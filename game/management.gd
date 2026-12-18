extends RefCounted

const Economy = preload("res://economy.gd")
const BUILDINGS := ["inn","farm"]
const Battle = preload("res://expedition.gd")
var inn = preload("res://inn_menu.gd").new()
var center = preload("res://pet_center.gd").new()
var collection = preload("res://collection.gd").new()
var expedition = preload("res://dungeon_menu.gd").new()
const Progress = preload("res://progress.gd")
const Pet = preload("res://companion.gd")
const Art = preload("res://item_art.gd")
const MUTED := Color("c7b6b3")
const EDGE := Color("835d5c")
const CARD := Color("403043")
const ROWS := 5
const HOUSE := [
	".......##...###..",
	"......#hh#..#b#..",
	".....#hRRR###b#..",
	"....#hRRRrr#bb#..",
	"...#hRRrRRrr#b#..",
	"..#hRRrrrRRrr##..",
	".#hRRr#hh#rRrr##.",
	"#hRRr#wwww#rRrrr#",
	"####BBBBBBBBB####",
	"..#BwwwwwwwwwB#..",
	"..#B###ww####B#..",
	"..#B#h#wB#hh#B#..",
	"..#B###wB#bb#B#..",
	"..#BwwwwB#bh#B#..",
	".#BBBBBBB#bb#BB#.",
	".###############."]
const HOUSE_INK := {"#":"382133","h":"ffca58","R":"fe7740","r":"b63c30",
	"B":"b96c39","b":"744034","w":"ffe4a0"}

var hud
var state: Progress
var page := ""
var index := -1
var search := LineEdit.new()
var offset := 0
var notice := ""
var confirming := ""
var settings_open := false
var heart_until := 0.0

func setup(owner) -> void:
	hud = owner
	search.hide()
	search.placeholder_text = "Search inventory"
	search.clear_button_enabled = true
	search.add_theme_font_size_override("font_size",21)
	search.text_changed.connect(func(_value): offset = 0)
	hud.add_child(search)

func layout() -> void:
	var r := rect(370,87,568,54)
	search.position = r.position
	search.size = r.size

func rect(x: int,y: int,w: int,h: int) -> Rect2:
	return hud.nest_rect(x,y,w,h)

func button() -> Rect2:
	return Rect2(hud.inset+Vector2(0,73),Vector2(198,58))

func build_button() -> Rect2:
	var pets := button()
	return Rect2(pets.position+Vector2(0,pets.size.y+8),pets.size)

func build_tab(i: int) -> Rect2:
	return rect(305+155*i,14,144,54)

func draw_button() -> void:
	hud.panel(build_button(),Color("275c54"))
	var build := build_button()
	Pet.pixels(hud,HOUSE,HOUSE_INK,build.position+Vector2(13,9),2.5)
	hud.label("Build",build.position+Vector2(122,18),20)
	hud.label("Management",build.position+Vector2(122,40),17,hud.GOLD)
	hud.panel(button(),Color("275c54"))
	Pet.portrait(hud,Progress.EGGS[0],button().position+Vector2(34,45),1.5,hud.nest_time)
	var center := button().get_center()+Vector2(8,0)
	var incubating: bool = not hud.inventory.nest.pods.is_empty()
	hud.label("Pets",center-Vector2(0,10 if incubating else 0),21)
	if incubating:
		hud.label("Egg ready!" if hud.last_timer<=0 else "Egg  ·  %ds" % hud.last_timer,center+Vector2(0,13),15,hud.GOLD)
	var hungry: int = hud.inventory.hungry().size()
	if hungry>0:
		var badge := button().end-Vector2(20,42)
		hud.draw_circle(badge,16,Color("bd3841"))
		hud.label(str(hungry),badge,18,Color.WHITE)

func open_support() -> void:
	open("collection")
	collection.support = true

func open(target: String, pet_index: int=-1) -> void:
	state = hud.inventory
	confirming = ""
	settings_open = pet_index>=0 and state.nest.pets[pet_index].kind in Progress.TRADERS
	page = target
	heart_until = 0.0
	index = pet_index
	offset = 0
	notice = ""
	search.clear()
	search.visible = page in ["bag","chest"] and not settings_open and not editing(Progress.MEDIC) and not editing(Progress.CUB)
	if page=="dungeon":
		expedition.enter(state)
	if page=="collection": collection.enter(state)
	layout()
	hud.pet_opened.emit()
	hud.reset_inputs()
	hud.get_parent().get_parent().set_physics_process(false)
	hud.queue_redraw()

func close() -> void:
	confirming = ""
	page = ""
	index = -1
	search.hide()
	hud.get_parent().get_parent().set_physics_process(true)
	hud.queue_redraw()

func items() -> Array:
	var tags: Array = Progress.ACCEPTS.get(state.nest.pets[index].kind,[]) if index>=0 else []
	return state.inventory_items(search.text,tags)

func row(i: int) -> Rect2:
	return rect(370,151+62*i,568,55)

func cargo(i: int) -> Rect2:
	return rect(36,288+i*67,291,58)

func job_card(j: int) -> Rect2:
	return rect(24+(j%5)*186,85+floori(j/5.0)*155,176,145)

func nest_button() -> Rect2:
	return rect(24,404,304,72)

func dungeon_button() -> Rect2:
	return rect(338,404,304,72)

func collection_button() -> Rect2:
	return rect(652,404,292,72)

func card_kind(j: int) -> String:
	var key: String = Progress.PET_ORDER[j]
	return state.dungeon.team[Battle.slot(key)] if key in Battle.TEAM else key

func feed_all_button() -> Rect2:
	return rect(456,13,420,60)

func trade_tab() -> Rect2:
	return rect(176,14,150,52)

func train_button() -> Rect2:
	return rect(270,202,58,58)

func upgrade_box() -> Rect2:
	return rect(244,81,480,378)

func upgrade_choice(accept: bool) -> Rect2:
	return rect(491 if accept else 270,374,207,60)

func dismiss_upgrade() -> void:
	confirming = ""
	search.visible = not settings_open and not editing(Progress.MEDIC) and not editing(Progress.CUB)

func upgrade_press(pos: Vector2) -> void:
	if not upgrade_box().has_point(pos) or upgrade_choice(false).has_point(pos):
		dismiss_upgrade()
	elif upgrade_choice(true).has_point(pos):
		var pet: Dictionary = state.nest.pets[index]
		if state.gold()<state.training_cost(pet):
			return
		dismiss_upgrade()
		notice = state.nest_action("upgrade","",Time.get_unix_time_from_system(),index)
		if notice=="":
			notice = state.reward_notice() if state.new_reward>0 else state.skill_text(pet)
			hud.traded.emit()

func draw_level(pet: Dictionary) -> void:
	var box := train_button()
	var at := box.get_center()
	var top: Vector2 = hud.gear_area().position
	hud.label(pet.name,top+Vector2(154,215),20,hud.GOLD)
	hud.label("Lv. %d   ·   %s" % [state.pet_level(pet),Progress.JOBS[pet.kind]],top+Vector2(154,245),18)
	if state.training_cost(pet)==0:
		hud.label("MAX",at,18,hud.GOLD)
		return
	var locked := state.deployed(pet.kind)
	hud.panel(box,hud.DARK if locked else Color("276049"),EDGE if locked else hud.GREEN)
	var ink: Color = MUTED if locked else hud.GREEN
	hud.draw_rect(Rect2(at+Vector2(-4,-3),Vector2(8,16)),ink)
	for i in 4:
		hud.draw_rect(Rect2(at+Vector2(-4-i*3,-15+i*3),Vector2(8+i*6,3)),ink)

func draw_upgrade() -> void:
	var pet: Dictionary = state.nest.pets[index]
	var next := pet.duplicate()
	next.training += 1
	var cost := state.training_cost(pet)
	var enough := state.gold()>=cost
	var at := upgrade_box().get_center()
	hud.draw_rect(Rect2(Vector2.ZERO,hud.size),Color("120b1bc9"))
	hud.panel(upgrade_box())
	hud.label("Upgrade " + pet.name,at+Vector2(0,-147),26,hud.GOLD)
	for future in [false,true]:
		var target: Dictionary = next if future else pet
		var y := -36 if future else -111
		var ink: Color = hud.GREEN if future else hud.CREAM
		hud.panel(Rect2(at+Vector2(-214,y),Vector2(428,68)),CARD,hud.GREEN if future else EDGE)
		hud.label(("Next" if future else "Current")+"  ·  Lv. %d" % state.pet_level(target),at+Vector2(0,y+19),17,ink)
		hud.label(state.skill_text(target),at+Vector2(0,y+45),20,ink)
	hud.label("Cost  ·  %d Gold" % cost,at+Vector2(0,59),21,hud.GOLD)
	var balance := state.gold()
	var hint := "%d Gold available" % balance if enough else "Need %d more Gold" % (cost-balance)
	hud.label(hint,at+Vector2(0,83),16,MUTED if enough else Color("ff9185"))
	hud.shop_choice(upgrade_choice(false),"Cancel",false)
	if enough:
		hud.shop_choice(upgrade_choice(true),"Upgrade",true)
	else:
		hud.panel(upgrade_choice(true),CARD,EDGE)
		hud.label("Upgrade",upgrade_choice(true).get_center(),21,MUTED)

func feed_button() -> Rect2:
	return rect(146,426,182,64)

func editing(kind: String) -> bool:
	return page=="bag" and state.nest.pets[index].kind==kind

func feed() -> void:
	var now := Time.get_unix_time_from_system()
	var meals := state.hungry(now).size() if index<0 else int(not state.fed(state.nest.pets[index],now))
	if meals==0:
		return
	var missing := maxi(0,meals-state.counts[Progress.FOOD])
	var cost: int = missing*Progress.Economy.BUY[Progress.FOOD]
	if cost>0 and confirming!="feed%d" % cost:
		confirming = "feed%d" % cost
		notice = "Buy %d Pet Food for %d Gold and feed now?" % [missing,cost]
		return
	confirming = ""
	notice = state.nest_action("feed_all" if index<0 else "feed","",now,index,cost)
	if notice=="":
		notice = state.reward_notice() if state.new_reward>0 else "Fed for today!"
		hud.traded.emit()

func detail_press(pos: Vector2) -> bool:
	var pet: Dictionary = state.nest.pets[index]
	if feed_button().has_point(pos):
		feed()
		return true
	if train_button().has_point(pos) and state.training_cost(pet)>0:
		confirming = ""
		if state.deployed(pet.kind):
			notice = "Wait for the team to return"
		else:
			notice = ""
			search.release_focus()
			search.hide()
			confirming = "upgrade"
		return true
	confirming = ""
	notice = ""
	if pet.kind in Progress.TRADERS and trade_tab().has_point(pos):
		settings_open = not settings_open
		search.visible = not settings_open
	elif rect(36,426,101,64).has_point(pos):
		heart_until = hud.nest_time+1.2
	elif pet.kind==Progress.MEDIC:
		if trade_tab().has_point(pos): open_support()
		elif state.in_center and rect(344,14,163,52).has_point(pos):
			center.enter("ward")
			open("center")
	elif pet.kind==Progress.CUB:
		return true
	elif settings_open:
		market_controls(pos)
	else:
		return false
	return true

func change(i: int, action: String, item: String="") -> void:
	if not state.pet_action(i,action,item):
		notice = "Could not save changes"
		return
	notice = ""
	if action=="give":
		notice = "Gave 1 " + Progress.NAMES[item].trim_suffix("s")
		if not state.nest.pets[i].bag.has(item):
			notice = "Planted 1 " + Progress.NAMES[Progress.SEEDS[item]]
	elif action=="take":
		notice = "Collected 1 "+Progress.NAMES[item].trim_suffix("s")
	if state.new_reward>0:
		notice = state.reward_notice()
	hud.traded.emit()

func press(pos: Vector2) -> void:
	if confirming=="upgrade":
		upgrade_press(pos)
		return
	if hud.close_button().has_point(pos) or not hud.gear_area().has_point(pos):
		close()
		return
	if page in BUILDINGS:
		for i in BUILDINGS.size():
			if build_tab(i).has_point(pos):
				if page!=BUILDINGS[i]:
					page = BUILDINGS[i]
					confirming = ""
					notice = ""
					inn.enter_after_restore = false
				return
		if page=="inn":
			inn.press(self,pos)
		else:
			field_press(pos)
		return
	if page=="dungeon":
		expedition.press(self,pos)
		return
	if page=="collection":
		collection.press(self,pos)
		return
	if page=="center":
		center.press(self,pos)
		return
	if page=="pets":
		if collection_button().has_point(pos):
			open("collection")
			return
		if nest_button().has_point(pos):
			close()
			hud.center_requested.emit()
			return
		if dungeon_button().has_point(pos):
			open("dungeon")
			return
		if feed_all_button().has_point(pos):
			feed()
			return
		confirming = ""
		notice = ""
		for j in Progress.PET_ORDER.size():
			if not job_card(j).has_point(pos):
				continue
			var kind: String = card_kind(j)
			var i := state.pet_index(kind)
			if i>=0:
				open("bag",i)
			else:
				close()
				hud.show_nest(true,kind)
			return
		return
	if rect(24,14,138,52).has_point(pos):
		open("pets")
		return
	if index>=0 and detail_press(pos):
		return
	if search.visible and search.get_rect().has_point(pos):
		search.grab_focus()
		return
	search.release_focus()
	var list := items()
	for j in mini(ROWS,list.size()-offset):
		if row(j).has_point(pos):
			var item: String = list[offset+j]
			if index<0:
				notice = "" if state.shortcut(item) else "Could not save changes"
				hud.traded.emit()
			elif state.accepts(state.nest.pets[index].kind,item):
				change(index,"give",item)
			return
	if index>=0:
		var bag: Dictionary = state.nest.pets[index].bag
		for j in bag.size():
			if state.nest.pets[index].kind not in [Progress.DONKEY,Progress.ROCCO,Progress.NIBBY] and cargo(j).has_point(pos):
				change(index,"take",bag.keys()[j])
				return
	if offset>0 and rect(370,466,90,51).has_point(pos):
		offset -= ROWS
	if list.size()>offset+ROWS and rect(848,466,90,51).has_point(pos):
		offset += ROWS

func draw() -> void:
	draw_page()
	if confirming=="upgrade":
		draw_upgrade()

func draw_page() -> void:
	hud.draw_rect(Rect2(Vector2.ZERO,hud.size),Color("120b1bbd"))
	if page=="dungeon":
		expedition.draw(self)
		return
	hud.panel(hud.gear_area())
	hud.shop_choice(hud.close_button(),"×",false)
	var top: Vector2 = hud.gear_area().position
	if page in BUILDINGS:
		hud.journal_line("Build Management",top+Vector2(26,49),hud.GOLD,25)
		for i in BUILDINGS.size():
			hud.shop_choice(build_tab(i),BUILDINGS[i].capitalize(),page==BUILDINGS[i])
		hud.label("%d Gold"%state.gold(),top+Vector2(748,42),23,hud.GOLD)
		if page=="inn":
			inn.draw(self,top)
		else:
			draw_fields(top)
		return
	if page=="collection":
		collection.draw(self)
		return
	if page=="center":
		center.draw(self,top)
		return
	if page=="pets":
		draw_pets(top)
		return
	hud.shop_choice(rect(24,14,138,52),"Pets",false)
	if index<0:
		hud.label("Global Inventory",top+Vector2(484,40),28,hud.GOLD)
	elif editing(Progress.MEDIC):
		hud.shop_choice(trade_tab(),"Collection",false)
		if state.in_center: hud.shop_choice(rect(344,14,163,52),"Infirmary",false)
	elif state.nest.pets[index].kind in Progress.TRADERS:
		hud.shop_choice(trade_tab(),"Inventory" if settings_open else "Settings",false)
	hud.panel(rect(22,87,320,429),CARD,EDGE)
	if index<0:
		Pet.pixels(hud,Pet.BOX,Pet.WOOD,top+Vector2(118,134),8)
		hud.label("Home Chest",top+Vector2(182,262),26,hud.GOLD)
		hud.label("Unlimited storage",top+Vector2(182,300),19)
		hud.label("Tap a stack to add or",top+Vector2(182,375),18,MUTED)
		hud.label("remove a bar shortcut.",top+Vector2(182,402),18,MUTED)
		hud.label("Full bar replaces selected slot.",top+Vector2(182,464),16,MUTED)
	else:
		var pet: Dictionary = state.nest.pets[index]
		Pet.pet_pose(hud,pet,top+Vector2(182,191),4,hud.nest_time,not state.fed(pet))
		draw_level(pet)
		for j in pet.bag.size():
			var key: String = pet.bag.keys()[j]
			var slot := cargo(j)
			hud.panel(slot,hud.DARK,EDGE)
			Art.icon(hud,key,slot.position+Vector2(26,29),2)
			hud.label("%s  ×%d" % [Progress.NAMES[key],pet.bag[key]],slot.get_center()+Vector2(12,0),17)
		if Battle.slot(pet.kind)>=0:
			hud.label(job_status(pet),top+Vector2(182,320),19,hud.GREEN)
			hud.label(Battle.skill(pet.kind),top+Vector2(182,363),14,MUTED)
		elif pet.kind==Progress.MEDIC:
			hud.label("On duty" if state.fed(pet) else "Hungry",top+Vector2(182,334),22,hud.GREEN if state.fed(pet) else hud.GOLD)
		elif pet.kind==Progress.CUB:
			hud.label(job_status(pet),top+Vector2(182,334),20,hud.GREEN)
		elif pet.bag.is_empty():
			hud.label("Empty",top+Vector2(182,334),22,MUTED)
		hud.shop_choice(rect(36,426,101,64),"Pet",false)
		var full := state.fed(pet)
		var meal := "Feed  ·  %d left" % state.counts[Progress.FOOD] if state.counts[Progress.FOOD]>0 else "Feed  ·  %d G" % Progress.Economy.BUY[Progress.FOOD]
		if confirming.begins_with("feed"):
			meal = "Buy & feed"
		hud.shop_choice(feed_button(),"Fed today" if full else meal,not full)
		if heart_until>hud.nest_time:
			var at := top+Vector2(222,115+30*(heart_until-hud.nest_time))
			Pet.pixels(hud,[".##.##.","#######","#######",".#####.","..###..","...#..."],{"#":"ff7798"},at,4)
		hud.label(state.skill_text(pet),top+Vector2(182,273),15,MUTED)
		if pet.kind==Progress.CUB:
			draw_feeder(top)
			return
		if pet.kind==Progress.MEDIC:
			draw_medic(top)
			return
		if settings_open:
			market_controls()
			hud.label(notice,top+Vector2(654,491),17,hud.GOLD)
			return
	var list := items()
	if offset>=list.size():
		offset = maxi(0,offset-ROWS)
	if list.is_empty():
		hud.label("No items found",top+Vector2(654,288),22,MUTED)
	for j in mini(ROWS,list.size()-offset):
		var item: String = list[offset+j]
		var enabled := index<0 or state.accepts(state.nest.pets[index].kind,item)
		var r := row(j)
		hud.panel(r,hud.DARK,hud.GREEN if enabled else EDGE)
		Art.icon(hud,item,r.position+Vector2(32,27),2.4)
		hud.journal_line(Progress.NAMES[item],r.position+Vector2(66,34),hud.CREAM if enabled else MUTED,19)
		hud.label("×%d" % state.counts[item],r.position+Vector2(339,27),18)
		var prompt := "Give 1" if enabled else "Unavailable"
		if index<0:
			prompt = "Unpin" if state.slots.has(item) else "Pin to bar"
		hud.label(prompt,r.position+Vector2(482,27),18,hud.GREEN if enabled else MUTED)
	if offset>0:
		hud.shop_choice(rect(370,466,90,51),"<",false)
	if list.size()>offset+ROWS:
		hud.shop_choice(rect(848,466,90,51),">",false)
	hud.label(notice if notice!="" else "%d items" % list.size(),top+Vector2(654,491),17,hud.GOLD)

func draw_feeder(top: Vector2) -> void:
	hud.panel(rect(366,87,572,368),CARD,EDGE)
	var c := top+Vector2(652,0)
	hud.label("Daily feeding  ·  6 AM",c+Vector2(0,133),25,hud.GOLD)
	Art.icon(hud,Progress.FOOD,c+Vector2(0,202),4)
	hud.label("Pet Food  ×%d    ·    %d hungry" % [state.counts[Progress.FOOD],state.hungry().size()],c+Vector2(0,267),21)
	hud.label("Uses stored food first, then buys the rest",c+Vector2(0,312),18,MUTED)
	hud.label("for %d Gold each at the market." % Economy.BUY[Progress.FOOD],c+Vector2(0,338),18,MUTED)
	hud.label("Eats last and stays awake even when hungry.",c+Vector2(0,402),18,hud.GREEN)
	hud.label(notice if notice!="" else "%d Gold" % state.gold(),c+Vector2(0,486),18,hud.GOLD)

func draw_medic(top: Vector2) -> void:
	hud.panel(rect(366,87,572,368),CARD,EDGE)
	var c := top+Vector2(652,0)
	hud.label("Infirmary",c+Vector2(0,133),26,hud.GOLD)
	hud.label("Treatment times while fed",c+Vector2(0,176),19)
	for i in 2:
		var y := 246+i*65
		var seconds: int = Progress.Care.RECOVERY[i]
		hud.journal_line(["Defeat","Boss defeat"][i],top+Vector2(408,y+7),hud.CREAM,19)
		hud.label(expedition.duration(seconds),c+Vector2(47,y),20,MUTED)
		hud.label("→",c+Vector2(112,y),21,hud.CREAM)
		hud.label(expedition.duration(roundi(seconds*(1.0-state.medic_percent()/100.0))),c+Vector2(180,y),21,hud.GREEN)
	hud.label("Feed daily to shorten ongoing and new treatments.",c+Vector2(0,410),17,MUTED)
	hud.label(notice if notice!="" else "%d Gold" % state.gold(),c+Vector2(0,486),18,hud.GOLD)

func delivery_status(pet: Dictionary) -> String:
	if not state.fed(pet):
		return "Sleeping"
	if not pet.bag.is_empty():
		return "To chest"
	var source := state.awake_worker(Progress.MONKEY)
	if source>=0 and not state.nest.pets[source].bag.is_empty():
		return "Picking up"
	return "Returning" if pet.get("travel",0)>0 else "Waiting for crops"

func draw_pets(top: Vector2) -> void:
	hud.label("Pets",top+Vector2(83,42),30,hud.GOLD)
	Art.icon(hud,Progress.FOOD,top+Vector2(170,42),2.6)
	hud.label("×%d" % state.counts[Progress.FOOD],top+Vector2(225,42),19)
	hud.label("%d Gold" % state.gold(),top+Vector2(350,42),20,hud.GOLD)
	var count := state.hungry().size()
	var title := "No pets yet" if state.nest.pets.is_empty() else "All Pets Fed"
	if count>0:
		title = "Feed All  ·  %d hungry" % count
		if confirming.begins_with("feed"):
			title = "Confirm & feed  ·  %s Gold" % confirming.trim_prefix("feed")
	hud.shop_choice(feed_all_button(),title,count>0)
	for j in Progress.PET_ORDER.size():
		var kind: String = card_kind(j)
		var i := state.pet_index(kind)
		var box := job_card(j)
		var center := box.get_center()
		hud.panel(box,CARD if i>=0 else hud.DARK,EDGE)
		var title_text: String = Progress.SPECIES[kind]
		var status := "Unlock  ·  %d G" % Progress.Economy.UNLOCK.get(kind,0)
		var ink: Color = hud.GOLD
		if i>=0:
			var pet: Dictionary = state.nest.pets[i]
			title_text = "%s  ·  Lv. %d" % [pet.name,state.pet_level(pet)]
			Pet.pet_pose(hud,pet,center-Vector2(0,6),2.1,hud.nest_time,not state.fed(pet))
			status = job_status(pet)
			ink = hud.GREEN if status=="Working" else hud.GOLD
		else:
			Art.icon(hud,kind,center-Vector2(0,37),3.3)
			if state.nest.basket.has(kind):
				status = "In basket"
			elif state.pending_egg(kind):
				status = "Hatching  ·  %ds" % maxi(0,ceili(state.pod_for(kind).ready-Time.get_unix_time_from_system()))
		var font := ThemeDB.fallback_font
		var px := 17
		while px>10 and font.get_string_size(title_text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>158:
			px -= 1
		hud.label(title_text,center+Vector2(0,9),px)
		hud.label(Progress.JOBS[kind],center+Vector2(0,33),16,MUTED)
		hud.label(status,center+Vector2(0,55),15,ink)
	var ready := int(state.dungeon.shards.get(Progress.MEDIC,0)>=Battle.COST)
	for key in Battle.SPECIAL:
		if state.pet_index(key)<0 and state.dungeon.shards.get(key,0)>=Battle.COST: ready += 1
	var book := collection_button()
	hud.panel(book,Color("512e52"),hud.GREEN if ready else hud.GOLD)
	collection.gem(hud,Battle.SPECIAL[2],book.get_center()-Vector2(99,0),7,true)
	hud.label("Collection",book.get_center()+Vector2(19,-12),21,hud.GOLD)
	hud.label("%d ready to unlock" % ready if ready else "Shards & team",book.get_center()+Vector2(19,14),16,hud.CREAM)
	var nest := nest_button()
	hud.panel(nest,Color("22594f"),hud.GREEN)
	Art.icon(hud,state.nest.pods[0].kind if not state.nest.pods.is_empty() else Progress.EGGS[0],nest.get_center()-Vector2(90,0),3.5)
	hud.label("Pet Center",nest.get_center()+Vector2(26,-12),21,hud.GOLD)
	hud.label("Eggs & care",nest.get_center()+Vector2(26,14),16,hud.CREAM)
	var cave := dungeon_button()
	hud.panel(cave,Color("38355e"),hud.GOLD)
	Art.icon(hud,"dungeon",cave.get_center()-Vector2(90,0),3.0)
	hud.label("Dungeon",cave.get_center()+Vector2(26,-12),21,hud.GOLD)
	hud.label("Watch battle" if not state.dungeon.run.is_empty() else "Send team",cave.get_center()+Vector2(26,14),16,hud.CREAM)
	hud.label(notice if notice!="" else "Tap a pet to manage it. Meals reset at 6 AM.",top+Vector2(484,502),18,hud.GOLD if notice else MUTED)

func job_status(pet: Dictionary) -> String:
	if pet.kind==Progress.CUB: return state.feeder.status(state.nest.get("breakfast",{}))
	if state.deployed(pet.kind): return "On expedition"
	if not state.patient(pet.kind).is_empty(): return "Recovering"
	if state.producing(pet.kind): return "Shard forge" if state.fed(pet) else "Forge · Hungry"
	if not state.fed(pet): return "Hungry"
	if Battle.slot(pet.kind)>=0: return "Ready"
	match pet.kind:
		Progress.ELEPHANT:
			if pet.bag.is_empty(): return "No seeds"
		Progress.DONKEY: return delivery_status(pet)
		Progress.ROCCO:
			if not pet.bag.is_empty(): return "To market"
			if pet.get("travel",0)>0: return "Returning"
			if pet.get(Progress.ROOT,-1)<0 and pet.get(Progress.BERRY,-1)<0: return "Sales off"
			return "Waiting for crops"
		Progress.NIBBY:
			if not pet.bag.is_empty(): return "To Pippo"
			if state.awake_worker(Progress.ELEPHANT)<0: return "Needs Pippo"
			return "Restocking" if state.seed_order(pet)>0 else "Waiting"
	return "Working"

func market_controls(pos: Variant=null) -> bool:
	var top: Vector2 = hud.gear_area().position
	var pet: Dictionary = state.nest.pets[index]
	var seller: bool = pet.kind==Progress.ROCCO
	if pos==null:
		hud.panel(rect(370,87,568,371),CARD,EDGE)
		hud.label("Auto-sell" if seller else "Supply Pippo",top+Vector2(654,128),24,hud.GOLD)
		hud.label("Keep this many in the chest" if seller else "Use stored seeds before spending Gold",top+Vector2(654,164),18,MUTED)
		hud.label("Off disables sales. 0 sells all." if seller else "New orders start when you leave this pet.",top+Vector2(654,421),17,MUTED)
	for n in ([0,1] if seller else [2,3,4]):
		var key: String = ["sunroot","berrybean","seed","minimum","reserve"][n]
		var y: int = [218,296,196,266,336][n]
		var defaults := Progress.SALES if n<2 else Progress.SUPPLY
		var value = pet.get(key,defaults[key])
		if n==2:
			for j in 2:
				var seed: String = Progress.SEEDS.keys()[j]
				var box := rect(420+j*254,y,246,48)
				if pos==null:
					hud.shop_choice(box,Progress.NAMES[seed],value==seed)
				elif box.has_point(pos):
					return set_option(pet.kind,key,seed)
			continue
		var step := 5 if n==4 else 1
		var low := -1 if n<2 else 1 if n==3 else 0
		var title: String = [Progress.NAMES[Progress.ROOT],Progress.NAMES[Progress.BERRY],"","Restock below","Keep Gold"][n]
		if pos==null:
			hud.journal_line(title,top+Vector2(424,y+31),hud.CREAM,18)
			hud.label("Off" if value<0 else str(int(value)),top+Vector2(766,y+24),20,hud.GOLD)
		for j in 2:
			var button_rect := rect(620+j*218,y,84,48)
			if pos==null:
				hud.shop_choice(button_rect,"−" if j==0 else "+",false)
			elif button_rect.has_point(pos):
				return set_option(pet.kind,key,clampi(int(value)+(step if j else -step),low,9999))
	return false

func set_option(kind: String,key: String,value: Variant) -> bool:
	notice = "" if state.configure_trade(kind,key,value) else "Could not save settings"
	return true

func field_button() -> Rect2:
	return rect(284,416,400,68)

func field_press(pos: Vector2) -> void:
	if not field_button().has_point(pos) or state.at_limit(Economy.FIELD):
		confirming = ""
		return
	if state.gold()<state.price(Economy.FIELD):
		notice = "Not enough Gold"
	elif confirming!=Economy.FIELD:
		confirming = Economy.FIELD
		return
	elif state.upgrade(Economy.FIELD):
		notice = "All four beds upgraded to level %d" % state.levels.field
		hud.traded.emit()
	else:
		notice = "Could not save. No Gold spent."
	confirming = ""

func draw_fields(top: Vector2) -> void:
	var level := int(state.levels.field)
	Art.icon(hud,Progress.ROOT,top+Vector2(77,122),4)
	Art.icon(hud,Progress.BERRY,top+Vector2(891,122),4)
	hud.label("Field level %d   ·   All four beds" % level,top+Vector2(484,106),25,hud.GOLD)
	hud.label("Each harvest gives one crop or a larger yield. Figgy’s bonus stacks.",top+Vector2(484,143),18)
	var columns := [146,362,585,799]
	var headers := ["Level","Multi-crop chance","Total if triggered","Cost"]
	for i in columns.size():
		hud.label(headers[i],top+Vector2(columns[i],186),18,hud.GOLD)
	for tier in range(1,Economy.FIELD_MAX+1):
		var row := rect(48,204+(tier-1)*40,872,37)
		hud.panel(row,Color("22594f") if tier==level else hud.DARK,hud.GREEN if tier==level else Color("644b50"))
		var amount := "—" if tier==1 else "2" if tier==2 else "2–%d" % tier
		var price := "Owned" if tier<=level else "%d Gold" % Economy.cost(Economy.FIELD,tier-1)
		var values := [str(tier)+"  ·  Current" if tier==level else str(tier),"%d%%" % Economy.extra_chance(tier),amount,price]
		for i in columns.size():
			hud.label(values[i],Vector2(top.x+columns[i],row.get_center().y),18,hud.GREEN if tier==level else hud.CREAM)
	var maxed := state.at_limit(Economy.FIELD)
	var caption := "Max field level"
	if not maxed:
		var action := "Confirm" if confirming==Economy.FIELD else "Upgrade"
		caption = "%s to Lv. %d   ·   %d Gold" % [action,level+1,state.price(Economy.FIELD)]
	hud.shop_choice(field_button(),caption,not maxed and state.gold()>=state.price(Economy.FIELD))
	hud.label(notice if notice!="" else "Applies to hand picking and automatic harvesting.",top+Vector2(484,508),18,hud.GOLD if notice else hud.CREAM)
