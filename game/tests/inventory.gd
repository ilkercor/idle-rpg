extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Paths = preload("res://paths.gd")
var failures := 0
var totals := 0
var path := "user://inventory-%d.json" % Time.get_ticks_usec()

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, context: String) -> void:
	totals += 1
	if not ok:
		push_error(context)
		failures += 1

func tap(at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.index = 3
		event.pressed = down
		event.position = at
		root.push_input(event,true)

func key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event,true)

func drag(from: Vector2, to: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = from
	root.push_input(event,true)
	var motion := InputEventMouseMotion.new()
	motion.position = to
	root.push_input(motion,true)
	event.pressed = false
	event.position = to
	root.push_input(event,true)

func run() -> void:
	var farm = Scene.instantiate()
	var state := Progress.new(path)
	farm.state = state
	root.add_child(farm)
	await process_frame
	var hud = farm.hud
	check(state.slots.size()==9 and state.held()==Progress.ROOT_SEED,"Default selection")
	check(state.done_count()==0 and not state.tasks_open,"New journal")
	for screen in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(1024,768)]:
		root.size = screen
		await process_frame
		var view := Rect2(Vector2.ZERO, hud.size)
		check(view.encloses(hud.task_area()) and view.encloses(hud.bar_rect()),"HUD fits")
		check(not hud.message_area().intersects(hud.switch_area()) and not hud.message_area().intersects(hud.task_area()),"Header fits")
		check(hud.bar_rect().position.x > hud.base().x+105 and hud.bar_rect().end.x < hud.use_pos().x-82,"Stick and action clear")
		for bed in Paths.BEDS:
			var aim: Vector2 = farm.get_canvas_transform()*bed
			check(not hud.bar_rect().has_point(aim) and not hud.task_area().has_point(aim),"Bed accessible")
		for i in Progress.SLOT_COUNT:
			check(hud.slot_at(hud.slot_rect(i).get_center())==i,"Slot hit area %d" % i)
	tap(hud.task_area().get_center())
	tap(hud.task_header().get_center())
	check(not state.tasks_open and farm.route.is_empty(),"Journal consumes tap")
	key(KEY_J)
	check(state.tasks_open,"Journal keyboard")
	tap(hud.task_header().get_center())
	key(KEY_9)
	check(state.held()=="" and state.selected==8 and farm.hand.item=="","Empty hands")
	check(state.tend(0,100)=="Select a seed packet first" and state.planted[0]==0,"No free planting")
	key(KEY_1)
	tap(farm.get_canvas_transform()*Paths.BEDS[0])
	check(farm.pending==0,"Start walking to bed")
	tap(hud.slot_rect(1).get_center())
	check(farm.pending==0 and state.held()==Progress.BERRY_SEED and farm.hand.item==state.held(),"Change held item en route")
	check(state.complete(1) and not state.tasks_open,"Hidden journal records selection")
	for tick in 600:
		if farm.route.is_empty():
			break
		farm._physics_process(1.0/60.0)
	check(state.crops[0]==Progress.BERRY and state.counts[Progress.BERRY_SEED]==2 and state.counts[Progress.ROOT_SEED]==6,"Plant selected seed on arrival")
	check(state.complete(2) and not state.complete(0),"Out-of-order planting")
	drag(hud.slot_rect(1).get_center(),hud.slot_rect(8).get_center())
	check(state.selected==8 and state.slots[1]=="" and state.held()==Progress.BERRY_SEED and farm.route.is_empty(),"Move selected stack")
	drag(hud.slot_rect(0).get_center(),hud.slot_rect(8).get_center())
	check(state.selected==0 and state.slots[8]==Progress.ROOT_SEED and state.held()==Progress.BERRY_SEED,"Swap stacks")
	drag(hud.slot_rect(0).get_center(),Vector2(600,400))
	check(not hud.dragging and state.selected==0 and farm.route.is_empty(),"Cancel drag outside bar")
	key(KEY_9)
	farm.near_action()
	check(state.counts[Progress.ROOT_SEED]==6 and state.counts[Progress.BERRY]==0,"No early harvest")
	state.planted[0] -= 31
	farm.near_action()
	check(state.counts[Progress.BERRY_SEED]==2 and state.counts[Progress.BERRY]==1 and state.harvest_types()==1,"Harvest by bed type")
	tap(hud.slot_rect(state.slots.find(Progress.BERRY)).get_center())
	farm.near_action()
	check(state.tilled[0]==3,"Tilling works without a seed")
	farm.near_action()
	check(state.planted[0]==0 and not state.is_seed(),"Produce cannot be planted")
	key(KEY_M)
	hud.press(2,hud.base()+Vector2(20,0),true)
	tap(hud.slot_rect(8).get_center())
	check(hud.finger==2 and state.held()==Progress.ROOT_SEED,"Simultaneous stick + bar")
	hud.press(2,hud.base(),false)
	tap(hud.use_pos())
	check(state.crops[0]==Progress.ROOT and state.done_count()==3,"Joystick plant")
	state.planted[0] -= 31
	tap(hud.use_pos())
	check(state.done_count()==4 and state.harvest_types()==2,"All tasks complete")
	tap(hud.slot_rect(0).get_center())
	tap(hud.use_pos())
	check(state.needs_till[0]==false and state.planted[0]==0,"Till before new crop")
	tap(hud.use_pos())
	check(state.crops[0]==Progress.BERRY and state.counts[Progress.BERRY_SEED]==1,"Joystick berry")
	await process_frame
	farm.free()
	var saved := Progress.new(path)
	saved.restore()
	check(saved.selected==0 and saved.slots==state.slots and saved.counts==state.counts,"Slot and quantity persistence")
	check(saved.done_count()==4 and not saved.tasks_open and saved.crops==state.crops,"Task and crop persistence")
	var fresh := Progress.new(path)
	fresh.select_slot(1)
	for i in 3:
		fresh.tend(i,100)
	check(fresh.held()=="" and fresh.counts[Progress.BERRY_SEED]==0,"Last seed consumed")
	check(fresh.tend(3,105)=="Select a seed packet first" and fresh.planted[3]==0,"No negative seed count")
	check(fresh.remaining(1,129)==1 and fresh.tend(1,130)=="Harvested","Time boundary")
	check(fresh.held()==Progress.BERRY and fresh.counts[Progress.BERRY_SEED]==0,"No seed return")
	fresh.tend(0,131)
	check(fresh.counts[Progress.BERRY]==2 and fresh.harvest_types()==1 and not fresh.complete(3),"Harvest two species, not two items")
	var old := path+".legacy"
	var example := '{"manual":false,"planted":[1797104514,1797104511,1797104512,1797104506],"roots":8,"seeds":2,"version":1}'
	var file := FileAccess.open(old,FileAccess.WRITE)
	file.store_string(example)
	file.close()
	var migrated := Progress.new(path+".new",old)
	migrated.restore()
	check(migrated.crops.count(Progress.ROOT)==4 and migrated.planted[3]==1797104506,"Legacy crop times")
	check(migrated.counts[Progress.ROOT]==8 and migrated.counts[Progress.ROOT_SEED]==2 and migrated.counts[Progress.BERRY_SEED]==3,"Legacy counts")
	check(migrated.complete(0) and migrated.harvest_types()==1 and migrated.done_count()==1,"Legacy tasks")
	migrated.select_slot(1)
	migrated.tend(2,1797104612)
	migrated.tend(2,1797104613)
	migrated.tend(2,1797104614)
	check(migrated.save() and FileAccess.get_file_as_string(old)==example,"Legacy file untouched")
	var reload := Progress.new(path+".new",old)
	reload.restore()
	check(reload.crops[2]==Progress.BERRY and reload.counts[Progress.BERRY_SEED]==2 and reload.done_count()==3,"No repeat starter grant")
	for filename in [path,path+".backup",old,path+".new"]:
		DirAccess.remove_absolute(filename)
	print("INVENTORY TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
