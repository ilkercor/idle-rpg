extends RefCounted

const Pet = preload("res://companion.gd")
const Battle = preload("res://expedition.gd")
const Progress = preload("res://progress.gd")
const Item = preload("res://item_art.gd")
const Economy = preload("res://economy.gd")
const Care = preload("res://care.gd")
const MUTED := Color("dfc6ba")
const EDGE := Color("916b73")
const CARD := Color("44334e")
var view := ""
var worker := ""
var target := ""
var note := ""
var confirm := false
var pending_heal := []
var pending_bulk := false

func enter(page: String) -> void:
	pending_heal = []
	pending_bulk = false
	view = page
	worker = ""
	target = ""
	note = ""
	confirm = false

func eggs(ui) -> Rect2: return ui.rect(34,452,147,56)
func shards(ui) -> Rect2: return ui.rect(191,452,155,56)
func action(ui) -> Rect2: return ui.rect(620,447,315,60)
func member(ui,i: int) -> Rect2: return ui.rect(28+174*(i%3),125+119*floori(i/3.0),164,110)
func recipe(ui,i: int) -> Rect2: return ui.rect(566+191*(i%2),125+97*floori(i/2.0),180,88)

func press(ui,pos: Vector2) -> void:
	var s: Progress = ui.state
	var now := Time.get_unix_time_from_system()
	if ui.rect(23,15,156,52).has_point(pos):
		ui.close()
		return
	if view=="ward":
		press_ward(ui,pos,now)
		return
	if view=="forge":
		if not s.nest.forge.is_empty():
			if action(ui).has_point(pos):
				if not confirm:
					confirm = true
				elif s.advance_center(now,true): ui.close()
				else: note = "Save failed"
			elif ui.rect(36,447,282,60).has_point(pos):
				ui.open("bag",s.pet_index(s.nest.forge.worker))
			return
		for i in 9:
			if not member(ui,i).has_point(pos): continue
			var key: String = (Battle.TEAM+Battle.SPECIAL)[i]
			note = availability(s,key,now)
			worker = key if note=="Ready" else ""
			if worker!="": note = ""
			return
		for i in 6:
			if not recipe(ui,i).has_point(pos): continue
			var key: String = Battle.SPECIAL[i]
			target = key if s.discovered(key) else ""
			note = "" if target!="" else "Find a "+Progress.SPECIES[key]+" shard in Dungeon first."
			return
		if action(ui).has_point(pos) and worker!="" and target!="":
			note = s.assign_forge(worker,target,now)
			if note=="": ui.close()
		return
	if view=="basket":
		if eggs(ui).has_point(pos):
			ui.close()
			ui.hud.show_nest(true)
		return
func availability(s: Progress,key: String,now: float) -> String:
	if s.pet_index(key)<0: return "Locked"
	if s.deployed(key): return "Away"
	if not s.patient(key,now).is_empty(): return "In care"
	return "Ready" if s.awake_worker(key,now)>=0 else "Hungry"

func timer(seconds: float) -> String:
	var left := maxi(0,ceili(seconds))
	return "%02d:%02d" % [floori(left/60.0),left%60]

func draw(ui,top: Vector2) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var now := Time.get_unix_time_from_system()
	h.shop_choice(ui.rect(23,15,156,52),"Back",false)
	h.label({"basket":"Egg basket","ward":"Infirmary","forge":"Shard forge"}[view],top+Vector2(484,40),29,h.GOLD)
	if view=="forge":
		draw_forge(ui,top,now)
		return
	if view=="basket":
		h.label("Waiting eggs enter the next available incubator in order.",top+Vector2(484,117),20,MUTED)
		if s.nest.basket.is_empty(): h.label("No eggs waiting",top+Vector2(484,284),24)
		for i in s.nest.basket.size():
			var box: Rect2 = ui.rect(35+226*(i%4),170,214,195)
			h.panel(box,CARD,EDGE)
			var key: String = s.nest.basket[i]
			Item.icon(h,key,box.get_center(),5)
			h.label("#%d" % (i+1),box.get_center()-Vector2(0,65),19,h.GOLD)
			h.label(Progress.SPECIES[key],box.get_center()+Vector2(0,64),20)
		h.shop_choice(eggs(ui),"Egg shop",true)
		return
	if view=="ward":
		draw_ward(ui,top,now)

func patient_card(ui,i: int) -> Rect2:
	return ui.rect(24+185*(i%5),106+166*floori(i/5.0),178,158)

func heal_button(ui,i: int) -> Rect2:
	var card := patient_card(ui,i)
	return Rect2(card.position+Vector2(7,105),Vector2(164,46))

func patients(s: Progress,now: float) -> Array:
	var ids := []
	for p in s.dungeon.ward:
		if p.end>now: ids.append(p.kind)
	return ids

func medic_button(ui) -> Rect2:
	return ui.rect(193,15,183,52)

func press_ward(ui,pos: Vector2,now: float) -> void:
	var s: Progress = ui.state
	if medic_button(ui).has_point(pos):
		if s.medic_level()>0: ui.open("bag",s.pet_index(Progress.MEDIC))
		else: ui.open_support()
		return
	var ids := patients(s,now)
	var bulk := action(ui).has_point(pos)
	var chosen := []
	if bulk:
		chosen = ids
	else:
		for i in ids.size():
			if heal_button(ui,i).has_point(pos):
				chosen = [ids[i]]
				break
	var accepted := not chosen.is_empty() and chosen==pending_heal and bulk==pending_bulk
	pending_heal = []
	note = ""
	if chosen.is_empty(): return
	if s.gold()<Economy.HEAL_PER_PET*chosen.size():
		note = "Not enough Gold"
		return
	if not accepted:
		pending_heal = chosen
		pending_bulk = bulk
		return
	note = s.heal_patients(chosen,now)
	if note=="":
		note = "Healed %d pets" % chosen.size() if bulk and chosen.size()>1 else "Pet healed"
		ui.hud.traded.emit()

func draw_ward(ui,top: Vector2,now: float) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var ids := patients(s,now)
	if not pending_heal.is_empty() and ((pending_bulk and pending_heal!=ids) or pending_heal[0] not in ids):
		pending_heal = []
	h.label("%d Gold" % s.gold(),top+Vector2(772,41),20,h.GOLD)
	var medic_status := "Complete Into the Depths to unlock Mendingpaw."
	if s.medic_level()>0:
		medic_status = "Recovery time −%d%%" % (s.medic_percent()) if s.awake_worker(Progress.MEDIC,now)>=0 else "Feed Mendingpaw to shorten recovery."
	elif s.quest_done("into_depths"):
		medic_status = "6 shards ready! Unlock Mendingpaw in Collection."
	h.shop_choice(medic_button(ui),"Mendingpaw",s.dungeon.shards.get(Progress.MEDIC,0)>0)
	h.label("5 beds  ·  Free recovery  ·  "+medic_status,top+Vector2(484,83),17,MUTED)
	if ids.is_empty():
		h.label("All pets are healthy",top+Vector2(484,266),24,h.GREEN)
	for i in ids.size():
		var key: String = ids[i]
		var p := s.patient(key,now)
		var waiting: bool = p.start>now
		var selected := not pending_bulk and pending_heal==[key]
		var box := patient_card(ui,i)
		var origin := box.position+Vector2(89,0)
		h.panel(box,CARD,h.GOLD if selected else EDGE)
		Pet.rest_pose(h,key,origin+Vector2(0,47),2.5,h.nest_time,false)
		var title: String = s.nest.pets[s.pet_index(key)].name
		var px := 18
		while px>10 and ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>162:
			px -= 1
		h.label(title,origin+Vector2(0,63),px,h.CREAM)
		var status := "Waiting  ·  "+timer(p.start-now) if waiting else "Bed %d  ·  %s" % [p.bed+1,timer(p.end-now)]
		h.label(status,origin+Vector2(0,87),16,h.GOLD if waiting else h.GREEN)
		var caption := "Confirm" if selected else "Heal"
		h.shop_choice(heal_button(ui,i),caption+" · %d G" % Economy.HEAL_PER_PET,selected)
	var hint := note
	if not pending_heal.is_empty(): hint = "Tap again to confirm"
	elif hint=="" and not ids.is_empty(): hint = "Heal All includes waiting pets"
	h.label(hint,top+Vector2(313,477),18,h.GOLD)
	if not ids.is_empty():
		var caption := "Confirm all" if pending_bulk and pending_heal==ids else "Heal All"
		var cost := ids.size()*Economy.HEAL_PER_PET
		h.shop_choice(action(ui),caption+"  ·  %d G" % cost,s.gold()>=cost)

func draw_forge(ui,top: Vector2,now: float) -> void:
	var h = ui.hud
	var s: Progress = ui.state
	var job: Dictionary = s.nest.forge
	if not job.is_empty():
		var pet: Dictionary = s.nest.pets[s.pet_index(job.worker)]
		h.panel(ui.rect(32,96,904,280),CARD,EDGE)
		Pet.pet_pose(h,pet,top+Vector2(236,255),5,h.nest_time,not s.fed(pet,now))
		h.label(pet.name,top+Vector2(236,303),22)
		ui.collection.gem(h,job.target,top+Vector2(732,203),14,true)
		h.label(Progress.SPECIES[job.target]+" shard",top+Vector2(732,303),21,h.GOLD)
		h.label(forge_time(s,now),top+Vector2(484,194),21,h.GREEN)
		ui.expedition.bar(h,top+Vector2(377,227),214,s.forge_work(now)/Care.CYCLE,h.GREEN)
		h.label("1 shard every 5 min",top+Vector2(484,266),17)
		h.label("Release discards the unfinished shard." if confirm else "Automatically collected. Feed at dawn to resume.",top+Vector2(484,406),18,h.GOLD)
		h.shop_choice(ui.rect(36,447,282,60),"Manage pet",false)
		h.shop_choice(action(ui),"Confirm release" if confirm else "Release pet",confirm)
		if note!="": h.label(note,top+Vector2(470,474),15)
		return
	h.label("Choose a battle pet",top+Vector2(280,95),20,h.GOLD)
	h.label("Choose a discovered shard",top+Vector2(749,95),19,h.GOLD)
	for i in 9:
		var key: String = (Battle.TEAM+Battle.SPECIAL)[i]
		var box := member(ui,i)
		var c := box.get_center()
		var status := availability(s,key,now)
		h.panel(box,CARD,h.GOLD if worker==key else EDGE)
		if status=="Locked" and key in Battle.SPECIAL:
			Pet.special_pose(h,key,c+Vector2(0,4),2,0,true)
		else: Pet.battle_pet(h,key,c+Vector2(0,4),2,h.nest_time)
		h.label(Progress.SPECIES[key],c+Vector2(0,18),16)
		h.label(status,c+Vector2(0,39),14,h.GREEN if status=="Ready" else MUTED)
	for i in 6:
		var key: String = Battle.SPECIAL[i]
		var box := recipe(ui,i)
		h.panel(box,CARD,h.GOLD if target==key else EDGE)
		ui.collection.gem(h,key,box.get_center()-Vector2(62,0),5,s.discovered(key))
		h.label(Progress.SPECIES[key],box.get_center()+Vector2(18,-12),17)
		h.label("×%d" % s.dungeon.shards.get(key,0) if s.discovered(key) else "Undiscovered",box.get_center()+Vector2(18,15),15,MUTED)
	h.shop_choice(action(ui),"Start  ·  1 shard / 5 min",worker!="" and target!="")
	h.label(note if note!="" else "Assigned pets cannot fight. Feed daily to keep producing.",top+Vector2(301,501),16,h.GOLD)

func forge_time(s: Progress,now: float) -> String:
	if s.awake_worker(s.nest.forge.worker,now)<0: return "Hungry · Feed to resume"
	return timer(Care.CYCLE-s.forge_work(now))
