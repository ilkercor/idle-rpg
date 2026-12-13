extends RefCounted

const Progress = preload("res://progress.gd")
const Pet = preload("res://companion.gd")
const Art = preload("res://item_art.gd")
const MUTED := Color("c7b6b3")
const EDGE := Color("835d5c")
const CARD := Color("403043")
const ROWS := 5

var hud
var state: Progress
var page := ""
var index := -1
var search := LineEdit.new()
var offset := 0
var notice := ""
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
	return Rect2(hud.inset+Vector2(0,141),Vector2(198,58))

func draw_button() -> void:
	hud.panel(button(),Color("275c54"))
	Pet.portrait(hud,Progress.EGGS[0],button().position+Vector2(34,45),1.5,hud.nest_time)
	hud.label("Pets",button().get_center()+Vector2(16,0),22)

func open(target: String, pet_index: int=-1) -> void:
	state = hud.inventory
	page = target
	heart_until = 0.0
	index = pet_index
	offset = 0
	notice = ""
	search.clear()
	search.visible = page!="farm"
	layout()
	hud.pet_opened.emit()
	hud.reset_inputs()
	hud.get_parent().get_parent().set_physics_process(false)
	hud.queue_redraw()

func close() -> void:
	page = ""
	search.hide()
	hud.get_parent().get_parent().set_physics_process(true)
	hud.queue_redraw()

func items() -> Array:
	var tags: Array = Progress.ACCEPTS[state.nest.pets[index].kind] if index>=0 else []
	return state.inventory_items(search.text,tags)

func row(i: int) -> Rect2:
	return rect(370,151+62*i,568,55)

func cargo(i: int) -> Rect2:
	return rect(36,288+i*67,291,58)

func job_card(j: int) -> Rect2:
	return rect(28+j*184,81,176,401)

func action_box(j: int) -> Rect2:
	return Rect2(job_card(j).position+Vector2(8,322),Vector2(160,62))

func portrait_box(j: int) -> Rect2:
	return Rect2(job_card(j).position+Vector2(4,84),Vector2(168,222))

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
	if hud.close_button().has_point(pos) or not hud.gear_area().has_point(pos):
		close()
		return
	if page=="farm":
		for j in Progress.FARM_PETS.size():
			var i := state.pet_index(Progress.FARM_PETS[j])
			if action_box(j).has_point(pos):
				if i<0:
					close()
					hud.show_nest(true)
				else:
					change(i,"assign")
				return
			if i<0:
				continue
			if portrait_box(j).has_point(pos):
				open("bag",i)
				return
		return
	if search.get_rect().has_point(pos):
		search.grab_focus()
		return
	search.release_focus()
	if rect(24,14,138,52).has_point(pos):
		open("farm")
		return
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
		if rect(36,426,101,64).has_point(pos):
			heart_until = hud.nest_time+1.2
			return
		if rect(146,426,182,64).has_point(pos):
			notice = state.nest_action("feed","",Time.get_unix_time_from_system(),index)
			if notice=="":
				notice = "Fed for today!"
				hud.traded.emit()
			return
		var bag: Dictionary = state.nest.pets[index].bag
		for j in bag.size():
			if state.nest.pets[index].kind!=Progress.DONKEY and cargo(j).has_point(pos):
				change(index,"take",bag.keys()[j])
				return
	if offset>0 and rect(370,466,90,51).has_point(pos):
		offset -= ROWS
	if list.size()>offset+ROWS and rect(848,466,90,51).has_point(pos):
		offset += ROWS

func draw() -> void:
	hud.draw_rect(Rect2(Vector2.ZERO,hud.size),Color("120b1bbd"))
	hud.panel(hud.gear_area())
	hud.shop_choice(hud.close_button(),"×",false)
	var top: Vector2 = hud.gear_area().position
	if page=="farm":
		hud.label("Pets   /   Farm",top+Vector2(484,41),30,hud.GOLD)
		for j in Progress.FARM_PETS.size():
			draw_job(j,Vector2(job_card(j).get_center().x,top.y))
		hud.label(notice if notice!="" else "Tap a pet to open its inventory. Feed and rename pets in the Nest.",top+Vector2(484,504),18,MUTED)
		return
	hud.shop_choice(rect(24,14,138,52),"Pets",false)
	hud.label("Global Inventory",top+Vector2(484,40),28,hud.GOLD)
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
		hud.label(pet.name,top+Vector2(182,215),20,hud.GOLD)
		hud.label("Lv. %d   ·   %s" % [state.pet_level(pet),Progress.JOBS[pet.kind]],top+Vector2(182,249),18)
		for j in pet.bag.size():
			var key: String = pet.bag.keys()[j]
			var slot := cargo(j)
			hud.panel(slot,hud.DARK,EDGE)
			Art.icon(hud,key,slot.position+Vector2(26,29),2)
			hud.label("%s  ×%d" % [Progress.NAMES[key],pet.bag[key]],slot.get_center()+Vector2(12,0),17)
		if pet.bag.is_empty():
			hud.label("Empty",top+Vector2(182,334),22,MUTED)
		hud.shop_choice(rect(36,426,101,64),"Pet",false)
		var full := state.fed(pet)
		hud.shop_choice(rect(146,426,182,64),"Fed today" if full else "Feed  ·  %d left" % state.counts[Progress.FOOD],not full)
		if heart_until>hud.nest_time:
			var at := top+Vector2(222,115+30*(heart_until-hud.nest_time))
			Pet.pixels(hud,[".##.##.","#######","#######",".#####.","..###..","...#..."],{"#":"ff7798"},at,4)
		var hint := "No supplies needed"
		match pet.kind:
			Progress.ELEPHANT: hint = "Seeds only  ·  Tap a stack to return 1"
			Progress.MONKEY: hint = "Tap a crop to collect 1"
			Progress.CUB: hint = state.skill_text(pet)
			Progress.DONKEY: hint = "%d / %d  ·  %s" % [state.cargo_size(pet),state.load_limit(pet),delivery_status(pet)]
		hud.label(hint,top+Vector2(182,273),15,MUTED)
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

func delivery_status(pet: Dictionary) -> String:
	if not state.fed(pet):
		return "Sleeping"
	if not pet.working:
		return "Off duty"
	if not pet.bag.is_empty():
		return "To chest"
	var source := state.awake_worker(Progress.MONKEY)
	if source>=0 and not state.nest.pets[source].bag.is_empty():
		return "Picking up"
	return "Returning" if pet.get("travel",0)>0 else "Waiting for crops"

func draw_job(j: int,center: Vector2) -> void:
	var kind: String = Progress.FARM_PETS[j]
	var i := state.pet_index(kind)
	hud.panel(job_card(j),CARD,EDGE)
	hud.label(Progress.JOBS[kind],center+Vector2(0,114),22,hud.GOLD)
	if i<0:
		Pet.portrait(hud,kind,center+Vector2(0,273),4.5,hud.nest_time)
		hud.label(Progress.SPECIES[kind]+"  ·  %d G" % Progress.Economy.UNLOCK[kind],center+Vector2(0,347),16)
		hud.shop_choice(action_box(j),"Open Nest",true)
		return
	var pet: Dictionary = state.nest.pets[i]
	var status := "Working" if pet.working else "Available"
	if kind==Progress.CUB and pet.working:
		status = "Warming egg" if state.hatch_left(Time.get_unix_time_from_system())>0 else "Keeping warm"
	if kind==Progress.DONKEY and pet.working:
		status = delivery_status(pet)
	if not state.fed(pet):
		status = "Tap to feed"
	hud.label(status,center+Vector2(0,151),16,hud.GREEN if state.fed(pet) else hud.GOLD)
	Pet.pet_pose(hud,pet,center+Vector2(0,295),3.6,hud.nest_time,not state.fed(pet))
	hud.label("%s   ·   Lv. %d" % [pet.name,state.pet_level(pet)],center+Vector2(0,324),12 if pet.name.length()>10 else 15)
	var supply := "All beds" if kind!=Progress.ELEPHANT else "%d seeds" % (pet.bag.get(Progress.ROOT_SEED,0)+pet.bag.get(Progress.BERRY_SEED,0))
	if kind==Progress.CUB:
		supply = "+%d%% heat" % state.heat_percent(pet)
	elif kind==Progress.MONKEY:
		supply = "%d crops" % state.cargo_size(pet)
	elif kind==Progress.DONKEY:
		supply = "Load %d/%d" % [state.cargo_size(pet),state.load_limit(pet)]
	hud.label(supply,center+Vector2(0,365),14,MUTED)
	hud.shop_choice(action_box(j),"Unassign" if pet.working else "Assign",not pet.working)
