extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Art = preload("res://item_art.gd")
var failures := 0
var totals := 0
var path := "user://nest-%d" % Time.get_ticks_usec()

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
	var bun := "dewbun_egg"
	var cub := "cindercub_egg"
	check(s.egg_stock(bun)==1 and s.egg_stock(cub)==1 and s.gold()==0,"Free pair")
	tap(h.nest_button().get_center())
	await process_frame
	check(h.nest_open and not f.is_physics_processing(),"Nest shortcut")
	tap(h.egg_button(0).get_center())
	await process_frame
	check(s.companion().kind==bun and s.nest.egg=="" and s.egg_stock(bun)==0,"Immediate hatch")
	check(s.nest_action("start",bun)!="" and s.nest.pets.size()==1,"No duplicate")
	tap(h.name_button().get_center())
	check(h.rename_box.visible,"Name editor")
	h.rename_box.text="  Drop  "
	tap(h.name_button().get_center())
	check(s.companion().name=="Drop" and not h.rename_box.visible,"Rename")
	check(s.nest_action("rename","  ")!="" and s.companion().name=="Drop","No empty name")
	tap(h.feed_button().get_center())
	check(not s.companion().grown,"Needs food")
	s._add("sunroot",1)
	tap(h.feed_button().get_center())
	check(s.companion().grown and s.counts.sunroot==0 and not s.slots.has("sunroot"),"Feed and grow")
	check(s.nest_action("feed")!="" and s.watering_percent()==10,"No duplicate growth")
	s.tend(0,100)
	s.tend(0,101)
	check(s.watered[0]==3,"Watering bonus")
	tap(h.close_button().get_center())
	f._physics_process(0.05)
	check(f.friend.visible and f.is_physics_processing(),"Follower")
	var from: Vector2 = f.friend.position
	f.request_target(Vector2(1220,420))
	for i in 600:
		f._physics_process(1.0/60)
		if h.nest_open:
			break
	check(h.nest_open and from.distance_to(f.friend.position)>100,"Walk to nest with companion")
	tap(h.close_button().get_center())
	f.toggle_mode()
	f.hero.position=Vector2(1224,552)
	f.update_prompt()
	tap(h.use_pos())
	check(h.nest_open and h.action=="Nest","Joystick nest")
	tap(h.shop_link().get_center())
	check(h.shop_open and h.egg_tab and not h.nest_open,"Egg shop link")
	tap(h.nest_rect(342,429,284,54).get_center())
	check(h.nest_open and not h.shop_open,"Return from shop")
	tap(h.close_button().get_center())
	s.income.first_steps=100
	s.trade(cub,1)
	check(s.egg_stock(cub)==2 and s.gold()==40,"Bought and free egg")
	check(s.nest_action("start",cub,300)=="" and s.counts[cub]==1,"Use free first")
	check(s.hatch_left(301)==29 and s.nest_action("start",cub,301)!="","Single nest")
	check(s.nest_action("hatch","",329.99)!="","No early hatch")
	f.free()
	var r := Progress.new(path)
	r.restore()
	check(r.nest.egg==cub and r.companion().name=="Drop" and r.companion().grown,"Persist nest")
	check(r.hatch_left(330)==0 and r.nest_action("hatch","",330)=="","Offline hatch")
	check(r.nest_action("hatch","",331)!="" and r.nest.pets.size()==2,"Only one cub")
	check(r.companion().kind==cub and r.watering_percent()==5,"Only active bonus")
	r._add("berrybean",1)
	check(r.nest_action("feed")=="" and r.incubation_time()==24,"Warmth")
	check(r.nest_action("start",cub,400)=="" and r.nest.ready==424 and r.counts[cub]==0,"Use paid egg")
	check(r.nest_action("prev")=="" and r.companion().name=="Drop" and r.nest.ready==424,"Switch preserves timer")
	check(r.nest_action("hatch","",424)=="" and r.nest.pets.size()==3,"Independent duplicate pets")
	var bad := Progress.new(path+"/missing")
	check(bad.nest_action("start",cub)!="" and bad.nest.pets.is_empty() and bad.egg_stock(cub)==1,"Rollback")
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	data.nest.active=77
	check(not bad._load_data(data),"Reject bad companion")
	data.version=6
	data.erase("nest")
	data.counts[cub]=2
	data.slots[data.slots.find("")]=cub
	var old := Progress.new(path)
	check(old._load_data(data) and old.egg_stock(cub)==3 and old.gold()==40,"Legacy paid eggs")
	check(old.nest_action("start",cub)=="" and old.companion().kind==cub and old.counts[cub]==2,"Cub first")
	var again := Progress.new(path)
	again.restore()
	check(again.egg_stock(cub)==2 and again.nest.pets.size()==1,"No repeated gift")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("NEST TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
