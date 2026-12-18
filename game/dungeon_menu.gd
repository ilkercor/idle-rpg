extends RefCounted

const Battle = preload("res://expedition.gd")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Pet = preload("res://companion.gd")
const MUTED := Color("dfc6ba")
const RED := Color("ff9185")
const MODES := {"push":"Advance","farm":"Repeat"}

var mode := "push"
var selected := 1
var report := false
var viewed_report := {}
var watching := false
var confirm := ""
var message := ""

func enter(state: Progress) -> void:
	cancel_drag()
	hungry_pick = ""
	page = 0
	selected = state.dungeon.best+1
	mode = "push"
	confirm = ""
	message = ""
	watching = not state.dungeon.run.is_empty()
	report = not watching and not state.dungeon.report.is_empty() and not is_same(viewed_report,state.dungeon.report)
	if report: viewed_report = state.dungeon.report

var lineup := []
var page := 0
var dragging := ""
var origin := Vector2.ZERO
var cursor := Vector2.ZERO
var from_field := false
var pointer := -2
var hungry_pick := ""
var pending_position := 0

func roster(s: Progress) -> Array:
	var kinds := []
	var locked := []
	for kind in Battle.TEAM + Battle.SPECIAL:
		if s.pet_index(kind)>=0: kinds.append(kind)
		elif kind in Battle.TEAM: locked.append(kind)
	return kinds + locked

func ready(s: Progress,kind: String,now: float) -> bool:
	return s.awake_worker(kind,now)>=0 and not s.producing(kind) and s.patient(kind,now).is_empty()

func member_box(ui,i: int) -> Rect2:
	return ui.rect(41,56+120*i,247,120)

func field_box(ui,i: int) -> Rect2:
	return Rect2(ui.hud.gear_area().position+LANDINGS[i]-Vector2(70,95),Vector2(140,140))

func action_box(ui) -> Rect2:
	return ui.rect(628,420,316,92)

func arrow_box(ui,right: bool) -> Rect2:
	return ui.rect(734 if right else 441,55,59,50)

func page_box(ui,right: bool) -> Rect2:
	return ui.rect(225 if right else 52,425,53,48)

func place(kind: String,target: int) -> void:
	lineup.erase(kind)
	for old in lineup.duplicate():
		if Battle.slot(old)==Battle.slot(kind): lineup.erase(old)
	lineup.insert(clampi(target,0,lineup.size()),kind)
	message = ""
	confirm = ""

func cancel_drag() -> void:
	dragging = ""
	pointer = -2

func drag_input(ui,event) -> bool:
	var touch := event is InputEventScreenTouch or event is InputEventScreenDrag
	var id: int = event.index if touch else -1
	if dragging=="" or id!=pointer: return false
	cursor = event.position
	if event is InputEventMouseMotion or event is InputEventScreenDrag: return true
	if event.pressed: return true
	var kind := dragging
	cancel_drag()
	if event.canceled: return true
	if cursor.distance_to(origin)<10:
		if kind in lineup: lineup.erase(kind)
		else: request_place(ui.state,kind,lineup.size())
	elif ui.rect(302,106,666,312).has_point(cursor):
		var target := lineup.size()
		for i in 3:
			if field_box(ui,i).has_point(cursor): target = i
		request_place(ui.state,kind,target)
	elif from_field and ui.rect(35,35,264,396).has_point(cursor):
		lineup.erase(kind)
	return true

func request_place(s: Progress,kind: String,target: int) -> void:
	var now := Time.get_unix_time_from_system()
	if ready(s,kind,now):
		place(kind,target)
	elif not s.patient(kind,now).is_empty():
		message = "Recovering at the Pet Center."
	elif s.producing(kind):
		message = "Release this pet at the Shard Forge first."
	else:
		hungry_pick = kind
		pending_position = target

func begin_drag(kind: String,pos: Vector2,field: bool) -> void:
	dragging = kind
	from_field = field
	origin = pos
	cursor = pos

func change_region(best: int,delta: int) -> void:
	var count := ceili(float(best)/Battle.REGION_SIZE)
	var index := 0 if mode=="push" else ceili(float(selected)/Battle.REGION_SIZE)
	index = posmod(index+delta,count+1)
	mode = "push" if index==0 else "farm"
	selected = best+1 if index==0 else 1+(index-1)*Battle.REGION_SIZE

func feed_step(s: Progress,kind: String,i: int) -> Dictionary:
	var index := s.pet_index(kind)
	var pet_name: String = s.nest.pets[index].name
	var cost: int = Economy.BUY[Progress.FOOD] if s.counts[Progress.FOOD]==0 else 0
	if cost>s.gold(): return earn_gold(s,cost,i,"pet food")
	var hint := "Use 1 Pet Food to get ready for battle."
	if cost>0: hint = "Buy 1 Pet Food for %d Gold and feed your pet." % cost
	var button := "Feed & add" if hungry_pick==kind else "Feed "+pet_name
	if cost>0 and confirm=="feed:"+kind: button = "Confirm  ·  %d Gold" % cost
	return {"action":"feed","slot":i,"title":pet_name+" is hungry","hint":hint,"button":button,"cost":cost}

func next_step(s: Progress,now: float) -> Dictionary:
	var kinds := roster(s)
	if hungry_pick!="":
		if hungry_pick in kinds and not ready(s,hungry_pick,now):
			return feed_step(s,hungry_pick,kinds.find(hungry_pick))
		hungry_pick = ""
	if kinds.any(func(kind): return ready(s,kind,now)):
		if lineup.is_empty():
			return {"action":"fill","slot":-1,"title":"Drag pets into the cave","hint":"Tap a pet to add it. The front pet takes the first hit.","button":"Auto-fill"}
		var title := "%d / 3 ready" % lineup.size()
		var hint := "Front pet takes the first hit. Drag to reorder or tap to remove."
		var button := "Start battle"
		if mode=="farm":
			hint = "Repeat until the whole team falls."
			button = "Repeat %d–%d" % [selected,Battle.region_end(selected,s.dungeon.best)]
		return {"action":"send","slot":-1,"title":title,"hint":hint,"button":button}
	var waiting := -1
	var earliest := INF
	var forge := false
	for i in kinds.size():
		var kind: String = kinds[i]
		if s.pending_egg(kind):
			var hatch_time := float(s.pod_for(kind).get("ready",INF))
			if waiting<0 or hatch_time<earliest:
				waiting = i
				earliest = hatch_time
			continue
		var index := s.pet_index(kind)
		if index<0 or not s.patient(kind,now).is_empty(): continue
		if s.producing(kind):
			forge = true
			continue
		return feed_step(s,kind,i)
	var rest := 0
	for kind in kinds:
		var injury := s.patient(kind,now)
		if not injury.is_empty(): rest = maxi(rest,ceili(injury.end-now))
	if rest>0:
		return {"action":"center","slot":-1,"title":"Recovering  ·  "+duration(rest),"hint":"Wait for recovery or visit the infirmary for faster care.","button":"Visit Pet Center"}
	if forge:
		return {"action":"center","slot":-1,"title":"Pet working at the forge","hint":"Release your pet at the Shard Forge to fight again.","button":"Visit Pet Center"}
	if waiting>=0:
		var kind: String = kinds[waiting]
		return {"action":"close","slot":waiting,"title":Progress.SPECIES[kind]+" egg  ·  "+egg_status(s,kind,now),"hint":"Your egg will hatch automatically. Feed your pet next.","button":"Keep playing"}
	var cost: int = Economy.UNLOCK[Battle.TANK]
	if s.gold()<cost: return earn_gold(s,cost,kinds.find(Battle.TANK),"your first egg")
	return {"action":"egg","slot":kinds.find(Battle.TANK),"title":"One pet is enough to start","hint":"Choose an egg on the left. Mossnug blocks hits.","button":"Get %s egg" % Progress.SPECIES[Battle.TANK]}

func earn_gold(s: Progress,cost: int,slot: int,item: String) -> Dictionary:
	var quest := not s.quest_done("first_steps")
	var hint := "Complete First Steps to earn %d Gold." % Economy.REWARDS.first_steps if quest else "Sell harvested crops at the market to earn Gold."
	return {"action":"quest" if quest else "sell","slot":slot,"title":"Need %d Gold for %s" % [cost-s.gold(),item],"hint":hint,"button":"View First Steps" if quest else "Sell crops"}

func egg_status(s: Progress,kind: String,now: float) -> String:
	var pod := s.pod_for(kind)
	return "Queued" if pod.is_empty() else "Hatching in %ds" % maxi(0,ceili(pod.ready-now))

func take_step(ui,step: Dictionary,now: float) -> void:
	var s: Progress = ui.state
	var h = ui.hud
	message = ""
	match step.action:
		"fill":
			for kind in s.dungeon.team + roster(s):
				if not ready(s,kind,now): continue
				if not lineup.any(func(k): return Battle.slot(k)==Battle.slot(kind)): lineup.append(kind)
		"send":
			message = s.expedition_action(mode,selected,now,lineup)
			watching = not s.dungeon.run.is_empty()
			if watching: h.traded.emit()
		"feed":
			var kind: String = roster(s)[step.slot]
			if step.cost>0 and confirm!="feed:"+kind:
				confirm = "feed:"+kind
				return
			message = s.nest_action("feed","",now,s.pet_index(kind),step.cost)
			if message=="":
				if hungry_pick==kind:
					place(kind,pending_position)
					hungry_pick = ""
				h.traded.emit()
		"egg":
			ui.close()
			h.show_nest(true,roster(s)[step.slot],true)
		"quest":
			ui.close()
			h.show_journal(true)
			h.quest_page = "first_steps"
		"sell":
			ui.close()
			h.show_shop(true)
			h.shop_page = h.ShopPage.SELL
		"center":
			ui.close()
			h.center_requested.emit()
		"close":
			ui.close()
	confirm = ""

func press(ui,pos: Vector2) -> void:
	var s: Progress = ui.state
	var now := Time.get_unix_time_from_system()
	s.advance_dungeon(now)
	if watching and s.dungeon.run.is_empty():
		enter(s)
		return
	if report:
		if s.dungeon.report.get("medic_reward",false) and reward_button(ui).has_point(pos):
			ui.open_support()
			return
		if action_box(ui).has_point(pos): report = false
		return
	if not s.dungeon.run.is_empty():
		return
	lineup = lineup.filter(func(k): return ready(s,k,now))
	if action_box(ui).has_point(pos):
		take_step(ui,next_step(s,now),now)
		return
	confirm = ""
	message = ""
	hungry_pick = ""
	var kinds := roster(s)
	var pages := ceili(kinds.size()/3.0)
	for right in [false,true]:
		var delta := 1 if right else -1
		if arrow_box(ui,right).has_point(pos):
			change_region(s.dungeon.best,delta)
			return
		if pages>1 and page_box(ui,right).has_point(pos):
			page = posmod(page+delta,pages)
			return
	if ui.rect(508,55,218,50).has_point(pos):
		change_region(s.dungeon.best,1)
		return
	for i in 3:
		if field_box(ui,i).has_point(pos) and i<lineup.size():
			begin_drag(lineup[i],pos,true)
			return
		var row := member_box(ui,i)
		if not row.has_point(pos) or page*3+i>=kinds.size(): continue
		var kind: String = kinds[page*3+i]
		var index := s.pet_index(kind)
		if index<0:
			ui.close()
			ui.hud.show_nest(true,kind,true)
		elif not s.patient(kind,now).is_empty():
			message = "Recovering at the Pet Center."
		elif s.producing(kind):
			message = "Release this pet at the Shard Forge first."
		else:
			begin_drag(kind,pos,false)
		return

func duration(seconds: int) -> String:
	return "%02d:%02d" % [floori(seconds/60.0),seconds%60]

const JOURNAL = preload("res://art/dungeon/journal.png")
const ARENAS = preload("res://art/dungeon/regions.png")
const BUTTONS = preload("res://art/dungeon/controls.png")
const Art = preload("res://item_art.gd")
const INK := Color("372225")
const PAPER := Color("fff1cb")
const LANDINGS := [Vector2(570,304),Vector2(426,206),Vector2(413,378)]
const ENEMY := Vector2(825,313)
var lettering = preload("res://pixel_type.gd").new()

func word(h,text: String,at: Vector2,scale: float,width: float,color:=PAPER,shadow:=true) -> void:
	lettering.write(h,text,at,scale,color,width,shadow)

func button(h,r: Rect2,title: String,primary:=false) -> void:
	var src := Rect2(62,33,1584,455) if primary else Rect2(62,567,1584,320)
	if r.size.x<100:
		# Keep the wood corners square on narrow controls.
		var cap := r.size.y*0.34
		for side in 2:
			var offset := side*(r.size.x-cap)
			h.draw_texture_rect_region(BUTTONS,Rect2(r.position+Vector2(offset,0),Vector2(cap,r.size.y)),Rect2(src.position+Vector2(side*1474,0),Vector2(110,320)))
		h.draw_texture_rect_region(BUTTONS,Rect2(r.position+Vector2(cap,0),Vector2(r.size.x-2*cap,r.size.y)),Rect2(680,567,300,320))
	else:
		h.draw_texture_rect_region(BUTTONS,r,src)
	var center := r.get_center()
	if title=="Start battle":
		Art.icon(h,Progress.SWORD,center-Vector2(110,0),2.6)
		center.x+=22
	word(h,title,center,3.8 if primary else 3.1,r.size.x-(104 if title=="Start battle" else 29))

func scenery(h,top: Vector2,stage: int) -> void:
	var zone := Battle.region(stage)
	var src := Rect2(1+561*(zone%2),2+467*floori(zone/2.0),559,463)
	h.draw_texture_rect_region(ARENAS,Rect2(top+Vector2(300,0),Vector2(668,536)),src)
	h.draw_texture_rect_region(JOURNAL,Rect2(top,Vector2(302,536)),Rect2(0,0,520,941))
	for offset in [Vector2(389,119),Vector2(695,204)]:
		for ring in 3:
			var pulse := sin(h.nest_time*4.0+offset.x+ring)
			h.draw_circle(top+offset,18+10*ring+2*pulse,Color(1,0.63,0.17,0.06+0.03*pulse))
	if zone in [0,1,2,4]:
		for i in 9:
			var y := fposmod(h.nest_time*62+i*13,60)
			h.draw_rect(Rect2(top+Vector2(604+i*6,122+y),Vector2(2,7)),Color(1,1,1,0.28*sin(y*PI/60)))
	for i in 13:
		var pos := top+Vector2(341+(i*181)%580,145+(i*79)%312+8*sin(i+h.nest_time))
		h.draw_rect(Rect2(pos,Vector2.ONE*3),Color(1,0.91,0.52,0.42+0.4*sin(i+h.nest_time*2)))
	button(h,h.close_button(),"×")

func draw(ui) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var top: Vector2 = h.gear_area().position
	var now := Time.get_unix_time_from_system()
	if watching and s.dungeon.run.is_empty(): enter(s)
	if report:
		scenery(h,top,s.dungeon.report.floor)
		draw_report(ui,top,now)
		return
	if not s.dungeon.run.is_empty():
		draw_fight(ui,top,now)
		return
	lineup = lineup.filter(func(k): return ready(s,k,now))
	var kinds := roster(s)
	var pages := ceili(kinds.size()/3.0)
	page = mini(page,pages-1)
	var step := next_step(s,now)
	var stage := int(s.dungeon.best)+1 if mode=="push" else selected
	scenery(h,top,stage)
	for i in 3:
		var index := page*3+i
		if index>=kinds.size(): break
		draw_member(ui,i,kinds[index],now,index==step.slot)
	if pages>1:
		button(h,page_box(ui,false),"‹")
		button(h,page_box(ui,true),"›")
		word(h,"%d / %d" % [page+1,pages],top+Vector2(171,450),2.4,90,INK,false)
	else:
		for x in [77,253]: paw(h,top+Vector2(x,460))
	word(h,"%d/3 ready" % lineup.size(),top+Vector2(166,484 if pages>1 else 460),2.7,170,INK,false)
	draw_field(ui,top,stage)
	if step.action!="send" or message!="":
		h.draw_rect(ui.rect(313,421,300,95),Color("0a172be6"))
		word(h,step.title,top+Vector2(463,442),2.5,284,h.GOLD)
		wrapped(h,step.hint if message=="" else message,top+Vector2(463,471),284)
	button(h,action_box(ui),step.button,true)
	if dragging!="":
		h.draw_circle(cursor-Vector2(0,14),55,Color("ffce6244"))
		Pet.battle_pet(h,dragging,cursor+Vector2(0,29),4,h.nest_time)

func wrapped(h,text: String,at: Vector2,width: float) -> void:
	var cut := text.rfind(" ",30)
	if cut<1 or text.length()<=30:
		word(h,text,at,2,width)
	else:
		word(h,text.left(cut),at,2,width)
		word(h,text.substr(cut+1),at+Vector2(0,22),2,width)

func paw(h,at: Vector2) -> void:
	Pet.pixels(h,["..#.#..","#.#.#.#","#.....#","..###..",".#####.",".##.##."],{"#":"9a623c"},at-Vector2(10,9),3)

func rule(h,p: Vector2) -> void:
	for k in 17:
		h.draw_rect(Rect2(p+Vector2(14*k,0),Vector2(9,2)),Color("b5804e"))

func draw_member(ui,i: int,kind: String,now: float,focus: bool) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var c := member_box(ui,i).get_center()
	var index := s.pet_index(kind)
	var active := kind in lineup
	var role := Battle.slot(kind)
	var at := c-Vector2(83,0)
	if dragging==kind or focus:
		h.draw_circle(at,41+3*sin(h.nest_time*4),Color("f6b72e66"))
	Pet.battle_pet(h,kind,at+Vector2(0,31),2.9,h.nest_time)
	var name: String = Progress.SPECIES[kind]
	var sub: String = Progress.JOBS[kind]
	var state_text := ""
	if index>=0:
		var pet: Dictionary = s.nest.pets[index]
		name = pet.name
		sub+=" Lv.%d" % s.pet_level(pet)
		if not ready(s,kind,now): state_text = ui.job_status(pet)
		for j in 6:
			h.draw_rect(Rect2(c+Vector2(101+9*(j%2),-13+10*floori(j/2.0)),Vector2(5,5)),Color("8b5835"))
	else:
		state_text = egg_status(s,kind,now) if s.pending_egg(kind) else "Egg  %d G" % Economy.UNLOCK[kind]
	word(h,name,c+Vector2(26,-21),2.9,134,INK,false)
	var icon := c+Vector2(-28,10)
	if role==2:
		Pet.pixels(h,["..###..","..#G#..","###G###","#GGGGG#","###G###","..#G#..","..###.."],{"#":"24422b","G":"7dcc53"},icon-Vector2(10,10),3)
	else:
		Art.icon(h,Progress.SHIELD if role==0 else Progress.SWORD,icon,1.45)
	word(h,sub,c+Vector2(40,10),2,111,INK,false)
	if state_text!="": word(h,state_text,c+Vector2(28,35),2,140,Color("963d21"),false)
	if active:
		h.draw_circle(at+Vector2(30,28),12,Color("376643"))
		word(h,str(lineup.find(kind)+1),at+Vector2(30,28),2,16)
	rule(h,c+Vector2(-105,58))

func draw_field(ui,top: Vector2,stage: int) -> void:
	var h = ui.hud
	var best: int = ui.state.dungeon.best
	var caption := "Floor %d" % stage if mode=="push" else "%d–%d" % [stage,Battle.region_end(stage,best)]
	word(h,Battle.REGIONS[Battle.region(stage)],top+Vector2(617,28),4.4,447)
	if best>0:
		button(h,arrow_box(ui,false),"‹")
		button(h,arrow_box(ui,true),"›")
	button(h,ui.rect(508,55,218,50),caption)
	var boss := top+ENEMY
	word(h,Battle.enemy(stage),boss-Vector2(0,151),2.9,220)
	monster(h,boss-Vector2(0,absf(4*sin(h.nest_time*3))),stage)
	for i in 3:
		var feet: Vector2 = top+LANDINGS[i]
		var hover := dragging!="" and field_box(ui,i).has_point(cursor)
		if hover: h.draw_circle(feet-Vector2(0,37),55,Color("ffe08577"))
		if i<lineup.size():
			Pet.battle_pet(h,lineup[i],feet,3.55,h.nest_time)
		else:
			var pulse := 0.5+0.5*sin(h.nest_time*4)
			h.draw_circle(feet-Vector2(0,33),24,Color("091b24cc"))
			word(h,"+",feet-Vector2(0,33),4,36,h.GOLD.lerp(PAPER,pulse))
		h.draw_rect(Rect2(feet+Vector2(-20,16),Vector2(40,28)),Color("162532d9"))
		word(h,str(i+1),feet+Vector2(0,30),2.7,28)

func reward_button(ui) -> Rect2:
	return ui.rect(27,422,295,67)

func report_line(h,text: String,at: Vector2,size: int,ink:=PAPER) -> void:
	word(h,text,at,size/8.0,860,ink)

func draw_report(ui,top: Vector2,now: float) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var r: Dictionary = s.dungeon.report
	var lost: bool = r.reason=="Defeat"
	h.draw_rect(ui.rect(26,78,916,325),Color("0d2134f5"))
	report_line(h,MODES[r.mode]+"   /   Expedition report",top+Vector2(484,133),25,h.GOLD)
	var reason := "Returned at dawn" if r.reason=="Dawn" else "Team recalled"
	if lost: reason = "Defeated by %s on floor %d" % [Battle.enemy(r.floor),r.floor]
	report_line(h,reason,top+Vector2(484,181),24,RED if lost else h.GREEN)
	var values := [str(int(r.start)),str(int(r.wins)),"+%d" % r.gold,duration(r.elapsed)]
	for i in 4:
		report_line(h,["Start floor","Clears","Gold","Time"][i],top+Vector2(160+215*i,238),17,MUTED)
		report_line(h,values[i],top+Vector2(160+215*i,275),28,h.GOLD)
	var first: bool = r.get("medic_reward",false)
	if first:
		report_line(h,"Into the Depths complete!   +6 Mendingpaw shards",top+Vector2(484,322),21,h.GOLD)
		button(h,reward_button(ui),"Open Collection")
	else:
		report_line(h,"Best cleared  ·  %d      Next floor  ·  %d" % [s.dungeon.best,s.dungeon.best+1],top+Vector2(484,322),19)
	var loot := PackedStringArray()
	for key in r.shards:
		loot.append("%s +%d" % [Progress.SPECIES[key],r.shards[key]])
	report_line(h,"Shards   ·   "+"    ".join(loot) if not loot.is_empty() else ("Combine six matching shards to unlock a pet." if first else "No shards this run"),top+Vector2(484,363),17,h.GREEN if not loot.is_empty() else MUTED)
	var rest := s.recovery_left(now)
	var status := "Recovering "+duration(rest) if rest>0 else "Team recovered"
	if first:
		h.draw_rect(ui.rect(338,437,264,44),Color("0a172be6"))
		word(h,status,top+Vector2(470,459),2,250,RED if rest>0 else h.GREEN)
	else:
		word(h,status,top+Vector2(165,459),2,235,INK,false)
	button(h,action_box(ui),"Back to team",true)

const CAVES := ["488577","387ba5","8c63b9","bd523e","5db4cf","b07b43"]
const SLIME := [
	"......####......","....##WWLL##....","...#WWLLLLLL#...",
	"..#WLLLLLLLLL#..",".#LLDLLLLLLDLL#.",".#LL#DLLLLD#LL#.",
	"#LLL##LLLL##LLM#","#LLLW#LLLLW#LLM#","#LLPPLLLLLLPPLM#",
	"#MLLLL#WW#LLLMM#",".#MMLLLLLLLMMM#.","#LLMMDMMMMMDMML#",
	"#MMDDDDDDDDDDDM#",".##############."]
const CROWN := ["#.....##.....#","#Y#..#YY#..#Y#","#YY##YWWY##YY#","#YYYYYYYYYYYY#",".#YYDYYYYDYY#.",".############."]
const CRYSTAL := ["..#..",".#W#.","#WLL#","#WLM#","#LLM#","#LMD#",".#D#.","..#.."]
const WING := ["####....","#WLL##..",".#LLLM#.",".#LMMMM#","..#DMMD#","..#D##D#","...#..#."]

func bar(h,at: Vector2,width: int,ratio: float,color: Color) -> void:
	h.draw_rect(Rect2(at,Vector2(width,12)),Color("1e132c"))
	h.draw_rect(Rect2(at+Vector2(2,2),Vector2(roundf((width-4)*clampf(ratio,0,1)),8)),color)

func monster(h,feet: Vector2,stage: int) -> void:
	var zone := Battle.region(stage)
	var base := Color(CAVES[zone])
	var ink := {"#":"1a1731","W":"fffbe5","Y":"ffd053","L":base.lightened(0.42).to_html(false),"M":base.to_html(false),"D":base.darkened(0.5).to_html(false),"P":"ff9091"}
	var px := 7 if stage%10==0 else 5
	var at := feet-Vector2(8,14)*px
	for side in 2:
		var pos := at+Vector2(-5+18*side,3+roundf(sin(h.nest_time*6)))*px
		if zone in [1,3,5]:
			Pet.pixels(h,WING,ink,pos,px,side==1)
		elif zone in [2,4]:
			Pet.pixels(h,CRYSTAL,ink,pos+Vector2(3,-5)*px,px)
		else:
			Pet.pixels(h,Pet.EAR,ink,pos+Vector2(3,-4)*px,px)
	Pet.pixels(h,SLIME,ink,at,px)
	if stage%10==0:
		Pet.pixels(h,CROWN,ink,at+Vector2(1,-5)*px,px)

func draw_fight(ui,top: Vector2,now: float) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var r: Dictionary = s.dungeon.run
	var e := s.battle_event
	var phase := clampf(now-r.started-r.tick,0,1)
	var defeated: bool = not e.is_empty() and e.gold>0
	var stage := int(e.stage if defeated else r.floor)
	var visible_hp := 0 if defeated else int(r.enemy_hp)
	var strike := sin(phase*PI)
	var traveling: bool = r.tick<Battle.WALK
	scenery(h,top,stage)
	word(h,Battle.REGIONS[Battle.region(stage)],top+Vector2(615,29),4,446)
	word(h,"%s  ·  Floor %d" % [MODES[r.mode],stage],top+Vector2(615,77),2.7,315,h.GOLD)
	for i in 3:
		if r.levels[i]==0: continue
		var hp := int(r.hp[i])
		var cap := Battle.max_hp(i,r.levels[i])
		var rank: int = r.get("order",[0,1,2]).find(i)
		var kind: String = s.dungeon.team[i]
		var name: String = s.nest.pets[s.pet_index(kind)].name
		var c := member_box(ui,rank).get_center()
		Pet.battle_pet(h,kind,c+Vector2(-79,26),2.6,h.nest_time)
		word(h,name,c+Vector2(32,-26),2.6,150,INK,false)
		bar(h,c+Vector2(-38,-3),144,float(hp)/cap,Color("57b461"))
		word(h,"%d / %d" % [hp,cap],c+Vector2(33,29),2,144,INK,false)
		rule(h,c+Vector2(-105,58))
		var feet: Vector2 = top+LANDINGS[rank]
		var hit: bool = not e.is_empty() and e.hits[i]>0
		if hit: feet.x+=strike*23
		if hp==0:
			Pet.rest_pose(h,kind,feet,2.6,h.nest_time,false)
			continue
		feet.y-=absf(sin(h.nest_time*4+i))*4
		Pet.battle_pet(h,kind,feet,3.45,h.nest_time)
		if hit:
			var spark := (feet-Vector2(0,32)).lerp(top+ENEMY-Vector2(0,40),minf(1,phase*2))
			if phase<0.52:
				h.draw_circle(spark,6,[h.GOLD,RED,h.GREEN][i])
				h.draw_circle(spark,3,Color.WHITE)
			else:
				word(h,"−%d" % e.hits[i],top+ENEMY+Vector2(-90+78*i,-85-45*phase),2.4,77,h.GOLD)
		if not e.is_empty() and e.target==i:
			word(h,"−%d" % e.damage,feet+Vector2(54,-46-phase*24),2.4,82,RED)
		if not e.is_empty() and e.heal==i:
			word(h,"+%d" % e.amount,feet+Vector2(45,-70-phase*34),2.4,82,h.GREEN)
		if i==0 and r.round>0 and (int(r.round)-1)%8<(5 if kind=="rimepuff" else 3):
			h.draw_arc(feet-Vector2(0,35),47,-1.25,1.25,12,Color("a1ede8"),5)
	if traveling:
		word(h,"Approaching",top+Vector2(825,201),2.6,205)
		bar(h,top+Vector2(736,234),178,(now-r.started)/Battle.WALK,h.GOLD)
		word(h,"%ds" % (Battle.WALK-r.tick),top+Vector2(825,272),2.5,90,h.GOLD)
	else:
		var lunge := strike*54 if not e.is_empty() and e.target>=0 else 0.0
		monster(h,top+ENEMY-Vector2(lunge,absf(sin(h.nest_time*3))*6),stage)
		word(h,Battle.enemy(stage),top+Vector2(825,151),2.75,214,h.GOLD)
		bar(h,top+Vector2(732,332),186,float(visible_hp)/Battle.enemy_hp(stage),RED)
		word(h,"%d / %d" % [visible_hp,Battle.enemy_hp(stage)],top+Vector2(825,363),2,180)
		if defeated:
			word(h,"+%d G" % e.gold,top+Vector2(668,206-50*phase),2.5,140,h.GOLD)
			if e.has("shard"):
				word(h,"+1 "+Progress.SPECIES[e.shard]+" shard",top+Vector2(628,240-50*phase),2,208,h.GREEN)
	if message!="": word(h,message,top+Vector2(614,518),2,592,RED)
