extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Paths = preload("res://paths.gd")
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
	tap(ui.feed_button().get_center())
	check(not s.fed(s.companion()) and s.watering_percent()==Economy.water_percent(),"Needs food")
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
	check(r.pending_egg(cub) and r.companion().name==Progress.SPECIES[r.companion().kind] and r.companion().fed_day>0,"Persist nest")
	check(r.hatch_left(330)==0 and r.nest_action("hatch","",330)=="","Offline hatch")
	check(r.nest_action("hatch","",331)!="" and r.nest.pets.size()==2,"Only one cub")
	check(r.companion().kind==cub and r.watering_percent()==10,"Browsing keeps feeding bonus")
	check(r.nest_action("feed")=="" and r.incubation_time()==30,"All species use food")
	check(r.nest_action("start",cub,400)!="" and r.gold()==41,"No repeat purchases")
	check(r.nest.pets[0].name==Progress.SPECIES[r.nest.pets[0].kind],"Retain species name after another hatch")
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
	var menu = ui_farm.hud
	ui = menu.management
	tap(ui.button().get_center())
	tap(ui.job_card(0).get_center())
	tap(ui.train_button().get_center())
	tap(ui.upgrade_choice(true).get_center())
	check(ui.confirming=="upgrade" and again.gold()==21 and again.companion().training==1,"Block unaffordable upgrade")
	tap(menu.close_button().get_center())
	check(ui.page=="bag" and ui.search.visible,"Outside tap only closes preview")
	again.income.gear_up=100
	tap(ui.train_button().get_center())
	await process_frame
	check(again.gold()==121 and ui.confirming=="upgrade","Training preview does not spend")
	check(not ui.search.visible,"Hide inventory search behind preview")
	tap(ui.upgrade_choice(false).get_center())
	check(ui.search.visible and again.gold()==121 and ui.confirming=="","Cancel restores inventory")
	tap(ui.train_button().get_center())
	tap(ui.upgrade_choice(true).get_center())
	check(again.gold()==81 and again.companion().training==2,"UI confirms once")
	again.income.sunroot=500
	for i in 2:
		check(again.nest_action("upgrade")=="","Paid tier")
	var limit := again.gold()
	check(again.pet_level(again.companion())==5 and again.training_cost(again.companion())==0 and again.nest_action("upgrade")!="" and again.gold()==limit,"Training cap")
	tap(ui.train_button().get_center())
	check(ui.confirming=="" and again.gold()==limit,"Max level has no preview")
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
	ui.open("bag",again.pet_index(cub))
	await process_frame
	check(ui.editing(cub) and not ui.search.visible,"Feeding schedule replaces unused inventory")
	ui.close()
	ui_farm.enter_center()
	var garden: Vector2 = Vector2(351,270)
	ui_farm.frame_camera()
	await process_frame
	check(again.worker(cub)==1 and again.incubation_time()==30,"Normal incubation")
	tap(ui_farm.get_canvas_transform()*garden)
	check(menu.nest_open,"No attendant in the incubator area")
	tap(menu.close_button().get_center())
	ui_farm.free()

	var s2 := Progress.new(path)
	s2.dawn = 1000
	s2.income.first_steps = 100
	s2.income.gear_up = 100
	s2.nest_action("start",cub,1000)
	s2.nest_action("start",bun,1000)
	check(s2.awake_worker(cub,1000)==0 and not s2.fed(s2.companion(),1000),"Toastuft stays awake without eating")
	s2.nest_action("feed","",1010,0,2)
	s2.nest_action("upgrade","",1011,0)
	check(s2.hatch_left(1011)==19,"Feeding and upgrading never change hatch time")
	s2.nest_action("hatch","",1030)
	s2.nest_action("start",Progress.ELEPHANT,1030)
	s2.nest_action("hatch","",1060)
	s2._add(Progress.FOOD,1)
	var coins := s2.gold()
	check(s2.feeder.advance(s2,1720) and s2.nest.breakfast.target=="shop","Leave at 6 AM")
	check(s2.gold()==coins and s2.hungry(1720).size()==3,"No early charge")
	var shop_time := float(s2.nest.breakfast.due)
	var mid: Vector2 = s2.feeder.position(s2.nest.breakfast,(1720+shop_time)/2)
	check(mid!=s2.feeder.HOME and mid!=s2.feeder.SHOP,"Walk to the stall")
	s2.path = path+"/bad"
	check(not s2.feeder.advance(s2,shop_time) and s2.gold()==coins and s2.counts[Progress.FOOD]==1 and s2.nest.breakfast.target=="shop","Failed save rolls back food, payment and route")
	s2.path = path
	check(s2.feeder.advance(s2,shop_time) and s2.gold()==coins-4 and s2.counts[Progress.FOOD]==3,"Buy only two missing meals")
	var round_state := Progress.new(path)
	round_state.restore(shop_time)
	check(round_state.gold()==coins-4 and round_state.hungry(shop_time).size()==3,"Reload after purchase cannot buy twice")
	for i in 3:
		var due := float(round_state.nest.breakfast.due)
		check(round_state.feeder.advance(round_state,due) and round_state.hungry(due).size()==2-i,"One meal per stop")
		check(round_state.fed(round_state.nest.pets[0],due)==(i==2),"Feeder eats last")
	check(round_state.feeder.advance(round_state,1850) and round_state.nest.breakfast.target=="done","Return to the farm")
	check(not round_state.feeder.advance(round_state,1900) and round_state.gold()==coins-4,"No second round")
	var offline := Progress.new(path)
	offline.restore(4000)
	check(offline.hungry(4000).is_empty() and offline.gold()==coins-10,"Only current day charged after extended absence")
	offline.restore(4001)
	check(offline.gold()==coins-10,"No duplicate offline charge")
	offline.indoors = true
	check(offline.sleep_to_dawn(4002) and offline.feeder.advance(offline,4002) and offline.nest.breakfast.target=="shop","Sleep starts next round")
	var poor := Progress.new(path)
	poor.dawn = 1000
	poor.income.sunroot = 2
	poor.hatch(cub)
	poor.hatch(bun)
	poor.feeder.advance(poor,1000)
	poor.feeder.advance(poor,1060)
	check(poor.gold()==0 and poor.fed(poor.nest.pets[1],1060) and not poor.fed(poor.nest.pets[0],1060),"Limited Gold goes to other pets first")
	check(poor.awake_worker(cub,1060)==0 and not poor.feeder.advance(poor,1061),"Wait without sleeping or repeating transactions")
	poor.income.sunroot += 2
	poor.feeder.advance(poor,1070)
	poor.feeder.advance(poor,1100)
	check(poor.gold()==0 and poor.hungry(1100).is_empty(),"Resume when more Gold arrives")
	var all := Progress.new(path)
	all.dawn = 2000
	all.income.sunroot = 500
	for kind in Progress.EGGS + Progress.Battle.SPECIAL + [Progress.MEDIC]:
		all.hatch(kind)
	all.dungeon.shards[Progress.MEDIC] = 0
	for kind in [Progress.DONKEY,Progress.NIBBY,Progress.ROCCO]:
		all.nest.pets[all.pet_index(kind)].travel = 0.55
	all.feeder.advance(all,2000)
	var stall := float(all.nest.breakfast.due)
	all.nest_action("feed","",2001,all.pet_index(bun),2)
	all.feeder.advance(all,stall)
	check(all.counts[Progress.FOOD]==all.nest.pets.size()-1,"Skip manually fed pets when purchasing")
	for kind in [Progress.DONKEY,Progress.NIBBY,Progress.ROCCO]:
		var pet: Dictionary = all.nest.pets[all.pet_index(kind)]
		var point := Paths.delivery_point(pet) if kind==Progress.DONKEY else Paths.market_point(pet,kind==Progress.ROCCO)
		var stop: Vector2 = all.feeder.destination(all,kind,stall)
		check(all.feeder.paths.can_step(stop) and point.distance_to(stop)<=48,"Reach sleeping courier "+kind)
	all.feeder.advance(all,2200)
	check(all.hungry(2200).is_empty() and all.nest.breakfast.target=="done" and all.counts[Progress.FOOD]==0,"Feed farm, battle and infirmary pets")
	check(all.gold()==500-2*all.nest.pets.size(),"Charge once per pet including Toastuft")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("NEST TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
