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
	var ui = h.management
	var bun := Progress.EGGS[0]
	var elephant := Progress.ELEPHANT
	s.income.first_steps=100
	s.income.gear_up=100
	s._add(Progress.FOOD,4)
	s.nest_action("start",bun)
	s.nest_action("feed")
	s.nest_action("start",elephant,100)
	s.nest_action("hatch","",131)
	s.nest_action("feed")
	s._add(Progress.ROOT,2)
	f.request_target(Vector2(800,450))
	tap(ui.button().get_center())
	await process_frame
	check(ui.page=="pets" and f.route.is_empty() and not f.is_physics_processing(),"Open farm")
	check(s.worker(bun)==0,"Automatic watering")
	tap(ui.job_card(1).get_center())
	await process_frame
	check(ui.page=="bag" and ui.index==1 and ui.search.visible,"Open planter bag")
	check(ui.items()[0]==Progress.ROOT_SEED and ui.items()[1]==Progress.BERRY_SEED,"Seeds first")
	ui.search.text="RoOt"
	check(ui.items().size()==2,"Search insensitive")
	tap(ui.row(1).get_center())
	check(s.counts.sunroot==2 and s.nest.pets[1].bag.is_empty(),"Crop rejected")
	check(not s.pet_action(0,"give",Progress.ROOT_SEED) and not s.pet_action(1,"give",Progress.SWORD),"Enforce filters")
	for i in 6:
		tap(ui.row(0).get_center())
	check(s.counts.sunroot_seed==0 and not s.slots.has(Progress.ROOT_SEED),"Transfer last seed")
	tap(ui.cargo(0).get_center())
	check(s.counts.sunroot_seed+s.nest.pets[1].bag.get(Progress.ROOT_SEED,0)<=6,"Return seed")
	tap(ui.rect(24,14,138,52).get_center())
	await process_frame
	check(s.crops.count(Progress.ROOT)==4 and s.nest.pets[1].bag.sunroot_seed==1,"Plant all")
	check(s.watered.count(3.0)==4,"Water all")
	s.work_fields(Time.get_unix_time_from_system())
	check(s.watered.count(3.0)==4 and s.pet_level(s.nest.pets[0])==1,"No double watering")
	tap(h.close_button().get_center())
	f.hero.position=Vector2(900,656)
	f.frame_camera()
	f.toggle_mode()
	tap(f.get_canvas_transform()*(f.stations.POSTS[Progress.ELEPHANT]-Vector2(0,24)))
	await process_frame
	check(ui.page=="bag" and ui.index==1,"Field pet opens inventory in joystick mode")
	tap(ui.rect(36,426,101,64).get_center())
	check(ui.heart_until>h.nest_time,"Pet hearts")
	tap(h.close_button().get_center())
	var now := Time.get_unix_time_from_system()+40
	check(s.tend(0,now)=="Harvested" and s.planted[0]==now and s.watered[0]>0,"Replant and water")
	check(s.nest.pets[1].bag.is_empty(),"Exact consumption")
	s.tend(1,now)
	check(s.planted[1]==0 and s.counts.sunroot_seed==1,"Never consume player stock")
	for i in 4:
		check(s.pet_action(1,"give",Progress.BERRY_SEED if i<3 else Progress.ROOT_SEED),"Stock active planter")
		s.tend(1,now+100+i*40)
	s._add(Progress.ROOT_SEED,1)
	s.pet_action(1,"give",Progress.ROOT_SEED)
	check(s.pet_level(s.nest.pets[1])==1,"Repeated planting does not level up")
	f.hero.position=Vector2(248,376)
	f.frame_camera()
	tap(f.get_canvas_transform()*f.stations.CHEST.get_center())
	await process_frame
	check(ui.page=="chest" and ui.search.visible,"Open chest")
	ui.search.text="berrybean"
	tap(ui.row(0).get_center())
	check(not s.slots.has(Progress.BERRY) and s.counts.berrybean>0,"Unpin without loss")
	tap(h.close_button().get_center())
	var saved := Progress.new(path)
	saved.restore()
	check(saved.worker(elephant)==1 and saved.pet_level(saved.nest.pets[1])==1 and saved.counts==s.counts and saved.slots==s.slots,"Save and restore")
	check(saved.nest_action("start",elephant,400)!="" and saved.worker(elephant)==1,"No duplicate planter")
	saved._add(Progress.ROOT_SEED,1)
	saved.path = path+"/missing"
	check(not saved.pet_action(1,"give",Progress.ROOT_SEED) and saved.counts.sunroot_seed==1 and saved.nest.pets[1].bag.is_empty(),"Rollback seed")
	check(saved.inventory_items("",["crop"])[0]==Progress.ROOT,"Context sorts crops first")
	saved.path = path
	check(not saved.pet_action(1,"toggle") and saved.worker(elephant)==1,"Manual pause is unavailable")
	saved.nest.pets[1].working = false
	check(saved.save(),"Save previously paused Pippo")
	var reopened := Progress.new(path)
	reopened.restore()
	check(reopened.awake_worker(elephant)==1 and reopened.nest.pets[1].working and reopened.counts==saved.counts,"Restore paused pet as automatic without stock loss")
	var paused := Progress.new(path)
	paused.dawn = 1000
	paused.income.first_steps = 100
	paused.add_pet(elephant)
	paused.add_pet(bun)
	paused.nest.active = 0
	for helper in paused.nest.pets:
		helper.working = false
		helper.fed_day = 1
	paused.nest.pets[0].bag[Progress.ROOT_SEED] = 1
	paused.remove_stock(Progress.ROOT_SEED)
	check(paused.save(),"Save paused field helpers")
	paused.restore(1010)
	check(paused.planted[0]==1010 and paused.watered[0]>0 and paused.nest.pets[0].bag.is_empty(),"Resume planting and watering without manual input")
	paused.restore(1011)
	check(paused.planted[0]==1010 and paused.crops.count(Progress.ROOT)==1,"Reload does not replant")
	s.nest_action("start",Progress.MONKEY,100)
	s.nest_action("hatch","",131)
	s.nest_action("feed")
	tap(ui.button().get_center())
	tap(h.close_button().get_center())
	check(s.worker(Progress.MONKEY)==2,"Automatic harvest")
	f._process(0.1)
	f.stations._process(2)
	s.planted[1]=Time.get_unix_time_from_system()-60
	s.crops[1]=Progress.ROOT
	s.needs_till[1]=false
	f._process(1)
	check(s.planted[1]==0 and f.stations.effects.size()==1,"Real-time pickup")
	await process_frame
	f.stations._process(2)
	check(f.stations.effects.is_empty(),"Effects expire")
	tap(h.management.button().get_center())
	tap(h.management.nest_button().get_center())
	tap(f.get_canvas_transform()*Vector2(240,350))
	tap(h.egg_button(4).get_center())
	tap(h.egg_button(4).get_center())
	check(s.pending_egg(Progress.DONKEY),"Fifth starter egg")
	s.nest_action("hatch","",s.nest.pods[0].ready+1)
	s.nest_action("feed")
	tap(h.close_button().get_center())
	tap(ui.button().get_center())
	tap(h.close_button().get_center())
	check(s.worker(Progress.DONKEY)==3,"Automatic delivery")
	f._process(2)
	var pos := Vector2(f.stations.delivery_point(s.nest.pets[3]))
	check(pos.x>425 and pos.x<843 and f.stations.pet_at(pos-Vector2(0,24))==3,"Tap moving courier")
	await process_frame
	s.dawn -= Progress.DAY_SECONDS
	await process_frame
	check(s.worker(bun)==0 and s.awake_worker(bun)==-1,"Sleeping remains assigned")
	s._add(Progress.FOOD,4)
	tap(ui.button().get_center())
	await process_frame
	tap(ui.feed_all_button().get_center())
	check(s.hungry().is_empty() and s.counts.pet_food==0,"Feed All UI")
	s.dawn -= Progress.DAY_SECONDS
	s._add(Progress.FOOD,2)
	var wallet := s.gold()
	tap(ui.feed_all_button().get_center())
	check(s.hungry().size()==4 and s.gold()==wallet and ui.notice.contains("4 Gold"),"Preview only missing food")
	tap(h.close_button().get_center())
	tap(ui.button().get_center())
	check(ui.confirming=="" and s.counts.pet_food==2,"Closing cancels purchase")
	s.path=path+"/bad"
	for i in 2:
		tap(ui.feed_all_button().get_center())
	check(s.gold()==wallet and s.counts.pet_food==2 and s.hungry().size()==4,"Rollback food purchase and meals together")
	s.path=path
	tap(ui.feed_all_button().get_center())
	s._add(Progress.FOOD,1)
	tap(ui.feed_all_button().get_center())
	check(s.gold()==wallet and ui.notice.contains("2 Gold"),"New amount requires new quote")
	tap(ui.feed_all_button().get_center())
	tap(ui.feed_all_button().get_center())
	check(s.hungry().is_empty() and s.gold()==wallet-2 and s.counts.pet_food==0,"Buy only missing meal once")
	var fed_save := Progress.new(path)
	fed_save.restore()
	check(fed_save.gold()==wallet-2 and fed_save.hungry().is_empty(),"Persist paid meals")
	s.dawn -= Progress.DAY_SECONDS
	s.income.clear()
	s.spending.clear()
	for i in 2:
		tap(ui.feed_all_button().get_center())
	check(s.gold()==0 and s.hungry().size()==4 and ui.notice=="Not enough Gold","No partial feed on insufficient funds")
	tap(h.close_button().get_center())
	f.free()
	var farm := Progress.new(path)
	farm.income.first_steps=100
	farm.income.gear_up=100
	farm._add(Progress.FOOD,4)
	for kind in [elephant,Progress.MONKEY,bun]:
		farm.nest_action("start",kind,100)
		if not farm.nest.pods.is_empty():
			farm.nest_action("hatch","",131)
		farm.nest_action("feed")
	for i in 5:
		farm.pet_action(0,"give",Progress.ROOT_SEED)
	check(farm.field_events.size()==4 and farm.field_events[3].bed==3,"Active planter sprays once per planting")
	farm.field_events.clear()
	var start := farm.planted[0]
	farm.work_fields(start+1)
	check(farm.field_events.is_empty() and farm.nest.pets[0].bag.sunroot_seed==1,"No spray while full despite spare seed")
	check(not farm.collect_ready(start+20),"Never collect prematurely")
	farm.path=path+"/missing"
	check(not farm.collect_ready(start+31) and farm.counts.sunroot==0 and farm.field_events.is_empty(),"Failed auto-harvest rolls back")
	farm.path=path
	check(farm.collect_ready(start+31) and farm.counts.sunroot==0 and farm.nest.pets[1].bag.sunroot==4,"Collect all four")
	check(farm.crops.count(Progress.ROOT)==1 and farm.watered[0]>0 and farm.nest.pets[0].bag.is_empty(),"Replant and water from last seed")
	check(farm.field_events.size()==5 and farm.field_events[1].kind==elephant and farm.field_events[1].bed==0,"Only one new seed burst")
	check(not farm.collect_ready(start+31) and farm.counts.sunroot==0 and farm.nest.pets[1].bag.sunroot==4,"No double harvest")
	var loaded := Progress.new(path)
	loaded.restore()
	check(loaded.worker(Progress.MONKEY)==1 and loaded.field_events.is_empty() and loaded.counts.sunroot==0 and loaded.nest.pets[1].bag.sunroot==4,"Resume without replaying effects")
	check(loaded.pet_action(1,"take",Progress.ROOT) and loaded.counts.sunroot==1 and loaded.nest.pets[1].bag.sunroot==3,"Collect by hand")
	check(not loaded.pet_action(1,"give",Progress.ROOT),"Figgy accepts no deposits")
	loaded.nest_action("start",Progress.DONKEY,500)
	loaded.nest_action("hatch","",531)
	loaded.nest_action("feed")
	loaded.nest.pets[1].bag.berrybean=3
	check(loaded.worker(Progress.DONKEY)==3,"Miso starts automatically")
	var leg := Economy.TRIP_SECONDS
	check(not loaded.advance_delivery(leg/2) and loaded.cargo_size(loaded.nest.pets[1])==6,"Walk before pickup")
	check(loaded.advance_delivery(leg/2) and loaded.cargo_size(loaded.nest.pets[3])==4 and loaded.cargo_size(loaded.nest.pets[1])==2,"Mixed load capped at four")
	check(loaded.counts.sunroot==1 and loaded.counts.berrybean==0 and not loaded.pet_action(3,"take",Progress.ROOT),"No early access to delivery")
	loaded.advance_delivery(leg/2)
	check(loaded.save(),"Save mid-trip")
	var transit := Progress.new(path)
	transit.restore()
	check(transit.nest.pets[3].travel==0.5 and transit.cargo_size(transit.nest.pets[3])==4,"Restore exact load and position")
	transit.path=path+"/missing"
	check(not transit.advance_delivery(leg/2) and transit.counts.sunroot==1 and transit.cargo_size(transit.nest.pets[3])==4,"Failed delivery restores cargo")
	transit.path=path
	check(transit.advance_delivery(0.1) and transit.counts.sunroot==4 and transit.counts.berrybean==1,"Deposit once")
	check(transit.advance_delivery(leg) and transit.cargo_size(transit.nest.pets[3])==2,"Take partial load")
	check(transit.collect_ready(start+100),"Monkey harvests while active")
	check(transit.advance_delivery(leg) and transit.counts.berrybean==3 and transit.pet_level(transit.nest.pets[3])==1,"Deliver even if Figgy leaves")
	transit.nest.pets[3].travel=0
	transit.nest.pets[3].bag={}
	transit.nest.pets[1].bag={}
	check(not transit.advance_delivery(leg) and transit.pet_level(transit.nest.pets[3])==1,"No empty delivery")
	# Mid-trip hunger must preserve both position and cargo.
	transit.nest.pets[3].travel=0.5
	transit.nest.pets[3].bag={Progress.ROOT:2}
	transit.dawn -= Progress.DAY_SECONDS
	check(transit.hungry().size()==4 and transit.worker(Progress.DONKEY)==3 and transit.awake_worker(Progress.DONKEY)<0,"Dawn sleeps assigned pets")
	check(not transit.advance_delivery(leg) and transit.nest.pets[3].travel==0.5 and transit.nest.pets[3].bag.sunroot==2,"Sleep with cargo in place")
	check(transit.watering_percent()==5 and not transit.collect_ready(Time.get_unix_time_from_system()+100),"No sleeping bonuses or harvest")
	transit._add(Progress.FOOD,3)
	check(transit.nest_action("feed_all")!="" and transit.counts.pet_food==3 and transit.hungry().size()==4,"No partial batch without stock")
	check(transit.nest_action("feed","",Time.get_unix_time_from_system(),3)=="" and transit.advance_delivery(leg/2),"Wake courier and finish trip")
	check(transit.nest_action("feed")!="" and transit.counts.pet_food==2,"Cannot feed twice")
	transit._add(Progress.FOOD,1)
	var real_path := transit.path
	transit.path=real_path+"/missing"
	check(transit.nest_action("feed_all")!="" and transit.counts.pet_food==3 and transit.hungry().size()==3,"Rollback failed feed")
	transit.path=real_path
	check(transit.nest_action("feed_all")=="" and transit.counts.pet_food==0 and transit.hungry().is_empty(),"Feed only hungry pets")
	var today := Progress.new(path)
	today.restore()
	check(today.hungry().is_empty() and today.nest_action("feed_all")!="","Remember daily feed")
	today.indoors=true
	check(today.sleep_to_dawn(Time.get_unix_time_from_system()) and today.hungry().size()==4,"Sleep resets meals")
	today.income.sunroot=500
	for i in 4:
		var cost := today.training_cost(today.nest.pets[i])
		var previous := today.gold()
		check(today.nest_action("upgrade","",Time.get_unix_time_from_system(),i)=="" and today.gold()==previous-cost,"Training costs Gold")
	check(today.load_limit(today.nest.pets[3])==5 and today.watering_percent()==5,"Training cannot bypass hunger")
	today._add(Progress.FOOD,4)
	today.nest_action("feed_all")
	check(today.watering_percent()==12,"Upgraded watering after food")
	today.nest.pets[1].crop_remainder=0
	for i in 9:
		today.crops[0]=Progress.BERRY
		today.harvest(0,1)
	today.crops[0]=Progress.BERRY
	today.planted[0]=Time.get_unix_time_from_system()-60
	today.needs_till[0]=false
	today.nest.pets[0].bag={Progress.ROOT_SEED:1}
	var prev_stock := int(today.nest.pets[1].bag.get(Progress.BERRY,0))
	today.collect_ready(Time.get_unix_time_from_system())
	check(today.pet_level(today.nest.pets[1])==2,"Harvest bonus does not raise level")
	check(today.nest.pets[1].bag.berrybean==prev_stock+2 and today.tilled[0]==Economy.HOE_SECONDS+1,"Upgraded harvest and planting")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("PET TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
