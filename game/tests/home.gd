extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Art = preload("res://item_art.gd")
var failures := 0
var totals := 0
var path := "user://home-%d" % Time.get_ticks_usec()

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

func walk(f) -> void:
	for tick in 600:
		if f.route.is_empty():
			break
		f._physics_process(1.0/60)
	check(f.route.is_empty(),"Walk completes")

func run() -> void:
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state=s
	root.add_child(f)
	await process_frame
	var h=f.hud
	var base := s.dawn
	var lamps = f.get_node("Meadow/StreetLamps")
	f.update_time(base+180)
	check(not lamps.lights[0].enabled and not lamps.halos[0].visible,"Daytime lamps off")
	f.update_time(base+381)
	var dusk: float = lamps.lights[0].energy
	f.update_time(base+540)
	check(dusk>0 and dusk<lamps.lights[0].energy,"Lamp intensity rises at dusk")
	check(lamps.lights.size()==5 and lamps.halos[0].visible,"Nighttime lamps on")
	f.update_time(base)
	check(s.day_number(base)==1 and s.hour(base)==6,"First morning")
	check(s.day_number(base+540)==1 and s.hour(base+540)==0,"Midnight")
	check(s.day_number(base+720)==2 and s.hour(base+720)==6,"Next morning")
	check(not s.sleep_to_dawn(base),"No sleep outside")
	f.update_time(base+180)
	check(f.lighting.color==Color.WHITE and h.time_minutes==720,"Noon")
	f.update_time(base+540)
	check(f.lighting.color.b>f.lighting.color.r and f.lighting.color.r<0.5,"Cool night")
	for screen in [Vector2i(1280,720),Vector2i(1600,720)]:
		root.size=screen
		await process_frame
		var build: Rect2 = h.management.build_button()
		var width := ThemeDB.fallback_font.get_string_size("Management",HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		check(build.size.x-122>width/2+5 and 122-width/2>56,"Build icon and label fit")
		check(not h.clock_area().intersects(h.message_area()) and not h.clock_area().intersects(h.task_header()),"Clock fits")
	tap(f.get_canvas_transform()*Vector2(221,250))
	walk(f)
	await process_frame
	check(s.indoors and f.cabin.visible and not f.beds.visible,"Enter home")
	check(not lamps.lights[0].is_visible_in_tree(),"Street lights stay outside")
	tap(f.get_canvas_transform()*Vector2(405,311))
	walk(f)
	await process_frame
	check(h.sleep_prompt and not f.is_physics_processing(),"Sleep prompt")
	tap(h.sleep_choice(0).get_center())
	check(not h.sleep_prompt and s.dawn==base,"Cancel sleep")
	var now := Time.get_unix_time_from_system()
	s.tend(0,now)
	s.income.first_steps=100
	s.nest_action("start","dewbun_egg",now)
	s.nest_action("start","cindercub_egg",now)
	tap(f.get_canvas_transform()*Vector2(402,320))
	walk(f)
	tap(h.sleep_choice(1).get_center())
	h._process(0.7)
	h._process(0.7)
	now=Time.get_unix_time_from_system()
	check(s.day_number(now)==2 and s.hour(now)<6.1 and h.fade==0,"Wake up")
	check(s.remaining(0,now)==0 and s.hatch_left(now)==0,"Timers advance")
	check(s.counts.sunroot==0 and s.nest.pets.size()==2 and s.nest.pods.is_empty(),"Auto hatch without crop collection")
	var load_state:=Progress.new(path)
	load_state.restore()
	check(load_state.indoors and load_state.dawn==s.dawn and load_state.day_number(now)==2,"Remember morning and room")
	tap(f.get_canvas_transform()*Vector2(640,570))
	walk(f)
	check(not s.indoors and f.hero.position==f.HOME and f.beds.visible,"Return outside")
	f.toggle_mode()
	f.near_action()
	check(s.indoors,"Enter by joystick")
	f.hero.position=Vector2(520,360)
	f.near_action()
	check(h.sleep_prompt,"Manual bed")
	h.show_sleep(false)
	f.hero.position=Vector2(640,511)
	f.near_action()
	check(not s.indoors,"Manual exit")
	f.free()
	var late:=Progress.new(path)
	late.income.first_steps=100
	late.dawn=10000
	late.indoors=true
	late.tend(0,10715)
	late.nest_action("start","dewbun_egg",10715)
	late.nest_action("start","cindercub_egg",10715)
	check(late.sleep_to_dawn(10715) and late.remaining(0,10715)==25 and late.hatch_left(10715)==25,"Partial wait near sunrise")
	var saved := late.dawn
	late.path=path+"/invalid"
	check(not late.sleep_to_dawn(10716) and late.dawn==saved and late.remaining(0,10716)==24 and late.hatch_left(10716)==24,"Failed sleep rollback")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("HOME TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
