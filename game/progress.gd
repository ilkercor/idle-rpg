extends RefCounted

const Economy = preload("res://economy.gd")
const GROW_SECONDS := Economy.GROW_SECONDS
const HOE := "hoe"
const CAN := "watering_can"
const SWORD := "sword"
const HELMET := "helmet"
const CHEST := "chestplate"
const GLOVES := "gloves"
const BOOTS := "boots"
const SHIELD := "shield"
const ARMOR_PARTS := [HELMET,CHEST,GLOVES,BOOTS]
const OLD_GEAR := [HOE,CAN,SWORD,"armor"]
const TOOLS := [HOE,CAN,SWORD]
const GEAR := [CAN,SWORD,HELMET,CHEST,GLOVES,BOOTS,SHIELD]
const SLOT_COUNT := 9
const DAY_SECONDS := 720.0
const SAVE_PATH := "user://farm-v8.json"
const NEST_PREV := "user://farm-v7.json"
const FARM_PREV := "user://farm-v6.json"
const MARKET_PREV := "user://farm-v5.json"
const CONTEXT_PATH := "user://farm-v4.json"
const GEAR_PATH := "user://farm-v3.json"
const PREVIOUS_PATH := "user://farm-v2.json"
const LEGACY_PATH := "user://farm-v1.json"
const ROOT_SEED := "sunroot_seed"
const BERRY_SEED := "berrybean_seed"
const ROOT := "sunroot"
const BERRY := "berrybean"
const SEEDS := {ROOT_SEED: ROOT, BERRY_SEED: BERRY}
const SPECIES := {"dewbun_egg":"Dewbun","cindercub_egg":"Cindercub"}
const FOOD := {"dewbun_egg":ROOT,"cindercub_egg":BERRY}
const EGGS := ["dewbun_egg","cindercub_egg"]
const NAMES := {
	"dewbun_egg":"Dewbun Egg", "cindercub_egg":"Cindercub Egg",
	ROOT_SEED: "Sunroot seeds", BERRY_SEED: "Berrybean seeds",
	ROOT: "Sunroot", BERRY: "Berrybean", "": "Empty slot",
	SHIELD: "Shield", CAN: "Watering Can", SWORD: "Sword", HELMET: "Helmet",
	CHEST: "Chestplate", GLOVES: "Gloves", BOOTS: "Boots"
}
const QUEST_NAMES := {"first_steps":"First Steps", "gear_up":"Gear Up"}
const TARGETS := {CAN:3,CHEST:2,HELMET:2}
const TASKS := ["Plant Sunroot", "Equip Berrybean seeds", "Plant Berrybean", "Harvest both crops"]
const GOALS := ["plant_sunroot", "equip_berrybean", "plant_berrybean", "harvest_sunroot", "harvest_berrybean"]

var nest := {"gifts":["dewbun_egg","cindercub_egg"],"egg":"","ready":0,"pets":[],"active":-1}
var dawn := Time.get_unix_time_from_system()
var indoors := false
var manual := false
var planted: Array[float] = [0, 0, 0, 0]
var crops: Array[String] = ["","","",""]
var slots: Array[String] = [ROOT_SEED, BERRY_SEED, "", "", "", "", "", "", ""]
var counts := {ROOT_SEED: Economy.START_SEEDS[ROOT_SEED], BERRY_SEED: Economy.START_SEEDS[BERRY_SEED], ROOT: 0, BERRY: 0, "dewbun_egg":0, "cindercub_egg":0}
var levels := {}
# Store actual payouts and outlays. Price edits never revalue earlier transactions.
var income := {}
var spending := {}
var tilled: Array[int] = [0,0,0,0]
var needs_till: Array[bool] = [false,false,false,false]
# Snapshot seconds when applied, including existing saves from the fixed-time system.
var watered: Array[float] = [0,0,0,0]
var migrated := false
var new_reward := 0
var selected := 0
var tasks_open := false
var goals: Array[String] = []
var path: String
var legacy: String
var recovered := false

func _init(save_path: String = SAVE_PATH, previous: String = "") -> void:
	for item in GEAR:
		levels[item] = Economy.START_LEVEL
	path = save_path
	legacy = LEGACY_PATH if save_path == SAVE_PATH else previous

func gold() -> int:
	var balance := 0
	for amount in income.values():
		balance += int(amount)
	for amount in spending.values():
		balance -= int(amount)
	return balance

func active_quest() -> String:
	if not income.has("first_steps"):
		return "first_steps"
	return "" if income.has("gear_up") else "gear_up"

func gear_progress() -> int:
	var total := 0
	for item in TARGETS:
		total += int(levels[item] >= TARGETS[item])
	return total

func settle_tasks() -> void:
	if not income.has("first_steps") and done_count() == TASKS.size():
		income["first_steps"] = Economy.REWARDS["first_steps"]
		new_reward += income["first_steps"]
	if active_quest()=="gear_up" and gear_progress()==TARGETS.size():
		income["gear_up"] = Economy.REWARDS["gear_up"]
		new_reward += income["gear_up"]

func reward_notice() -> String:
	var title := "Gear Up" if income.has("gear_up") else "First Steps"
	if new_reward > income.get("gear_up",new_reward):
		title = "Both quests"
	var message := "%s complete!  +%d Gold" % [title,new_reward]
	new_reward = 0
	return message

func defense() -> int:
	var total := power(SHIELD)
	for part in ARMOR_PARTS:
		total += power(part)
	return total

func power(item: String) -> int:
	return Economy.power(item,levels.get(item,0))

func at_limit(item: String) -> bool:
	return power(item) == Economy.power(item,levels[item]+1)

func price(item: String) -> int:
	return Economy.cost(item,levels.get(item,0))

func upgrade(item: String) -> bool:
	if item not in GEAR or at_limit(item):
		return false
	var amount := price(item)
	if amount <= 0 or gold() < amount:
		return false
	var previous := int(spending.get(item,0))
	spending[item] = previous + amount
	levels[item] += 1
	var old_income := income.duplicate()
	var pending_reward := new_reward
	settle_tasks()
	if save():
		return true
	income = old_income
	new_reward = pending_reward
	levels[item] -= 1
	if previous == 0:
		spending.erase(item)
	else:
		spending[item] = previous
	return false

func held() -> String:
	return slots[selected]

func is_seed() -> bool:
	return SEEDS.has(held()) and counts[held()] >= Economy.SEED_COST

func select_slot(index: int) -> void:
	if index < 0 or index >= SLOT_COUNT:
		return
	selected = index
	if held() == BERRY_SEED:
		mark("equip_berrybean")

func swap_slots(a: int, b: int) -> void:
	if a == b or a < 0 or b < 0 or a >= SLOT_COUNT or b >= SLOT_COUNT or slots[a] == "":
		return
	var item := slots[a]
	slots[a] = slots[b]
	slots[b] = item
	if selected == a:
		selected = b
	elif selected == b:
		selected = a

func mark(goal: String) -> void:
	if not goals.has(goal):
		goals.append(goal)
		settle_tasks()

func harvest_types() -> int:
	return int(goals.has("harvest_sunroot")) + int(goals.has("harvest_berrybean"))

func complete(task: int) -> bool:
	return harvest_types() == 2 if task == 3 else goals.has(GOALS[task])

func done_count() -> int:
	var total := 0
	for task in TASKS.size():
		total += int(complete(task))
	return total

func _add(item: String, amount: int) -> void:
	if counts[item] == 0:
		slots[slots.find("")] = item
	counts[item] += amount

func rescue_seed() -> bool:
	return gold() < Economy.BUY[ROOT_SEED] and planted.count(0.0)==4 and counts[ROOT_SEED]+counts[BERRY_SEED]+counts[ROOT]+counts[BERRY]==0

func trade(item: String, qty: int, free: bool = false) -> String:
	var selling := Economy.SELL.has(item)
	if not selling and not Economy.BUY.has(item):
		return "Unknown item"
	if qty < 1 or qty > 1000000000:
		return "Invalid quantity"
	if free and (item != ROOT_SEED or qty != 1 or not rescue_seed()):
		return "Starter seed unavailable"
	if selling and counts[item] < qty:
		return "Not enough crops"
	var unit := int(Economy.SELL[item] if selling else Economy.BUY[item])
	var total := 0 if free else unit * qty
	if not selling and total > gold():
		return "Not enough Gold"
	if not selling and counts[item]==0 and not slots.has(""):
		return "Inventory full"
	var ledger := income if selling else spending
	var before := int(ledger.get(item,0))
	var old_slots := slots.duplicate()
	var stock := int(counts[item])
	if selling:
		counts[item] -= qty
		if counts[item] == 0:
			slots[slots.find(item)] = ""
	else:
		_add(item,qty)
	if total > 0:
		ledger[item] = before + total
	if not save():
		counts[item] = stock
		slots.assign(old_slots)
		if before > 0:
			ledger[item] = before
		else:
			ledger.erase(item)
		return "Save failed. Trade cancelled."
	return "%s %d × %s   %s%d Gold" % ["Sold" if selling else "Bought",qty,NAMES[item],"+" if selling else "−",total]

func grow_duration(i: int) -> float:
	return maxf(1.0,GROW_SECONDS - tilled[i] - watered[i])

func remaining(i: int, now: float) -> int:
	return ceili(maxf(0.0,grow_duration(i) - maxf(now - planted[i],0.0)))

func bed_action(i: int, now: float) -> String:
	if planted[i] == 0:
		if needs_till[i]:
			return "Till"
		return "Plant" if is_seed() else "Select"
	if remaining(i,now) == 0:
		return "Harvest"
	return "Water" if watered[i] == 0 else "Check"

func tend(i: int, now: float) -> String:
	if planted[i] == 0:
		if needs_till[i]:
			needs_till[i] = false
			tilled[i] = Economy.HOE_SECONDS
			return "Tilled"
		if not is_seed():
			return "Select a seed packet first"
		var seed := held()
		crops[i] = SEEDS[seed]
		counts[seed] -= Economy.SEED_COST
		if counts[seed] == 0:
			slots[selected] = ""
		planted[i] = now
		mark("plant_" + crops[i])
		return "Planted"
	if remaining(i, now) > 0:
		if watered[i] > 0:
			return "Growing"
		var percent := watering_percent()
		watered[i] = grow_duration(i) * percent / 100.0
		return "Watered"
	# Harvest depends on what grew here, even if the player switched slots.
	var crop := crops[i]
	var needed := int(counts[crop] == 0)
	if slots.count("") < needed:
		return "Make room in your inventory"
	_add(crop,Economy.HARVEST_CROP)
	mark("harvest_" + crop)
	crops[i] = ""
	planted[i] = 0
	tilled[i] = 0
	needs_till[i] = true
	watered[i] = 0
	return "Harvested"

func restore() -> void:
	var candidates := [path, path + ".backup"]
	if path == SAVE_PATH:
		candidates.append_array([NEST_PREV,NEST_PREV+".backup",FARM_PREV,FARM_PREV+".backup",MARKET_PREV,MARKET_PREV+".backup",CONTEXT_PATH,CONTEXT_PATH+".backup",GEAR_PATH,GEAR_PATH+".backup",PREVIOUS_PATH,PREVIOUS_PATH+".backup"])
	if not legacy.is_empty():
		candidates.append_array([legacy, legacy + ".backup"])
	for file_name in candidates:
		if not FileAccess.file_exists(file_name):
			continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(file_name))
		if data is Dictionary and _load_data(data):
			recovered = file_name != path
			migrated = data.version < 8
			settle_tasks()
			return

func _positive_or_zero(n: Variant) -> bool:
	return (n is int or n is float) and is_finite(n) and n >= 0

func _number(n: Variant) -> bool:
	return _positive_or_zero(n) and n == int(n)

func _load_data(data: Dictionary) -> bool:
	var times: Variant = data.get("planted")
	if not times is Array or times.size() != 4 or not times.all(_positive_or_zero) or not data.get("manual") is bool:
		return false
	if data.get("version") == 1:
		if not _number(data.get("seeds")) or not _number(data.get("roots")):
			return false
		counts[ROOT_SEED] = int(data.seeds)
		if data.seeds == 0:
			slots[0] = ""
		if data.roots > 0:
			slots[2] = ROOT
			counts[ROOT] = int(data.roots)
			mark("harvest_sunroot")
			mark("plant_sunroot")
		for i in 4:
			if times[i] > 0:
				crops[i] = ROOT
				mark("plant_sunroot")
	elif _number(data.get("version")) and data.version >= 2 and data.version <= 8:
		if data.version==8 and (not _positive_or_zero(data.get("dawn")) or not data.get("indoors") is bool):
			return false
		if data.version>=7 and not valid_nest(data.get("nest")):
			return false
		if not _valid_inventory(data,times):
			return false
		if data.version >= 3:
			if not _valid_economy(data,times):
				return false
			for item in GEAR:
				var key: String = "armor" if data.version < 5 and item == CHEST else item
				levels[item] = int(data.levels.get(key,Economy.START_LEVEL))
			for key in data.income:
				income[key] = int(data.income[key])
			for key in data.spending:
				spending[CHEST if key == "armor" else key] = int(data.spending[key])
			# Keep the original debit for auditing. Refund only the exact amount paid.
			if data.version < 5 and spending.has(HOE):
				income["hoe_refund"] = spending[HOE]
			for i in 4:
				tilled[i] = int(data.tilled[i])
				watered[i] = float(data.watered[i])
		if data.version>=7:
			nest = data.nest.duplicate(true)
			nest.active = int(nest.active)
		if data.version==8:
			dawn = float(data.dawn)
			indoors = data.indoors
		slots.assign(data.slots)
		if data.version == 3:
			for item in TOOLS:
				slots[slots.find(item)] = ""
		if data.version >= 4:
			needs_till.assign(data.needs_till)
		crops.assign(data.crops)
		goals.assign(data.goals)
		selected = int(data.selected)
		if data.slots[selected] in TOOLS:
			selected = maxi(0,slots.find_custom(func(item): return SEEDS.has(item)))
		tasks_open = false
		for item in counts:
			counts[item] = int(data.counts.get(item,0))
	else:
		return false
	manual = data.manual
	for i in 4:
		planted[i] = float(times[i])
		# Older saves only tracked harvest history for the whole farm.
		if data.version < 4 and harvest_types() > 0:
			needs_till[i] = planted[i] == 0 and tilled[i] == 0
	return true

func _valid_inventory(data: Dictionary, times: Array) -> bool:
	if not data.get("counts") is Dictionary or not data.get("slots") is Array or data.slots.size() != SLOT_COUNT:
		return false
	if not _number(data.get("selected")) or data.selected >= SLOT_COUNT or not data.get("tasks_open") is bool:
		return false
	if not data.get("goals") is Array or not data.get("crops") is Array or data.crops.size() != 4:
		return false
	for item in data.slots:
		if item != "" and not counts.has(item) and item not in TOOLS:
			return false
	for item in TOOLS:
		if data.slots.count(item) != int(data.version == 3):
			return false
	for item in counts:
		var n: Variant = data.counts.get(item,0 if item in EGGS and data.version < 6 else null)
		if not _number(n) or data.slots.count(item) != int(n > 0):
			return false
	for goal in data.goals:
		if not GOALS.has(goal):
			return false
	for i in 4:
		if times[i] == 0 and data.crops[i] != "":
			return false
		if times[i] > 0 and data.crops[i] not in [ROOT, BERRY]:
			return false
	return true

func _valid_economy(data: Dictionary,times: Array) -> bool:
	for key in ["levels","income","spending"]:
		if not data.get(key) is Dictionary:
			return false
	if not data.get("tilled") is Array or data.tilled.size()!=4 or not data.tilled.all(_number):
		return false
	if not data.get("watered") is Array or data.watered.size()!=4 or not data.watered.all(_positive_or_zero):
		return false
	if data.version >= 4:
		if not data.get("needs_till") is Array or data.needs_till.size()!=4:
			return false
		for i in 4:
			if not data.needs_till[i] is bool or (data.needs_till[i] and (times[i]>0 or data.tilled[i]>0)):
				return false
	for i in 4:
		if times[i]==0 and data.watered[i]>0:
			return false
	var expected := OLD_GEAR if data.version < 5 else GEAR
	for item in expected:
		# Early v5 saves predate shields.
		if item == SHIELD and not data.levels.has(item) and not data.spending.has(item):
			continue
		if not _number(data.levels.get(item)) or data.levels[item]<1:
			return false
	if data.version >= 5 and data.income.get("hoe_refund",0) != data.spending.get(HOE,0):
		return false
	var balance := 0
	for key in data.income:
		var refund: bool = data.version >= 5 and key == "hoe_refund"
		if (not refund and not Economy.REWARDS.has(key) and not Economy.SELL.has(key)) or not _number(data.income[key]):
			return false
		balance += int(data.income[key])
	for key in data.spending:
		if (key not in expected and key != HOE and not Economy.BUY.has(key)) or not _number(data.spending[key]):
			return false
		balance -= int(data.spending[key])
	return balance >= 0

func save() -> bool:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"version": 8, "dawn":dawn, "indoors":indoors, "nest": nest, "needs_till": needs_till, "levels": levels, "income": income,
		"spending": spending, "tilled": tilled, "watered": watered, "slots": slots, "counts": counts,
		"selected": selected, "planted": planted, "crops": crops, "manual": manual,
		"goals": goals, "tasks_open": false},"",true,true))
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	if not ok:
		return false
	if not recovered and FileAccess.file_exists(path):
		if DirAccess.copy_absolute(path, path + ".backup") != OK:
			return false
	if DirAccess.rename_absolute(temp, path) != OK:
		return false
	recovered = false
	return true

func valid_nest(data: Variant) -> bool:
	if not data is Dictionary or not data.get("gifts") is Array or not data.get("pets") is Array:
		return false
	for gift in data.gifts:
		if gift not in EGGS or data.gifts.count(gift)!=1:
			return false
	if data.get("egg") not in ["",EGGS[0],EGGS[1]] or not _positive_or_zero(data.get("ready")):
		return false
	if (data.egg=="") != (data.ready==0):
		return false
	if data.pets.is_empty():
		if data.get("active")!=-1:
			return false
	elif not _number(data.get("active")) or data.active>=data.pets.size():
		return false
	for pet in data.pets:
		if not pet is Dictionary or pet.get("kind") not in EGGS or not pet.get("grown") is bool:
			return false
		if not pet.get("name") is String or pet.name.is_empty() or pet.name.length()>14:
			return false
	return true

func companion() -> Dictionary:
	return {} if nest.active<0 else nest.pets[nest.active]

func helper(kind: String) -> bool:
	var pet := companion()
	return not pet.is_empty() and pet.kind==kind and pet.grown

func watering_percent() -> int:
	return Economy.water_percent(levels[CAN],Economy.DEWBUN_POINTS if helper(EGGS[0]) else 0)

func egg_stock(kind: String) -> int:
	return counts[kind]+int(kind in nest.gifts)

func incubation_time() -> int:
	if nest.pets.is_empty():
		return 0
	return Economy.HATCH_SECONDS - (Economy.WARMTH_SECONDS if helper(EGGS[1]) else 0)

func hatch_left(now: float) -> int:
	return maxi(0,ceili(nest.ready-now))

func remove_one(item: String) -> void:
	counts[item] -= 1
	if counts[item]==0:
		slots[slots.find(item)] = ""

# Nest, inventory and companion selection commit together.
func nest_action(action: String, value: String = "", now: float = Time.get_unix_time_from_system()) -> String:
	var old := nest.duplicate(true)
	var old_counts := counts.duplicate()
	var old_slots := slots.duplicate()
	var pet := companion()
	match action:
		"start":
			if nest.egg!="" or value not in EGGS or egg_stock(value)<1:
				return "Choose an available egg"
			if value in nest.gifts:
				nest.gifts.erase(value)
			else:
				remove_one(value)
			nest.egg = value
			nest.ready = now + incubation_time()
			if nest.pets.is_empty():
				hatch()
		"hatch":
			if nest.egg=="" or hatch_left(now)>0:
				return "No egg ready"
			hatch()
		"feed":
			if pet.is_empty() or pet.grown:
				return "Already grown"
			var food: String = FOOD[pet.kind]
			if counts[food]<1:
				return "Grow %s on your farm" % NAMES[food]
			remove_one(food)
			pet.grown = true
		"rename":
			var clean := value.strip_edges()
			if pet.is_empty() or clean.is_empty() or clean.length()>14:
				return "Use a name with 1–14 characters"
			pet.name = clean
		"next","prev":
			if nest.pets.size()<2:
				return "Hatch another friend first"
			nest.active = posmod(nest.active + (1 if action=="next" else -1),nest.pets.size())
		_:
			return "Unknown action"
	if save():
		return ""
	nest = old
	counts = old_counts
	slots = old_slots
	return "Save failed. No changes made."

func hatch() -> void:
	var kind: String = nest.egg
	nest.active = nest.pets.size()
	nest.pets.append({"kind":kind,"name":SPECIES[kind],"grown":false})
	nest.egg = ""
	nest.ready = 0

func day_number(now: float) -> int:
	return 1+floori(maxf(0,now-dawn)/DAY_SECONDS)

func hour(now: float) -> float:
	return fmod(6.0+maxf(0,now-dawn)*24.0/DAY_SECONDS,24.0)

func sleep_to_dawn(now: float) -> bool:
	if not indoors:
		return false
	var old := dawn
	var times := planted.duplicate()
	var ready := float(nest.ready)
	var skip := dawn+day_number(now)*DAY_SECONDS-now
	dawn -= skip
	for i in planted.size():
		if planted[i]>0:
			planted[i] = maxf(1.0,planted[i]-skip)
	if nest.egg!="":
		nest.ready = maxf(1.0,ready-skip)
	if save():
		return true
	dawn = old
	planted.assign(times)
	nest.ready = ready
	return false
