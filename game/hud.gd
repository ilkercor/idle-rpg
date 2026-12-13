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
signal nest_requested
signal pet_opened
signal feed_requested
var buddy: Node2D
var ranger: Node2D
var pet_menu := false
var hearts := 0.0
const HEART_TIME := 1.35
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
var egg_tab := false
var quantities: Array[int] = [1,1,1,1]
const GOODS := ["sunroot_seed","berrybean_seed","sunroot","berrybean","dewbun_egg","cindercub_egg"]
var confirming := ""
var feedback := ""
var inset := Vector2(26,22)

var nest_open := false
var rename_box := LineEdit.new()
var nest_time := 0.0
var reveal := 0.0
var last_timer := -1

func _ready() -> void:
	rename_box.visible = false
	rename_box.max_length = 14
	rename_box.add_theme_font_size_override("font_size",22)
	rename_box.text_submitted.connect(func(_text): apply_name())
	add_child(rename_box)
	resized.connect(layout)
	layout()

func layout() -> void:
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
	var line := i - 2 if armor else (2 if Progress.GEAR[i] == Progress.SHIELD else i)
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
	if pet_menu and event is InputEventKey:
		if event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
			show_pet_menu(false)
		get_viewport().set_input_as_handled()
		return
	if nest_open and event is InputEventKey:
		if event.pressed and not event.echo and (event.keycode==KEY_ESCAPE or (event.keycode==KEY_N and not rename_box.visible)):
			if rename_box.visible:
				rename_box.hide()
				queue_redraw()
			else:
				show_nest(false)
		if not rename_box.visible:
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
	if pet_menu:
		var petting := pet_option(0).has_point(pos)
		var feeding := pet_option(1).has_point(pos)
		show_pet_menu(false)
		if petting:
			hearts = HEART_TIME
			buddy.emoting = true
			buddy.queue_redraw()
		elif feeding:
			feed_requested.emit()
	elif nest_open:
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
	elif nest_button().has_point(pos):
		show_nest(true)
	elif shop_button().has_point(pos):
		show_shop(true)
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
	elif buddy.visible and not inventory.companion().is_empty() and buddy_hit(pos):
		show_pet_menu(true)
	else:
		ground.emit(pos)

func drag_stick(pos: Vector2) -> void:
	stick = ((pos - base())/59.0).limit_length()
	queue_redraw()

func panel(r: Rect2, background: Color = FILL, border: Color = GOLD) -> void:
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
	elif current=="gear_up":
		progress = "%d/3" % inventory.gear_progress()
	label(progress,row+Vector2(61,0),20,GREEN if current=="" else GOLD)

func show_journal(value: bool) -> void:
	inventory.tasks_open = value
	quest_page = inventory.active_quest()
	if quest_page=="":
		quest_page = "gear_up"
	reset_inputs()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func quest_card(key: String) -> Rect2:
	var y := 142
	if inventory.income.has(key):
		y = 293 if key=="first_steps" else 376
	return Rect2(gear_area().position+Vector2(27,y),Vector2(273,70))

func quest_action() -> Rect2:
	return Rect2(gear_area().position+Vector2(691,438),Vector2(211,60))

func journal_press(pos: Vector2) -> void:
	if close_button().has_point(pos) or not gear_area().has_point(pos):
		show_journal(false)
		return
	for key in Progress.QUEST_NAMES:
		if (inventory.income.has(key) or inventory.active_quest()==key) and quest_card(key).has_point(pos):
			quest_page = key
			queue_redraw()
			return
	if quest_page==inventory.active_quest() and quest_action().has_point(pos):
		show_journal(false)
		if quest_page=="gear_up":
			show_gear(true)

func journal_line(text: String, point: Vector2, ink: Color = CREAM, px: int = 21) -> void:
	draw_string(ThemeDB.fallback_font,point,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)

func draw_quests() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bbd"))
	panel(gear_area())
	var top := gear_area().position
	journal_line("Quests",top+Vector2(32,54),CREAM,32)
	panel(close_button(),Color("60333b"))
	label("×",close_button().get_center(),29)
	journal_line("Active",top+Vector2(32,123),GOLD)
	journal_line("Completed",top+Vector2(32,274),GREEN)
	if inventory.active_quest()=="":
		journal_line("All caught up!",top+Vector2(32,183),CREAM,19)
	if not inventory.income.has("first_steps"):
		journal_line("No completed quests yet",top+Vector2(32,332),CREAM,18)
	for key in Progress.QUEST_NAMES:
		if inventory.income.has(key) or inventory.active_quest()==key:
			shop_choice(quest_card(key),Progress.QUEST_NAMES[key],quest_page==key)
	var gear := quest_page=="gear_up"
	var paid := inventory.income.has(quest_page)
	panel(Rect2(top+Vector2(325,88),Vector2(610,425)),Color("403043"),Color("79584e"))
	journal_line(Progress.QUEST_NAMES[quest_page],top+Vector2(355,139),CREAM,28)
	journal_line("Upgrade your equipment in Gear." if gear else "Plant and harvest both crops.",top+Vector2(355,174),CREAM,19)
	for i in (Progress.TARGETS.size() if gear else Progress.TASKS.size()):
		var point := top+Vector2(379,218+i*55)
		var done: bool
		var title: String
		var detail := ""
		if gear:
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
	if gear and not paid:
		journal_line("Sell crops in the Shop for more Gold.",top+Vector2(355,400),Color("dfc2ad"),18)
	var amount := int(inventory.income.get(quest_page,Economy.REWARDS[quest_page]))
	journal_line(("Earned" if paid else "Reward")+"  ·  %d Gold" % amount,top+Vector2(355,476),GREEN if paid else GOLD)
	if not paid:
		panel(quest_action(),Color("275c54"))
		label("Open Gear" if gear else "Back to farm",quest_action().get_center(),21)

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
	var summary := Rect2(top+Vector2(22,385),Vector2(452,80))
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
		match item:
			Progress.CAN:
				stat = (str(power)+"%" if limited else "%d%% → %d%%" % [power,next]) + " less time"
			Progress.SWORD: stat += " attack"
			_: stat += " defense"
		draw_string(ThemeDB.fallback_font,name_pos+Vector2(0,27),stat,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("dfc2ad"))
		panel(button,Color("275c54") if can_buy else DARK,GOLD if can_buy else Color("82655e"))
		if limited:
			label("Max effect",button.get_center(),19)
		else:
			label("Confirm" if confirming == item else "Upgrade",button.get_center()-Vector2(0,11),19)
			label("%d Gold" % cost,button.get_center()+Vector2(0,12),17,GOLD if can_buy else Color("ceaba0"))
	var footer := feedback if feedback != "" else "All armor pieces are equipped automatically"
	label(footer,top+Vector2(484,500),19,GOLD)

func _draw() -> void:
	if inventory == null:
		return
	if hearts>0:
		draw_hearts()
	draw_journal()
	draw_clock()
	draw_nest_button()
	draw_bar()
	draw_wallet()
	panel(shop_button(),Color("275c54"))
	label("Shop",shop_button().get_center(),22)
	var message := message_area()
	panel(message)
	var title: String = "Home" if inventory.indoors else Progress.NAMES[inventory.held()]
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
	if manual:
		draw_circle(base(),82,Color("292134aa"))
		draw_arc(base(),82,0,TAU,64,CREAM,3)
		draw_circle(base()+stick*51,34,Color("ffda95db"))
		draw_circle(use_pos(),67,DARK)
		draw_circle(use_pos(),62,Color("275c54"))
		draw_arc(use_pos(),61,0,TAU,64,GOLD,4)
		label(action,use_pos(),23)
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
	if pet_menu:
		draw_pet_menu()
	if sleep_prompt:
		draw_sleep()
	if fade>0:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.04,0.025,0.09,sin(PI*fade)))

func shop_button() -> Rect2:
	return Rect2(wallet().position+Vector2(80,61),Vector2(128,56))

func show_shop(value: bool) -> void:
	shop_open = value
	egg_tab = false
	quantities.fill(1)
	confirming = ""
	feedback = ""
	reset_inputs()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func shop_choice(box: Rect2, title: String, selected: bool) -> void:
	panel(box,GOLD if selected else DARK,GOLD if selected else Color("786276"))
	label(title,box.get_center(),21,DARK if selected else CREAM)

func shop_tab(i: int) -> Rect2:
	return Rect2(gear_area().position+Vector2(338+151*i,13),Vector2(141,56))

func market_card(i: int) -> Rect2:
	var x := 22 if i < 2 or i == 4 else 490
	var y := 122 + 185 * (i%2) if i<4 else 155
	return Rect2(gear_area().position+Vector2(x,y),Vector2(456,173 if i<4 else 262))

func market_button(i: int) -> Rect2:
	var r := market_card(i)
	if i>=4:
		return Rect2(r.position+Vector2(44,166),Vector2(368,70))
	return Rect2(r.position+Vector2(286,89),Vector2(155,69))

func quantity_button(i: int,j: int) -> Rect2:
	return Rect2(market_card(i).position+Vector2([14,136,202][j],93),Vector2(65 if j==2 else 58,61))

func shop_items() -> Array:
	return [4,5] if egg_tab else [0,1,2,3]

func unit_price(i: int) -> int:
	var item: String = GOODS[i]
	return Economy.SELL[item] if Economy.SELL.has(item) else Economy.BUY[item]

func quantity_limit(i: int) -> int:
	if i>=2:
		return inventory.counts[GOODS[i]]
	if i==0 and inventory.rescue_seed():
		return 1
	return floori(float(inventory.gold()) / unit_price(i))

func shop_quantity(i: int) -> int:
	if i>=4:
		return 1
	# Keep the price of one seed visible even when the wallet is empty.
	return mini(quantities[i],maxi(1 if i<2 else 0,quantity_limit(i)))

func change_quantity(i: int,j: int) -> void:
	var limit := quantity_limit(i)
	var qty := shop_quantity(i)
	if limit == 0:
		feedback = "No crops to sell" if i>=2 else "Not enough Gold"
		return
	match j:
		0: quantities[i] = maxi(1,qty-1)
		1: quantities[i] = mini(limit,qty+1)
		2: quantities[i] = limit if i>=2 else mini(limit,qty+5)

func shop_press(pos: Vector2) -> void:
	if not gear_area().has_point(pos) or close_button().has_point(pos):
		show_shop(false)
		return
	var previous := confirming
	confirming = ""
	feedback = ""
	queue_redraw()
	for tab in 2:
		if shop_tab(tab).has_point(pos):
			egg_tab = tab == 1
			return
	if egg_tab and nest_rect(342,429,284,54).has_point(pos):
		show_shop(false)
		show_nest(true)
		return
	for i in shop_items():
		if i<4:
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
		elif egg_tab and previous!=item:
			confirming = item
			feedback = "Buy this egg for your nest?"
		else:
			var before := int(inventory.counts[item])
			feedback = inventory.trade(item,qty,free)
			if before!=inventory.counts[item]:
				if i<4:
					quantities[i] = 1
				# Never silently increase an order again after a balance change.
				for seed in 2:
					quantities[seed] = shop_quantity(seed)
				traded.emit()
		return

func draw_quantity(i: int) -> void:
	var qty := shop_quantity(i)
	var limit := quantity_limit(i)
	var r := market_card(i)
	label(str(qty),r.position+Vector2(104,123),23 if qty<1000 else 16)
	for j in 3:
		var btn := quantity_button(i,j)
		var enabled := qty>1 if j==0 else qty<limit
		var text := ["−","+","All" if i>=2 else "+5"]
		panel(btn,DARK,Color("a48a77") if enabled else Color("574759"))
		label(text[j],btn.get_center(),28 if j<2 else 20,CREAM if enabled else Color("998799"))

func draw_shop() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bbd"))
	panel(gear_area())
	var top := gear_area().position
	label("Farm Shop",top+Vector2(115,40),29)
	coin(top+Vector2(709,40))
	label("%d Gold" % inventory.gold(),top+Vector2(793,40),23,GOLD)
	panel(close_button(),Color("60333b"))
	label("×",close_button().get_center(),29)
	shop_choice(shop_tab(0),"Farm",not egg_tab)
	shop_choice(shop_tab(1),"Eggs",egg_tab)
	if not egg_tab:
		label("Buy seeds",top+Vector2(250,96),22,GREEN)
		label("Sell crops",top+Vector2(718,96),22,GOLD)
	for i in shop_items():
		var item: String = GOODS[i]
		var r := market_card(i)
		var sale := Economy.SELL.has(item)
		var stock := int(inventory.counts[item])
		var qty := shop_quantity(i)
		var free: bool = i==0 and inventory.rescue_seed()
		var unit := 0 if free else unit_price(i)
		var enabled := qty>0 and (stock>=qty if sale else inventory.gold()>=unit*qty)
		panel(r,Color("403043"),GOLD if confirming==item else Color("79584e"))
		Art.icon(self,item,r.position+(Vector2(99,83) if egg_tab else Vector2(47,43)),7 if egg_tab else 4)
		var pt := r.position+(Vector2(185,62) if egg_tab else Vector2(88,37))
		journal_line(Progress.NAMES[item],pt,CREAM,21)
		journal_line("Owned  %d" % stock,pt+Vector2(0,28),Color("e2c7b2"),18)
		var price_at := pt+Vector2(0,57) if egg_tab else r.position+Vector2(300,50)
		journal_line("Free seed" if free else "%d Gold each" % unit,price_at,GOLD,19)
		if egg_tab:
			journal_line("Watering boost" if i==4 else "Faster hatching",pt+Vector2(0,85),GREEN,17)
		else:
			draw_quantity(i)
		var btn := market_button(i)
		panel(btn,(Color("79432b") if sale else Color("236153")) if enabled else DARK,GOLD if enabled else Color("82655e"))
		var verb := "Sell" if sale else "Buy"
		if confirming==item:
			verb = "Confirm"
		var caption := "%s %d" % [verb,qty]
		var total := ("+" if sale else "−")+str(unit*qty)+" Gold"
		if free:
			caption = "Get 1 seed"
			total = "Free"
		elif qty==0:
			caption = "No stock"
			total = ""
		label(caption,btn.get_center()-Vector2(0,12 if total else 0),20,CREAM if enabled else Color("c3afaa"))
		if total:
			label(total,btn.get_center()+Vector2(0,13),19,GOLD if enabled else Color("c3afaa"))
	if egg_tab:
		shop_choice(nest_rect(342,429,284,54),"Open Nest",false)
	var tip := "Purchased eggs are stored in your inventory." if egg_tab else "All selects your full stock. Tap Sell to complete the sale."
	label(feedback if feedback!="" else tip,top+Vector2(484,508),18,GOLD if feedback else CREAM)

func nest_button() -> Rect2:
	return Rect2(inset+Vector2(0,73),Vector2(198,59))

func nest_rect(x: float,y: float,w: float,h: float) -> Rect2:
	return Rect2(gear_area().position+Vector2(x,y),Vector2(w,h))

func egg_button(i: int) -> Rect2:
	return nest_rect(46,168+i*119,390,103)

func hatch_button() -> Rect2:
	return nest_rect(72,330,340,64)

func feed_button() -> Rect2:
	return nest_rect(524,374,386,64)

func name_button() -> Rect2:
	return nest_rect(605,284,224,53)

func browse_button(i: int) -> Rect2:
	return nest_rect(520+332*i,189,62,60)

func shop_link() -> Rect2:
	return nest_rect(46,425,390,57)

func show_nest(value: bool) -> void:
	if value:
		nest_requested.emit()
	nest_open = value
	rename_box.hide()
	reset_inputs()
	feedback = ""
	reveal = 0
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func _process(delta: float) -> void:
	if inventory==null:
		return
	if hearts>0:
		hearts = maxf(0,hearts-delta)
		if hearts==0:
			buddy.emoting = false
			buddy.queue_redraw()
		queue_redraw()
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
	if left != last_timer or nest_open:
		last_timer = left
		queue_redraw()

func nest_do(action_name: String, value: String="") -> void:
	var count: int = inventory.nest.pets.size()
	feedback = inventory.nest_action(action_name,value)
	if feedback.is_empty():
		if inventory.nest.pets.size()>count:
			feedback = "Welcome, %s!" % inventory.companion().name
			reveal = 1.1
		elif action_name=="feed":
			feedback = "%s grew up!" % inventory.companion().name
			reveal = 0.6
		elif action_name=="rename":
			rename_box.hide()
		traded.emit()
	queue_redraw()

func apply_name() -> void:
	if rename_box.visible:
		nest_do("rename",rename_box.text)

func nest_press(pos: Vector2) -> void:
	if close_button().has_point(pos) or not gear_area().has_point(pos):
		show_nest(false)
		return
	if rename_box.visible:
		if name_button().has_point(pos):
			apply_name()
		elif not rename_box.get_rect().has_point(pos):
			rename_box.hide()
		return
	if shop_link().has_point(pos):
		show_nest(false)
		show_shop(true)
		egg_tab = true
		return
	if inventory.nest.egg=="":
		for i in 2:
			if egg_button(i).has_point(pos):
				nest_do("start",Progress.EGGS[i])
				return
	elif hatch_button().has_point(pos):
		nest_do("hatch")
		return
	var pet := inventory.companion()
	if pet.is_empty():
		return
	if feed_button().has_point(pos) and not pet.grown:
		nest_do("feed")
	elif name_button().has_point(pos):
		rename_box.text = pet.name
		rename_box.position = nest_rect(572,214,290,56).position
		rename_box.size = Vector2(290,56)
		rename_box.show()
		rename_box.grab_focus()
		rename_box.select_all()
	elif inventory.nest.pets.size()>1:
		for i in 2:
			if browse_button(i).has_point(pos):
				nest_do("prev" if i==0 else "next")

func draw_nest_button() -> void:
	var btn := nest_button()
	var egg: String = inventory.nest.egg
	var title := "Nest"
	if egg!="":
		title = "Ready!" if last_timer<=0 else "Nest  %ds" % last_timer
	elif inventory.nest.gifts.size()>0:
		title = "Nest  ·  %d" % inventory.nest.gifts.size()
	panel(btn,FILL,GREEN if egg!="" and last_timer<=0 else GOLD)
	Art.icon(self,egg if egg!="" else Progress.EGGS[0],btn.position+Vector2(30,29),2.4)
	label(title,btn.get_center()+Vector2(19,0),21)

func draw_nest() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("120b1bbd"))
	panel(gear_area())
	var top := gear_area().position
	journal_line("Nest",top+Vector2(36,54),CREAM,31)
	label(feedback,top+Vector2(510,42),20,GOLD)
	panel(close_button(),Color("60333b"))
	label("×",close_button().get_center(),29)
	for i in 2:
		panel(nest_rect(22+474*i,84,450,422),Color("403043"),Color("79584e"))
	label("Incubator",top+Vector2(244,116),24,GOLD)
	var egg: String = inventory.nest.egg
	if egg=="":
		var seconds := inventory.incubation_time()
		label("First hatch is instant" if seconds==0 else "Hatch time  ·  %ds" % seconds,top+Vector2(244,145),17)
		for i in 2:
			var kind: String = Progress.EGGS[i]
			var stock := inventory.egg_stock(kind)
			var box := egg_button(i)
			panel(box,Color("22594f") if stock else DARK,GREEN if stock else Color("796476"))
			Art.icon(self,kind,box.position+Vector2(46,52),4.5)
			var verb := "Hatch" if seconds==0 else "Incubate"
			journal_line(("%s %s" % [verb,Progress.SPECIES[kind]]) if stock else Progress.NAMES[kind],box.position+Vector2(90,31),CREAM,20)
			var detail := "Free starter" if kind in inventory.nest.gifts else "In inventory"
			journal_line("%s  ·  %d available" % [detail,stock],box.position+Vector2(90,59),GOLD,17)
			journal_line("Sunroot  ·  Watering boost" if i==0 else "Berrybean  ·  Faster hatching",box.position+Vector2(90,84),CREAM,16)
	else:
		var left := inventory.hatch_left(Time.get_unix_time_from_system())
		Art.icon(self,egg,top+Vector2(244+sin(nest_time*8)*3,218),8)
		label(Progress.NAMES[egg],top+Vector2(244,303),20)
		shop_choice(hatch_button(),"Hatch now" if left==0 else "Ready in %ds" % left,left==0)
	shop_choice(shop_link(),"Egg shop",false)
	var pet := inventory.companion()
	var center := top+Vector2(717,0)
	if pet.is_empty():
		label("Your companion",center+Vector2(0,116),24,GOLD)
		FriendArt.portrait(self,Progress.EGGS[0],center+Vector2(0,264),5,nest_time)
		label("Choose an egg to meet",center+Vector2(0,329),21)
		label("your first friend.",center+Vector2(0,359),21)
		return
	label("Companion   %d / %d" % [inventory.nest.active+1,inventory.nest.pets.size()],center+Vector2(0,116),23,GOLD)
	if inventory.nest.pets.size()>1:
		for i in 2:
			shop_choice(browse_button(i),"‹" if i==0 else "›",false)
	if not rename_box.visible:
		var bounce := sin(reveal*PI*3)*reveal*10
		if reveal>0.78:
			Art.icon(self,pet.kind,center+Vector2(bounce,196),6)
		else:
			FriendArt.portrait(self,pet.kind,center+Vector2(0,240-absf(bounce)),4.6 if pet.grown else 3.8,nest_time)
		if reveal>0:
			for i in 9:
				var at := center+Vector2(0,196)+Vector2.from_angle(i*TAU/9.0)*(97-40*reveal)
				draw_rect(Rect2(at,Vector2.ONE*5*reveal),GOLD)
		label(pet.name,center+Vector2(0,262),18 if pet.name.length()>10 else 22)
	shop_choice(name_button(),"Save name" if rename_box.visible else "Rename",rename_box.visible)
	var species: String = Progress.SPECIES[pet.kind]
	label(("Adult " if pet.grown else "Baby ")+species,center+Vector2(0,355),18)
	if not pet.grown:
		var food: String = Progress.FOOD[pet.kind]
		shop_choice(feed_button(),"Feed 1 %s   ·   Owned %d" % [Progress.NAMES[food],inventory.counts[food]],inventory.counts[food]>0)
	else:
		label("Helping on the farm",center+Vector2(0,403),21,GREEN)
	var bonus := "+%d points to watering" % Economy.DEWBUN_POINTS if pet.kind==Progress.EGGS[0] else "New eggs hatch %ds sooner" % Economy.WARMTH_SECONDS
	label(("Active  ·  " if pet.grown else "After feeding  ·  ")+bonus,center+Vector2(0,470),17,GOLD)

func buddy_point(height: float) -> Vector2:
	return buddy.get_global_transform_with_canvas() * Vector2(0,-height-buddy.hop)

func buddy_hit(pos: Vector2) -> bool:
	var center := buddy_point(26 if inventory.companion().grown else 20)
	return pos.distance_to(center)<=36 or (not inventory.companion().grown and not buddy.emoting and fmod(buddy.clock,8)<3 and pos.distance_to(buddy_point(65))<=22)

func show_pet_menu(value: bool) -> void:
	pet_menu = value
	reset_inputs()
	if value:
		pet_opened.emit()
	get_parent().get_parent().set_physics_process(not value)
	queue_redraw()

func pet_panel() -> Rect2:
	var anchor := buddy_point(0)
	var extent := Vector2(296,114)
	var y := anchor.y-213
	if y < inset.y+140:
		y = anchor.y+25
	var at := Vector2(anchor.x-148,y)
	return Rect2(at.clamp(inset,Vector2(size.x-inset.x,bar_rect().position.y-10)-extent),extent)

func pet_option(i: int) -> Rect2:
	return Rect2(pet_panel().position+Vector2(10+141*i,43),Vector2(135,61))

const PIXEL_HEART := [
	".###...###.",
	"#HHH#.#RRR#",
	"#HWWR#RRRR#",
	"#HWRRRRRRR#",
	"#RRRRRRRRD#",
	".#RRRRRRD#.",
	"..#RRRRD#..",
	"...#RRD#...",
	"....#D#....",
	".....#....."]
const HEART_INK := {"#":"64203d","H":"ff94af","R":"ff426c","D":"c72056","W":"fff4e3"}

func heart_icon(at: Vector2, px: float) -> void:
	FriendArt.pixels(self,PIXEL_HEART,HEART_INK,(at-Vector2(5.5,5)*px).round(),px)

func draw_hearts() -> void:
	var t := 1.0-hearts/HEART_TIME
	var px := (3.2+0.45*sin(t*PI*5))*smoothstep(0,0.12,t)*(1.0-smoothstep(0.75,1,t))
	var player := ranger.get_global_transform_with_canvas().origin
	var zoom := buddy.get_global_transform_with_canvas().get_scale().y
	var above := player-Vector2(0,121*zoom)
	var other := buddy_point(79 if inventory.companion().grown else 67)
	if above.distance_to(other)<42:
		above.x += 19
		other.x -= 19
	for pt in [above,other]:
		heart_icon(pt+Vector2(sin(t*TAU)*3,-t*34),px)

func draw_pet_menu() -> void:
	var pet := inventory.companion()
	var r := pet_panel()
	panel(r)
	label(pet.name,r.position+Vector2(148,23),19)
	var left := pet_option(0)
	var right := pet_option(1)
	panel(left,Color("813553"),Color("ff97ad"))
	heart_icon(left.get_center()-Vector2(28,0),2.5)
	label("Pet",left.get_center()+Vector2(18,0),21)
	var food: String = Progress.FOOD[pet.kind]
	var available: bool = not pet.grown and inventory.counts[food]>0
	panel(right,Color("275c54") if available else DARK,GREEN if available else Color("877164"))
	Art.icon(self,food,right.get_center()-Vector2(42,0),2)
	label("Feed",right.get_center()+Vector2(16,-10),19)
	label("Full" if pet.grown else "1 "+Progress.NAMES[food],right.get_center()+Vector2(16,12),14,GREEN if available else CREAM)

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
