extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Art = preload("res://item_art.gd")
var failures := 0
var totals := 0
var path := "user://quests-%d" % Time.get_ticks_usec()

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

func run() -> void:
	var farm = Scene.instantiate()
	var state := Progress.new(path)
	farm.state = state
	root.add_child(farm)
	await process_frame
	var h = farm.hud
	tap(h.task_header().get_center())
	await process_frame
	check(state.tasks_open and h.quest_page=="first_steps","Farm quest first")
	tap(h.quest_action().get_center())
	check(not state.tasks_open and not h.gear_open,"Back to farm")
	state.levels.watering_can=4
	state.income.sunroot=64
	state.income.berrybean=70
	state.spending.watering_can=180
	state.spending.berrybean_seed=12
	state.spending.sunroot_seed=2
	for goal in Progress.GOALS:
		state.mark(goal)
	farm.persist()
	check(state.gold()==40 and state.gear_progress()==1,"Existing watering can counts")
	tap(h.task_header().get_center())
	await process_frame
	check(h.quest_page=="gear_up" and state.active_quest()=="gear_up","Next quest")
	tap(h.quest_card("first_steps").get_center())
	check(h.quest_page=="first_steps" and state.gold()==40,"Review completed quest")
	tap(h.quest_card("gear_up").get_center())
	tap(h.quest_action().get_center())
	check(h.gear_open and not state.tasks_open and not farm.is_physics_processing(),"Go straight to Gear")
	state._add("sunroot",5)
	state.trade("sunroot",5)
	for item in [Progress.CHEST,Progress.HELMET]:
		var at: Vector2=h.buy_button(Progress.GEAR.find(item)).get_center()
		tap(at)
		tap(at)
		if item==Progress.CHEST:
			check(state.gear_progress()==2 and state.gold()==30,"Partial upgrades")
	check(state.gold()==100 and state.active_quest()=="" and state.income.gear_up==100,"Completion reward")
	check(h.feedback.contains("100 Gold"),"Completion shown")
	tap(h.close_button().get_center())
	tap(h.task_header().get_center())
	await process_frame
	check(not h.quest_card("gear_up").intersects(h.quest_card("first_steps")),"Completed entries have distinct bounds")
	tap(h.quest_card("first_steps").get_center())
	tap(h.quest_card("gear_up").get_center())
	check(h.quest_page=="gear_up" and state.gold()==100,"Review both quests")
	farm.free()
	var saved := Progress.new(path)
	saved.restore()
	check(saved.new_reward==0 and saved.gold()==100 and saved.active_quest()=="","No repeat after reload")
	var prior := Progress.new(path)
	prior.income.first_steps=100
	prior.levels.watering_can=3
	prior.levels.chestplate=2
	prior.levels.helmet=2
	prior.save()
	var migrated := Progress.new(path)
	migrated.restore()
	check(migrated.new_reward==100 and migrated.gold()==200,"Previously upgraded gear triggers payout")
	var missing := Progress.new(path+"/missing")
	missing.income.first_steps=100
	missing.levels.watering_can=3
	missing.levels.helmet=2
	check(not missing.upgrade("chestplate") and missing.active_quest()=="gear_up" and missing.gold()==100 and missing.new_reward==0,"Failed write rolls reward back")
	var early := Progress.new(path)
	early.levels.watering_can=4
	early.levels.chestplate=3
	early.levels.helmet=2
	early.settle_tasks()
	check(early.gold()==0 and early.active_quest()=="first_steps","First steps gates Gear Up")
	for goal in Progress.GOALS:
		early.mark(goal)
	check(early.gold()==200 and early.new_reward==200,"Both quests completed together")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("QUEST TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
