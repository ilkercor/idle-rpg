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
	check(h.quest_page=="first_helper" and state.active_quest()=="first_helper","Pet tutorial after First Steps")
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
	check(state.gold()==100 and state.active_quest()=="first_helper" and state.income.gear_up==100,"Completion reward")
	check(h.feedback.contains("100 Gold"),"Completion shown")
	tap(h.close_button().get_center())
	tap(h.task_header().get_center())
	await process_frame
	check(not h.quest_card("gear_up").intersects(h.quest_card("first_steps")),"Completed entries have distinct bounds")
	tap(h.quest_card("first_steps").get_center())
	tap(h.quest_card("gear_up").get_center())
	check(h.quest_page=="gear_up" and state.gold()==100,"Review both quests")
	tap(h.quest_card("first_helper").get_center())
	check(h.helper_step()=="nest" and state.helper_progress()==0,"Guide to egg")
	tap(h.quest_action().get_center())
	check(h.nest_open and h.preview_kind==Progress.ELEPHANT,"Preview Pippo from quest")
	for n in 2:
		tap(h.egg_button(Progress.EGGS.find(Progress.ELEPHANT)).get_center())
	check(state.helper_progress()==1 and state.gold()==65,"First pet hatched")
	tap(h.close_button().get_center())
	tap(h.task_header().get_center())
	tap(h.quest_action().get_center())
	check(h.management.page=="pets","Guide to feeding")
	for n in 2:
		tap(h.management.feed_all_button().get_center())
	check(state.helper_progress()==2 and state.gold()==63,"Feed step completed")
	tap(h.close_button().get_center())
	tap(h.task_header().get_center())
	tap(h.quest_action().get_center())
	check(h.management.page=="bag" and h.management.index==0,"Guide to seed transfer")
	state.path=path+"/bad"
	tap(h.management.row(0).get_center())
	check(state.gold()==63 and state.helper_progress()==2 and state.new_reward==0,"Failed planting rolls back quest")
	state.path=path
	tap(h.management.row(0).get_center())
	check(state.helper_progress()==3 and state.gold()==113 and state.active_quest()=="","Reward on first automatic planting")
	check(h.management.notice.contains("First Helper") and h.management.notice.contains("50 Gold"),"Helper reward notice")
	tap(h.management.row(0).get_center())
	check(state.gold()==113 and state.new_reward==0,"No repeat after more planting")
	tap(h.close_button().get_center())
	tap(h.task_header().get_center())
	for key in Progress.QUEST_NAMES:
		check(h.gear_area().encloses(h.quest_card(key)),"Completed card fits")
		for other in Progress.QUEST_NAMES:
			if other!=key:
				check(not h.quest_card(key).intersects(h.quest_card(other)),"Quest cards do not overlap")
	farm.free()
	var saved := Progress.new(path)
	saved.restore()
	check(saved.new_reward==0 and saved.gold()==113 and saved.active_quest()=="","No repeat after reload")
	var prior := Progress.new(path)
	prior.income.first_steps=100
	prior.levels.watering_can=3
	prior.levels.chestplate=2
	prior.levels.helmet=2
	prior.save()
	var resumed := Progress.new(path)
	resumed.restore()
	check(resumed.new_reward==100 and resumed.gold()==200,"Previously upgraded gear triggers payout")
	var missing := Progress.new(path+"/missing")
	missing.income.first_steps=100
	missing.levels.watering_can=3
	missing.levels.helmet=2
	check(not missing.upgrade("chestplate") and not missing.income.has("gear_up") and missing.gold()==100 and missing.new_reward==0,"Failed write rolls reward back")
	var early := Progress.new(path)
	early.levels.watering_can=4
	early.levels.chestplate=3
	early.levels.helmet=2
	early.settle_tasks()
	check(early.gold()==0 and early.active_quest()=="first_steps","First steps gates Gear Up")
	for goal in Progress.GOALS:
		early.mark(goal)
	check(early.gold()==200 and early.new_reward==200,"Both quests completed together")
	var starter := Progress.new(path)
	starter.income.sunroot=40
	starter.nest_action("start",Progress.ELEPHANT)
	starter._add(Progress.FOOD,1)
	starter.nest_action("feed_all")
	starter.pet_action(0,"give",Progress.ROOT_SEED)
	check(starter.helper_progress()==3 and starter.gold()==5,"Early pet progress tracked without early reward")
	for goal in Progress.GOALS:
		starter.mark(goal)
	check(starter.gold()==155 and starter.active_quest()=="gear_up","Prior automatic planting counts when unlocked")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("QUEST TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
