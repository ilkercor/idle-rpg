extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
var failures := 0
var totals := 0
var path := "user://center-%d" % Time.get_ticks_usec()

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

const Battle = preload("res://expedition.gd")
const Care = preload("res://care.gd")
const Paths = preload("res://paths.gd")
const Art = preload("res://center_art.gd")

func run() -> void:
	var s := Progress.new(path)
	s.dawn=1000
	s.income.sunroot=1200
	for key in Progress.EGGS:
		check(s.nest_action("start",key,1000)=="","Buy "+key)
	check(s.nest.pods.size()==5 and s.nest.basket==Progress.EGGS.slice(6),"Five pods plus ordered overflow")
	check(s.nest_action("start",Progress.EGGS[7],1000)!="","No queued duplicates")
	var next := Progress.new(path)
	next.restore(1031)
	check(next.nest.pets.size()==6 and next.nest.pods.size()==4 and next.nest.basket.is_empty(),"Batched offline hatch")
	check(next.nest.pods[0].ready==1060 and next.nest.pods[0].kind==Progress.EGGS[6],"Queue starts at exact vacancy")
	next.path=path+"/bad"
	check(not next.advance_center(1080) and next.nest.pets.size()==6 and next.nest.pods.size()==4,"Restore failed save")
	next.path=path
	check(next.advance_center(1060) and next.nest.pets.size()==10 and not next.advance_center(1061),"No duplicate hatches")
	var mixed := Progress.new(path+"-mix")
	mixed.income.sunroot=600
	mixed.dawn=1000
	mixed._add(Progress.FOOD,1)
	mixed.nest_action("start",Progress.CUB,1000)
	for key in Progress.EGGS:
		if key!=Progress.CUB: mixed.nest_action("start",key,1000)
	mixed.nest_action("feed","",1010,0)
	check(mixed.nest.pods.all(func(p): return p.ready==1030),"Feeding never changes pod timers")
	mixed.advance_center(1030)
	check(mixed.nest.pods.size()==4 and mixed.nest.pods[3].ready==1060,"Normal timer for next wave")
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	old.nest.pets=old.nest.pets.slice(0,1)
	old.nest.active=0
	for key in ["pods","basket","forge"]: old.nest.erase(key)
	old.nest.egg=Progress.CUB
	old.nest.ready=1111
	var legacy := Progress.new(path)
	check(legacy._load_data(old) and legacy.hatch_left(1100)==11,"Old single egg")
	var ward := []
	for i in 7: Care.admit(ward,(Battle.TEAM+Battle.SPECIAL)[i],1000,60 if i==3 else 180)
	check(ward[5].start==1060 and ward[5].bed==3 and ward[6].start==1180,"First free bed receives sixth patient")
	Care.discharge(ward,1070)
	check(ward.size()==6 and ward[4].end==1240,"Exact queue timer")
	Care.discharge(ward,1071,[Battle.TANK])
	check(ward.size()==5 and ward[4].start==1071,"Immediate admission after paid healing")
	Care.discharge(ward,1400)
	check(ward.is_empty(),"All recover offline")
	var now := Time.get_unix_time_from_system()
	next.dawn=now
	next._add(Progress.FOOD,32)
	next.nest_action("feed_all","",now)
	for key in Battle.SPECIAL:
		next.dungeon.shards[key]=6
		next.unlock_special(key)
	next.nest_action("feed_all","",now)
	for team in [Battle.TEAM,["briaruff","glimclaw","tidewhim"]]:
		for key in team: next.select_member(key)
		check(next.expedition_action("push",0,now)=="","Fresh lineup can deploy")
		next.dungeon.run.hp=[0,0,0]
		Battle.finish(next.dungeon,now)
	check(next.dungeon.ward.size()==6 and next.dungeon.ward[5].start==now+180,"Second group queues")
	check(next.assign_forge("briaruff",now)!="","Patient cannot work")
	next.save()
	var f = Scene.instantiate()
	s=Progress.new(path)
	f.state=s
	root.add_child(f)
	await process_frame
	var ui=f.hud.management
	var center=ui.center
	check(s.dungeon.ward.size()==6 and s.party(now)==[0,0,0],"Patients survive load and cannot deploy")
	f.hero.position=Vector2(712,376)
	f.frame_camera()
	await process_frame
	tap(f.get_canvas_transform()*(Paths.CENTER.get_center()))
	check(not f.route.is_empty() and not s.in_center,"Walk to the door first")
	check(not f.field.route(f.HOME,Paths.CENTER_DOOR).is_empty() and not f.field.can_step(Paths.CENTER.get_center()),"Reachable exterior with solid walls")
	for i in 240:
		f._physics_process(1.0/60)
		if s.in_center: break
	await process_frame
	check(s.in_center and ui.page=="" and f.clinic.visible and not f.stations.visible and not f.beds.visible and f.is_physics_processing(),"Physical clinic")
	var restored := Progress.new(path)
	restored.restore()
	check(restored.in_center and not restored.indoors,"Restore clinic independently of cabin")
	var tr: Transform2D = f.get_canvas_transform()
	tap(tr*Vector2(275,541))
	for i in 140: f._physics_process(1.0/60)
	check(f.hero.position.distance_to(Vector2(275,541))<1,"Walk across clinic")
	tap(tr*Vector2(640,395))
	var clear := true
	for i in 160:
		f._physics_process(1.0/60)
		if not f.clinic.can_walk(f.hero.position): clear=false
		if f.route.is_empty(): break
	check(clear and f.hero.position.distance_to(Vector2(640,395))<1,"Turn into central aisle")
	tap(tr*Art.EXIT.get_center())
	for i in 100:
		f._physics_process(1.0/60)
		if not s.in_center: break
	check(not s.in_center and f.hero.position==Paths.CENTER_DOOR and f.field.can_step(f.hero.position),"Exit onto farm doorstep")
	f.request_target(Paths.TRAINING.get_center())
	check(f.destination_text.begins_with("Training grounds") and not f.route.is_empty(),"Training ground moved to southeast")
	for i in 360:
		f._physics_process(1.0/60)
		if f.route.is_empty(): break
	check(f.hero.position.distance_to(Paths.TRAINING_GATE)<20 and not s.in_center,"Walk to relocated training gate")
	check(not f.field.can_step(Paths.TRAINING.get_center()) and f.field.can_step(Paths.TRAINING_GATE),"Training fence and entrance")
	f.hero.position=Paths.CENTER_DOOR
	f.toggle_mode()
	f.near_action()
	check(s.in_center and f.clinic.visible,"Enter with joystick")
	f.hero.position=Art.STOPS["Ward"]
	f.near_action()
	check(ui.page=="center" and center.view=="ward","Joystick opens ward")
	ui.close()
	f.hero.position=Art.ENTRY
	f.near_action()
	check(not s.in_center and f.stations.visible,"Joystick exit")
	f.enter_center()
	f.toggle_mode()
	await process_frame
	tap(tr*Vector2(250,260))
	check(ui.page=="collection","Shard ledger on left")
	tap(f.hud.close_button().get_center())
	s.nest.basket = [Progress.ELEPHANT,Progress.MONKEY]
	tap(tr*Art.ZONES["Basket"].get_center())
	await process_frame
	check(center.view=="basket" and s.nest.basket[0]==Progress.ELEPHANT,"Visible ordered queue")
	s.nest.basket.clear()
	tap(ui.rect(23,15,156,52).get_center())
	tap(tr*Art.ZONES["Ward"].get_center())
	await process_frame
	check(center.view=="ward","Open patient list")
	tap(ui.rect(23,15,156,52).get_center())
	tap(tr*Art.ZONES["Basket"].get_center())
	await process_frame
	check(center.view=="basket","Open basket")
	tap(ui.rect(23,15,156,52).get_center())
	tap(tr*Art.ZONES["Forge"].get_center())
	await process_frame
	check(center.view=="forge","Open shard slot")
	s.select_member("flaruffin")
	tap(center.member(ui,3).get_center())
	check(s.assign_forge(Battle.TANK,now)!="","Ordinary fighter cannot generate special shards")
	tap(center.action(ui).get_center())
	await process_frame
	check(s.producing("flaruffin") and s.party(now)==[0,0,0],"Assignment removes fighter")
	check(s.assign_forge("rimepuff",now)!="" and s.producing("flaruffin"),"Only one worker")
	tap(tr*Art.ZONES["Forge"].get_center())
	await process_frame
	s.path=path+"/bad"
	check(not s.advance_center(now+350) and s.dungeon.shards.flaruffin==0 and s.dungeon.ward.size()==6,"Center rollback on save error")
	s.path=path
	var saved := Progress.new(path)
	saved.restore(now+750)
	check(saved.dungeon.ward.is_empty() and saved.dungeon.shards.flaruffin==2 and saved.dungeon.shards.briaruff==0,"Offline hospital and forge stop at dawn")
	check(not saved.advance_center(now+800) and saved.dungeon.shards.flaruffin==2,"No replay")
	saved.nest_action("feed_all","",now+800)
	check(saved.advance_center(now+982) and saved.dungeon.shards.flaruffin==3,"Feeding resumes partial shard")
	check(saved.advance_center(now+983,true) and saved.party(now+983)==[1,1,1],"Release returns to lineup")
	check(saved.expedition_action("push",0,now+984)=="" and saved.assign_forge("flaruffin",now+984)!="","Away pet cannot work")
	# The original scene still has six patients, including one waiting.
	ui.close()
	f.use_station("Ward")
	var coins := s.gold()
	var first: String = s.dungeon.ward[0].kind
	var queued: String = s.dungeon.ward[5].kind
	var single: Vector2 = center.heal_button(ui,0).get_center()
	var bulk: Vector2 = center.action(ui).get_center()
	check(center.heal_button(ui,8).end.y<center.action(ui).position.y,"Nine patients fit above Heal All")
	tap(single)
	check(center.pending_heal==[first] and s.gold()==coins,"Confirm one patient by identity")
	s.path=path+"/bad"
	tap(single)
	check(s.gold()==coins and s.dungeon.ward.size()==6 and center.note.begins_with("Save failed"),"Rollback failed payment and bed change")
	s.path=path
	tap(single)
	tap(single)
	check(s.gold()==coins-5 and s.patient(first).is_empty() and s.dungeon.ward.size()==5,"Only chosen patient healed")
	check(s.patient(queued).start<=Time.get_unix_time_from_system(),"Waiting pet takes released bed")
	check(s.heal_patients([first],now)!="" and s.gold()==coins-5,"No charge for healed pet")
	var after := Progress.new(path)
	after.restore()
	check(after.dungeon.ward.size()==5 and after.gold()==coins-5,"Persist payment and queue")
	Care.admit(s.dungeon.ward,first,now,180)
	tap(bulk)
	check(center.pending_heal.size()==6 and s.gold()==coins-5,"All includes waiting and reserve pets")
	Care.discharge(s.dungeon.ward,now,[queued])
	tap(bulk)
	check(center.pending_heal.size()==5 and s.gold()==coins-5,"Reconfirm after roster changes")
	var balance := s.income.duplicate()
	s.income.clear()
	tap(bulk)
	check(center.note=="Not enough Gold" and s.dungeon.ward.size()==5,"No partial treatment when short of Gold")
	s.income=balance
	tap(bulk)
	tap(bulk)
	check(s.gold()==coins-30 and s.dungeon.ward.is_empty(),"Heal all across teams")
	tap(bulk)
	check(s.gold()==coins-30,"No payment for empty ward")
	f.free()
	for file in [path,path+".backup",path+"-mix",path+"-mix.backup"]: DirAccess.remove_absolute(file)
	print("CENTER TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
