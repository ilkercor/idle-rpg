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
	check(s.nest_action("start",bun)=="Not enough Gold","Locked at start")
	s.income.first_steps=100
	tap(h.management.button().get_center())
	tap(h.management.nest_button().get_center())
	tap(f.get_canvas_transform()*Vector2(240,350))
	await process_frame
	check(h.nest_open and not f.is_physics_processing(),"Nest shortcut")
	tap(h.egg_button(0).get_center())
	check(s.gold()==100 and s.nest.pets.is_empty(),"Confirm unlock")
	tap(h.egg_button(0).get_center())
	await process_frame
	check(s.companion().kind==bun and s.nest.pods.is_empty() and s.gold()==70,"Immediate hatch")
	check(s.nest_action("start",bun)!="" and s.nest.pets.size()==1,"No duplicate")
	var ui = h.management
	tap(h.pets_link().get_center())
	tap(ui.job_card(0).get_center())
	tap(ui.name_button().get_center())
	check(ui.rename.visible,"Name editor")
	ui.rename.text="  Drop  "
	tap(ui.name_button().get_center())
	check(s.companion().name=="Drop" and not ui.rename.visible,"Rename")
	check(s.nest_action("rename","  ")!="" and s.companion().name=="Drop","No empty name")
	tap(ui.feed_button().get_center())
	check(not s.fed(s.companion()) and s.watering_percent()==Economy.water_percent(s.levels[Progress.CAN],0),"Needs food")
	s.trade(Progress.FOOD,2)
	tap(ui.feed_button().get_center())
	check(not s.companion().has("grown") and s.counts.pet_food==1 and s.fed(s.companion()),"Feed activates work")
	check(s.nest_action("feed")!="" and s.watering_percent()==10,"No duplicate meal")
	s.tend(0,100)
	s.tend(0,101)
	check(s.watered[0]==3,"Watering bonus")
	tap(h.close_button().get_center())
	f._physics_process(0.05)
	check(s.worker(bun)==0 and f.is_physics_processing(),"Active at hatch")
	f.use_station("Exit")
	f.hero.position=f.HOME
	var clearing := Vector2(1220,420)
	f.request_target(clearing)
	for i in 600:
		f._physics_process(1.0/60)
		if f.route.is_empty(): break
	check(not h.nest_open and f.hero.position.distance_to(clearing)<16,"Walk freely through former egg shop")
	check(f.field.can_step(Vector2(1416,456)),"Former pen has no fence collision")
	f.toggle_mode()
	f.hero.position=Vector2(1224,552)
	f.update_prompt()
	tap(h.use_pos())
	check(not h.nest_open and h.action!="Nest","No outdoor nest prompt")
	f.use_station("Eggs")
	check(h.nest_open,"Pet Center egg station opens shop")
	tap(h.pets_link().get_center())
	check(ui.page=="pets" and not h.nest_open,"Open Pets from Nest")
	tap(ui.job_card(4).get_center())
	check(h.nest_open and h.preview_kind==cub and s.gold()==66,"Locked card previews egg")
	tap(h.close_button().get_center())
	check(s.nest_action("start",cub,300)=="" and s.gold()==41,"Unlock second egg")
	check(s.hatch_left(301)==29 and s.nest_action("start",cub,301)!="","Single nest")
	check(s.nest_action("hatch","",329.99)!="","No early hatch")
	f.free()
	var r := Progress.new(path)
	r.restore(301)
	check(r.pending_egg(cub) and r.companion().name=="Drop" and r.companion().fed_day>0,"Persist nest")
	check(r.hatch_left(330)==0 and r.nest_action("hatch","",330)=="","Offline hatch")
	check(r.nest_action("hatch","",331)!="" and r.nest.pets.size()==2,"Only one cub")
	check(r.companion().kind==cub and r.watering_percent()==10,"Browsing keeps feeding bonus")
	check(r.nest_action("feed")=="" and r.incubation_time()==24,"All species use food")
	check(r.nest_action("start",cub,400)!="" and r.gold()==41,"No repeat purchases")
	check(r.nest.pets[0].name=="Drop","Retain name after another hatch")
	r.nest.active=0
	check(r.nest_action("upgrade")=="" and r.gold()==21 and r.watering_percent()==12 and r.pet_level(r.companion())==2,"Paid training")
	check(r.nest_action("upgrade")!="" and r.gold()==21 and r.companion().training==1,"No overdraft")
	var bad := Progress.new(path+"/missing")
	bad.income.first_steps=100
	check(bad.nest_action("start",cub)!="" and bad.nest.pets.is_empty() and bad.gold()==100,"Rollback")
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	var legacy := data.duplicate(true)
	for kind in Progress.OLD_DEFAULT_NAMES:
		var old_pet: Dictionary = legacy.nest.pets[1]
		old_pet.kind = kind
		old_pet.name = Progress.OLD_DEFAULT_NAMES[kind]
		check(bad._load_data(legacy) and bad.nest.pets[1].name==Progress.SPECIES[kind],"Update default pet name")
		check(Progress.NAMES[kind]==Progress.SPECIES[kind]+" Egg","Matching egg label")
		old_pet.name = "Cocoa"
		check(bad._load_data(legacy) and bad.nest.pets[1].name=="Cocoa","Keep nickname")
	var invalid := data.duplicate(true)
	invalid.version = Progress.SAVE_VERSION-1
	check(not bad._load_data(invalid),"Only current format accepted")
	invalid = data.duplicate(true)
	invalid.nest.pets.append(invalid.nest.pets.front())
	check(not bad._load_data(invalid),"Reject duplicate species")
	data.nest.active=77
	check(not bad._load_data(data),"Reject bad companion")
	var again := Progress.new(path)
	again.restore()
	check(again.gold()==21 and again.nest.pets.size()==2 and again.companion().training==1,"Restore pets and training")
	var ui_farm = Scene.instantiate()
	ui_farm.state=again
	root.add_child(ui_farm)
	await process_frame
	again.income.gear_up=100
	var menu = ui_farm.hud
	ui = menu.management
	tap(ui.button().get_center())
	tap(ui.job_card(0).get_center())
	tap(ui.train_button().get_center())
	await process_frame
	check(again.gold()==121 and ui.confirming=="upgrade","Training preview does not spend")
	tap(ui.train_button().get_center())
	check(again.gold()==81 and again.companion().training==2,"UI confirms once")
	again.income.sunroot=500
	for i in 2:
		check(again.nest_action("upgrade")=="","Paid tier")
	var limit := again.gold()
	check(again.pet_level(again.companion())==5 and again.training_cost(again.companion())==0 and again.nest_action("upgrade")!="" and again.gold()==limit,"Training cap")
	var meal_day := again.day_number(Time.get_unix_time_from_system())
	check(again.fed(again.companion(),again.dawn+meal_day*720-0.01) and not again.fed(again.companion(),again.dawn+meal_day*720),"Exact 06:00 reset")
	tap(menu.close_button().get_center())
	tap(ui.button().get_center())
	await process_frame
	var nest_box: Rect2 = ui.nest_button()
	var dungeon_box: Rect2 = ui.dungeon_button()
	check(menu.gear_area().encloses(nest_box) and menu.gear_area().encloses(dungeon_box),"Shortcuts fit")
	check(nest_box.end.x < dungeon_box.position.x and nest_box.position.y == dungeon_box.position.y,"Shortcuts side by side")
	for i in Progress.PET_ORDER.size():
		check(ui.job_card(i).end.y < nest_box.position.y,"Pet cards above shortcuts")
		check(menu.gear_area().encloses(ui.job_card(i)) and not ui.job_card(i).intersects(ui.feed_all_button()),"Job card fits")
	tap(menu.close_button().get_center())
	ui_farm.enter_center()
	var garden: Vector2 = ui_farm.clinic.ZONES["Helper"].get_center()
	ui_farm.frame_camera()
	await process_frame
	check(again.worker(cub)==1 and again.incubation_time()==24,"Incubation assignment")
	tap(ui_farm.get_canvas_transform()*garden)
	check(ui.page=="bag" and ui.index==1,"Open Toastuft in the Pet Center")
	tap(menu.close_button().get_center())
	ui_farm.free()

	var heat := Progress.new(path)
	heat.dawn = 1000
	heat.income.first_steps=100
	heat.income.gear_up=100
	heat._add(Progress.FOOD,3)
	heat.nest_action("start",cub,1000)
	check(heat.incubation_time(1000)==30,"Sleeping cub has no effect")
	heat.nest_action("start",bun,1000)
	heat.nest_action("feed","",1010)
	check(heat.hatch_left(1010)==16,"Waking boosts remaining work only")
	heat.pet_action(0,"toggle","",1014)
	check(heat.hatch_left(1014)==15,"Unassign retains four heated seconds")
	heat.pet_action(0,"toggle","",1014)
	check(heat.hatch_left(1014)==12,"Reassign cannot stack bonuses")
	var resume := Progress.new(path)
	resume.restore(1025)
	check(resume.hatch_left(1025)==1 and resume.nest_action("hatch","",1026)=="","Heated timer persists offline")
	check(resume.pet_level(resume.nest.pets[0])==1,"Heating never levels up the cub")
	resume.nest_action("start",Progress.ELEPHANT,1712)
	check(resume.hatch_left(1712)==28 and resume.hatch_left(1720)==20,"Heat ends at dawn")
	resume.nest_action("feed","",1720,0)
	check(resume.hatch_left(1720)==16,"Feeding resumes heat")
	resume.nest_action("upgrade","",1720,0)
	check(resume.nest_heat(1720)==30 and is_equal_approx(resume.nest.pods[0].ready,1720+20.0/1.3),"Training affects current incubation")
	var due := float(resume.nest.pods[0].ready)
	resume.path=path+"/missing"
	check(not resume.pet_action(0,"toggle","",1721) and resume.nest.pods[0].ready==due and resume.worker(cub)==0,"Rollback ETA and assignment")
	resume.path=path
	resume.indoors=true
	check(resume.sleep_to_dawn(1722) and resume.hatch_left(1722)==0 and resume.nest_heat(1722)==0,"Sleep skips time and stops heat")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("NEST TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
