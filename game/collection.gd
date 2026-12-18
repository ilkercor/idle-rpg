extends RefCounted

const Battle = preload("res://expedition.gd")
const Progress = preload("res://progress.gd")
const Pet = preload("res://companion.gd")
const ORDER := Battle.TEAM + Battle.SPECIAL
const CARD := Color("40334e")
const EDGE := Color("80657e")
const MUTED := Color("e0c8bf")
const GEM := ["..#..",".#W#.","#WLL#","#LLM#",".#M#.","..#.."]
var support := false
var selected := 3
var reward := ""
var revealed := -1.0
var message := ""

func enter(s: Progress) -> void:
	revealed = -1
	message = ""
	reward = ""
	support = s.dungeon.shards.get(Progress.MEDIC,0)>=Battle.COST
	for kind in Battle.SPECIAL:
		if s.pet_index(kind)<0 and s.dungeon.shards.get(kind,0)>=Battle.COST:
			selected = ORDER.find(kind)
			return

func tab(ui,is_support: bool) -> Rect2:
	return ui.rect(430 if is_support else 190,15,222,52)

func card(ui,i: int) -> Rect2:
	return ui.rect(23+185*(i%3),86+145*floori(i/3.0),175,136)

func action(ui) -> Rect2:
	return ui.rect(605,439,316,60)

func manage(ui) -> Rect2:
	return ui.rect(605,375,316,52)

func press(ui,pos: Vector2) -> void:
	var s: Progress = ui.state
	var kind: String = Progress.MEDIC if support else ORDER[selected]
	var idx := s.pet_index(kind)
	if revealed>=0:
		if ui.hud.nest_time-revealed>1.1:
			revealed = -1
		return
	if ui.rect(24,15,138,52).has_point(pos):
		ui.open("pets")
		return
	if ui.rect(702,15,171,52).has_point(pos):
		ui.open("dungeon")
		return
	for side in [false,true]:
		if tab(ui,side).has_point(pos):
			support = side
			message = ""
			return
	if support and idx>=0:
		if action(ui).has_point(pos):
			ui.open("bag",idx)
		return
	for i in ORDER.size():
		if not support and card(ui,i).has_point(pos):
			selected = i
			message = ""
			return
	if idx>=0 and manage(ui).has_point(pos):
		ui.open("bag",idx)
		return
	if not action(ui).has_point(pos): return
	message = ""
	if idx>=0:
		if not s.dungeon.team.has(kind):
			message = s.select_member(kind)
	elif kind in Battle.TEAM:
		ui.close()
		ui.hud.show_nest(true,kind)
		return
	elif s.dungeon.shards.get(kind,0)>=Battle.COST:
		message = s.unlock_special(kind)
		if message=="":
			revealed = ui.hud.nest_time
			reward = s.reward_notice() if s.new_reward>0 else ""
	ui.hud.traded.emit()

func gem(h,kind: String,center: Vector2,px: float,lit: bool) -> void:
	var ink := Pet.special_ink(kind)
	if not lit: ink = {"#":"20172e","W":"786b83","L":"564961","M":"3a324a"}
	Pet.pixels(h,GEM,ink,center-Vector2(2.5,3)*px,px)

func draw(ui) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var top: Vector2 = h.gear_area().position
	var kind: String = Progress.MEDIC if support else ORDER[selected]
	if revealed>=0:
		celebrate(h,kind,top+Vector2(484,260),h.nest_time-revealed)
		return
	h.shop_choice(ui.rect(24,15,138,52),"Pets",false)
	h.shop_choice(tab(ui,false),"Battle Pets",not support)
	h.shop_choice(tab(ui,true),"Support Pets",support)
	h.shop_choice(ui.rect(702,15,171,52),"Dungeon",false)
	if support:
		draw_support(ui,top)
		return
	for i in ORDER.size():
		var key: String = ORDER[i]
		var box := card(ui,i)
		var c := box.get_center()
		var owned := s.pet_index(key)>=0
		var equipped: bool = owned and s.dungeon.team.has(key)
		var count := int(s.dungeon.shards.get(key,0))
		var ready := not owned and count>=Battle.COST
		h.panel(box,CARD if owned or ready else Color("352b43"),h.GOLD if selected==i else (h.GREEN if ready or equipped else EDGE))
		if owned or i<3:
			Pet.battle_pet(h,key,c+Vector2(0,3),2.25,h.nest_time)
		else:
			Pet.special_pose(h,key,c+Vector2(0,3),2.25,0,true)
		h.label(Progress.SPECIES[key],c+Vector2(0,20),18,h.CREAM)
		var status := "In team" if equipped else ("Owned" if owned else "Egg shop")
		if i>=3 and not owned: status = "Unlock!" if ready else "%d / 6 shards" % count
		h.label(status,c+Vector2(0,46),16,h.GREEN if equipped or ready else MUTED)
	h.panel(ui.rect(583,86,360,426),CARD,EDGE)
	var center := top+Vector2(763,0)
	var idx := s.pet_index(kind)
	var zone := Battle.SPECIAL.find(kind)
	var title: String = Progress.SPECIES[kind]
	var role: String = Progress.JOBS[kind]
	if zone>=0: role = Battle.RARITY[zone]+"   ·   "+role
	h.label(title,center+Vector2(0,120),26,h.GOLD)
	h.label(role,center+Vector2(0,154),18,h.GREEN)
	h.label(Battle.skill(kind),center+Vector2(0,186),16)
	var caption := "Egg shop"
	var enabled := true
	if zone>=0:
		var count := int(s.dungeon.shards.get(kind,0))
		for j in Battle.COST:
			gem(h,kind,center+Vector2((j-2.5)*44,226),5,idx>=0 or j<count)
		h.label("%d spare shards" % count if idx>=0 else "%d / 6 shards" % count,center+Vector2(0,261),18,h.GOLD)
		h.label(Battle.REGIONS[zone]+"   ·   %d–%d" % [1+zone*50,50+zone*50],center+Vector2(0,297),18)
		h.label("Repeats every 300 floors",center+Vector2(0,321),15,MUTED)
		h.label("Normal %d%%   ·   Boss %d%%" % [Battle.CHANCE[zone],Battle.CHANCE[zone]*4],center+Vector2(0,348),16,MUTED)
		caption = "Unlock" if count>=Battle.COST else "Locked"
		enabled = count>=Battle.COST
		if idx<0: h.label("1 guaranteed per new boss floor",center+Vector2(0,389),16,h.GREEN)
	else:
		Pet.battle_pet(h,kind,center+Vector2(0,310),4,h.nest_time)
		h.label("Standard   ·   Egg shop",center+Vector2(0,344),18,MUTED)
	if idx>=0:
		h.shop_choice(manage(ui),"Manage pet",false)
		enabled = not s.dungeon.team.has(kind) and s.dungeon.run.is_empty()
		caption = "In team" if s.dungeon.team.has(kind) else ("Use as "+Progress.JOBS[kind] if enabled else "Team away")
	if message!="":
		h.label(message,top+Vector2(376,68),15,Color("ff9785"))
	if enabled: h.shop_choice(action(ui),caption,true)
	else:
		h.panel(action(ui),h.DARK,EDGE)
		h.label(caption,action(ui).get_center(),20,MUTED)

func draw_support(ui,top: Vector2) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var level := s.medic_level()
	var count := int(s.dungeon.shards.get(Progress.MEDIC,0))
	var ready := count>=Battle.COST
	h.panel(ui.rect(25,88,391,421),CARD,h.GREEN if ready else h.GOLD)
	h.label("Mendingpaw",top+Vector2(220,136),28,h.GOLD)
	h.label("Infirmary  ·  Support",top+Vector2(220,173),19,MUTED)
	h.draw_circle(top+Vector2(220,292),97,Color("302339"))
	Pet.medic(h,top+Vector2(220,357),6,h.nest_time)
	for j in Battle.COST:
		gem(h,Progress.MEDIC,top+Vector2(220+(j-2.5)*48,425),5,level>0 or j<count)
	h.label("Owned  ·  Lv. %d" % level if level>0 else "%d / 6 shards" % count,top+Vector2(220,470),21,h.GREEN if ready or level>0 else MUTED)
	var c := top+Vector2(686,0)
	h.label("Shorter recovery for every pet",c+Vector2(0,144),23,h.GOLD)
	h.label("Feed Mendingpaw daily to shorten treatment.",c+Vector2(0,190),18)
	h.label("Lv. 1   −10%     ·     Lv. 5   −50%",c+Vector2(0,227),21,h.GREEN)
	h.panel(ui.rect(445,271,482,137),CARD,EDGE)
	if level>0:
		h.label("On duty" if s.awake_worker(Progress.MEDIC)>=0 else "Hungry",c+Vector2(0,310),22,h.GOLD)
		h.label("Feed and upgrade in pet details.",c+Vector2(0,360),18)
	elif ready:
		h.label("6 matching shards collected!",c+Vector2(0,310),21,h.GREEN)
		h.label("Combine them to unlock Mendingpaw.",c+Vector2(0,360),18)
	else:
		h.label("Complete Into the Depths",c+Vector2(0,310),21,h.GOLD)
		h.label("Return from your first dungeon expedition.",c+Vector2(0,360),18)
	h.shop_choice(action(ui),"Manage pet" if level>0 else ("Unlock" if ready else "Locked"),level>0 or ready)
	if message!="": h.label(message,top+Vector2(510,77),16,Color("ff9785"))

func celebrate(h,kind: String,c: Vector2,t: float) -> void:
	var ink := Pet.special_ink(kind)
	var hue := Color(ink.L)
	var u := clampf(t/0.8,0,1)
	for i in 6:
		var angle := TAU*i/6+t*2
		var pos := c+Vector2.from_angle(angle)*(1-u*u)*164
		if u<1: gem(h,kind,pos,6,true)
	if u<1: return
	var burst := clampf((t-0.8)/0.55,0,1)
	for i in 24:
		var dir := Vector2.from_angle(i*TAU/24)
		var pos := c+dir*(68+burst*(80+(i%3)*16))
		h.draw_line(pos,pos+dir*(3+22*(1-burst)),Color(hue,1-burst*0.8),3)
	h.draw_circle(c,94,Color(hue,0.16))
	h.draw_arc(c,97,0,TAU,80,hue,3)
	var feet := c+Vector2(0,64-sin(burst*PI)*18)
	if support: Pet.medic(h,feet,6,h.nest_time)
	else: Pet.battle_pet(h,kind,feet,6,h.nest_time)
	h.label("New support pet!" if support else "New battle pet!",c-Vector2(0,166),29,h.GOLD)
	h.label(Progress.SPECIES[kind],c+Vector2(0,154),31,h.CREAM)
	if reward!="": h.label(reward,c-Vector2(0,208),20,h.GREEN)
	h.label("Feed Mendingpaw to shorten recovery." if support else "Feed your pet and choose it for your team.",c+Vector2(0,191),18,MUTED)
	if t>1.1: h.label("Tap to continue",c+Vector2(0,233),17,h.GOLD)
