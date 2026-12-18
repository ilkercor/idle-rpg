extends RefCounted
const Room = preload("res://inn_room.gd")
const Inn = preload("res://inn.gd")
const Art = preload("res://inn_pixels.gd")
const CARD := Color("453043")
const EDGE := Color("965e50")
const MUTED := Color("dbc4b5")
const OPTIONS := ["level","chef","waiter","cashier"]

var enter_after_restore := false

func open(h,at_door: bool=false) -> void:
	enter_after_restore = at_door
	h.management.open("inn")

func exit_box(h) -> Rect2:
	return Rect2(h.wallet().position+Vector2(80,61),Vector2(128,56))

func rate(data: Dictionary) -> String:
	return "%s Gold / hr" % str(snappedf(Inn.rate(data),0.1))

func service_hint(h) -> String:
	var data: Dictionary = h.inventory.inn
	if h.inventory.welcome_gold>0 and h.nest_time<6:
		return "Away earnings  +%d Gold" % h.inventory.welcome_gold
	return rate(data)

func button(ui,key: String) -> Rect2:
	if key=="restore": return ui.rect(274,415,420,72)
	return ui.rect(699,108+98*OPTIONS.find(key),208,62)

func press(ui,pos: Vector2) -> void:
	var s = ui.state
	var keys := ["restore"] if s.inn.level==0 else OPTIONS
	for key in keys:
		if not button(ui,key).has_point(pos): continue
		var cost := Inn.price(s.inn,key)
		if cost==0: return
		if cost>s.gold():
			ui.confirming = ""
			ui.notice = "Need %d more Gold" % (cost-s.gold())
			return
		if ui.confirming!=key:
			ui.notice = ""
			ui.confirming = key
			return
		ui.confirming = ""
		var now := Time.get_unix_time_from_system()
		if s.inn.level>0 and Inn.services(s.inn,now)>=1:
			ui.notice = "Waiting for checkout"
			return
		ui.notice = s.invest_inn(key,now)
		if ui.notice=="":
			ui.hud.traded.emit()
			if key=="restore":
				ui.close()
				if enter_after_restore: ui.hud.inn_enter.emit()
		return
	ui.confirming = ""
	ui.notice = ""

func action(ui,key: String) -> void:
	var h = ui.hud
	var amount := Inn.price(ui.state.inn,key)
	var caption := "%d Gold"%amount if amount else "MAX"
	if amount and (key=="restore" or ui.confirming==key):
		caption = ("Confirm" if ui.confirming==key else "Restore")+"  ·  "+caption
	h.shop_choice(button(ui,key),caption,amount>0 and ui.state.gold()>=amount)

func draw(ui,top: Vector2) -> void:
	var h = ui.hud
	var s = ui.state
	var data: Dictionary = s.inn
	if data.level==0:
		h.label("Your staff runs the inn, even while you are away.",top+Vector2(484,102),22)
		for i in 3:
			var at := top+Vector2(220+i*264,242)
			h.panel(Rect2(at-Vector2(119,108),Vector2(238,201)),CARD,EDGE)
			Art.staff(h,i,at,4,h.nest_time)
			h.label(Inn.NAMES[i],at+Vector2(0,29),23,h.GOLD)
			h.label(Inn.JOBS[i],at+Vector2(0,62),18,MUTED)
		h.label(ui.notice if ui.notice!="" else "1 table   ·   150 Gold / hr   ·   Up to 8 hours offline",top+Vector2(484,376),21,h.GREEN if ui.notice=="" else h.GOLD)
		action(ui,"restore")
		return
	for i in OPTIONS.size():
		var key: String = OPTIONS[i]
		var at := top+Vector2(0,139+98*i)
		var selected: bool = ui.confirming==key
		h.panel(Rect2(at+Vector2(31,-45),Vector2(904,90)),CARD,h.GOLD if selected else EDGE)
		if i==0:
			Art.sprite(h,"mug",Room.MUG,at+Vector2(53,-33),7)
		else:
			Art.staff(h,i-1,at+Vector2(83,34),3,h.nest_time)
		var title := "Inn" if i==0 else "%s  ·  %s"%[Inn.NAMES[i-1],Inn.JOBS[i-1]]
		h.journal_line("%s    Lv. %d"%[title,data[key]],at+Vector2(142,-5),h.GOLD,21)
		var next := Inn.preview(data,key)
		var detail := effect(data,key)
		if Inn.price(data,key)>0: detail += "   →   "+effect(next,key)
		h.journal_line(detail,at+Vector2(142,25),h.CREAM,18)
		action(ui,key)
	var hint := rate(data)+"   ·   Up to 8 hours offline"
	if ui.confirming in OPTIONS: hint = rate(data)+"   →   "+rate(Inn.preview(data,ui.confirming))
	h.label(ui.notice if ui.notice!="" else hint,top+Vector2(484,504),19,h.GOLD if ui.notice!="" else h.GREEN)

func effect(data: Dictionary,key: String) -> String:
	match key:
		"level": return "%d / 9 tables"%data.level
		"cashier": return "%d Gold per guest"%Inn.payout(data)
		"chef": return "%ds cooking"%Inn.seconds(data.chef)
	return "%ds service"%Inn.seconds(data.waiter)
