extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Art = preload("res://item_art.gd")
var failures := 0
var totals := 0
var path := "user://pet-%d" % Time.get_ticks_usec()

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
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state = s
	root.add_child(f)
	await process_frame
	var h = f.hud
	s.nest_action("start","dewbun_egg")
	f._physics_process(0.02)
	f.request_target(Vector2(800,450))
	tap(h.buddy_point(20))
	await process_frame
	check(h.pet_menu and f.route.is_empty() and not f.is_physics_processing(),"Tap cancels route")
	var snapshot := FileAccess.get_file_as_string(path)
	tap(h.pet_option(0).get_center())
	h._process(0.23)
	await process_frame
	check(h.hearts>0 and f.friend.emoting and not h.pet_menu,"Pet emote")
	check(FileAccess.get_file_as_string(path)==snapshot,"Cosmetic only")
	h._process(2)
	check(h.hearts==0 and not f.friend.emoting,"Emote ends")
	tap(h.buddy_point(20))
	tap(h.pet_option(1).get_center())
	check(not s.companion().grown and f.note.contains("Sunroot"),"Missing food")
	f.toggle_mode()
	s._add("sunroot",2)
	tap(h.buddy_point(20))
	check(h.pet_menu,"Joystick pet menu")
	tap(h.pet_option(1).get_center())
	check(s.companion().grown and s.counts.sunroot==1 and s.watering_percent()==10,"Feed")
	tap(h.buddy_point(26))
	tap(h.pet_option(1).get_center())
	check(s.counts.sunroot==1,"No duplicate feed")
	f.toggle_mode()
	tap(h.buddy_point(26))
	tap(Vector2(650,450))
	check(not h.pet_menu and f.route.is_empty(),"Dismiss without move")
	s.nest_action("start","cindercub_egg",100)
	s.nest_action("hatch","",131)
	f._physics_process(0.02)
	s._add("berrybean",1)
	tap(h.buddy_point(20))
	tap(h.pet_option(1).get_center())
	check(s.companion().grown and s.counts.berrybean==0 and s.incubation_time()==24,"Feed cub")
	var saved := Progress.new(path)
	saved.restore()
	check(saved.companion().grown and saved.counts.sunroot==1,"Save growth")
	f.free()
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("PET TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
