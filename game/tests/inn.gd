extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
var failures := 0
var totals := 0
var path := "user://inn-%d" % Time.get_ticks_usec()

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

const Inn = preload("res://inn.gd")
const Traffic = preload("res://inn_traffic.gd")

func run() -> void:
	root.size = Vector2i(1280,720)
	await process_frame
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state = s
	root.add_child(f)
	await process_frame
	var h = f.hud
	var facade = f.get_node("Meadow/Landmarks/PetCenter")
	var depth: int = f.get_node("Meadow").z_index + facade.get_parent().z_index + facade.z_index
	check(f.inn_room.z_index < depth and depth < f.hero.z_index,"Clinic covers the trail below the player")
	var outside_scale: Vector2 = f.hero.scale
	var outside_zoom: Vector2 = f.camera.zoom
	var ui = h.management
	var menu = ui.inn
	var initial := s.nest.duplicate(true)
	var stock := s.counts.duplicate()
	tap(f.get_canvas_transform()*Vector2(509,275))
	walk(f)
	await process_frame
	check(ui.page=="inn" and not s.in_inn,"Walk to locked inn")
	var unlock: Vector2 = menu.button(ui,"restore").get_center()
	tap(unlock)
	check(s.inn.level==0 and s.gold()==0 and ui.notice.contains("1000"),"Cannot afford")
	s.income.sunroot=50000
	tap(unlock)
	check(s.inn.level==0 and ui.confirming=="restore","Confirm before paying")
	tap(h.close_button().get_center())
	check(s.gold()==50000 and s.inn.level==0,"Cancel restoration")
	f.toggle_mode()
	f.near_action()
	tap(unlock)
	s.path = path+"/bad"
	tap(unlock)
	check(s.gold()==50000 and s.inn.level==0,"Failed restore rolled back")
	s.path = path
	for j in 2: tap(unlock)
	await process_frame
	check(s.in_inn and s.inn.level==1 and s.gold()==49000 and f.inn_room.visible and f.hero.visible and f.hand.visible,"Enter restored inn")
	check(s.nest==initial and s.counts==stock and s.hungry().is_empty(),"Staff never enter the pet roster or eat")
	check(Inn.rate(s.inn)==150 and s.inn.chef==1 and s.inn.waiter==1 and s.inn.cashier==1,"Opening rate and staff")
	check(h.management.inn.service_hint(h)==h.management.inn.rate(s.inn),"Hourly rate without checkout countdown")
	check(s.invest_inn("restore")!="","No second restoration")
	var checkpoint := Progress.new(path)
	checkpoint.restore(s.inn.since)
	check(checkpoint.in_inn and checkpoint.inn==s.inn,"Reload inside")
	var room = f.inn_room
	s.inn.since = Time.get_unix_time_from_system()-120
	room.traffic = Traffic.new()
	f._process(0.01)
	check(s.gold()==49000,"No credit before checkout")
	room.traffic.tick(s.inn,0.05,0.0)
	var buyer: Dictionary = room.traffic.customer
	f._process(0.01)
	check(s.gold()==49005 and buyer.at==Traffic.TILL and room.traffic.payment==room.traffic.clock and room.traffic.tip==5,"Gold and animation at checkout")
	f._process(0.01)
	check(s.gold()==49005 and room.traffic.customer.is_empty(),"No duplicate payment")
	room.traffic = Traffic.new()
	check(f.hero.scale==outside_scale and f.camera.zoom==outside_zoom,"Same character size as outdoors")
	var entrance_camera: float = f.camera.position.y
	check((f.get_canvas_transform()*room.EXIT.end).y<h.bar_rect().position.y,"Rug clears inventory")
	check(room.can_walk(f.hero.position) and not room.EXIT.has_point(f.hero.position),"Spawn in an open aisle")
	check(not h.bar_rect().has_point(f.get_canvas_transform()*room.ENTRY),"Entrance clear of inventory")
	tap(ui.button().get_center())
	check(ui.page=="pets" and s.in_inn,"Pets inside inn")
	tap(h.close_button().get_center())
	tap(ui.build_button().get_center())
	check(ui.page=="inn" and s.in_inn,"Build Management inside inn")
	tap(ui.build_tab(1).get_center())
	check(ui.page=="farm" and s.in_inn,"Farm tab inside inn")
	tap(h.close_button().get_center())
	var down := InputEventScreenTouch.new()
	down.position = h.base()-Vector2(0,60)
	down.pressed = true
	root.push_input(down,true)
	for step in 40: f._physics_process(1.0/60)
	check(f.hero.position.y<550 and ui.page=="","Joystick moves through the inn")
	check(f.camera.position.y<entrance_camera,"Camera follows walk north")
	down.pressed = false
	root.push_input(down,true)
	check(h.stick.is_zero_approx(),"Release joystick")
	f.toggle_mode()
	for target in [Vector2(1110,456),Vector2(154,452),Vector2(760,300),Vector2(524,655)]:
		tap(f.get_canvas_transform()*target)
		check(ui.page=="" and not f.route.is_empty(),"Floor tap starts walk")
		check(Array(f.route).all(func(p): return room.can_walk(p)),"Stay in aisle")
		walk(f)
		check(f.hero.position.distance_to(target)<8,"Reach selected floor")
	check(absf(f.camera.position.y-entrance_camera)<1.0,"Camera returns to exit")
	for table in 9:
		check(not room.can_walk(Traffic.table(table)),"Table blocks travel")
	for obstacle in [Vector2(171,372),Vector2(1110,357),Vector2(157,548),Vector2(1100,552)]:
		check(not room.can_walk(obstacle),"Counter or barrel blocks travel")
	f.near_action()
	await process_frame
	check(ui.page=="inn" and not ui.search.visible,"Inn menu")
	for key in ["level","chef","waiter","cashier"]:
		var maximum := 9 if key=="level" else 5
		for level in range(2,maximum+1):
			var cost := Inn.price(s.inn,key)
			var coins := s.gold()
			var rate := Inn.rate(s.inn)
			var point: Vector2 = menu.button(ui,key).get_center()
			tap(point)
			check(coins==s.gold() and s.inn[key]==level-1,"Preview "+key)
			tap(point)
			check(coins-cost==s.gold() and s.inn[key]==level and Inn.rate(s.inn)>rate,"Improve "+key)
			await process_frame
		check(Inn.price(s.inn,key)==0 and s.invest_inn(key)!="","Level cap "+key)
	check(s.nest==initial and s.counts==stock,"Farm stock unchanged")
	tap(h.close_button().get_center())
	var traffic = f.inn_room.traffic
	var guests := {}
	var left := false
	var capacity := true
	var full := false
	var served := false
	var closest := 1000.0
	for j in 4800:
		traffic.tick(s.inn,0.05,0.0)
		if not traffic.customer.is_empty(): traffic.paid(Inn.payout(s.inn))
		var group := []
		for person in traffic.road:
			var at := Traffic.lane_point(Traffic.OUTBOUND if person.out else Traffic.INBOUND,person.d)
			for prev in group: closest = minf(closest,at.distance_to(prev))
			group.append(at)
			guests[person.kind]=true
			if person.out: left=true
		capacity = capacity and traffic.seats.size()<=9 and traffic.road.size()<=4 and traffic.road.filter(func(p):return not p.out).size()<=2
		if traffic.seats.size()==9: full=true
		if traffic.seats.values().any(func(p):return p.served): served=true
		if j%300==0:
			f.inn_room.queue_redraw()
			await process_frame
	check(closest>=34,"Street spacing %.2f"%closest)
	check(capacity and full and served,"Tables fill and waiter serves")
	check(guests.size()==5 and left,"All five guests and return road")
	tap(menu.exit_box(h).get_center())
	await process_frame
	check(not s.in_inn and f.hero.visible and f.hero.position==f.INN_DOOR,"Exit to inn door")
	var pets: Rect2 = ui.button()
	tap(pets.get_center()+Vector2(0,pets.size.y+8))
	check(ui.page=="inn","Build Management below Pets")
	tap(ui.build_tab(1).get_center())
	tap(ui.field_button().get_center())
	check(ui.confirming=="field","Prepare field upgrade")
	tap(ui.build_tab(0).get_center())
	check(ui.page=="inn" and ui.confirming=="" and s.levels.field==1,"Tab switch cancels field upgrade")
	tap(h.close_button().get_center())
	tap(f.get_canvas_transform()*f.Signs.face(f.Signs.INN_UPGRADE).get_center())
	check(ui.page=="inn" and not s.in_inn,"Manage from farm")
	tap(h.close_button().get_center())
	f.near_action()
	check(s.in_inn,"Joystick re-entry")
	tap(f.get_canvas_transform()*room.EXIT.get_center())
	walk(f)
	check(not s.in_inn,"Rug exit")
	f.free()
	var a := Progress.new(path)
	a.income.sunroot = 4000
	check(a.invest_inn("restore",1000)=="","Paid opening")
	check(a.advance_inn(1119)==0 and a.advance_inn(1120)==5 and a.advance_inn(1120)==0,"Payment exactly once")
	check(a.advance_inn(4600)==145 and a.gold()==3150,"One hour")
	check(not a.in_inn,"Upgrade remotely")
	a.path = path+"/bad"
	check(a.invest_inn("chef",4720)!="" and a.gold()==3150 and a.inn.since==4600,"Failed upgrade preserves unpaid bill")
	a.path = path
	check(a.invest_inn("chef",4780)=="" and a.gold()==3005 and a.inn.progress==0.5,"Prior rate and fractional service")
	check(a.advance_inn(4834)==0 and a.advance_inn(4835)==5,"Fraction after upgrade")
	var b := Progress.new(path)
	b.restore(4835+10*3600)
	check(b.welcome_gold==floori(28800.0/110)*5 and b.gold()==a.gold()+b.welcome_gold,"Cap at eight hours")
	var c := Progress.new(path)
	c.restore(4835+10*3600)
	check(b.gold()==c.gold() and c.welcome_gold==0 and c.advance_inn(4835)==0,"No replay or clock rewind")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	raw.inn.level=10
	check(not c._load_data(raw),"Reject impossible inn")
	raw.erase("inn")
	raw.erase("in_inn")
	raw.income.erase("inn")
	raw.spending.erase("inn")
	check(c._load_data(raw) and c.inn.level==0,"Existing farm without inn")
	for level in range(1,10):
		var sim := Traffic.new()
		var config := {"level":level,"chef":1+level%5,"waiter":1+level%4}
		var closest_inside := INF
		var bounded := true
		var interval := float(Inn.cycle(config))/level
		var due := interval
		var sales := 0
		# Allow a final customer up to three seconds to finish the walk.
		for step in 3660:
			if due>180.0001: break
			sim.tick(config,0.05,due-sim.clock)
			if not sim.customer.is_empty() and sim.clock+0.0001>=due:
				check(sim.customer.at==Traffic.TILL,"Payment at counter")
				sim.paid(5)
				sales += 1
				due += interval
			var diners := sim.leaving+sim.seats.values()
			for n in diners.size():
				for k in n: closest_inside = minf(closest_inside,diners[n].at.distance_to(diners[k].at))
			bounded = bounded and sim.seats.size()<=level
		check(bounded and closest_inside>=33.9 and sales==floori(180.0/interval),"Guest flow, seats and clearance level %d"%level)
	for file in [path,path+".backup"]: DirAccess.remove_absolute(file)
	print("INN TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
