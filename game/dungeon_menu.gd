extends RefCounted

const Battle = preload("res://expedition.gd")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Pet = preload("res://companion.gd")
const CARD := Color("3c3149")
const EDGE := Color("826276")
const MUTED := Color("dfc6ba")
const RED := Color("ff9185")
const STEPS := [-10,-1,1,10]
var mode := "push"
var selected := 1
var report := false
var viewed_report := {}
var watching := false
var confirm := ""
var message := ""

func enter(state: Progress) -> void:
	selected = maxi(1,state.dungeon.best)
	mode = "push"
	confirm = ""
	message = ""
	watching = not state.dungeon.run.is_empty()
	report = not watching and not state.dungeon.report.is_empty() and not is_same(viewed_report,state.dungeon.report)
	if report: viewed_report = state.dungeon.report

func member_box(ui,i: int) -> Rect2:
	return ui.rect(26+309*i,85,298,214)

func action_box(ui) -> Rect2:
	return ui.rect(618,422,322,67)

func step_box(ui,i: int) -> Rect2:
	return ui.rect([390,466,772,848][i],322,70,57)

func press(ui,pos: Vector2) -> void:
	var s: Progress = ui.state
	var now := Time.get_unix_time_from_system()
	s.advance_dungeon(now)
	if ui.rect(27,15,126,51).has_point(pos):
		ui.open("pets")
		return
	if watching and s.dungeon.run.is_empty():
		enter(s)
		return
	if report:
		if action_box(ui).has_point(pos):
			report = false
		return
	if not s.dungeon.run.is_empty():
		if action_box(ui).has_point(pos):
			if confirm!="recall":
				confirm = "recall"
				return
			message = s.expedition_action("recall",0,now)
			if message=="": enter(s)
		elif ui.rect(26,422,244,67).has_point(pos):
			ui.close()
		else:
			confirm = ""
		return
	if ui.rect(380,15,203,51).has_point(pos):
		ui.open("collection")
		return
	if ui.rect(670,15,205,51).has_point(pos) and not s.dungeon.report.is_empty():
		report = true
		confirm = ""
		return
	for i in 3:
		if not member_box(ui,i).has_point(pos): continue
		var kind: String = s.dungeon.team[i]
		var index := s.pet_index(kind)
		if index<0:
			ui.close()
			ui.hud.show_nest(true,kind)
		else:
			ui.open("bag",index)
		return
	if action_box(ui).has_point(pos):
		if s.recovery_left(now)>0:
			if confirm!="heal":
				confirm = "heal"
				return
			message = s.expedition_action("heal",0,now)
		elif confirm!="heal":
			message = s.expedition_action(mode,selected,now)
			watching = not s.dungeon.run.is_empty()
			if watching: ui.hud.traded.emit()
		confirm = ""
		return
	confirm = ""
	message = ""
	if ui.rect(26,322,155,57).has_point(pos): mode = "push"
	if ui.rect(191,322,155,57).has_point(pos):
		if s.dungeon.best==0:
			message = "Clear floor 1 in Push first."
		else:
			mode = "farm"
	if mode=="farm":
		for i in 4:
			if step_box(ui,i).has_point(pos):
				selected = clampi(selected+STEPS[i],1,s.dungeon.best)

func duration(seconds: int) -> String:
	return "%02d:%02d" % [floori(seconds/60.0),seconds%60]

func draw(ui) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var top: Vector2 = h.gear_area().position
	var now := Time.get_unix_time_from_system()
	if watching and s.dungeon.run.is_empty(): enter(s)
	h.shop_choice(ui.rect(27,15,126,51),"Pets",false)
	h.label("Dungeon",top+Vector2(265,40),29,h.GOLD)
	if report or not s.dungeon.run.is_empty():
		h.label("%d Gold" % s.gold(),top+Vector2(509,40),22,h.GOLD)
	else:
		h.shop_choice(ui.rect(380,15,203,51),"Collection",false)
	if report:
		draw_report(ui,top,now)
		return
	if not s.dungeon.run.is_empty():
		draw_fight(ui,top,now)
		return
	if not s.dungeon.report.is_empty():
		h.shop_choice(ui.rect(670,15,205,51),"Last report",false)
	for i in 3:
		var kind: String = s.dungeon.team[i]
		var index := s.pet_index(kind)
		var box := member_box(ui,i)
		var c := box.get_center()
		var ready := s.awake_worker(kind)>=0
		h.panel(box,CARD,h.GREEN if ready else EDGE)
		h.label(Progress.JOBS[kind],c+Vector2(0,-84),17,h.GOLD)
		Pet.battle_pet(h,kind,c+Vector2(0,6),2.9,h.nest_time)
		var name: String = Progress.SPECIES[kind]
		var status := "Hatch  ·  %d G" % Economy.UNLOCK.get(kind,0)
		if index>=0:
			var pet: Dictionary = s.nest.pets[index]
			name = "%s  ·  Lv. %d" % [pet.name,s.pet_level(pet)]
			status = ui.job_status(pet)
		elif s.nest.egg==kind:
			status = "Open Nest"
		h.label(name,c+Vector2(0,29),17 if name.length()>17 else 20)
		h.label(Battle.skill(kind),c+Vector2(0,55),14,MUTED)
		h.label(status,c+Vector2(0,83),17,h.GREEN if ready else h.GOLD)
	h.shop_choice(ui.rect(26,322,155,57),"Push",mode=="push")
	h.shop_choice(ui.rect(191,322,155,57),"Farm",mode=="farm")
	if mode=="farm":
		for i in 4:
			h.shop_choice(step_box(ui,i),"%+d" % STEPS[i],false)
		h.label("Repeat  ·  %d" % selected,top+Vector2(652,351),22,h.GOLD)
	else:
		h.label("Next floor  %d   ·   Best cleared  %d" % [s.dungeon.best+1,s.dungeon.best],top+Vector2(643,350),22,h.GOLD)
	var stage := int(s.dungeon.best)+1 if mode=="push" else selected
	var drop: String = Battle.SPECIAL[Battle.region(stage)]
	var rate := 100 if stage%10==0 and stage>s.dungeon.best else Battle.chance(stage)
	h.label("%s shard   ·   %d%%" % [Progress.SPECIES[drop],rate],top+Vector2(651,400),16,h.GREEN)
	var rest := s.recovery_left(now)
	var caption := "Send team  ·  Floor %d" % stage
	var hint := "Tap a pet to hatch or upgrade. Team returns at 6 AM."
	if rest>0:
		caption = ("Confirm" if confirm=="heal" else "Heal now")+"  ·  %d G" % Economy.HEAL_COST
		hint = "Recovering  ·  "+duration(rest)
	elif confirm=="heal":
		confirm = ""
	h.journal_line(Battle.REGIONS[Battle.region(stage)]+"  ·  "+Battle.enemy(stage),top+Vector2(31,440),h.GOLD,20)
	h.journal_line(message if message!="" else hint,top+Vector2(31,478),RED if message else MUTED,17)
	h.shop_choice(action_box(ui),caption,true)

func draw_report(ui,top: Vector2,now: float) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var r: Dictionary = s.dungeon.report
	var lost: bool = r.reason=="Defeat"
	h.panel(ui.rect(27,91,913,300),CARD,EDGE)
	h.label(r.mode.capitalize()+"   /   Expedition report",top+Vector2(484,133),25,h.GOLD)
	var reason := "Returned at dawn" if r.reason=="Dawn" else "Team recalled"
	if lost: reason = "Defeated by %s on floor %d" % [Battle.enemy(r.floor),r.floor]
	h.label(reason,top+Vector2(484,181),24,RED if lost else h.GREEN)
	var values := [str(int(r.start)),str(int(r.wins)),"+%d" % r.gold,duration(r.elapsed)]
	for i in 4:
		h.label(["Start floor","Clears","Gold","Time"][i],top+Vector2(160+215*i,238),17,MUTED)
		h.label(values[i],top+Vector2(160+215*i,275),28,h.GOLD)
	h.label("Best cleared  ·  %d      Next push  ·  %d" % [s.dungeon.best,s.dungeon.best+1],top+Vector2(484,322),19)
	var loot := PackedStringArray()
	for key in r.shards:
		loot.append("%s +%d" % [Progress.SPECIES[key],r.shards[key]])
	h.label("Shards   ·   "+"    ".join(loot) if not loot.is_empty() else "No shards this run",top+Vector2(484,363),17,h.GREEN if not loot.is_empty() else MUTED)
	var rest := s.recovery_left(now)
	h.label("Recovering  ·  "+duration(rest) if rest>0 else "Team recovered",top+Vector2(268,454),22,RED if rest>0 else h.GREEN)
	h.shop_choice(action_box(ui),"Team & upgrades",true)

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

func cave(h,top: Vector2,stage: int) -> void:
	var hue := Color(CAVES[Battle.region(stage)])
	h.panel(Rect2(top+Vector2(26,82),Vector2(916,319)),Color("211932").lerp(hue,0.15),hue)
	for i in 24:
		var height := 15+((i*41)%67)
		var x := 34+i*37
		h.draw_rect(Rect2(top+Vector2(x,86),Vector2(38,height)),hue.darkened(0.68))
		h.draw_rect(Rect2(top+Vector2(x+10,86),Vector2(18,height+13)),hue.darkened(0.68))
		h.draw_rect(Rect2(top+Vector2(x,373-(i%4)*6),Vector2(38,18+(i%4)*6)),hue.darkened(0.57))
	for i in 14:
		var at := top+Vector2(55+i*65,326+sin(h.nest_time+i)*22-(i*33)%162)
		h.draw_rect(Rect2(at,Vector2(4,4)),hue.lightened(0.24))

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
	cave(h,top,stage)
	h.label("%s   ·   Floor %d" % [r.mode.capitalize(),stage],top+Vector2(770,41),21,h.GOLD)
	h.label(Battle.REGIONS[Battle.region(stage)],top+Vector2(486,111),19,h.CREAM)
	for i in 3:
		if r.levels[i]==0: continue
		var hp := int(r.hp[i])
		var cap := Battle.max_hp(i,r.levels[i])
		var y := 168+i*81
		var kind: String = s.dungeon.team[i]
		var name: String = s.nest.pets[s.pet_index(kind)].name
		h.journal_line(name,top+Vector2(52,y-14),h.CREAM,16)
		bar(h,top+Vector2(52,y-4),146,float(hp)/cap,h.GREEN)
		h.label("%d / %d" % [hp,cap],top+Vector2(122,y+23),15)
		var feet := top+Vector2([349,285,252][i],y+30)
		var hit: bool = not e.is_empty() and e.hits[i]>0
		if hit: feet.x += strike*32
		if hp==0:
			Pet.rest_pose(h,kind,feet,2.25,h.nest_time,false)
			continue
		feet.y -= absf(sin(h.nest_time*4+i))*4
		Pet.battle_pet(h,kind,feet,2.65,h.nest_time)
		if hit:
			var spark := (feet-Vector2(0,26)).lerp(top+Vector2(714,254),minf(1,phase*2))
			if phase<0.52:
				h.draw_circle(spark,6,[h.GOLD,RED,h.GREEN][i])
				h.draw_circle(spark,3,Color.WHITE)
			else:
				h.label("−%d" % e.hits[i],top+Vector2(602+i*46,240-74*phase),20,h.GOLD)
		if not e.is_empty() and e.target==i:
			h.label("−%d" % e.damage,feet+Vector2(63,-30-phase*24),20,RED)
		if not e.is_empty() and e.heal==i:
			h.label("+%d" % e.amount,feet+Vector2(99,-34-phase*34),20,h.GREEN)
		if i==0 and r.round>0 and (int(r.round)-1)%8<(5 if kind=="rimepuff" else 3):
			h.draw_arc(feet-Vector2(0,27),44,-1.25,1.25,12,Color("a1ede8"),5)
	if traveling:
		h.label("Heading to the cave",top+Vector2(679,221),23)
		bar(h,top+Vector2(547,250),264,(now-r.started)/Battle.WALK,h.GOLD)
		h.label("Battle starts in %ds" % (Battle.WALK-r.tick),top+Vector2(679,294),18,h.GOLD)
	else:
		var lunge := strike*54 if not e.is_empty() and e.target>=0 else 0.0
		monster(h,top+Vector2(727-lunge,298-absf(sin(h.nest_time*3))*7),stage)
		var prefix := "BOSS   ·   " if stage%10==0 else ""
		h.label(prefix+Battle.enemy(stage),top+Vector2(720,321),21,h.GOLD)
		bar(h,top+Vector2(583,340),274,float(visible_hp)/Battle.enemy_hp(stage),RED)
		h.label("%d / %d" % [visible_hp,Battle.enemy_hp(stage)],top+Vector2(720,371),16)
		if not e.is_empty() and e.gold>0:
			h.label("+%d G" % e.gold,top+Vector2(494,274-50*phase),23,h.GOLD)
			if e.has("shard"):
				h.label("+1 "+Progress.SPECIES[e.shard]+" shard",top+Vector2(473,316-50*phase),17,h.GREEN)
	h.shop_choice(ui.rect(26,422,244,67),"Back to farm",false)
	h.label("%d clears    +%d Gold" % [r.wins,r.gold],top+Vector2(440,439),19,h.GOLD)
	h.label("Dawn in "+duration(ceili(r.until-now)),top+Vector2(440,470),17,MUTED)
	h.shop_choice(action_box(ui),"Confirm recall" if confirm=="recall" else "Recall team",false)
	if message!="": h.label(message,top+Vector2(484,511),16,RED)
