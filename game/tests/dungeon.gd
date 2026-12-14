extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
var failures := 0
var totals := 0
var path := "user://expedition-%d" % Time.get_ticks_usec()

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, context: String) -> void:
	totals += 1
	if not ok:
		push_error(context)
		failures += 1

func tap(pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	for down in [true,false]:
		event.pressed = down
		root.push_input(event,true)

const Companion = preload("res://companion.gd")
const Battle = preload("res://expedition.gd")

func run() -> void:
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state = s
	root.add_child(f)
	await process_frame
	var h = f.hud
	var ui = h.management
	var menu = ui.expedition
	check(s.expedition_action("push")!="" and s.dungeon.run.is_empty(),"No deployment without pets")
	f.hero.position=Vector2(1480,312)
	f.frame_camera()
	await process_frame
	tap(f.get_canvas_transform()*Vector2(1480,210))
	check(ui.page=="dungeon" and not ui.search.visible,"Cave opens team")
	s.income.sunroot=500
	for i in 3:
		var kind: String = Battle.TEAM[i]
		tap(menu.member_box(ui,i).get_center())
		check(h.nest_open and h.preview_kind==kind,"Show matching egg")
		var box: Rect2 = h.egg_button(Progress.EGGS.find(kind))
		check(h.gear_area().encloses(box),"Egg fits")
		tap(box.get_center())
		tap(box.get_center())
		if not s.nest.pods.is_empty():
			s.nest_action("hatch","",s.nest.pods[0].ready+1)
		check(s.pet_index(kind)==i,"Hatch "+kind)
		check(not s.nest.pets[i].has("grown") and not s.fed(s.nest.pets[i]),"Adult and hungry at hatch")
		tap(h.pets_link().get_center())
		await process_frame
		tap(ui.dungeon_button().get_center())
		await process_frame
	check(ui.page=="dungeon" and s.gold()==415,"Team cost and dungeon shortcut")
	for i in 3:
		var pillow := Companion.Yard.feet(i,false,0)
		check(f.stations.pet_at(pillow-Vector2(0,14))==i,"Select sleeping teammate")
		check(f.stations.pet_at(Companion.Yard.feet(i,true,0))==-1,"Empty training lane")
	check(s.expedition_action("push")!="","Hungry team stays home")
	tap(ui.rect(27,15,126,51).get_center())
	tap(ui.feed_all_button().get_center())
	tap(ui.feed_all_button().get_center())
	check(s.gold()==409 and s.hungry().is_empty(),"Feed all includes battle team")
	for i in 3:
		check(f.stations.pet_at(Companion.Yard.feet(i,false,0))==-1,"Vacated pillow")
		for t in [0.0,0.5,1.2]:
			f.stations.clock=t
			var feet := Companion.Yard.feet(i,true,t)
			check(Companion.Paths.TRAINING.has_point(feet) and f.stations.pet_at(feet-Vector2(0,24))==i,"Moving teammate selectable")
		check(Companion.Yard.feet(i,true,0)!=Companion.Yard.feet(i,true,0.5),"Distinct exercise frames")
		check(Companion.march_feet(i,Battle.WALK)==Vector2(1480,237),"Reach cave in walk time")
	var now_yard := Time.get_unix_time_from_system()
	s.nest.forge.worker=Battle.TANK
	check(not f.stations.yard_layout(now_yard).any(func(p): return p.index==0),"No duplicate shard worker")
	s.nest.forge.erase("worker")
	preload("res://care.gd").admit(s.dungeon.ward,Battle.HEALER,now_yard,180)
	check(not f.stations.yard_layout(now_yard).any(func(p): return p.index==2),"No training during recovery")
	s.dungeon.ward.clear()
	tap(ui.dungeon_button().get_center())
	check(s.expedition_action("farm",1)!="","No farming uncleared floors")
	tap(menu.action_box(ui).get_center())
	await process_frame
	check(s.dungeon.run.levels==[1,1,1] and s.dungeon.run.floor==1,"Start Push")
	for i in 3:
		check(f.stations.pet_at(Companion.Yard.feet(i,true,f.stations.clock)-Vector2(0,24))==-1,"Departed teammate leaves lane")
	check(s.nest_action("upgrade","",Time.get_unix_time_from_system(),1)!="" and not s.pet_action(1,"toggle"),"Lock deployed levels")
	check(s.expedition_action("push")!="","Only one team")
	tap(ui.rect(26,422,244,67).get_center())
	check(ui.page=="" and f.is_physics_processing() and not s.dungeon.run.is_empty(),"Fight while farming")
	var start := float(s.dungeon.run.started)
	check(s.advance_dungeon(start+8) and s.dungeon.run.wins==0,"Walk before fighting")
	s.advance_dungeon(start+10)
	ui.open("dungeon")
	await process_frame
	check(s.dungeon.run.enemy_hp<Battle.enemy_hp(1),"Live hit")
	check(s.save(),"Save during battle")
	var saved := Progress.new(path)
	saved.restore()
	check(saved.dungeon.run.tick==10 and saved.dungeon.run.hp==s.dungeon.run.hp,"Mid-fight restore")
	for t in range(11,160):
		s.advance_dungeon(start+t)
	saved.advance_dungeon(start+159)
	check(s.dungeon.report==saved.dungeon.report and s.gold()==saved.gold(),"Online and offline agree")
	check(s.dungeon.best>=10 and s.dungeon.report.floor==s.dungeon.best+1 and s.dungeon.report.reason=="Defeat","Boss and blocked floor")
	check(s.gold()==409+s.dungeon.report.gold,"Payout matches report")
	check(not saved.advance_dungeon(start+180) and s.gold()==saved.gold(),"No replay")
	await process_frame
	check(menu.report and s.recovery_left(start+159)>0,"Show report after defeat")
	tap(menu.action_box(ui).get_center())
	check(not menu.report and s.expedition_action("push",0,start+159)!="","Injury prevents relaunch")
	var coins := s.gold()
	tap(menu.action_box(ui).get_center())
	check(s.gold()==coins and s.in_center and ui.page=="" and not s.dungeon.ward.is_empty(),"Dungeon can only visit Pet Center")
	check(s.expedition_action("heal")!="" and s.gold()==coins,"No healing through expedition")
	f.use_station("Ward")
	var heal_all: Vector2 = ui.center.action(ui).get_center()
	var cost: int = s.dungeon.ward.size()*Economy.HEAL_PER_PET
	tap(heal_all)
	check(s.gold()==coins and not ui.center.pending_heal.is_empty(),"Heal prompts first")
	tap(heal_all)
	check(s.gold()==coins-cost and s.dungeon.ward.is_empty(),"Paid recovery from infirmary")
	ui.close()
	f.use_station("Exit")
	ui.open("dungeon")
	var best := int(s.dungeon.best)
	tap(menu.member_box(ui,1).get_center())
	tap(ui.train_button().get_center())
	tap(ui.train_button().get_center())
	check(s.nest.pets[1].training==1 and s.gold()==coins-cost-15,"Upgrade fighter")
	tap(ui.rect(320,14,150,52).get_center())
	check(not menu.report,"Return from upgrade directly to team")
	tap(menu.action_box(ui).get_center())
	check(s.dungeon.run.floor==best+1 and s.dungeon.run.levels[1]==2,"Retry failed floor")
	tap(menu.action_box(ui).get_center())
	tap(menu.action_box(ui).get_center())
	check(menu.report and s.dungeon.report.reason=="Recall","Confirm recall")
	tap(menu.action_box(ui).get_center())
	tap(ui.rect(191,322,155,57).get_center())
	for i in 3: tap(menu.step_box(ui,0).get_center())
	check(menu.mode=="farm" and menu.selected==1,"Select cleared floor")
	tap(menu.action_box(ui).get_center())
	start = s.dungeon.run.started
	s.path=path+"/bad"
	coins=s.gold()
	check(not s.advance_dungeon(start+80) and s.gold()==coins and s.dungeon.run.wins==0,"Rollback failed checkpoint")
	s.path=path
	s.advance_dungeon(start+80)
	check(s.dungeon.best==best and s.dungeon.run.wins>1 and s.dungeon.run.floor==1,"Farm repeat without frontier changes")
	s.advance_dungeon(start+800)
	check(s.dungeon.run.is_empty() and s.dungeon.report.reason=="Dawn","Dawn bounds offline simulation")
	var restored := Progress.new(path)
	restored.restore()
	check(restored.dungeon.report.gold==s.gold()-coins and restored.gold()==s.gold(),"Offline farm rewards once")
	check(saved.recovery_left(start+800)==0,"Passive healing")
	check(Battle.region(50)==0 and Battle.region(51)==1 and Battle.region(301)==0,"Zone changes")
	check(Battle.enemy_hp(100)>Battle.enemy_hp(99)*2 and Economy.floor_reward(100)>Economy.floor_reward(90),"Major boss")
	var frontier := Battle.fresh()
	frontier.best=382
	frontier.run=Battle.start([1,1,1],"push",383,0,720)
	Battle.advance(frontier,100)
	check(frontier.best==382 and frontier.report.floor==383 and frontier.report.reason=="Defeat","Hold frontier on 383 defeat")
	frontier.run=Battle.start([500,500,500],"push",frontier.best+1,400,1120)
	Battle.advance(frontier,420)
	check(frontier.best>=383,"Upgraded team can clear 383")
	var now := Time.get_unix_time_from_system()
	restored.dawn=now-400
	coins=restored.gold()
	check(restored.expedition_action("push",0,now-340)=="","Save past deployment")
	var back := Progress.new(path)
	back.restore()
	check(back.dungeon.run.is_empty() and back.dungeon.report.reason=="Defeat" and back.dungeon.report.start==best+1,"Load advances past deployment automatically")
	check(back.gold()==coins+back.dungeon.report.gold and back.recovery_left(now)==0,"Offline payout and recovery")
	f.free()
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("DUNGEON TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
