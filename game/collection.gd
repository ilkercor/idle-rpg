extends RefCounted

const Battle = preload("res://expedition.gd")
const Progress = preload("res://progress.gd")
const Pet = preload("res://companion.gd")
const ORDER := Battle.TEAM + Battle.SPECIAL
const CARD := Color("40334e")
const EDGE := Color("80657e")
const MUTED := Color("e0c8bf")
const GEM := ["..#..",".#W#.","#WLL#","#LLM#",".#M#.","..#.."]
var selected := 3
var revealed := -1.0
var message := ""

func enter(s: Progress) -> void:
	revealed = -1
	message = ""
	for kind in Battle.SPECIAL:
		if s.pet_index(kind)<0 and s.dungeon.shards.get(kind,0)>=Battle.COST:
			selected = ORDER.find(kind)
			return

func card(ui,i: int) -> Rect2:
	return ui.rect(23+185*(i%3),86+145*floori(i/3.0),175,136)

func action(ui) -> Rect2:
	return ui.rect(605,439,316,60)

func manage(ui) -> Rect2:
	return ui.rect(605,375,316,52)

func press(ui,pos: Vector2) -> void:
	var s: Progress = ui.state
	var kind: String = ORDER[selected]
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
	for i in ORDER.size():
		if card(ui,i).has_point(pos):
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
		if message=="": revealed = ui.hud.nest_time
	ui.hud.traded.emit()

func gem(h,kind: String,center: Vector2,px: float,lit: bool) -> void:
	var ink := Pet.special_ink(kind)
	if not lit: ink = {"#":"20172e","W":"786b83","L":"564961","M":"3a324a"}
	Pet.pixels(h,GEM,ink,center-Vector2(2.5,3)*px,px)

func draw(ui) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var top: Vector2 = h.gear_area().position
	var kind: String = ORDER[selected]
	if revealed>=0:
		celebrate(h,kind,top+Vector2(484,260),h.nest_time-revealed)
		return
	h.shop_choice(ui.rect(24,15,138,52),"Pets",false)
	h.label("Battle Collection",top+Vector2(376,41),27,h.GOLD)
	h.shop_choice(ui.rect(702,15,171,52),"Dungeon",false)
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
	Pet.battle_pet(h,kind,c+Vector2(0,64-sin(burst*PI)*18),6,h.nest_time)
	h.label("New battle pet!",c-Vector2(0,166),29,h.GOLD)
	h.label(Progress.SPECIES[kind],c+Vector2(0,154),31,h.CREAM)
	h.label("Feed your pet and choose it for your team.",c+Vector2(0,191),18,MUTED)
	if t>1.1: h.label("Tap to continue",c+Vector2(0,233),17,h.GOLD)
