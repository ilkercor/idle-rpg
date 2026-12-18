extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
var failures := 0
var totals := 0
var path := "user://market-%d" % Time.get_ticks_usec()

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

const R := Progress.ROCCO
const N := Progress.NIBBY
const LEG := Economy.TRIP_SECONDS

func run() -> void:
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state = s
	root.add_child(f)
	await process_frame
	var h = f.hud
	var ui = h.management
	f.set_process(false)
	f.hero.position = Vector2(570,736)
	f.frame_camera()
	await process_frame
	var market: Vector2 = f.stations.MARKET.get_center()
	var road = f.get_node("Meadow/MarketPath")
	var walkable := true
	for row in road.ROAD:
		if not f.field.can_step(Vector2(row.x,row.y)):
			walkable = false
	check(walkable,"House to market trail clears the stump and stall")
	var fence = f.get_node("Meadow/SouthFence")
	var fence_top := INF
	for vertex in fence.polygon:
		fence_top = minf(fence_top,fence.to_global(vertex).y)
	check(fence_top>f.stations.MARKET.end.y+60 and f.field.can_step(Vector2(328,728)),"Room for carts above fence")
	check(f.field.blocked(market) and not f.field.blocked(Vector2(464,654)),"Stall blocks only its new site")
	check(f.hero.z_index>f.stations.z_index and f.hand.z_index>f.hero.z_index,"Ranger and tool draw above pets")
	for kind in Progress.TRADERS:
		var clear := true
		for step in 101:
			var point: Vector2 = f.stations.market_point({"kind":kind,"travel":step/100.0})
			if not f.field.can_step(point):
				clear = false
		check(clear,"Clear path to stall for "+kind)
	tap(f.get_canvas_transform()*market)
	check(h.shop_open,"Stall opens Shop")
	h.show_shop(false)
	s.income.sunroot=500
	s._add(Progress.FOOD,3)
	tap(h.management.button().get_center())
	tap(h.management.nest_button().get_center())
	tap(f.get_canvas_transform()*Vector2(240,350))
	for i in [5,6,2]:
		var kind: String = Progress.EGGS[i]
		tap(h.egg_button(i).get_center())
		tap(h.egg_button(i).get_center())
		if not s.nest.pods.is_empty():
			s.nest_action("hatch","",s.nest.pods[0].ready+1)
		check(s.pet_index(kind)>=0,"Unlock "+kind)
	check(s.gold()==215,"Unlock prices")
	# Keep Pippo hungry until the supply test so Nibby cannot order early.
	for trader in [0,1]:
		check(s.nest_action("feed","",Time.get_unix_time_from_system(),trader)=="","Feed trader")
	tap(h.close_button().get_center())
	tap(ui.button().get_center())
	tap(ui.job_card(5).get_center())
	check(ui.editing(R) and not ui.search.visible,"Tallywhisk settings")
	await process_frame
	for i in 2:
		check(s.worker(Progress.TRADERS[i])==i,"Assign trader")
	s._add(Progress.ROOT,8)
	s._add(Progress.BERRY,2)
	check(not s.advance_market(R,LEG) and s.counts.sunroot==8,"Sales initially off")
	for i in 4:
		tap(ui.rect(838,218,84,48).get_center())
	f._process(LEG)
	check(s.counts.sunroot==8 and s.nest.pets[0].bag.is_empty(),"No pickup while editing")
	check(s.nest.pets[0].get("sunroot")==3,"Keep three roots")
	tap(ui.trade_tab().get_center())
	check(ui.search.visible and ui.items().size()>0,"Market inventory")
	tap(ui.trade_tab().get_center())
	check(ui.settings_open and not ui.search.visible,"Back to market settings")
	tap(ui.rect(24,14,138,52).get_center())
	tap(ui.job_card(6).get_center())
	check(ui.editing(N) and not ui.search.visible,"Nibby settings")
	tap(ui.rect(674,196,246,48).get_center())
	check(s.nest.pets[1].get("seed")==Progress.BERRY_SEED,"Select berry seeds")
	tap(ui.rect(24,14,138,52).get_center())
	check(ui.page=="pets","Return to unified list")
	tap(h.close_button().get_center())
	check(s.advance_market(R,LEG) and s.counts.sunroot==3 and s.counts.berrybean==2 and s.gold()==215,"Pay only on arrival")
	check(not s.pet_action(0,"take",Progress.ROOT),"Protect cart")
	s.advance_market(R,LEG/2)
	var at: Vector2 = f.stations.market_point(s.nest.pets[0])
	check(f.stations.pet_at(at-Vector2(0,24))==0,"Tap traveling Tallywhisk")
	check(s.nest.pets[0].travel==0.5 and s.nest.pets[0].bag.get(Progress.ROOT)==5 and s.gold()==215,"Cargo still in transit halfway to market")
	var saved := Progress.new(path)
	saved.restore()
	check(saved.nest.pets.size()==3 and saved.nest.pets[0].bag.get(Progress.ROOT)==5,"Restore cart")
	saved.path=path+"/bad"
	check(not saved.advance_market(R,LEG) and saved.gold()==215 and saved.nest.pets[0].bag.get(Progress.ROOT)==5,"Sale rollback")
	saved.path=path
	check(saved.advance_market(R,LEG) and saved.gold()==235,"Sell once")
	check(not saved.advance_market(R,LEG) and saved.gold()==235,"Return empty")
	f._process(LEG)
	check(f.stations.sale_time>0,"Coin effect")
	check(not s.advance_market(N,LEG) and s.nest.pets[1].bag.is_empty(),"No orders while Pippo is hungry")
	check(s.nest_action("feed_all")=="" and s.awake_worker(Progress.ELEPHANT)==2,"Feeding Pippo enables orders")
	check(s.configure_trade(N,"reserve",231),"Gold reserve")
	check(not s.configure_trade(N,"seed",Progress.FOOD),"Reject nonseed")
	s.path=path+"/bad"
	check(not s.advance_market(N,LEG) and s.gold()==235 and s.counts.berrybean_seed==3,"Failed purchase restores stock")
	s.path=path
	check(s.advance_market(N,LEG) and s.nest.pets[1].bag.get(Progress.BERRY_SEED)==4 and s.gold()==231 and s.counts.berrybean_seed==0,"Stock before spending, partial order")
	check(not s.slots.has(Progress.BERRY_SEED),"Clear empty shortcut")
	s.dawn -= Progress.DAY_SECONDS
	await process_frame
	check(not s.advance_market(N,LEG) and not s.nest.pets[1].bag.is_empty(),"Sleep with cargo")
	s._add(Progress.FOOD,3)
	s.nest_action("feed_all")
	check(s.advance_market(N,LEG) and s.crops.count(Progress.BERRY)==4,"Wake, deliver and plant")
	check(not s.advance_market(N,LEG) and s.gold()==231,"Respect reserve")
	s.nest_action("upgrade","",Time.get_unix_time_from_system(),0)
	check(s.load_limit(s.nest.pets[0])==10,"Upgrade cart")
	s._add(Progress.ROOT,20)
	for i in 2:
		s.advance_market(R,LEG)
		s.advance_market(R,LEG)
	check(s.gold()==292 and s.counts.sunroot==3,"Fractional bonus carries between sales")
	# Follow the same four crops from the field to payment.
	for kind in [Progress.MONKEY,Progress.DONKEY]:
		s.nest_action("start",kind)
		s.nest_action("hatch","",s.nest.pods[0].ready+1)
		s._add(Progress.FOOD,1)
		s.nest_action("feed")
	s.configure_trade(R,Progress.BERRY,2)
	var balance := s.gold()
	check(s.collect_ready(Time.get_unix_time_from_system()+40),"Figgy harvests Pippo's crop")
	check(s.advance_delivery(LEG) and s.advance_delivery(LEG) and s.counts.berrybean==6,"Miso delivers four")
	check(s.advance_market(R,LEG) and s.counts.berrybean==2 and s.gold()==balance,"Tallywhisk keeps two")
	check(s.advance_market(R,LEG) and s.gold()==balance+29,"Sale includes saved fractional premium")
	f.free()
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("MARKET TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
