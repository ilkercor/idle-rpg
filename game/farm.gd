extends Node2D

const Economy = preload("res://economy.gd")
const CenterArt = preload("res://center_art.gd")
const Companion = preload("res://companion.gd")
const Signs = preload("res://map_signs.gd")
const Paths = preload("res://paths.gd")
const Progress = preload("res://progress.gd")
const Beds = preload("res://beds.gd")
const Hand = preload("res://hand.gd")
const Cabin = preload("res://cabin.gd")
const INN_DOOR := Vector2(504,360)
var inn_room = preload("res://inn_room.gd").new()
const HOME := Vector2(248,376)
var cabin := Cabin.new()
var clinic := CenterArt.new()
var lighting := CanvasModulate.new()
var minute := -1
const SPEED := 245.0
const REACH := 124.0
const INTEREST := [
	[Rect2(122,155,185,173), Vector2(248,376), "home"],
	[Rect2(308,130,355,193), INN_DOOR, "inn"],
	[Paths.TRAINING, Paths.TRAINING_GATE, "Training grounds  ·  Feed your team to wake them up"],
	[Rect2(1365,70,255,216), Vector2(1480,312), "dungeon"],
	[Rect2(590,358,111,147), Vector2(648,552), "Well  ·  Fresh spring water"]
]
@onready var hero: Sprite2D = $Ranger
@onready var camera: Camera2D = $Camera
@onready var hud := $Overlay/HUD
var field := Paths.new()
var state := Progress.new()
var stations := Companion.new()
var hand := Hand.new()
var beds := Beds.new()
var route := PackedVector2Array()
var pending := -1
var destination_text := ""
var direction := 0
var walk_clock := 0.0
var elapsed := 0.0
var note := ""
var note_left := 0.0
var last_bed_tick := -1

func _ready() -> void:
	state.feeder.paths = field
	state.restore()
	if state.load_failed:
		process_mode = Node.PROCESS_MODE_DISABLED
		var warning := AcceptDialog.new()
		warning.process_mode = Node.PROCESS_MODE_ALWAYS
		warning.title = "Unable to load game"
		warning.dialog_text = "Neither save could be loaded. Your files have been preserved."
		warning.confirmed.connect(get_tree().quit)
		warning.canceled.connect(get_tree().quit)
		add_child(warning)
		warning.popup_centered()
		return
	add_child(lighting)
	inn_room.state = state
	inn_room.z_index = -1
	add_child(inn_room)
	move_child(inn_room,1)
	hud.inn_enter.connect(enter_inn)
	hud.inn_exit.connect(func(): set_room(false))
	clinic.state = state
	clinic.z_index = -1
	add_child(clinic)
	move_child(clinic,1)
	add_child(cabin)
	move_child(cabin,1)
	hud.sleep_requested.connect(sleep_now)
	beds.state = state
	add_child(beds)
	move_child(beds, 1)
	stations.state = state
	stations.visible = false
	add_child(stations)
	add_child(hand)
	hand.z_index = hero.z_index + 1
	hud.inventory = state
	hud.pet_opened.connect(cancel)
	hud.traded.connect(refresh)
	hud.nest_requested.connect(cancel)
	hud.center_requested.connect(enter_center)
	hud.slot_chosen.connect(choose_slot)
	hud.slots_swapped.connect(swap_items)
	hud.toggle_tasks.connect(toggle_tasks)
	hud.upgrade_gear.connect(upgrade_gear)
	hud.change_mode.connect(toggle_mode)
	hud.use_action.connect(near_action)
	hud.ground.connect(walk_to)
	hud.manual = state.manual
	set_room(state.indoors,false,state.in_center,state.in_inn)
	if state.welcome_gold>0 and not state.in_inn: tell("Inn earned %d Gold while away"%state.welcome_gold)
	if state.new_reward > 0 or not FileAccess.file_exists(state.path):
		persist()
	update_prompt()
	get_viewport().size_changed.connect(frame_camera)
	frame_camera()
	refresh()
	set_physics_process(true)

func frame_camera() -> void:
	var view := get_viewport_rect().size
	if state.indoors or state.in_center:
		camera.zoom = Vector2.ONE
		camera.position = Cabin.CENTER
		camera.force_update_scroll()
		return
	var zoom := maxf(0.92, maxf(view.x / 1672.0, view.y / 941.0))
	camera.zoom = Vector2.ONE * zoom
	var half := view / (2.0 * zoom)
	if state.in_inn:
		# Pan between the wall sign and the rug, accounting for both HUD rows.
		var top: float = inn_room.ROOM.position.y+24+(view.y/2-hud.message_area().end.y-6)/zoom
		var bottom: float = inn_room.EXIT.end.y-(hud.bar_rect().position.y-8-view.y/2)/zoom
		var center: Vector2 = inn_room.ROOM.get_center()
		if bottom>top:
			center.y = lerpf(top,bottom,smoothstep(300,inn_room.ENTRY.y,hero.position.y))
		var travel: float = maxf(0,inn_room.ROOM.size.x/2-half.x)
		center.x = clampf(hero.position.x,center.x-travel,center.x+travel)
		camera.position = center
		camera.force_update_scroll()
		return
	# Leave room for the rooftop plaques below the fixed HUD near the north road.
	var focus := hero.position.clamp(half, Vector2(1672,941) - half)
	var margin := clampf((hud.message_area().end.y+9)/zoom-Signs.face(Signs.INN).position.y,0,96)
	focus.y = lerpf(half.y-margin,focus.y,smoothstep(392,550,hero.position.y))
	camera.position = focus
	camera.force_update_scroll()

func refresh() -> void:
	hand.equip(state.held())
	beds.queue_redraw()
	hud.queue_redraw()

func choose_slot(index: int) -> void:
	state.select_slot(index)
	note_left = 0
	persist()
	refresh()

func swap_items(a: int, b: int) -> void:
	state.swap_slots(a, b)
	persist()
	refresh()

func toggle_tasks() -> void:
	hud.show_journal(not state.tasks_open)

func tell(message: String) -> void:
	note = message
	note_left = 2.2

func persist() -> void:
	if not state.save():
		tell("Could not save to this device")
	elif state.new_reward > 0:
		tell(state.reward_notice())
		note_left = 5.0

func upgrade_gear(item: String) -> void:
	if state.upgrade(item):
		hud.feedback = "%s reached Lv. %d" % [Progress.NAMES[item], state.levels[item]]
		if state.new_reward > 0:
			hud.feedback = state.reward_notice()
			tell(hud.feedback)
	else:
		hud.feedback = "Upgrade failed. No Gold spent."
	refresh()

func cancel() -> void:
	pending = -1
	destination_text = ""
	route.clear()

func toggle_mode() -> void:
	cancel()
	state.manual = not state.manual
	hud.manual = state.manual
	hud.reset_inputs()
	tell("Joystick" if state.manual else "Tap to Move")
	persist()
	refresh()

func closest_bed() -> int:
	var chosen := -1
	var dist := REACH
	for i in 4:
		var d := hero.position.distance_to(Paths.BEDS[i])
		if d < dist:
			dist = d
			chosen = i
	return chosen

func near_dungeon() -> bool:
	return hero.position.distance_to(Vector2(1480,312))<110

func near_center() -> bool:
	return hero.position.distance_to(Paths.CENTER_DOOR)<82

func near_inn() -> bool:
	return hero.position.distance_to(INN_DOOR)<85

func enter_inn() -> void:
	if state.inn.level==0:
		hud.management.inn.open(hud,true)
	else:
		set_room(false,true,false,true)

func enter_center() -> void:
	if not state.in_center: set_room(false,true,true)

func use_station(key: String) -> void:
	cancel()
	match key:
		"Exit": set_room(false)
		"Eggs": hud.show_nest(true)
		"Shards": hud.management.open("collection")
		"Medic":
			if state.medic_level()>0:
				hud.management.open("bag",state.pet_index(Progress.MEDIC))
			else:
				hud.management.open_support()
		"Basket","Ward","Forge":
			hud.management.center.enter(key.to_lower())
			hud.management.open("center")
		_: tell("Move closer to a station")

func near_action() -> void:
	cancel()
	if state.in_inn:
		if inn_room.EXIT.has_point(hero.position): set_room(false)
		else: hud.management.inn.open(hud)
		return
	if state.in_center:
		use_station(clinic.nearby(hero.position))
		return
	if state.indoors:
		match room_action():
			"Sleep": hud.show_sleep(true)
			"Exit": set_room(false)
			_: tell("Move closer to the bed or the door")
		return
	if near_inn():
		enter_inn()
		return
	if hero.position.distance_to(HOME)<85:
		set_room(true)
		return
	var bed := closest_bed()
	if near_dungeon():
		hud.management.open("dungeon")
	elif near_center():
		enter_center()
	elif bed != -1:
		tend(bed)
	else:
		tell("Move closer to a garden bed")

func walk_to(screen_point: Vector2) -> void:
	var world := get_canvas_transform().affine_inverse() * screen_point
	if state.in_inn:
		if inn_room.ROOM.has_point(world) and (not state.manual or inn_room.EXIT.has_point(world)):
			request_target(world)
		return
	if state.in_center:
		var key := clinic.station(world)
		if key!="" and key!="Exit": use_station(key)
		elif not state.manual or key=="Exit": request_target(world)
		return
	if not state.indoors:
		match Signs.hit(world):
			Signs.FARM:
				hud.management.open("farm")
				return
			Signs.CENTER: world = Paths.CENTER.get_center()
			Signs.DUNGEON: world = INTEREST[3][0].get_center()
			Signs.SHOP: world = Paths.MARKET.get_center()
			Signs.INN_UPGRADE:
				cancel()
				hud.management.inn.open(hud)
				return
			Signs.INN:
				request_target(INTEREST[1][0].get_center())
				return
		if INTEREST[3][0].has_point(world):
			hud.management.open("dungeon")
			return
		var index := stations.pet_at(world)
		if Paths.CENTER.has_point(world):
			request_target(world)
			return
		if index<0 and Companion.MARKET.has_point(world):
			cancel()
			hud.show_shop(true)
			return
		if index>=0 or Companion.CHEST.has_point(world):
			hud.management.open("bag" if index>=0 else "chest",index)
			return
	if not state.manual or (state.indoors and (Cabin.BED.has_point(world) or Cabin.DOOR.has_point(world))) or (not state.indoors and INTEREST[0][0].has_point(world)):
		request_target(world)

func request_target(world: Vector2) -> void:
	cancel()
	if state.in_inn:
		if inn_room.EXIT.has_point(world):
			destination_text = "exit"
			world = inn_room.EXIT.get_center()
		route = inn_room.steps(hero.position,world)
		return
	note_left = 0
	if state.in_center:
		var key := clinic.station(world)
		route = clinic.steps(hero.position,world,key)
		destination_text = key
		return
	if state.indoors:
		var target := cabin.floor_point(world)
		if Cabin.BED.has_point(world):
			target = Cabin.PILLOW
			destination_text = "sleep"
		elif Cabin.DOOR.has_point(world):
			target = Cabin.ENTRY
			destination_text = "exit"
		route.append(target)
		return
	pending = field.bed_at(world)
	var goal := world
	if Paths.CENTER.has_point(world):
		goal = Paths.CENTER_DOOR
		destination_text = "clinic"
	elif pending != -1:
		goal = Paths.BEDS[pending]
	else:
		for info in INTEREST:
			if info[0].has_point(world):
				goal = info[1]
				destination_text = info[2]
				break
	route = field.route(hero.position, goal)
	if route.is_empty():
		cancel()
		tell("Find a clear spot on the path")

func tend(i: int) -> void:
	if hero.position.distance_to(Paths.BEDS[i]) > REACH:
		return
	var now := Time.get_unix_time_from_system()
	var crop := state.crops[i]
	var held := state.held()
	var stock := int(state.counts.get(crop,0))
	var result := state.tend(i, now)
	if result == "Planted":
		crop = state.crops[i]
	var title: String = Progress.NAMES[crop]
	match result:
		"Growing":
			tell("%s  ·  %ds to harvest" % [title, state.remaining(i, now)])
		"Planted", "Harvested", "Tilled", "Watered":
			match result:
				"Planted":
					hand.play_action(held,Paths.BEDS[i]-hero.position)
					tell(title + " planted")
				"Harvested":
					hand.play_action(crop,Paths.BEDS[i]-hero.position)
					tell("+%d %s  ·  Sell in Shop" % [state.counts[crop]-stock,title])
				"Tilled":
					hand.play_action(Progress.HOE,Paths.BEDS[i]-hero.position)
					if state.is_seed():
						tell("Tilled  ·  Tap again to plant" if not state.manual else "Tilled  ·  Press Plant to sow")
					else:
						tell("Tilled  ·  Select a seed packet")
				"Watered":
					hand.play_action(Progress.CAN,Paths.BEDS[i]-hero.position)
					tell("Watered  ·  −%d%% growth time" % state.watering_percent())
			beds.pulse(i)
			persist()
			refresh()
		_:
			tell(result)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			choose_slot(event.keycode - KEY_1)
			return
		match event.keycode:
			KEY_J: toggle_tasks()
			KEY_M: toggle_mode()
			KEY_SPACE, KEY_E: near_action()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		hud.reset_inputs()

func _physics_process(delta: float) -> void:
	elapsed += delta
	note_left -= delta
	var prev := hero.position
	var move := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	move.x += int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A))
	move.y += int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W))
	if state.manual:
		move += hud.stick
	if move.length() > 0.10:
		cancel()
		var shift := move.limit_length() * minf(delta * SPEED, 7.0)
		for part in [Vector2(shift.x,0),Vector2(0,shift.y)]:
			var next: Vector2 = hero.position+part
			var allowed := Cabin.FLOOR.has_point(next) if state.indoors else field.can_step(next)
			if state.in_center: allowed = clinic.can_walk(next)
			if state.in_inn: allowed = inn_room.can_walk(next)
			if allowed:
				hero.position += part
	elif not route.is_empty():
		hero.position = hero.position.move_toward(route[0], delta * SPEED)
		if hero.position.is_equal_approx(route[0]):
			route.remove_at(0)
			if route.is_empty():
				if state.in_center and destination_text!="":
					use_station(destination_text)
					return
				if destination_text=="inn":
					enter_inn()
					return
				if destination_text=="clinic":
					enter_center()
					return
				if pending >= 0:
					tend(pending)
				elif destination_text == "home":
					set_room(true)
					return
				elif destination_text == "exit":
					set_room(false)
					return
				elif destination_text == "sleep":
					hud.show_sleep(true)
				elif destination_text == "dungeon":
					hud.management.open("dungeon")
				elif destination_text != "":
					tell(destination_text)
				cancel()
	animate(hero.position - prev,delta)
	frame_camera()
	update_prompt()
	queue_redraw()

func animate(motion: Vector2, delta: float) -> void:
	if motion.length_squared() > 0.001:
		walk_clock += delta * 9
		if absf(motion.x) >= absf(motion.y):
			direction = 1 if motion.x < 0 else 2
		else:
			direction = 3 if motion.y < 0 else 0
	else:
		walk_clock = 0.0
	var col := int(walk_clock) % 4
	# Cell centers measured on the transparent sheet, including irregular padding.
	var centers := [193,482,772,1059]
	var feet := [288,600,907,1224]
	hero.region_rect = Rect2(centers[col]-118, feet[direction]-280,236,300)
	hero.offset.y = -130 + (roundf(sin(elapsed*3.5))*2 if walk_clock == 0 else 0)

	hand.update_pose(hero.position,direction,(hero.offset.y + 130.0)*hero.scale.y,delta)

func update_prompt() -> void:
	if state.in_inn:
		hud.prompt(hud.management.inn.service_hint(hud),"Exit" if inn_room.EXIT.has_point(hero.position) else "Manage")
		return
	if state.in_center:
		var guide := "Eggs left  ·  Forge above  ·  Care right  ·  Rug to exit"
		hud.prompt(note if note_left>0 else guide,clinic.nearby(hero.position))
		return
	if state.indoors:
		var tip := "Tap the bed to sleep or the rug to leave"
		if state.manual:
			tip = "Bed on the left  ·  Exit on the red rug"
		hud.prompt(note if note_left>0 else tip,room_action())
		return
	var now := Time.get_unix_time_from_system()
	var nearby := closest_bed()
	var highlighted := nearby if state.manual else pending
	if highlighted != beds.selected or int(now*10) != last_bed_tick:
		beds.selected = highlighted
		last_bed_tick = int(now*10)
		beds.queue_redraw()
	var ready_count := 0
	var shortest := Progress.GROW_SECONDS + 1
	var next_crop := ""
	var can_water := false
	for i in 4:
		if state.planted[i] > 0:
			if state.watered[i] == 0:
				can_water = true
			if state.remaining(i,now) < shortest:
				shortest = state.remaining(i,now)
				next_crop = Progress.NAMES[state.crops[i]]
			if state.remaining(i,now) == 0:
				ready_count += 1
	var action := "Tend" if nearby == -1 else state.bed_action(nearby,now)
	var hint := "Walk to a bed and press Plant" if state.manual else "Tap a garden bed to plant"
	if not state.is_seed():
		hint = "Select a seed packet below" if state.counts.sunroot_seed + state.counts.berrybean_seed > 0 else "Open Shop for more seeds"
	if state.manual and nearby != -1:
		match action:
			"Till": hint = "Press Till before replanting"
			"Water": hint = "Water once  ·  −%d%% growth time" % state.watering_percent()
			"Harvest": hint = "Press Harvest to collect"
			"Check": hint = "Watered  ·  %ds to harvest" % state.remaining(nearby,now)
	elif ready_count > 0:
		hint = "Approach a ripe crop" if state.manual else "Tap a ripe crop to harvest"
	elif next_crop != "":
		hint = "%s  ·  %ds to harvest" % [next_crop, shortest]
		if not state.manual and can_water:
			hint = "Tap a growing crop to water  ·  %ds" % shortest
	elif state.needs_till.has(true):
		hint = "Approach a hoe marker" if state.manual else "Tap a hoe marker to till the soil"
	if state.manual and hero.position.distance_to(HOME)<85:
		action = "Enter"
		hint = "Enter your home"
	if state.manual and near_inn():
		action = "Enter" if state.inn.level>0 else "Restore"
		hint = "Enter the inn" if state.inn.level>0 else "Restore the inn"
	if state.manual and near_dungeon():
		action = "Dungeon"
		hint = "Manage expeditions"
	if state.manual and near_center():
		action = "Center"
		hint = "Manage eggs, shards and recovery"
	if pending >= 0:
		hint = "Walking to the garden"
	elif note_left > 0:
		hint = note
	hud.prompt(hint,action)

func _draw() -> void:
	if not route.is_empty() and pending == -1:
		var target := route[route.size()-1]
		draw_arc(target,13+sin(elapsed*5)*2,0,TAU,24,Color("fff2bd"),3)
	draw_set_transform(hero.position,0,Vector2(1,0.34))
	draw_circle(Vector2.ZERO,32,Color("321c3480"))
	draw_set_transform(Vector2.ZERO)

func room_action() -> String:
	if hero.position.distance_to(Cabin.PILLOW)<89:
		return "Sleep"
	if hero.position.distance_to(Cabin.ENTRY)<72:
		return "Exit"
	return "Use"

func set_room(inside: bool, change: bool=true, center: bool=false, inn: bool=false) -> void:
	cancel()
	hud.reset_inputs()
	note_left = 0
	var leaving_center := state.in_center
	var leaving_inn := state.in_inn
	state.in_inn = inn
	inn_room.visible = not inside and not center
	inn_room.queue_redraw()
	state.indoors = inside
	state.in_center = center
	cabin.visible = inside
	clinic.visible = center
	var outside := not inside and not center and not inn
	$Meadow.visible = outside
	beds.visible = outside
	stations.visible = outside
	if inn:
		hero.position = inn_room.ENTRY
	elif center:
		hero.position = Vector2(640,501)
	elif inside:
		hero.position = Cabin.ENTRY-Vector2(0,80)
	elif change:
		hero.position = Paths.CENTER_DOOR if leaving_center else (INN_DOOR if leaving_inn else HOME)
	direction = 0
	animate(Vector2.ZERO,0)
	frame_camera()
	minute = -1
	update_time(Time.get_unix_time_from_system())
	if change:
		persist()
	update_prompt()
	queue_redraw()

func sleep_now() -> void:
	var now := Time.get_unix_time_from_system()
	if state.sleep_to_dawn(now):
		tell("Good morning!  ·  Day %d" % state.day_number(now))
		update_time(now)
		refresh()
	else:
		tell("Could not save. Time unchanged.")
	update_prompt()

var harvest_delay := 0.0

func _process(delta: float) -> void:
	var now := Time.get_unix_time_from_system()
	update_time(now)
	var payments := 0 if inn_room.traffic.customer.is_empty() else state.advance_inn(now)
	if payments>0:
		inn_room.traffic.paid(payments)
		refresh()
	var previous: int = state.nest.pets.size()
	if state.advance_center(now):
		if state.nest.pets.size()>previous:
			var count: int = state.nest.pets.size()-previous
			tell("Hatched  ·  "+state.companion().name if count==1 else "%d pets hatched" % count)
			if hud.nest_open and state.pet_index(hud.preview_kind)>=previous:
				hud.feedback = "Welcome, "+Progress.SPECIES[hud.preview_kind]+"!"
				hud.reveal = 1.1
		refresh()
	if state.advance_dungeon(now):
		if state.dungeon.run.is_empty():
			tell("Into the Depths complete!  ·  6 Mendingpaw shards  ·  Open Dungeon" if state.dungeon.report.get("medic_reward",false) else "Team home  ·  Open Dungeon for the report")
		refresh()
	if state.feeder.advance(state,now):
		if state.new_reward>0: tell(state.reward_notice())
		refresh()
	if state.advance_delivery(delta):
		refresh()
	for kind in Progress.TRADERS:
		if state.advance_market(kind,delta,hud.management.editing(kind)):
			if kind==Progress.ROCCO and state.nest.pets[state.pet_index(kind)].bag.is_empty():
				stations.sale_time = 1.0
			if state.new_reward>0:
				tell(state.reward_notice())
			refresh()
	harvest_delay -= delta
	if harvest_delay<=0:
		harvest_delay = 0.5
		if state.collect_ready(now):
			refresh()
			if state.new_reward>0:
				tell(state.reward_notice())
	if not state.field_events.is_empty():
		if stations.visible:
			stations.play_work(state.field_events)
		state.field_events.clear()

func update_time(now: float) -> void:
	var h := state.hour(now)
	var m := floori(h*60)
	var day := state.day_number(now)
	if minute==m and hud.day==day:
		return
	minute = m
	hud.day = day
	hud.time_minutes = m
	hud.queue_redraw()
	var sun := smoothstep(4.8,8.0,h)*(1.0-smoothstep(17.0,20.5,h))
	$Meadow/StreetLamps.set_daylight(sun)
	var amber := 4.0*sun*(1-sun)
	var night := Color("ffce9b") if state.indoors or state.in_center or state.in_inn else Color("526197")
	lighting.color = night.lerp(Color.WHITE,sun).lerp(Color("ffb179"),amber*0.48)
	if state.indoors:
		cabin.daylight = sun
