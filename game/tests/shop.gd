extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Signs = preload("res://map_signs.gd")
var failures := 0
var totals := 0
var path := "user://shop-%d" % Time.get_ticks_usec()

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
	s.tend(0,100)
	s.tend(0,130)
	check(s.counts.sunroot_seed==5 and s.counts.sunroot==1,"Harvest")
	tap(f.get_canvas_transform()*Signs.face(Signs.SHOP).get_center())
	await process_frame
	check(h.shop_open and f.route.is_empty() and h.ShopPage.size()==2,"Open shop")
	tap(h.shop_tab(1).get_center())
	check(h.shop_items()==[2,3],"Only crops for sale")
	tap(h.market_button(2).get_center())
	check(s.gold()==4 and s.counts.sunroot==0 and not s.slots.has("sunroot"),"Sell")
	tap(h.shop_tab(0).get_center())
	tap(h.market_button(1).get_center())
	check(s.gold()==0 and s.counts.berrybean_seed==4,"Buy")
	tap(h.market_button(1).get_center())
	check(s.gold()==0 and s.counts.berrybean_seed==4,"Insufficient")
	s.income.first_steps=100
	s._add("berrybean",8)
	check(h.unit_price(0)==2 and h.unit_price(3)==7,"Unit prices")
	var buy_rect: Rect2=h.market_button(0)
	tap(h.quantity_button(0,2).get_center())
	tap(h.quantity_button(0,0).get_center())
	check(h.shop_quantity(0)==5 and h.shop_quantity(1)==1,"Seed quantities are independent")
	tap(h.shop_tab(1).get_center())
	tap(h.quantity_button(3,2).get_center())
	check(h.shop_quantity(3)==8 and s.gold()==100,"All selects without selling")
	tap(h.quantity_button(3,0).get_center())
	check(h.shop_quantity(3)==7 and h.shop_quantity(3)*h.unit_price(3)==49,"All minus one")
	check(h.market_button(0)==buy_rect and h.shop_quantity(0)==5 and h.shop_quantity(2)==0,"All leaves other cards in place")
	tap(h.shop_tab(0).get_center())
	tap(h.market_button(0).get_center())
	check(s.counts.sunroot_seed==10 and s.gold()==90 and h.shop_quantity(3)==7,"Buy five while sell selection active")
	tap(h.shop_tab(1).get_center())
	for j in 3:
		tap(h.quantity_button(3,0).get_center())
	tap(h.quantity_button(3,1).get_center())
	check(h.shop_quantity(3)==5,"Choose an exact amount")
	tap(h.market_button(3).get_center())
	check(s.gold()==125 and s.counts.berrybean==3,"Sell five")
	check(h.shop_quantity(3)==1,"Reset only completed row")
	tap(h.quantity_button(3,2).get_center())
	check(s.gold()==125,"Confirm all")
	tap(h.market_button(3).get_center())
	check(s.gold()==146 and s.counts.berrybean==0,"Sell all")
	tap(h.shop_tab(0).get_center())
	await process_frame
	check(h.shop_page==h.ShopPage.BUY and h.quantities==[1,1,1,1,1],"Buy page")
	check(h.shop_items()==[0,1,4] and h.GOODS[4]==Progress.FOOD,"No eggs listed")
	for egg in Progress.EGGS:
		check(s.trade(egg,1)=="Unknown item" and s.gold()==146,"Cannot trade basic eggs")
	tap(h.quantity_button(4,2).get_center())
	tap(h.market_button(4).get_center())
	check(s.gold()==134 and s.counts.pet_food==6 and s.slots.has(Progress.FOOD),"Buy six meals")
	tap(h.close_button().get_center())
	check(not h.shop_open and f.is_physics_processing(),"Close")
	tap(f.get_canvas_transform()*Signs.face(Signs.SHOP).get_center())
	check(h.shop_page==h.ShopPage.BUY and h.quantities==[1,1,1,1,1] and h.management.confirming=="","Fresh buy view")
	for size in [Vector2i(1280,720),Vector2i(1600,720)]:
		root.size=size
		await process_frame
		for i in h.GOODS.size():
			for j in 3:
				var btn: Rect2=h.quantity_button(i,j)
				check(h.market_card(i).encloses(btn) and not btn.intersects(h.market_button(i)),"Quantity fits")
		for i in h.GOODS.size():
			check(h.gear_area().encloses(h.market_card(i)) and h.market_card(i).encloses(h.market_button(i)),"Shop hit targets")
	tap(h.close_button().get_center())
	tap(f.get_canvas_transform()*Signs.face(Signs.FARM).get_center())
	await process_frame
	check(h.management.page=="farm" and not h.shop_open and h.gear_area().encloses(h.management.field_button()),"Fields page")
	tap(h.management.field_button().get_center())
	check(h.management.confirming==Economy.FIELD and s.gold()==134,"Preview field price")
	tap(h.close_button().get_center())
	tap(f.get_canvas_transform()*Signs.face(Signs.FARM).get_center())
	check(h.management.confirming=="","Closing farm cancels purchase")
	tap(h.management.field_button().get_center())
	tap(h.management.field_button().get_center())
	check(s.gold()==74 and s.levels.field==2 and s.spending.field==60,"Buy shared field upgrade")
	tap(h.management.field_button().get_center())
	check(s.gold()==74 and s.levels.field==2 and h.management.notice=="Not enough Gold","No overdraft")
	f.free()
	var loaded := Progress.new(path)
	loaded.restore()
	check(loaded.gold()==74 and loaded.levels.field==2 and loaded.counts==s.counts and loaded.slots==s.slots,"Restore")
	var reborn := Progress.new(path)
	reborn.counts.sunroot_seed=0
	reborn.counts.berrybean_seed=0
	reborn.slots.fill("")
	check(reborn.rescue_seed(),"Rescue available")
	reborn.trade("sunroot_seed",1,true)
	reborn.trade("sunroot_seed",1,true)
	check(reborn.counts.sunroot_seed==1 and not reborn.rescue_seed(),"Single rescue")
	reborn.select_slot(0)
	reborn.tend(0,99)
	reborn.tend(0,100)
	check(not reborn.rescue_seed(),"Growing")
	reborn.tend(0,131)
	check(not reborn.rescue_seed(),"Sellable")
	reborn.path=path+"/bad"
	reborn.trade("sunroot",1)
	check(reborn.gold()==0 and reborn.counts.sunroot==1,"Rollback")
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("SHOP TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
