extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
var failures := 0
var totals := 0
var path := "user://medic-%d" % Time.get_ticks_usec()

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
const M := Progress.MEDIC

func run() -> void:
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state = s
	root.add_child(f)
	await process_frame
	var h = f.hud
	var ui = h.management
	var book = ui.collection
	var now := Time.get_unix_time_from_system()
	s.dawn = now
	s.income.sunroot = 500
	s._add(Progress.FOOD,5)
	s.nest_action("start",Battle.TANK)
	s.nest_action("feed")
	f.enter_center()
	f.frame_camera()
	await process_frame
	tap(f.get_canvas_transform()*f.clinic.ZONES.Medic.get_center())
	check(ui.page=="collection" and book.support,"Locked medic opens support tab")
	tap(book.action(ui).get_center())
	check(s.medic_level()==0 and not s.quest_done("into_depths"),"Cannot bypass expedition")
	tap(book.tab(ui,false).get_center())
	check(not book.support,"Battle collection tab")
	ui.close()
	f.use_station("Exit")
	tap(h.task_header().get_center())
	tap(h.quest_card("into_depths").get_center())
	await process_frame
	check(h.quest_page=="into_depths","Dungeon quest appears with first fighter")
	tap(h.quest_action().get_center())
	check(ui.page=="dungeon","Quest opens dungeon")
	tap(ui.expedition.member_box(ui,0).get_center())
	tap(ui.expedition.action_box(ui).get_center())
	check(not s.dungeon.run.is_empty() and not s.quest_done("into_depths"),"No shards on departure")
	s.path = path+"/bad"
	s.dungeon.run.hp[0]=1
	var defeat: float = s.dungeon.run.started+Battle.WALK+2
	check(not s.advance_dungeon(defeat) and not s.quest_done("into_depths"),"Failed return cannot grant reward")
	s.path = path
	s.advance_dungeon(defeat)
	await process_frame
	check(ui.expedition.report and s.dungeon.report.wins==0 and s.dungeon.shards.get(M)==6,"First defeat without clears")
	var coins := s.gold()
	tap(ui.expedition.reward_button(ui).get_center())
	check(ui.page=="collection" and book.support,"Report opens Mendingpaw")
	await process_frame
	s.path = path+"/bad"
	tap(book.action(ui).get_center())
	check(s.medic_level()==0 and s.gold()==coins and s.dungeon.shards.get(M)==6 and not s.quest_done("piece_by_piece"),"Failed unlock rolls back Gold, shards and pet")
	s.path = path
	tap(book.action(ui).get_center())
	check(s.medic_level()==1 and s.gold()==coins+50 and s.dungeon.shards[M]==0,"Unlock spends six shards and pays once")
	check(s.select_member(M)!="" and s.nest_action("start",M)!="" and not s.discovered(M),"No combat, eggs or forge recipe")
	check(s.unlock_special(M)!="" and s.gold()==coins+50,"Duplicate unlock blocked")
	h.nest_time += 1.5
	await process_frame
	tap(book.action(ui).get_center())
	tap(book.action(ui).get_center())
	await process_frame
	check(ui.page=="bag" and ui.index==s.pet_index(M) and not ui.search.visible,"Manage medic")
	var i := s.pet_index(M)
	now = Time.get_unix_time_from_system()
	s.dungeon.ward.clear()
	Care.admit(s.dungeon.ward,Battle.TANK,now,180)
	s.path = path+"/bad"
	check(s.nest_action("feed","",now,i)!="" and s.recovery_left(now)==180 and not s.fed(s.nest.pets[i],now),"Failed feed restores time and meal")
	s.path = path
	tap(ui.feed_button().get_center())
	check(absf(s.dungeon.ward[0].end-now-162)<0.2,"Feeding shortens active treatment")
	for level in [2,3]:
		tap(ui.train_button().get_center())
		await process_frame
		tap(ui.upgrade_choice(true).get_center())
		check(s.medic_level()==level and absf(s.dungeon.ward[0].end-now-(180-18*level))<0.3,"Upgrade recalculates remaining work")
	check(s.gold()==coins+90 and ui.notice.contains("100 Gold"),"Level three pays after 20 and 40 Gold costs")
	ui.close()
	tap(h.task_header().get_center())
	for key in Progress.SUPPORT_QUESTS:
		tap(h.quest_card(key).get_center())
		await process_frame
		check(h.quest_page==key and s.quest_done(key),"Review "+key)
	tap(h.close_button().get_center())
	f.enter_center()
	f.use_station("Ward")
	await process_frame
	tap(ui.center.medic_button(ui).get_center())
	check(ui.index==i and ui.page=="bag","Ward opens pet details")
	ui.close()
	f.free()
	var saved := Progress.new(path)
	saved.restore(now)
	check(saved.medic_level()==3 and saved.gold()==coins+90 and saved.new_reward==0 and saved.dungeon.shards.get(M)==0,"Reload never pays twice")
	check(absf(saved.dungeon.ward[0].end-now-126)<0.3,"Save keeps adjusted timer")
	for level in [4,5]: check(saved.nest_action("upgrade","",now,i)=="","Upgrade to level %d" % level)
	check(saved.training_cost(saved.nest.pets[i])==0 and saved.gold()==coins-50,"Level cap and no second reward")
	var boost := saved.medic_boost()
	check(Care.finish_time(100,300,boost)==250 and Care.finish_time(100,60,boost)==130,"Max bonus for long and short treatments")
	check(Care.finish_time(100,180,{"factor":0.5,"until":130})==250,"Only time before dawn is accelerated")
	var ward := []
	for key in (Battle.TEAM+Battle.SPECIAL).slice(0,6): Care.admit(ward,key,100,180)
	Care.retime(ward,120,{},boost)
	check(ward[0].end==200 and ward[5].start==200 and ward[5].end==290,"Preserve elapsed work and update queue")
	Care.discharge(ward,130,[Battle.TANK],boost)
	check(ward[4].start==130 and ward[4].end==220,"Paid heal frees bed without double bonus")
	saved.dungeon.ward.clear()
	check(saved.expedition_action("push",0,now)=="","Second trip")
	check(saved.advance_dungeon(now+600) and saved.dungeon.run.is_empty(),"Second return")
	check(saved.dungeon.shards[M]==0 and not saved.dungeon.report.get("medic_reward",false),"No repeat on return")
	var old := Progress.new(path)
	old.dawn = now
	old.hatch(Battle.TANK)
	old.nest.pets[0].fed_day = 1
	old.dungeon.report = {"reason":"Dawn","mode":"push","start":1,"floor":1,"wins":0,"gold":0,"elapsed":8,"recovery":0}
	old.save()
	old.restore(now)
	check(old.dungeon.shards.get(M)==6,"Pre-update report grants missing shards")
	old.dungeon.shards.briaruff=6
	check(old.unlock_special("briaruff")=="" and old.gold()==50 and old.unlock_special(M)=="" and old.gold()==50,"Any shard pet qualifies exactly once")
	var first := Progress.new(path)
	first.dawn = 1000
	first.hatch(Battle.TANK)
	first.nest.pets[0].fed_day = 1
	check(first.expedition_action("push",0,1000)=="","Start offline trip")
	var offline := Progress.new(path)
	offline.restore(1700)
	check(offline.dungeon.report.get("reason")=="Defeat" and offline.dungeon.shards.get(M)==6,"Offline defeat grants shards")
	first.indoors = true
	first.advance_dungeon(1015)
	var before_sleep: Dictionary = first.dungeon.run.duplicate(true)
	first.dungeon.shards.briaruff = 6
	check(first.unlock_special("briaruff")=="" and not first.quest_done("piece_by_piece"),"Early unlock waits for first return")
	first.path = path+"/bad"
	check(not first.sleep_to_dawn(1015) and first.gold()==0 and not first.quest_done("into_depths"),"Failed sleep rolls back quest chain")
	first.path = path
	check(first.sleep_to_dawn(1015) and first.dungeon.run==before_sleep and first.gold()==0 and not first.quest_done("into_depths"),"Sleep preserves the fight without granting rewards")
	check(first.advance_dungeon(1700) and first.dungeon.shards.get(M)==6 and first.gold()>=50 and first.quest_done("piece_by_piece"),"Defeat after sleep counts early unlock")
	for file in [path,path+".backup"]: DirAccess.remove_absolute(file)
	print("MEDIC TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
