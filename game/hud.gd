extends Control

signal ground(point: Vector2)
signal change_mode
signal use_action
signal slot_chosen(index: int)
signal slots_swapped(a: int,b: int)
signal toggle_tasks
signal sleep_requested
var day := 1
var time_minutes := 360
var sleep_prompt := false
var fade := 0.0
signal traded
signal center_requested
signal inn_enter
signal inn_exit
signal nest_requested
signal pet_opened
var management = preload("res://management.gd").new()
const FriendArt = preload("res://companion.gd")
signal upgrade_gear(item: String)

const Economy = preload("res://economy.gd")

const Progress = preload("res://progress.gd")
const Art = preload("res://item_art.gd")
const GREEN := Color("9be4a0")

const CREAM := Color("fff1c8")
const GOLD := Color("ffc969")
const DARK := Color("291e2a")
const FILL := Color("292134f5")
var manual := false
var inventory: Progress
var bar_finger := -1
var pressed_slot := -1
var origin := Vector2.ZERO
var drag_at := Vector2.ZERO
var dragging := false
var stick := Vector2.ZERO
var finger := -1
var hint := ""
var action := ""
var settings := false
var gear_open := false
var quest_page := ""
var shop_open := false
enum ShopPage { BUY, SELL }
var shop_page := ShopPage.BUY
var quantities: Array[int] = [1,1,1,1,1]
const GOODS := ["sunroot_seed","berrybean_seed","sunroot","berrybean",Progress.FOOD]
var confirming := ""
var feedback := ""
var inset := Vector2(26,22)

var nest_open := false
var nest_from_dungeon := false
var preview_kind := ""
var nest_time := 0.0
var reveal := 0.0
var last_timer := -1

func _ready() -> void:
	management.setup(self)
	resized.connect(layout)
	layout()

func layout() -> void:
	management.layout()
	inset = Vector2(26,22)
	if OS.get_name() in ["Android","iOS"]:
		var safe := DisplayServer.get_display_safe_area()
		var screen := DisplayServer.screen_get_size()
		if screen.x > 0 and screen.y > 0:
			inset += Vector2(safe.position.max(screen-safe.end))*size/Vector2(screen)
	queue_redraw()

func prompt(text: String, verb: String) -> void:
	if text != hint or verb != action:
		hint = text
		action = verb
		queue_redraw()

func reset_inputs() -> void:
	bar_finger = -1
	dragging = false
	release_stick()

func release_stick() -> void:
	finger = -1
	stick = Vector2.ZERO
	queue_redraw()

func base() -> Vector2:
	return Vector2(inset.x+95,size.y-inset.y-95)

func use_pos() -> Vector2:
	return Vector2(size.x-inset.x-89,size.y-inset.y-92)

func switch_area() -> Rect2:
	return Rect2(size.x-inset.x-208,inset.y,208,66)

func wallet() -> Rect2:
	return Rect2(switch_area().position + Vector2(0,74),Vector2(208,53))

func gear_area() -> Rect2:
	return Rect2(size/2-Vector2(484,268),Vector2(968,536))

func gear_row(i: int) -> Rect2:
	var armor: bool = Progress.GEAR[i] in Progress.ARMOR_PARTS
	var line := Progress.ARMOR_PARTS.find(Progress.GEAR[i]) if armor else i
	return Rect2(gear_area().position+Vector2(494 if armor else 22,115+90*line),Vector2(452,80))

func buy_button(i: int) -> Rect2:
	return Rect2(gear_row(i).position+Vector2(301,10),Vector2(140,60))

func close_button() -> Rect2:
	return Rect2(gear_area().position+Vector2(894,15),Vector2(50,48))

func option(i: int) -> Rect2:
	return Rect2(size/2 + Vector2(-182,-48+84*i),Vector2(364,68))

func task_header() -> Rect2:
	return Rect2(inset,Vector2(198,64))

func task_area() -> Rect2:
	return task_header()

func message_area() -> Rect2:
	var left := clock_area().end.x + 12
	var right := switch_area().position.x - 12
	var width := minf(462, right-left)
	return Rect2(roundf((left+right-width)/2),inset.y,width,66)

func step_size() -> float:
	return floorf(minf(78,(size.x - 2 * (inset.x+207) - 12)/Progress.SLOT_COUNT))

func bar_rect() -> Rect2:
	var step := step_size()
	var width := Progress.SLOT_COUNT * step + 12
	return Rect2(floorf((size.x-width)/2),size.y-inset.y-step-12,width,step+12)

func slot_rect(index: int) -> Rect2:
	var step := step_size()
	return Rect2(bar_rect().position + Vector2(9+step*index,9),Vector2.ONE*(step-6))

func slot_at(pos: Vector2) -> int:
	if not bar_rect().has_point(pos):
		return -1
	var index := floori((pos.x-bar_rect().position.x-6)/step_size())
	return index if index >= 0 and index < Progress.SLOT_COUNT else -1

func motion(id: int,pos: Vector2) -> void:
	if id == finger:
		drag_stick(pos)
	elif id == bar_finger and inventory.slots[pressed_slot] != "":
		drag_at = pos
		dragging = dragging or pos.distance_to(origin) >= 12
		queue_redraw()

func _input(event: InputEvent) -> void:
	if fade>0:
		get_viewport().set_input_as_handled()
		return
	if sleep_prompt and event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode==KEY_ESCAPE:
				show_sleep(false)
			elif event.keycode==KEY_ENTER:
				begin_sleep()
		get_viewport().set_input_as_handled()
		return
	if management.page!="":
		if event is InputEventKey:
			if event.pressed and event.keycode==KEY_ESCAPE:
				if management.confirming=="upgrade":
					management.dismiss_upgrade()
				else:
					management.close()
				get_viewport().set_input_as_handled()
			elif not management.search.has_focus():
				get_viewport().set_input_as_handled()
			return
		var button: bool = event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT)
		if management.page=="dungeon" and management.expedition.dragging!="":
			if button or event is InputEventScreenDrag or event is InputEventMouseMotion:
				management.expedition.drag_input(management,event)
			return
		if button and event.pressed:
			management.press(event.position)
			if management.page=="dungeon" and management.expedition.dragging!="":
				management.expedition.pointer = event.index if event is InputEventScreenTouch else -1
		return
	if nest_open and event is InputEventKey:
		if event.pressed and event.keycode in [KEY_ESCAPE,KEY_N]:
			show_nest(false)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		if event.canceled and event.index == bar_finger:
			bar_finger = -1
			dragging = false
			queue_redraw()
		else:
			press(event.index,event.position,event.pressed)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		press(100,event.position,event.pressed)
	elif event is InputEventScreenDrag:
		motion(event.index,event.position)
	elif event is InputEventMouseMotion:
		motion(100,event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if inventory.tasks_open:
			if event.keycode in [KEY_ESCAPE,KEY_J]:
				show_journal(false)
			get_viewport().set_input_as_handled()
			return
		if shop_open:
			if event.keycode in [KEY_ESCAPE,KEY_B]:
				show_shop(false)
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_K and not settings and not gear_open:
			management.open("dungeon")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_P and not settings and not gear_open:
			management.open("pets")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_N and not settings and not gear_open:
			show_nest(true)
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_B and not settings and not gear_open:
			show_shop(true)
		elif event.keycode == KEY_G and not settings:
			show_gear(not gear_open)
		elif event.keycode == KEY_ESCAPE:
			if gear_open:
				show_gear(false)
			elif inventory.in_inn and not settings:
				inn_exit.emit()
				get_viewport().set_input_as_handled()
			else:
				open_menu(not settings)
		if settings or gear_open or shop_open:
			get_viewport().set_input_as_handled()

func open_menu(value: bool) -> void:
	settings = value
	reset_inputs()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func show_gear(value: bool) -> void:
	gear_open = value
	confirming = ""
	feedback = ""
	reset_inputs()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func gear_press(pos: Vector2) -> void:
	if not gear_area().has_point(pos) or close_button().has_point(pos):
		show_gear(false)
		return
	for i in Progress.GEAR.size():
		if not buy_button(i).has_point(pos):
			continue
		var item: String = Progress.GEAR[i]
		if inventory.at_limit(item):
			feedback = "This tool is at its current limit."
		elif inventory.price(item) > inventory.gold():
			feedback = "Not enough Gold."
		elif confirming == item:
			upgrade_gear.emit(item)
		else:
			confirming = item
			feedback = "Spend %d Gold on %s? Tap Confirm to upgrade." % [inventory.price(item),Progress.NAMES[item]]
			queue_redraw()
			return
		confirming = ""
		queue_redraw()
		return
	confirming = ""
	feedback = ""
	queue_redraw()

func press(id: int, pos: Vector2, down: bool) -> void:
	if fade>0:
		return
	if sleep_prompt:
		if down:
			if sleep_choice(1).has_point(pos):
				begin_sleep()
			elif sleep_choice(0).has_point(pos) or not sleep_area().has_point(pos):
				show_sleep(false)
		return
	if not down:
		if finger == id:
			release_stick()
		elif id == bar_finger:
			var target := slot_at(pos)
			bar_finger = -1
			if dragging and target >= 0 and target != pressed_slot:
				slots_swapped.emit(pressed_slot,target)
			elif not dragging and target == pressed_slot:
				slot_chosen.emit(target)
			dragging = false
			queue_redraw()
		return
	if nest_open:
		nest_press(pos)
	elif inventory.tasks_open:
		journal_press(pos)
	elif shop_open:
		shop_press(pos)
	elif gear_open:
		gear_press(pos)
	elif settings:
		if option(0).has_point(pos) or option(1).has_point(pos):
			if option(1).has_point(pos) != manual:
				change_mode.emit()
		open_menu(false)
	elif management.button().has_point(pos):
		management.open("pets")
	elif management.build_button().has_point(pos):
		management.inn.open(self)
	elif inventory.in_inn and management.inn.exit_box(self).has_point(pos):
		inn_exit.emit()
	elif wallet().has_point(pos):
		show_gear(true)
	elif switch_area().has_point(pos):
		open_menu(true)
	elif task_header().has_point(pos):
		toggle_tasks.emit()
	elif clock_area().has_point(pos) or task_area().has_point(pos) or message_area().has_point(pos):
		return
	elif bar_rect().has_point(pos):
		if bar_finger == -1 and slot_at(pos) >= 0:
			bar_finger = id
			origin = pos
			pressed_slot = slot_at(pos)
			dragging = false
	elif manual and pos.distance_to(base()) < 105 and finger == -1:
		finger = id
		drag_stick(pos)
	elif manual and pos.distance_to(use_pos()) < 82:
		use_action.emit()
	else:
		ground.emit(pos)

func drag_stick(pos: Vector2) -> void:
	stick = ((pos - base())/59.0).limit_length()
	queue_redraw()

# Keep the illustrated corners at a fixed scale as the window grows.
const MenuArt = preload("res://dungeon_menu.gd")
var menu_drawing := false

func menu_window(box: Rect2) -> void:
	var dst := box.grow(9)
	var xs := [62,194,1514,1646]
	var ys := [567,665,789,887]
	var dx := [dst.position.x,dst.position.x+29,dst.end.x-29,dst.end.x]
	var dy := [dst.position.y,dst.position.y+22,dst.end.y-22,dst.end.y]
	for y in 3:
		for x in 3:
			var patch := Rect2(dx[x],dy[y],dx[x+1]-dx[x],dy[y+1]-dy[y])
			var source := Rect2(xs[x],ys[y],xs[x+1]-xs[x],ys[y+1]-ys[y])
			draw_texture_rect_region(MenuArt.BUTTONS,patch,source)
	draw_rect(box.grow(-6),Color("27151bd4"))
	draw_rect(box.grow(-6),Color("d28a49"),false,2)

func menu_card(r: Rect2, background: Color, edge: Color) -> void:
	var accent := edge==GOLD or edge==GREEN
	var rim := edge if accent else Color("976040")
	var fill := background.lerp(Color("593525"),0.48)
	if background.g>background.r: fill = Color("305340")
	draw_rect(Rect2(r.position+Vector2(0,3),r.size),Color("1f101890"))
	draw_rect(r,Color("24131a"))
	draw_rect(r.grow(-2),rim)
	draw_rect(r.grow(-4),fill)
	draw_rect(Rect2(r.position+Vector2(5,4),Vector2(r.size.x-10,2)),Color("ffcc7733"))
	for corner in [r.position+Vector2(3,3),r.end-Vector2(6,6)]:
		draw_rect(Rect2(corner,Vector2(3,3)),Color("f0b865"))

func panel(r: Rect2, background: Color = FILL, border: Color = GOLD) -> void:
	if menu_drawing:
		if background==FILL and r.size.x>=400:
			menu_window(r)
		else:
			menu_card(r,background,border)
		return
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(13)
	style.shadow_color = Color("24182799")
	style.shadow_size = 3
	style.shadow_offset = Vector2(0,4)
	draw_style_box(style,r)

func label(text: String, center: Vector2, px: int, ink: Color = CREAM) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if menu_drawing and px>=20 and text.length()<=26 and not text.contains("→"):
		management.expedition.word(self,text,center,px/8.0,width+5,ink)
		return
	draw_string(font,(center+Vector2(-width/2.0,px*0.34)).round(),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)

func draw_journal() -> void:
	panel(task_header())
	var row := task_header().get_center()
	var book := row - Vector2(70,0)
	draw_rect(Rect2(book-Vector2(11,14),Vector2(22,28)),GOLD)
	draw_rect(Rect2(book-Vector2(7,11),Vector2(16,22)),Color("733d3a"))
	for i in 3:
		draw_line(book+Vector2(-4,-5+i*5),book+Vector2(6,-5+i*5),CREAM,2)
	label("Quests",row-Vector2(12,0),22)
	var current := inventory.active_quest()
	var progress := "✓"
	if current=="first_steps":
		progress = "%d/4" % inventory.done_count()
	elif current=="first_helper":
		progress = "%d/3" % inventory.helper_progress()
	elif current=="gear_up":
		progress = "%d/%d" % [inventory.gear_progress(),Progress.TARGETS.size()]
	elif current in Progress.SUPPORT_QUESTS:
		progress = "%d/3" % inventory.medic_level() if current=="helping_paw" else "0/1"
	label(progress,row+Vector2(61,0),20,GREEN if current=="" else GOLD)

func show_journal(value: bool) -> void:
	inventory.tasks_open = value
	quest_page = inventory.active_quest()
	if quest_page=="":
		quest_page = "gear_up"
	reset_inputs()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func completed_y() -> int:
	var active := 0
	for key in Progress.QUEST_NAMES:
		if inventory.available_quest(key) and not inventory.quest_done(key): active += 1
	return 105+56*maxi(1,active)+41

func quest_card(key: String) -> Rect2:
	var paid := inventory.quest_done(key)
	var y := completed_y() if paid else 105
	for other in Progress.QUEST_NAMES:
		if other==key:
			break
		if inventory.available_quest(other) and inventory.quest_done(other)==paid:
			y += 56
	return Rect2(gear_area().position+Vector2(27,y),Vector2(273,50))

func quest_action() -> Rect2:
	return Rect2(gear_area().position+Vector2(691,438),Vector2(211,60))

func journal_press(pos: Vector2) -> void:
	if close_button().has_point(pos) or not gear_area().has_point(pos):
		show_journal(false)
		return
	for key in Progress.QUEST_NAMES:
		if inventory.available_quest(key) and quest_card(key).has_point(pos):
			quest_page = key
			queue_redraw()
			return
	if not inventory.quest_done(quest_page) and quest_action().has_point(pos):
		var selected := quest_page
		show_journal(false)
		if selected=="gear_up":
			show_gear(true)
		elif selected=="first_helper":
			open_helper_step()
		elif selected=="into_depths":
			management.open("dungeon")
		elif selected=="piece_by_piece":
			management.open_support()
		elif selected=="helping_paw":
			if inventory.medic_level()>0: management.open("bag",inventory.pet_index(Progress.MEDIC))
			else: management.open_support()

const HELPER_LINKS := {
	"nest":["Egg shop","Select Pippo’s egg for %d Gold, then confirm." % Economy.UNLOCK[Progress.ELEPHANT]],
	"hatch":["Egg shop","Pippo will hatch automatically in the Pet Center."],
	"feed":["Open Pets","Tap Feed All. You can buy missing food there."],
	"shop":["Buy seeds","Buy seeds, then tap Pippo in Pets to give him one."],
	"field":["Back to farm","Harvest a crop so Pippo has an empty bed."],
	"seeds":["Open Pippo","Tap a seed in Global Inventory to give it to Pippo."]
}

func helper_step() -> String:
	var i := inventory.pet_index(Progress.ELEPHANT)
	if i<0:
		return "hatch" if inventory.pending_egg(Progress.ELEPHANT) else "nest"
	var pet: Dictionary = inventory.nest.pets[i]
	if not inventory.fed(pet):
		return "feed"
	if pet.bag.is_empty() and inventory.counts[Progress.ROOT_SEED]+inventory.counts[Progress.BERRY_SEED]==0:
		return "shop"
	if not pet.bag.is_empty() and not inventory.planted.has(0.0):
		return "field"
	return "seeds"

func open_helper_step() -> void:
	match helper_step():
		"nest","hatch": show_nest(true,Progress.ELEPHANT)
		"feed": management.open("pets")
		"shop": show_shop(true)
		"seeds": management.open("bag",inventory.pet_index(Progress.ELEPHANT))

func journal_line(text: String, point: Vector2, ink: Color = CREAM, px: int = 21) -> void:
	if menu_drawing and px>=24:
		var width := ThemeDB.fallback_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		management.expedition.word(self,text,point+Vector2(width/2,-px*0.35),px/8.0,width,ink)
		return
	draw_string(ThemeDB.fallback_font,point,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)

func draw_quests() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bbd"))
	panel(gear_area())
	var top := gear_area().position
	journal_line("Quests",top+Vector2(32,54),CREAM,32)
	panel(close_button(),Color("60333b"))
	label("×",close_button().get_center(),29)
	journal_line("Active",top+Vector2(32,93),GOLD)
	journal_line("Completed",top+Vector2(32,completed_y()-12),GREEN)
	if inventory.active_quest()=="":
		journal_line("All caught up!",top+Vector2(32,140),CREAM,19)
	if not Progress.QUEST_NAMES.keys().any(func(key): return inventory.quest_done(key)):
		journal_line("No completed quests yet",top+Vector2(32,completed_y()+30),CREAM,18)
	for key in Progress.QUEST_NAMES:
		if inventory.available_quest(key):
			shop_choice(quest_card(key),Progress.QUEST_NAMES[key],quest_page==key)
	var gear := quest_page=="gear_up"
	var helper := quest_page=="first_helper"
	var paid := inventory.quest_done(quest_page)
	panel(Rect2(top+Vector2(325,88),Vector2(610,425)),Color("403043"),Color("79584e"))
	journal_line(Progress.QUEST_NAMES[quest_page],top+Vector2(355,139),CREAM,28)
	if quest_page in Progress.SUPPORT_QUESTS:
		draw_support_quest(top,paid)
		return
	var intro := "Upgrade your equipment in Gear." if gear else "Plant and harvest both crops."
	if helper:
		intro = "Pippo plants empty beds automatically. Feed pets daily."
	journal_line(intro,top+Vector2(355,174),CREAM,18)
	var rows := Progress.TARGETS.size() if gear else Progress.TASKS.size()
	for i in (Progress.HELPER_TASKS.size() if helper else rows):
		var point := top+Vector2(379,218+i*55)
		var done: bool
		var title: String
		var detail := ""
		if helper:
			title = Progress.HELPER_TASKS[i]
			done = inventory.helper_progress()>i
			Art.icon(self,[Progress.ELEPHANT,Progress.FOOD,Progress.ROOT_SEED][i],point,2)
		elif gear:
			var item: String = Progress.TARGETS.keys()[i]
			var goal := int(Progress.TARGETS[item])
			var level := int(inventory.levels[item])
			done = level>=goal
			Art.icon(self,item,point,2)
			title = "%s   ·   Lv. %d" % [Progress.NAMES[item],goal]
			detail = "Lv. %d" % level
		else:
			done = inventory.complete(i)
			title = Progress.TASKS[i]
			Art.icon(self,[Progress.ROOT_SEED,Progress.BERRY_SEED,Progress.BERRY,Progress.ROOT][i],point,2)
			if i==3:
				detail = "%d/2" % inventory.harvest_types()
		var ink := GREEN if done else CREAM
		journal_line(title,point+Vector2(33,7),ink)
		label(detail,point+Vector2(427,0),19,ink)
		var box := point+Vector2(504,0)
		draw_rect(Rect2(box-Vector2(11,11),Vector2(22,22)),GREEN if done else GOLD,false,2)
		if done:
			draw_polyline(PackedVector2Array([box+Vector2(-7,0),box+Vector2(-2,6),box+Vector2(8,-6)]),GREEN,3)
	if helper and not paid:
		journal_line(HELPER_LINKS[helper_step()][1],top+Vector2(355,400),Color("dfc2ad"),18)
	if gear and not paid:
		journal_line("Sell crops in the Shop for more Gold.",top+Vector2(355,400),Color("dfc2ad"),18)
	var amount := int(inventory.income.get(quest_page,Economy.REWARDS[quest_page]))
	journal_line(("Earned" if paid else "Reward")+"  ·  %d Gold" % amount,top+Vector2(355,476),GREEN if paid else GOLD)
	if not paid:
		panel(quest_action(),Color("275c54"))
		var action := "Open Gear" if gear else "Back to farm"
		label(HELPER_LINKS[helper_step()][0] if helper else action,quest_action().get_center(),21)

func draw_support_quest(top: Vector2,paid: bool) -> void:
	var depth := quest_page=="into_depths"
	var pieces := quest_page=="piece_by_piece"
	var title := "Return from a dungeon expedition"
	var hint := "The team returns when all fighters fall."
	var action := "Open Dungeon"
	var reward := "6 Mendingpaw shards"
	var progress := "1 / 1" if paid else "0 / 1"
	if not depth:
		reward = "%d Gold" % inventory.income.get(quest_page,Economy.REWARDS[quest_page])
		action = "Open Collection"
		if pieces:
			title = "Unlock a pet with shards"
			hint = "Combine 6 matching shards in Collection."
		else:
			title = "Raise Mendingpaw to Lv. 3"
			progress = "%d / 3" % mini(3,inventory.medic_level())
			hint = "Feed daily to shorten treatment for all injured pets."
			if inventory.medic_level()>0: action = "Manage pet"
	var c := top+Vector2(630,0)
	if depth or pieces:
		for i in 6:
			management.collection.gem(self,Progress.MEDIC,c+Vector2((i-2.5)*54,224),6,inventory.quest_done("into_depths"))
	else:
		FriendArt.medic(self,c+Vector2(0,262),4,nest_time)
	label(title,c+Vector2(0,303),22)
	label(progress,c+Vector2(0,340),23,GREEN if paid else GOLD)
	label(hint,c+Vector2(0,390),18,CREAM)
	journal_line(("Earned" if paid else "Reward")+"  ·  "+reward,top+Vector2(348,476),GREEN if paid else GOLD,18)
	if not paid: shop_choice(quest_action(),action,true)

func draw_bar() -> void:
	panel(bar_rect(),FILL,Color("d29c65"))
	for i in Progress.SLOT_COUNT:
		var r := slot_rect(i)
		var current := i == inventory.selected
		var item := inventory.slots[i]
		var frame := GOLD if current else Color("79584e")
		if dragging and i == slot_at(drag_at):
			frame = GREEN
		draw_rect(r,Color("744332") if current else Color("403043"))
		draw_rect(r,frame,false,4 if current else 2)
		draw_line(r.position+Vector2(5,5),Vector2(r.end.x-5,r.position.y+5),Color("ffffff22"),2)
		if current:
			var top := Vector2(r.get_center().x,r.position.y-5)
			draw_colored_polygon(PackedVector2Array([top,top-Vector2(9,9),top+Vector2(9,-9)]),GOLD)
		label(str(i+1),r.position+Vector2(12,13),14,GOLD if current else Color("cca98e"))
		if item.is_empty():
			continue
		Art.icon(self,item,r.get_center(),minf(3.0,floorf(r.size.x/22)))
		var qty := str(inventory.counts[item])
		var at := r.end-Vector2(15+5*(qty.length()-1),16)
		var font := ThemeDB.fallback_font
		var width := font.get_string_size(qty,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
		draw_string_outline(font,(at+Vector2(-width/2,7)).round(),qty,HORIZONTAL_ALIGNMENT_LEFT,-1,20,5,DARK)
		label(qty,at,20)
	if dragging:
		Art.icon(self,inventory.slots[pressed_slot],drag_at-Vector2(0,28),3)

func coin(at: Vector2) -> void:
	draw_circle(at+Vector2(0,2),14,Color("9f532a"))
	draw_circle(at,14,Color("ffdc6b"))
	draw_circle(at,10,Color("e59431"))
	draw_rect(Rect2(at-Vector2(2,7),Vector2(5,14)),Color("ffe679"))
	draw_rect(Rect2(at-Vector2(9,10),Vector2(5,4)),CREAM)

func draw_wallet() -> void:
	var box := wallet()
	panel(box)
	var pt := box.get_center()
	coin(pt-Vector2(77,0))
	label("%d Gold" % inventory.gold(),pt-Vector2(19,0),19,GOLD)
	draw_line(pt+Vector2(31,-15),pt+Vector2(31,15),Color("926146"),2)
	label("Gear",pt+Vector2(66,0),19)

func draw_gear() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bbd"))
	var box := gear_area()
	panel(box)
	var top := box.position
	label("Gear",top+Vector2(115,40),29)
	coin(top+Vector2(713,40))
	label("%d Gold" % inventory.gold(),top+Vector2(793,40),23,GOLD)
	panel(close_button(),Color("60333b"))
	label("×",close_button().get_center(),29)
	draw_line(top+Vector2(22,74),top+Vector2(946,74),Color("76544c"),2)
	label("Equipment",top+Vector2(248,94),20,GOLD)
	label("Armor",top+Vector2(720,94),20,GOLD)
	var summary := Rect2(top+Vector2(22,295),Vector2(452,80))
	panel(summary,Color("302d40"),Color("786056"))
	label("Attack   %d" % inventory.power(Progress.SWORD),summary.position+Vector2(113,40),22,GOLD)
	label("Defense   %d" % inventory.defense(),summary.position+Vector2(339,40),22,GREEN)
	draw_line(summary.position+Vector2(226,15),summary.position+Vector2(226,65),Color("786056"),2)
	for i in Progress.GEAR.size():
		var row := gear_row(i)
		var item: String = Progress.GEAR[i]
		var level := int(inventory.levels[item])
		var power := inventory.power(item)
		var next := Economy.power(item,level+1)
		var limited := inventory.at_limit(item)
		var cost := inventory.price(item)
		var can_buy := inventory.gold() >= cost and not limited
		var button := buy_button(i)
		var name_pos := row.position+Vector2(68,32)
		panel(row,Color("403043"),GOLD if confirming == item else Color("775559"))
		Art.icon(self,item,row.position+Vector2(33,40),3.0)
		draw_string(ThemeDB.fallback_font,name_pos,"%s   ·   Lv. %d" % [Progress.NAMES[item],level],HORIZONTAL_ALIGNMENT_LEFT,-1,18,CREAM)
		var stat := str(power) if limited else "%d → %d" % [power,next]
		stat += " attack" if item == Progress.SWORD else " defense"
		draw_string(ThemeDB.fallback_font,name_pos+Vector2(0,27),stat,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("dfc2ad"))
		panel(button,Color("275c54") if can_buy else DARK,GOLD if can_buy else Color("82655e"))
		if limited:
			label("Max effect",button.get_center(),19)
		else:
			label("Confirm" if confirming == item else "Upgrade",button.get_center()-Vector2(0,11),19)
			label("%d Gold" % cost,button.get_center()+Vector2(0,12),17,GOLD if can_buy else Color("ceaba0"))
	var footer := feedback if feedback != "" else "All armor pieces are equipped automatically"
	label(footer,top+Vector2(484,500),19,GOLD)

func draw_controls() -> void:
	if manual:
		draw_circle(base(),82,Color("292134aa"))
		draw_arc(base(),82,0,TAU,64,CREAM,3)
		draw_circle(base()+stick*51,34,Color("ffda95db"))
		draw_circle(use_pos(),67,DARK)
		draw_circle(use_pos(),62,Color("275c54"))
		draw_arc(use_pos(),61,0,TAU,64,GOLD,4)
		label(action,use_pos(),23)

func _draw() -> void:
	if inventory == null:
		return
	draw_journal()
	draw_clock()
	management.draw_button()
	if inventory.in_inn:
		shop_choice(management.inn.exit_box(self),"Exit",false)
	draw_bar()
	draw_wallet()
	var message := message_area()
	panel(message)
	var title: String = "Pet Center" if inventory.in_center else ("Home" if inventory.indoors else Progress.NAMES[inventory.held()])
	if inventory.in_inn: title = "Inn Lv. %d" % inventory.inn.level
	label(title,message.get_center()-Vector2(0,13),21,GOLD)
	var font := ThemeDB.fallback_font
	var px := 19
	while px > 12 and font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > message.size.x-20:
		px -= 1
	label(hint,message.get_center()+Vector2(0,13),px)
	var mode := switch_area()
	panel(mode)
	label("Joystick" if manual else "Tap to Move",mode.get_center()+Vector2(-18,0),21)
	var cog := mode.end - Vector2(32,33)
	for i in 8:
		var ray := Vector2.from_angle(i*PI/4)
		draw_line(cog+ray*9,cog+ray*14,GOLD,5)
	draw_arc(cog,8,0,TAU,24,GOLD,5)
	draw_controls()
	menu_drawing = true
	if settings:
		draw_rect(Rect2(Vector2.ZERO,size),Color("130f20a0"))
		panel(Rect2(size/2-Vector2(220,145),Vector2(440,290)))
		label("Controls",size/2-Vector2(0,94),30)
		for i in 2:
			var selected := (i==1)==manual
			panel(option(i),Color("266052") if selected else DARK,GOLD if selected else Color("877164"))
			label("Tap to Move" if i==0 else "Joystick",option(i).get_center(),23)
	if gear_open:
		draw_gear()
	if shop_open:
		draw_shop()
	if inventory.tasks_open:
		draw_quests()
	if nest_open:
		draw_nest()
	if management.page!="":
		menu_drawing = management.page!="dungeon"
		management.draw()
	if sleep_prompt:
		draw_sleep()
	menu_drawing = false
	if fade>0:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.04,0.025,0.09,sin(PI*fade)))

func show_shop(value: bool) -> void:
	shop_open = value
	shop_page = ShopPage.BUY
	quantities.fill(1)
	confirming = ""
	feedback = ""
	reset_inputs()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func shop_choice(box: Rect2, title: String, selected: bool) -> void:
	if menu_drawing:
		management.expedition.button(self,box,title.replace("<","‹").replace(">","›"),selected)
		return
	panel(box,GOLD if selected else DARK,GOLD if selected else Color("786276"))
	label(title,box.get_center(),21,DARK if selected else CREAM)

func shop_tab(i: int) -> Rect2:
	return Rect2(gear_area().position+Vector2(222+151*i,13),Vector2(141,56))

func market_card(i: int) -> Rect2:
	var row := 2 if i==4 else i%2
	return nest_rect(24,94+132*row,920,118)

func market_button(i: int) -> Rect2:
	return Rect2(market_card(i).position+Vector2(718,24),Vector2(182,70))

func quantity_button(i: int,j: int) -> Rect2:
	return Rect2(market_card(i).position+Vector2([416,550,622][j],28),Vector2(72 if j==2 else 62,62))

func shop_items() -> Array:
	return [0,1,4] if shop_page==ShopPage.BUY else [2,3]

func unit_price(i: int) -> int:
	var item: String = GOODS[i]
	return Economy.SELL[item] if Economy.SELL.has(item) else Economy.BUY[item]

func quantity_limit(i: int) -> int:
	if i in [2,3]:
		return inventory.counts[GOODS[i]]
	if i==0 and inventory.rescue_seed():
		return 1
	return floori(float(inventory.gold()) / unit_price(i))

func shop_quantity(i: int) -> int:
	# Keep the price of one seed visible even when the wallet is empty.
	return mini(quantities[i],maxi(0 if i in [2,3] else 1,quantity_limit(i)))

func change_quantity(i: int,j: int) -> void:
	var limit := quantity_limit(i)
	var qty := shop_quantity(i)
	if limit == 0:
		feedback = "No crops to sell" if i in [2,3] else "Not enough Gold"
		return
	match j:
		0: quantities[i] = maxi(1,qty-1)
		1: quantities[i] = mini(limit,qty+1)
		2: quantities[i] = limit if i in [2,3] else mini(limit,qty+5)

func shop_press(pos: Vector2) -> void:
	if not gear_area().has_point(pos) or close_button().has_point(pos):
		show_shop(false)
		return
	feedback = ""
	queue_redraw()
	for tab in ShopPage.size():
		if shop_tab(tab).has_point(pos):
			shop_page = tab as ShopPage
			return
	for i in shop_items():
		for j in 3:
			if quantity_button(i,j).has_point(pos):
				change_quantity(i,j)
				return
		if not market_button(i).has_point(pos):
			continue
		var item: String = GOODS[i]
		var qty := shop_quantity(i)
		var free: bool = i==0 and inventory.rescue_seed()
		if qty==0:
			feedback = "No crops to sell"
		elif not free and i not in [2,3] and inventory.gold()<unit_price(i)*qty:
			feedback = "Not enough Gold"
		else:
			var before := int(inventory.counts[item])
			feedback = inventory.trade(item,qty,free)
			if before!=inventory.counts[item]:
				quantities[i] = 1
				# Never silently increase an order again after a balance change.
				for seed in [0,1,4]:
					quantities[seed] = shop_quantity(seed)
				traded.emit()
		return

func draw_quantity(i: int) -> void:
	var qty := shop_quantity(i)
	var limit := quantity_limit(i)
	var r := market_card(i)
	label(str(qty),r.position+Vector2(514,59),23 if qty<1000 else 16)
	for j in 3:
		var btn := quantity_button(i,j)
		var enabled := qty>1 if j==0 else qty<limit
		var text := ["−","+","All" if i in [2,3] else "+5"]
		panel(btn,DARK,Color("a48a77") if enabled else Color("574759"))
		label(text[j],btn.get_center(),28 if j<2 else 20,CREAM if enabled else Color("998799"))

func draw_market_header(title: String) -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bbd"))
	panel(gear_area())
	var top := gear_area().position
	journal_line(title,top+Vector2(32,51),CREAM,29)
	coin(top+Vector2(709,40))
	label("%d Gold" % inventory.gold(),top+Vector2(793,40),23,GOLD)
	panel(close_button(),Color("60333b"))
	label("×",close_button().get_center(),29)

func draw_shop() -> void:
	draw_market_header("Shop")
	shop_choice(shop_tab(0),"Buy",shop_page==ShopPage.BUY)
	shop_choice(shop_tab(1),"Sell",shop_page==ShopPage.SELL)
	for i in shop_items():
		var item: String = GOODS[i]
		var r := market_card(i)
		var sale := Economy.SELL.has(item)
		var stock := int(inventory.counts[item])
		var qty := shop_quantity(i)
		var free: bool = i==0 and inventory.rescue_seed()
		var unit := 0 if free else unit_price(i)
		var enabled := qty>0 and (stock>=qty if sale else inventory.gold()>=unit*qty)
		panel(r,Color("403043"),Color("79584e"))
		Art.icon(self,item,r.position+Vector2(50,59),4)
		var pt := r.position+Vector2(98,52)
		journal_line(Progress.NAMES[item],pt,CREAM,21)
		journal_line("Owned  %d" % stock,pt+Vector2(0,28),Color("e2c7b2"),18)
		journal_line("Free seed" if free else "%d Gold each" % unit,r.position+Vector2(282,66),GOLD,19)
		draw_quantity(i)
		var btn := market_button(i)
		panel(btn,(Color("79432b") if sale else Color("236153")) if enabled else DARK,GOLD if enabled else Color("82655e"))
		var verb := "Sell" if sale else "Buy"
		var caption := "%s  ·  %d Gold" % [verb,unit*qty]
		if free:
			caption = "Free seed"
		elif qty==0:
			caption = "No stock"
		label(caption,btn.get_center(),20 if caption.length()<16 else 17,CREAM if enabled else Color("c3afaa"))
	if feedback:
		label(feedback,gear_area().position+Vector2(484,508),18,GOLD)

func nest_rect(x: float,y: float,w: float,h: float) -> Rect2:
	return Rect2(gear_area().position+Vector2(x,y),Vector2(w,h))

func egg_button(i: int) -> Rect2:
	return nest_rect(38+(i%2)*212,159+floori(i/2.0)*67,206,61)

func pets_link() -> Rect2:
	return nest_rect(564,424,304,60)

func nest_dungeon_link() -> Rect2:
	return nest_rect(685,15,182,51)

func show_nest(value: bool, kind: String="", from_dungeon: bool=false) -> void:
	nest_from_dungeon = value and from_dungeon
	if value:
		nest_requested.emit()
	nest_open = value
	confirming = ""
	preview_kind = kind if kind!="" else Progress.EGGS[0]
	reset_inputs()
	feedback = ""
	reveal = 0
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func _process(delta: float) -> void:
	if inventory==null:
		return
	if fade>0:
		var prev := fade
		fade = maxf(0,fade-delta/1.25)
		if prev>0.5 and fade<=0.5:
			sleep_requested.emit()
		if fade==0:
			get_parent().get_parent().set_physics_process(true)
		queue_redraw()
	nest_time += delta
	reveal = maxf(0,reveal-delta)
	var left := inventory.hatch_left(Time.get_unix_time_from_system())
	if left != last_timer or nest_open or management.page!="":
		last_timer = left
		queue_redraw()

func nest_do(action_name: String, value: String="") -> void:
	var count: int = inventory.nest.pets.size()
	confirming = ""
	feedback = inventory.nest_action(action_name,value)
	if feedback.is_empty():
		if inventory.nest.pets.size()>count:
			feedback = "Welcome, %s!" % inventory.companion().name
			reveal = 1.1
			preview_kind = inventory.companion().kind
		elif action_name=="start":
			feedback = ""
		traded.emit()
	queue_redraw()

func nest_press(pos: Vector2) -> void:
	if close_button().has_point(pos) or not gear_area().has_point(pos):
		show_nest(false)
		return
	if nest_from_dungeon and nest_dungeon_link().has_point(pos):
		show_nest(false)
		management.open("dungeon")
		return
	if pets_link().has_point(pos):
		show_nest(false)
		management.open("pets")
		return
	if nest_rect(564,368,304,44).has_point(pos):
		if dungeon_egg_offer():
			select_egg(preview_kind)
		else:
			show_nest(false)
			center_requested.emit()
		return
	for i in Progress.EGGS.size():
		if egg_button(i).has_point(pos):
			select_egg(Progress.EGGS[i])
			return

func dungeon_egg_offer() -> bool:
	return nest_from_dungeon and preview_kind in Progress.Battle.TEAM and inventory.pet_index(preview_kind)<0 and not inventory.pending_egg(preview_kind)

func select_egg(kind: String) -> void:
	preview_kind = kind
	reveal = 0
	if inventory.pet_index(kind)>=0 or inventory.pending_egg(kind):
		confirming = ""
		feedback = ""
	elif confirming==kind or inventory.gold()<Economy.UNLOCK[kind]:
		nest_do("start",kind)
	else:
		confirming = kind
		feedback = "Unlock %s for %d Gold?" % [Progress.SPECIES[kind],Economy.UNLOCK[kind]]
	queue_redraw()

func draw_nest() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bbd"))
	panel(gear_area())
	var top := gear_area().position
	journal_line("Egg shop",top+Vector2(36,54),CREAM,31)
	label(feedback if feedback!="" else "%d Gold" % inventory.gold(),top+Vector2(451,42),19,GOLD)
	if nest_from_dungeon:
		shop_choice(nest_dungeon_link(),"Dungeon",not dungeon_egg_offer())
	panel(close_button(),Color("60333b"))
	label("×",close_button().get_center(),29)
	for i in 2:
		panel(nest_rect(22+474*i,84,450,422),Color("403043"),Color("79584e"))
	label("Incubators  %d / 5    ·    Queue  %d" % [inventory.nest.pods.size(),inventory.nest.basket.size()],top+Vector2(244,113),20,GOLD)
	var seconds := inventory.incubation_time()
	label("First hatch is instant" if seconds==0 else "Auto hatch  ·  %ds" % seconds,top+Vector2(244,142),16)
	for i in Progress.EGGS.size():
		var kind: String = Progress.EGGS[i]
		var owned := inventory.pet_index(kind)>=0
		var box := egg_button(i)
		panel(box,Color("22594f") if owned else DARK,GOLD if preview_kind==kind else (GREEN if owned else Color("796476")))
		Art.icon(self,kind,box.position+Vector2(23,30),2)
		journal_line(Progress.SPECIES[kind],box.position+Vector2(46,22),CREAM,16)
		journal_line(Progress.JOBS[kind],box.position+Vector2(46,46),GOLD,14)
		var cost: int = Economy.UNLOCK[kind]
		var caption := "Owned" if owned else ("Confirm" if confirming==kind else "Unlock")
		var pod: Dictionary = inventory.pod_for(kind)
		if not pod.is_empty():
			caption = "%ds" % maxi(0,ceili(pod.ready-Time.get_unix_time_from_system()))
		elif inventory.nest.basket.has(kind): caption = "Queued"
		elif not owned:
			label("%d G" % cost,box.position+Vector2(168,41),15,GOLD)
		label(caption,box.position+Vector2(168,30 if owned or inventory.pending_egg(kind) else 17),15,GREEN if owned else GOLD)
	var kind: String = preview_kind
	var center := top+Vector2(717,0)
	label(Progress.SPECIES[kind],center+Vector2(0,132),27,GOLD)
	var bounce := sin(reveal*PI*3)*reveal*10
	if reveal>0.78:
		Art.icon(self,kind,center+Vector2(bounce,232),6)
	else:
		FriendArt.portrait(self,kind,center+Vector2(0,293-absf(bounce)),5,nest_time)
	if reveal>0:
		for i in 9:
			var at := center+Vector2(0,236)+Vector2.from_angle(i*TAU/9.0)*(97-40*reveal)
			draw_rect(Rect2(at,Vector2.ONE*5*reveal),GOLD)
	label(Progress.JOBS[kind],center+Vector2(0,319),21,GREEN)
	var hint := "Starts work automatically when fed"
	if kind==Progress.CUB: hint = "6 AM auto-feed  ·  Buys missing food for %d G each" % Economy.BUY[Progress.FOOD]
	if kind in Progress.Battle.TEAM:
		hint = "Feed in Pets, then send from Dungeon"
		if nest_from_dungeon: hint = "Return to Dungeon to feed your pet."
		if dungeon_egg_offer(): hint = "Hatches instantly" if seconds==0 else "Hatches automatically in the Pet Center"
	label(hint,center+Vector2(0,348),17)
	var offer := "Pet Center"
	if dungeon_egg_offer():
		offer = ("Confirm" if confirming==kind else "Buy egg")+"  ·  %d Gold" % Economy.UNLOCK[kind]
	shop_choice(nest_rect(564,368,304,44),offer,dungeon_egg_offer())
	shop_choice(pets_link(),"Open Pets",false)

func clock_area() -> Rect2:
	return Rect2(task_header().position+Vector2(209,0),Vector2(171,64))

func draw_clock() -> void:
	var r := clock_area()
	panel(r)
	var at := r.position+Vector2(31,32)
	var hour := floori(time_minutes/60.0)
	if hour>=6 and hour<19:
		for i in 8:
			var ray := Vector2.from_angle(i*PI/4)
			draw_line(at+ray*14,at+ray*19,GOLD,3)
		draw_circle(at,11,Color("ffdb6c"))
	else:
		draw_circle(at,15,Color("c7e6ff"))
		draw_circle(at+Vector2(7,-5),13,Color("292134"))
		draw_rect(Rect2(at+Vector2(9,-9),Vector2(4,4)),GOLD)
	label("Day %d" % day,r.position+Vector2(108,18),17,GOLD)
	label("%d:%02d %s" % [(hour+11)%12+1,time_minutes%60,"AM" if hour<12 else "PM"],r.position+Vector2(108,43),20)

func sleep_area() -> Rect2:
	return Rect2(size/2-Vector2(252,112),Vector2(504,224))

func sleep_choice(i: int) -> Rect2:
	return Rect2(sleep_area().position+Vector2(26+233*i,127),Vector2(219,69))

func show_sleep(value: bool) -> void:
	sleep_prompt = value
	reset_inputs()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func begin_sleep() -> void:
	sleep_prompt = false
	fade = 1.0
	queue_redraw()

func draw_sleep() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bb0"))
	panel(sleep_area())
	label("Sleep until morning?",size/2-Vector2(0,63),28)
	label("Day %d   ·   6:00 AM" % (day+1),size/2-Vector2(0,20),21,GOLD)
	shop_choice(sleep_choice(0),"Stay awake",false)
	shop_choice(sleep_choice(1),"Sleep",true)
