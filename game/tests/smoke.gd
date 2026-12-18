extends SceneTree
const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Paths = preload("res://paths.gd")
var failures := 0
var totals := 0
var path := "user://smoke-%d.json" % Time.get_ticks_usec()

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, context: String) -> void:
	totals += 1
	if not ok:
		push_error(context)
		failures += 1

func travel(farm) -> void:
	for n in 600:
		if farm.route.is_empty():
			break
		farm._physics_process(1.0/60.0)
		if not farm.field.can_step(farm.hero.position):
			check(false, "Walked into a solid tile")
			break
	check(farm.route.is_empty(), "Route should finish")

func run() -> void:
	var farm = Scene.instantiate()
	farm.state = Progress.new(path)
	root.add_child(farm)
	await process_frame
	var hud = farm.hud
	check(farm.state.counts[Progress.ROOT_SEED] == 6, "New game")
	for viewport_size in [Vector2i(1280,720), Vector2i(1600,720)]:
		root.size = viewport_size
		await process_frame
		farm.frame_camera()
		var view := Rect2(Vector2.ZERO, farm.get_viewport_rect().size)
		for bed in Paths.BEDS:
			check(view.has_point(farm.get_canvas_transform() * bed), "Bed within initial viewport")
		check(view.encloses(hud.switch_area()), "Control switch fits")
		check(view.has_point(hud.base()) and view.has_point(hud.use_pos()), "Touch controls fit")
		print("Viewport ", view.size)
	var before: Vector2 = farm.hero.position
	var evt := InputEventScreenTouch.new()
	evt.pressed = true
	evt.position = farm.get_canvas_transform() * Paths.BEDS[0]
	root.push_input(evt,true)
	check(farm.pending == 0, "Touch reaches the correct bed")
	evt.pressed = false
	root.push_input(evt,true)
	travel(farm)
	check(farm.hero.position != before and farm.state.counts[Progress.ROOT_SEED] == 5, "Walk from home and plant")
	farm.state.planted[0] -= 31
	farm.near_action()
	check(farm.state.counts[Progress.ROOT_SEED] == 5 and farm.state.counts[Progress.ROOT] == 1,"Harvest only gives crops")
	farm.hero.position = before
	farm.frame_camera()
	farm.request_target(Paths.BEDS[0])
	farm._physics_process(1.0/60.0)
	hud.press(0,hud.switch_area().get_center(),true)
	hud.press(0,hud.option(1).get_center(),true)
	check(farm.state.manual and farm.route.is_empty() and farm.state.counts[Progress.ROOT_SEED] == 5,"Cancel on mode change")
	var start: Vector2 = farm.hero.position
	hud.press(0,hud.base()+Vector2(54,0),true)
	for n in 10:
		farm._physics_process(1.0/60.0)
	hud.press(0,hud.base(),false)
	check(farm.hero.position.x>start.x and hud.stick==Vector2.ZERO,"Joystick motion")
	farm.toggle_mode()
	for i in 4:
		var pos: Vector2 = Paths.BEDS[i]
		farm.hero.position = Vector2(408,456)
		farm.frame_camera()
		hud.press(0,farm.get_canvas_transform()*pos,true)
		check(farm.pending==i, "Pointer mapping")
		travel(farm)
		if i == 0:
			check(farm.state.tilled[0]==3 and farm.state.planted[0]==0 and farm.state.counts[Progress.ROOT_SEED]==5,"First tap tills without planting")
			check(farm.hand.item==Progress.HOE and farm.hand.visible,"Show hoe on arrival")
			farm.animate(Vector2.ZERO,0.35)
			await process_frame
			farm.animate(Vector2.ZERO,0.5)
			check(farm.hand.item==Progress.ROOT_SEED,"Return to seeds after tilling")
			hud.press(0,farm.get_canvas_transform()*pos,true)
			travel(farm)
		check(farm.state.counts[Progress.ROOT_SEED] == 4-i and farm.state.planted[i] > 0,"Plant bed %d" % i)
		farm.request_target(pos)
		travel(farm)
		check(farm.state.counts[Progress.ROOT_SEED] == 4-i,"No double charge")
		check(farm.hand.item==Progress.CAN and farm.hand.visible,"Show can on tap")
	farm.request_target(Vector2(1480,213))
	travel(farm)
	check(farm.hero.position.distance_to(Vector2(1480,312))<=16, "Cave access")
	check(hud.management.page=="dungeon","Cave opens expeditions")
	hud.management.close()
	farm.toggle_mode()
	farm.hero.position = Vector2(840,384)
	farm.state.planted[0] -= 31
	hud.press(1,hud.use_pos(),true)
	check(farm.state.counts[Progress.ROOT]==2 and farm.state.counts[Progress.ROOT_SEED]==1 and farm.state.planted[0]==0, "Harvest")
	hud.press(1,hud.use_pos(),true)
	check(farm.state.tilled[0]==3 and farm.state.planted[0]==0,"Till from joystick")
	hud.press(1,hud.use_pos(),true)
	check(farm.state.counts[Progress.ROOT_SEED]==0 and farm.state.planted[0]>0, "Plant from joystick")
	var expected: Array = farm.state.planted.duplicate()
	farm.free()
	var second = Scene.instantiate()
	second.state = Progress.new(path)
	root.add_child(second)
	await process_frame
	check(second.state.manual and second.state.counts[Progress.ROOT_SEED]==0 and second.state.counts[Progress.ROOT]==2, "Restore inventory and mode")
	check(second.state.planted == expected, "Restore timestamps")
	second.free()
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string("{}")
	file.close()
	var backup := Progress.new(path)
	backup.restore()
	check(backup.counts[Progress.ROOT]==2 and backup.counts[Progress.ROOT_SEED]==1, "Restore backup")
	file = FileAccess.open(path+".backup",FileAccess.WRITE)
	file.store_string("[]")
	file.close()
	var broken := Progress.new(path)
	broken.restore()
	check(broken.load_failed and not broken.save(),"Block saving over unreadable progress")
	check(FileAccess.get_file_as_string(path)=="{}" and FileAccess.get_file_as_string(path+".backup")=="[]","Preserve both files")
	for name in [path,path+".backup"]:
		DirAccess.remove_absolute(name)
	print("FARM TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
