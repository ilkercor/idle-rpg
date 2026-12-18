extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
var failures := 0
var totals := 0
var path := "user://expedition-%d" % Time.get_ticks_usec()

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

const Companion = preload("res://companion.gd")
const Battle = preload("res://expedition.gd")

func drag(a: Vector2,b: Vector2) -> void:
	var touch := InputEventScreenTouch.new()
	touch.position = a
	touch.pressed = true
	root.push_input(touch,true)
	var motion := InputEventScreenDrag.new()
	motion.position = b
	root.push_input(motion,true)
	touch.position = b
	touch.pressed = false
	root.push_input(touch,true)

func mouse_drag(a: Vector2,b: Vector2,menu) -> void:
	var button := InputEventMouseButton.new()
	button.button_index = MOUSE_BUTTON_LEFT
	button.position = a
	button.pressed = true
	root.push_input(button,true)
	var motion := InputEventMouseMotion.new()
	motion.position = b
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion,true)
	check(menu.dragging!="" and menu.cursor==b,"Mouse drag follows pointer")
	button.position = b
	button.pressed = false
	root.push_input(button,true)

func check_guide() -> void:
	var f = Scene.instantiate()
	var s := Progress.new(path+"-guide")
	f.state = s
	root.add_child(f)
	await process_frame
	var h = f.hud
	var ui = h.management
	var menu = ui.expedition
	ui.open("dungeon")
	var action: Vector2 = menu.action_box(ui).get_center()
	tap(action)
	check(s.tasks_open and h.quest_page=="first_steps" and ui.page=="","Guide an empty wallet to First Steps")
	h.show_journal(false)
	s.income.first_steps = Economy.REWARDS.first_steps
	s.spending.sunroot_seed = s.gold()
	ui.open("dungeon")
	tap(action)
	check(h.shop_open and h.shop_page==h.ShopPage.SELL,"Show crop sales when First Steps is done")
	h.show_shop(false)
	s.spending.clear()
	ui.open("dungeon")
	tap(action)
	check(h.nest_open and h.nest_from_dungeon and h.preview_kind==Battle.TANK,"Suggest the starter tank")
	var buy: Vector2 = h.nest_rect(564,368,304,44).get_center()
	var balance := s.gold()
	tap(buy)
	check(h.confirming==Battle.TANK and s.gold()==balance,"Preview cost before buying a battle egg")
	tap(buy)
	check(s.pet_index(Battle.TANK)==0 and s.gold()==balance-Economy.UNLOCK[Battle.TANK],"Buy the suggested egg")
	tap(h.nest_dungeon_link().get_center())
	check(ui.page=="dungeon" and not h.nest_open and not h.nest_from_dungeon,"Return directly from the egg shop")
	balance = s.gold()
	drag(menu.member_box(ui,0).get_center(),menu.field_box(ui,0).get_center())
	check(ui.page=="dungeon" and menu.hungry_pick==Battle.TANK and s.gold()==balance,"Hungry drag offers feeding without spending")
	tap(action)
	check(menu.confirm!="" and s.gold()==balance and not s.fed(s.nest.pets[0]),"Food needs confirmation")
	tap(action)
	check(s.fed(s.nest.pets[0]) and s.gold()==balance-Economy.BUY[Progress.FOOD],"Feed the first fighter in place")
	check(menu.lineup==[Battle.TANK],"Confirmed meal completes the drop")
	tap(menu.field_box(ui,0).get_center())
	drag(menu.member_box(ui,0).get_center(),menu.field_box(ui,0).get_center())
	check(menu.lineup==[Battle.TANK],"Drag fed pet into front slot")
	tap(action)
	check(s.dungeon.run.get("levels")==[1,0,0] and s.dungeon.run.get("floor")==1,"A single fed pet starts floor one")
	f.free()
	for file in [s.path,s.path+".backup"]:
		DirAccess.remove_absolute(file)

func run() -> void:
	await check_guide()
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state = s
	root.add_child(f)
	await process_frame
	var h = f.hud
	var ui = h.management
	var menu = ui.expedition
	check(s.expedition_action("push")!="" and s.dungeon.run.is_empty(),"No deployment without pets")
	f.hero.position=Vector2(1480,312)
	f.frame_camera()
	await process_frame
	tap(f.get_canvas_transform()*Vector2(1480,210))
	check(ui.page=="dungeon" and not ui.search.visible,"Cave opens team")
	s.income.sunroot=500
	for i in 3:
		var kind: String = Battle.TEAM[i]
		tap(menu.member_box(ui,i).get_center())
		check(h.nest_open and h.preview_kind==kind,"Show matching egg")
		var box: Rect2 = h.egg_button(Progress.EGGS.find(kind))
		check(h.gear_area().encloses(box),"Egg fits")
		tap(box.get_center())
		tap(box.get_center())
		if not s.nest.pods.is_empty():
			check(menu.egg_status(s,kind,s.nest.pods[0].ready-10)=="Hatching in 10s","Show egg countdown")
			s.nest_action("hatch","",s.nest.pods[0].ready+1)
		check(s.pet_index(kind)==i,"Hatch "+kind)
		check(not s.nest.pets[i].has("grown") and not s.fed(s.nest.pets[i]),"Adult and hungry at hatch")
		tap(h.pets_link().get_center())
		await process_frame
		tap(ui.dungeon_button().get_center())
		await process_frame
	check(ui.page=="dungeon" and s.gold()==415,"Team cost and dungeon shortcut")
	for i in 3:
		var pillow := Companion.Yard.feet(i,false,0)
		check(f.stations.pet_at(pillow-Vector2(0,14))==i,"Select sleeping teammate")
		check(f.stations.pet_at(Companion.Yard.feet(i,true,0))==-1,"Empty training lane")
	check(s.expedition_action("push")!="","Hungry team stays home")
	ui.open("pets")
	tap(ui.feed_all_button().get_center())
	tap(ui.feed_all_button().get_center())
	check(s.gold()==409 and s.hungry().is_empty(),"Feed all includes battle team")
	for i in 3:
		check(f.stations.pet_at(Companion.Yard.feet(i,false,0))==-1,"Vacated pillow")
		for t in [0.0,0.5,1.2]:
			f.stations.clock=t
			var feet := Companion.Yard.feet(i,true,t)
			check(Companion.Paths.TRAINING.has_point(feet) and f.stations.pet_at(feet-Vector2(0,24))==i,"Moving teammate selectable")
		check(Companion.Yard.feet(i,true,0)!=Companion.Yard.feet(i,true,0.5),"Distinct exercise frames")
		check(Companion.march_feet(i,Battle.WALK)==Vector2(1480,237),"Reach cave in walk time")
	var now_yard := Time.get_unix_time_from_system()
	s.nest.forge.worker=Battle.TANK
	check(not f.stations.yard_layout(now_yard).any(func(p): return p.index==0),"No duplicate shard worker")
	s.nest.forge.erase("worker")
	preload("res://care.gd").admit(s.dungeon.ward,Battle.HEALER,now_yard,180)
	check(not f.stations.yard_layout(now_yard).any(func(p): return p.index==2),"No training during recovery")
	s.dungeon.ward.clear()
	tap(ui.dungeon_button().get_center())
	drag(menu.member_box(ui,1).get_center(),menu.field_box(ui,0).get_center())
	drag(menu.member_box(ui,0).get_center(),menu.field_box(ui,1).get_center())
	check(menu.lineup==[Battle.FIGHTER,Battle.TANK],"Custom front line")
	drag(menu.field_box(ui,1).get_center(),menu.field_box(ui,0).get_center())
	tap(menu.member_box(ui,2).get_center())
	check(menu.lineup==Battle.TEAM,"Rearrange deployed pets and tap to add")
	for zone in Battle.REGIONS.size():
		s.dungeon.best=zone*Battle.REGION_SIZE
		ui.open("dungeon")
		await process_frame
		check(Battle.region(menu.selected)==zone,"Preview "+Battle.REGIONS[zone])
		for i in 3:
			var landing: Vector2 = ui.rect(0,0,1,1).position+Vector2([570,426,413][i],[304,206,378][i])
			check(menu.field_box(ui,i).has_point(landing),"Drop at illustrated platform "+str(i))
	s.dungeon.best=0
	ui.open("dungeon")
	check(s.expedition_action("farm",1)!="","No farming uncleared floors")
	tap(menu.action_box(ui).get_center())
	await process_frame
	check(s.dungeon.run.levels==[1,1,1] and s.dungeon.run.floor==1,"Start Push")
	for i in 3:
		check(f.stations.pet_at(Companion.Yard.feet(i,true,f.stations.clock)-Vector2(0,24))==-1,"Departed teammate leaves lane")
	check(s.nest_action("upgrade","",Time.get_unix_time_from_system(),1)!="" and s.nest.pets[1].training==0,"Lock deployed levels")
	check(s.expedition_action("push")!="","Only one team")
	tap(ui.rect(54,434,221,60).get_center())
	check(ui.page=="dungeon","Former back button is inactive")
	tap(ui.hud.close_button().get_center())
	check(ui.page=="" and f.is_physics_processing() and not s.dungeon.run.is_empty(),"Fight while farming")
	var start := float(s.dungeon.run.started)
	check(s.advance_dungeon(start+8) and s.dungeon.run.wins==0,"Walk before fighting")
	s.advance_dungeon(start+10)
	ui.open("dungeon")
	await process_frame
	check(s.dungeon.run.enemy_hp<Battle.enemy_hp(1),"Live hit")
	check(s.save(),"Save during battle")
	var saved := Progress.new(path)
	saved.restore()
	check(saved.dungeon.run.tick==10 and saved.dungeon.run.hp==s.dungeon.run.hp,"Mid-fight restore")
	for t in range(11,160):
		s.advance_dungeon(start+t)
	saved.advance_dungeon(start+159)
	check(s.dungeon.report==saved.dungeon.report and s.gold()==saved.gold(),"Online and offline agree")
	check(s.dungeon.best>=10 and s.dungeon.report.floor==s.dungeon.best+1 and s.dungeon.report.reason=="Defeat","Boss and blocked floor")
	check(s.gold()==409+s.dungeon.report.gold,"Payout matches report")
	check(not saved.advance_dungeon(start+180) and s.gold()==saved.gold(),"No replay")
	await process_frame
	check(menu.report and s.recovery_left(start+159)>0,"Show report after defeat")
	tap(menu.action_box(ui).get_center())
	check(not menu.report and s.expedition_action("push",0,start+159)!="","Injury prevents relaunch")
	var coins := s.gold()
	tap(menu.action_box(ui).get_center())
	check(s.gold()==coins and s.in_center and ui.page=="" and not s.dungeon.ward.is_empty(),"Dungeon can only visit Pet Center")
	check(s.expedition_action("heal")!="" and s.gold()==coins,"No healing through expedition")
	f.use_station("Ward")
	var heal_all: Vector2 = ui.center.action(ui).get_center()
	var cost: int = s.dungeon.ward.size()*Economy.HEAL_PER_PET
	tap(heal_all)
	check(s.gold()==coins and not ui.center.pending_heal.is_empty(),"Heal prompts first")
	tap(heal_all)
	check(s.gold()==coins-cost and s.dungeon.ward.is_empty(),"Paid recovery from infirmary")
	ui.close()
	f.use_station("Exit")
	ui.open("dungeon")
	var best := int(s.dungeon.best)
	var edge: Vector2 = menu.member_box(ui,1).get_center()+Vector2(122,0)
	mouse_drag(edge,menu.field_box(ui,0).get_center(),menu)
	check(ui.page=="dungeon" and menu.lineup==[Battle.FIGHTER],"Drag from right edge without opening details")
	tap(edge)
	check(ui.page=="dungeon" and menu.lineup.is_empty(),"Tap right edge to remove")
	ui.open("pets")
	tap(ui.job_card(Progress.PET_ORDER.find(Battle.FIGHTER)).get_center())
	tap(ui.train_button().get_center())
	tap(ui.upgrade_choice(true).get_center())
	check(s.nest.pets[1].training==1 and s.gold()==coins-cost-15,"Upgrade fighter")
	tap(ui.rect(24,14,138,52).get_center())
	tap(ui.dungeon_button().get_center())
	check(ui.page=="dungeon" and not menu.report,"Return from upgrade via Pets to team")
	if menu.lineup.is_empty(): tap(menu.action_box(ui).get_center())
	tap(menu.action_box(ui).get_center())
	check(s.dungeon.run.floor==best+1 and s.dungeon.run.levels[1]==2,"Retry failed floor")
	tap(menu.action_box(ui).get_center())
	tap(menu.action_box(ui).get_center())
	check(menu.confirm=="" and not s.dungeon.run.is_empty(),"Former recall button is inactive")
	s.dungeon.run.hp=s.dungeon.run.hp.map(func(hp): return mini(1,hp))
	s.advance_dungeon(s.dungeon.run.started+100)
	await process_frame
	check(menu.report and s.dungeon.report.reason=="Defeat","Show report on team defeat")
	s.dungeon.ward.clear()
	tap(menu.action_box(ui).get_center())
	tap(menu.arrow_box(ui,true).get_center())
	check(menu.mode=="farm" and menu.selected==1,"Select cleared floor")
	s.dawn = Time.get_unix_time_from_system()-Progress.DAY_SECONDS+2
	tap(menu.action_box(ui).get_center())
	start = s.dungeon.run.started
	s.path=path+"/bad"
	coins=s.gold()
	check(not s.advance_dungeon(start+80) and s.gold()==coins and s.dungeon.run.wins==0,"Rollback failed checkpoint")
	s.path=path
	s.advance_dungeon(start+80)
	check(s.dungeon.best==best and s.dungeon.run.wins>1 and s.dungeon.run.floor==1+int(s.dungeon.run.wins)%best,"Farm repeat without frontier changes")
	s.advance_dungeon(start+800)
	check(s.dungeon.run.is_empty() and s.dungeon.report.reason=="Defeat","Repeat ends on full defeat")
	var restored := Progress.new(path)
	restored.restore()
	check(restored.dungeon.report.gold==s.gold()-coins and restored.gold()==s.gold(),"Offline farm rewards once")
	check(saved.recovery_left(start+800)==0,"Passive healing")
	check(Battle.region(50)==0 and Battle.region(51)==1 and Battle.region(301)==0,"Zone changes")
	check(Battle.enemy_hp(100)>Battle.enemy_hp(99)*2 and Economy.floor_reward(100)>Economy.floor_reward(90),"Major boss")
	menu.change_region(123,1)
	check(menu.selected==51 and Battle.region_end(menu.selected,123)==100,"Select second region")
	menu.change_region(123,1)
	check(menu.selected==101 and Battle.region_end(menu.selected,123)==123,"Limit to cleared portion")
	menu.change_region(123,1)
	check(menu.mode=="push" and menu.selected==124,"Wrap to latest")
	var loop := Battle.start([500,500,0],"farm",51,0)
	loop.last = 52
	loop.order = [1,0,2]
	loop.round = 1
	loop.enemy_hp = 100000
	check(Battle.turn(loop).target==1,"Fighter in front takes damage first")
	loop.enemy_hp = 1
	Battle.turn(loop)
	check(loop.floor==52,"Repeat advances within map")
	Battle.turn(loop)
	check(loop.floor==51,"Repeat loops at map boundary")
	var partial := Battle.fresh()
	partial.run=Battle.start([1,1,0],"push",1,0)
	partial.run.hp[0]=1
	Battle.advance(partial,Battle.WALK+2)
	check(partial.run.hp==[0,78,0] and partial.report.is_empty() and partial.ward.is_empty(),"Surviving fighter continues alone")
	Battle.advance(partial,500)
	check(partial.report.reason=="Defeat" and partial.ward.size()==2,"Only deployed pets return after the last fighter falls")
	var frontier := Battle.fresh()
	frontier.best=382
	frontier.run=Battle.start([1,1,1],"push",383,0)
	Battle.advance(frontier,100)
	check(frontier.best==382 and frontier.report.floor==383 and frontier.report.reason=="Defeat","Hold frontier on 383 defeat")
	frontier.run=Battle.start([500,500,500],"push",frontier.best+1,400)
	Battle.advance(frontier,420)
	check(frontier.best>=383,"Upgraded team can clear 383")
	var long_trip := Progress.new(path+"-long")
	long_trip.dawn=1000
	long_trip.hatch(Battle.TANK)
	long_trip.hatch(Battle.FIGHTER)
	long_trip.nest.pets[1].fed_day=1
	long_trip.nest.pets[0].fed_day=1
	long_trip.dungeon.best=1
	check(long_trip.expedition_action("farm",1,1719)=="","Can deploy one second before dawn")
	long_trip.dungeon.run.until=1720
	long_trip.save()
	var resumed := Progress.new(long_trip.path)
	resumed.restore(3220)
	check(resumed.dungeon.run.get("tick")==1501 and resumed.dungeon.report.is_empty(),"Offline fight crosses multiple dawns and ignores old return time")
	var again := Progress.new(long_trip.path)
	again.restore(3220)
	check(not again.load_failed and again.dungeon==resumed.dungeon and again.gold()==resumed.gold(),"Long expeditions reload without duplicating loot")
	for file in [long_trip.path,long_trip.path+".backup"]: DirAccess.remove_absolute(file)
	var custom := Progress.new(path+"-lineup")
	custom.income.sunroot = 500
	custom.dungeon.best = 63
	for kind in Battle.TEAM:
		custom.hatch(kind)
	custom.nest_action("feed_all","",Time.get_unix_time_from_system(),-1,6)
	var now := Time.get_unix_time_from_system()
	check(custom.expedition_action("farm",51,now,[Battle.FIGHTER,Battle.TANK])=="","Launch reordered pair")
	var loaded := Progress.new(custom.path)
	loaded.restore(now)
	check(loaded.dungeon.run.get("order")==[1,0,2] and loaded.dungeon.run.get("levels")==[1,1,0],"Keep formation and bench across reload")
	check(loaded.dungeon.run.get("last")==63,"Preserve partial region on reload")
	for file in [custom.path,custom.path+".backup"]: DirAccess.remove_absolute(file)
	restored.dungeon.ward.clear()
	restored.dawn=now-400
	coins=restored.gold()
	check(restored.expedition_action("push",0,now-340)=="","Save past deployment")
	var back := Progress.new(path)
	back.restore()
	check(back.dungeon.run.is_empty() and back.dungeon.report.reason=="Defeat" and back.dungeon.report.start==best+1,"Load advances past deployment automatically")
	check(back.gold()==coins+back.dungeon.report.gold and back.recovery_left(now)==0,"Offline payout and recovery")
	f.free()
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("DUNGEON TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
