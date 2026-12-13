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
const GEAR := [CAN,SWORD,HELMET,CHEST,GLOVES,BOOTS,SHIELD]
const SLOT_COUNT := 9
const DAY_SECONDS := 720.0
const SAVE_VERSION := 12
const SAVE_PATH := "user://farm-v%d.json" % SAVE_VERSION
const ROOT_SEED := "sunroot_seed"
const BERRY_SEED := "berrybean_seed"
const ROOT := "sunroot"
const BERRY := "berrybean"
const SEEDS := {ROOT_SEED: ROOT, BERRY_SEED: BERRY}
const ELEPHANT := "pippo_egg"
const MONKEY := "figgy_egg"
const DONKEY := "miso_egg"
const CUB := "cindercub_egg"
const FARM_PETS := ["dewbun_egg",ELEPHANT,MONKEY,DONKEY,CUB]
const SPECIES := {"dewbun_egg":"Dewbun",CUB:"Cindercub",ELEPHANT:"Pippo",MONKEY:"Figgy",DONKEY:"Miso"}
const FOOD := "pet_food"
const EGGS := ["dewbun_egg",CUB,ELEPHANT,MONKEY,DONKEY]
const NAMES := {
	FOOD:"Pet Food",
	"dewbun_egg":"Dewbun Egg", CUB:"Cindercub Egg", ELEPHANT:"Pippo Egg", MONKEY:"Figgy Egg", DONKEY:"Miso Egg",
	ROOT_SEED: "Sunroot seeds", BERRY_SEED: "Berrybean seeds",
	ROOT: "Sunroot", BERRY: "Berrybean", "": "Empty slot",
	SHIELD: "Shield", CAN: "Watering Can", SWORD: "Sword", HELMET: "Helmet",
	CHEST: "Chestplate", GLOVES: "Gloves", BOOTS: "Boots"
}
const QUEST_NAMES := {"first_steps":"First Steps", "gear_up":"Gear Up"}
const TARGETS := {CAN:3,CHEST:2,HELMET:2}
const TASKS := ["Plant Sunroot", "Equip Berrybean seeds", "Plant Berrybean", "Harvest both crops"]
const GOALS := ["plant_sunroot", "equip_berrybean", "plant_berrybean", "harvest_sunroot", "harvest_berrybean"]

var nest := {"egg":"","ready":0,"pets":[],"active":-1}
var dawn := Time.get_unix_time_from_system()
var indoors := false
var manual := false
var planted: Array[float] = [0, 0, 0, 0]
var crops: Array[String] = ["","","",""]
var slots: Array[String] = [ROOT_SEED, BERRY_SEED, "", "", "", "", "", "", ""]
var counts := {FOOD:0,ROOT_SEED: Economy.START_SEEDS[ROOT_SEED], BERRY_SEED: Economy.START_SEEDS[BERRY_SEED], ROOT: 0, BERRY: 0}
var levels := {}
# Store actual payouts and outlays. Price edits never revalue earlier transactions.
var income := {}
var spending := {}
var tilled: Array[int] = [0,0,0,0]
var needs_till: Array[bool] = [false,false,false,false]
# Keep the watering bonus applied at planting time.
var watered: Array[float] = [0,0,0,0]
var new_reward := 0
var selected := 0
var tasks_open := false
var goals: Array[String] = []
var path: String
var recovered := false

func _init(save_path: String = SAVE_PATH) -> void:
	for item in GEAR:
		levels[item] = Economy.START_LEVEL
	path = save_path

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
	if counts[item] == 0 and slots.has(""):
		slots[slots.find("")] = item
	counts[item] += amount

func rescue_seed() -> bool:
	return not nest.pets.any(func(p): return p.kind!=DONKEY and not p.bag.is_empty()) and gold() < Economy.BUY[ROOT_SEED] and planted.count(0.0)==4 and counts[ROOT_SEED]+counts[BERRY_SEED]+counts[ROOT]+counts[BERRY]==0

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
	var ledger := income if selling else spending
	var before := int(ledger.get(item,0))
	var old_slots := slots.duplicate()
	var stock := int(counts[item])
	if selling:
		counts[item] -= qty
		if counts[item] == 0 and slots.has(item):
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
	var result := _manual_tend(i,now)
	if result in ["Planted","Harvested","Tilled"]:
		work_fields(now)
	return result

func _manual_tend(i: int, now: float) -> String:
	if planted[i] == 0:
		if needs_till[i]:
			needs_till[i] = false
			tilled[i] = Economy.HOE_SECONDS
			return "Tilled"
		if not is_seed():
			return "Select a seed packet first"
		var seed := held()
		plant(i,seed,now)
		counts[seed] -= Economy.SEED_COST
		if counts[seed] == 0:
			slots[selected] = ""
		return "Planted"
	if remaining(i, now) > 0:
		if watered[i] > 0:
			return "Growing"
		water(i,now)
		return "Watered"
	harvest(i)
	return "Harvested"

func harvest(i: int, collector: int=-1) -> void:
	var crop := crops[i]
	if collector<0:
		_add(crop,Economy.HARVEST_CROP)
	else:
		var bag: Dictionary = nest.pets[collector].bag
		var figgy: Dictionary = nest.pets[collector]
		var tenths := int(figgy.get("crop_remainder",0)) + int(figgy.training)
		figgy.crop_remainder = tenths % 10
		var bonus := int(tenths>=10)
		bag[crop] = bag.get(crop,0)+Economy.HARVEST_CROP+bonus
	mark("harvest_" + crop)
	crops[i] = ""
	planted[i] = 0
	tilled[i] = 0
	needs_till[i] = true
	watered[i] = 0

func restore() -> void:
	for file_name in [path,path+".backup"]:
		if not FileAccess.file_exists(file_name):
			continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(file_name))
		if data is Dictionary and _load_data(data):
			recovered = file_name != path
			settle_tasks()
			return

func _positive_or_zero(n: Variant) -> bool:
	return (n is int or n is float) and is_finite(n) and n >= 0

func _number(n: Variant) -> bool:
	return _positive_or_zero(n) and n == int(n)

func _load_data(data: Dictionary) -> bool:
	if data.get("version")!=SAVE_VERSION or not _positive_or_zero(data.get("dawn")):
		return false
	if not data.get("indoors") is bool or not data.get("manual") is bool:
		return false
	var times: Variant = data.get("planted")
	if not times is Array or times.size()!=4 or not times.all(_positive_or_zero):
		return false
	if not valid_nest(data.get("nest")) or not _valid_inventory(data,times) or not _valid_economy(data,times):
		return false

	dawn = data.dawn
	indoors = data.indoors
	manual = data.manual
	selected = int(data.selected)
	slots.assign(data.slots)
	crops.assign(data.crops)
	goals.assign(data.goals)
	needs_till.assign(data.needs_till)
	for i in planted.size():
		planted[i] = times[i]
		tilled[i] = int(data.tilled[i])
		watered[i] = data.watered[i]
	for item in counts:
		counts[item] = int(data.counts[item])
	for item in GEAR:
		levels[item] = int(data.levels[item])
	income = integer_counts(data.income)
	spending = integer_counts(data.spending)
	nest = data.nest.duplicate(true)
	nest.active = int(nest.active)
	for pet in nest.pets:
		pet.training = int(pet.training)
		pet.fed_day = int(pet.fed_day)
		pet.bag = integer_counts(pet.bag)
	return true

# JSON parses numbers as floats.
func integer_counts(values: Dictionary) -> Dictionary:
	var result := {}
	for key in values:
		result[key] = int(values[key])
	return result

func _valid_inventory(data: Dictionary, times: Array) -> bool:
	if not data.get("counts") is Dictionary or not data.get("slots") is Array or data.slots.size() != SLOT_COUNT:
		return false
	if not _number(data.get("selected")) or data.selected >= SLOT_COUNT:
		return false
	if not data.get("goals") is Array or not data.get("crops") is Array or data.crops.size() != 4:
		return false
	for item in data.slots:
		if item != "" and not counts.has(item):
			return false
	for item in counts:
		var n: Variant = data.counts.get(item)
		if not _number(n) or data.slots.count(item)>int(n>0):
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
	if not data.get("needs_till") is Array or data.needs_till.size()!=4:
		return false
	for i in 4:
		if not data.needs_till[i] is bool or (data.needs_till[i] and (times[i]>0 or data.tilled[i]>0)):
			return false
		if times[i]==0 and data.watered[i]>0:
			return false
	for item in GEAR:
		if not _number(data.levels.get(item)) or data.levels[item]<1:
			return false
	var balance := 0
	for key in data.income:
		if (not Economy.REWARDS.has(key) and not Economy.SELL.has(key)) or not _number(data.income[key]):
			return false
		balance += int(data.income[key])
	for key in data.spending:
		if (key not in GEAR and key not in EGGS and key!="pet_training" and not Economy.BUY.has(key)) or not _number(data.spending[key]):
			return false
		balance -= int(data.spending[key])
	return balance >= 0

func save() -> bool:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"version": SAVE_VERSION, "dawn":dawn, "indoors":indoors, "nest": nest, "needs_till": needs_till, "levels": levels, "income": income,
		"spending": spending, "tilled": tilled, "watered": watered, "slots": slots, "counts": counts,
		"selected": selected, "planted": planted, "crops": crops, "manual": manual,
		"goals": goals},"",true,true))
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
	if not data is Dictionary or not data.get("pets") is Array:
		return false
	if (data.get("egg")!="" and data.get("egg") not in EGGS) or not _positive_or_zero(data.get("ready")):
		return false
	if (data.egg=="") != (data.ready==0):
		return false
	if data.pets.is_empty():
		if data.get("active")!=-1:
			return false
	elif not _number(data.get("active")) or data.active>=data.pets.size():
		return false
	var kinds := []
	for pet in data.pets:
		if not pet is Dictionary or pet.get("kind") not in EGGS or not pet.get("grown") is bool:
			return false
		if not pet.get("working") is bool or not pet.get("bag") is Dictionary:
			return false
		if not _number(pet.get("fed_day")) or not _number(pet.get("training")) or pet.training>Economy.TRAINING.size():
			return false
		if not _number(pet.get("crop_remainder",0)) or pet.get("crop_remainder",0)>=10:
			return false
		if pet.kind==data.egg or pet.kind in kinds or (pet.working and pet.kind not in FARM_PETS):
			return false
		kinds.append(pet.kind)
		for item in pet.bag:
			if not can_store(pet.kind,item) or not _number(pet.bag[item]) or pet.bag[item]<1:
				return false
		if pet.kind==DONKEY:
			if not _positive_or_zero(pet.get("travel",0)) or pet.get("travel",0)>1 or cargo_size(pet)>load_limit(pet):
				return false
		if not pet.get("name") is String or pet.name.is_empty() or pet.name.length()>14:
			return false
	return true

func companion() -> Dictionary:
	return {} if nest.active<0 else nest.pets[nest.active]

func pet_index(kind: String) -> int:
	return nest.pets.find_custom(func(p): return p.kind==kind)

func fed(pet: Dictionary, now: float=Time.get_unix_time_from_system()) -> bool:
	return pet.fed_day==day_number(now)

func hungry(now: float=Time.get_unix_time_from_system()) -> Array:
	return nest.pets.filter(func(p): return not fed(p,now))

func awake_worker(kind: String, now: float=Time.get_unix_time_from_system()) -> int:
	var i := worker(kind)
	return i if i>=0 and fed(nest.pets[i],now) else -1

func watering_percent(now: float=Time.get_unix_time_from_system()) -> int:
	var bonus := 0
	for pet in nest.pets:
		if pet.kind==EGGS[0] and pet.grown and fed(pet,now):
			bonus = maxi(bonus,Economy.DEWBUN_POINTS+2*pet.training)
	return Economy.water_percent(levels[CAN],bonus)

func load_limit(pet: Dictionary) -> int:
	return Economy.LOAD_LIMIT+int(pet.training)

func training_cost(pet: Dictionary) -> int:
	if pet.kind not in FARM_PETS or pet.training>=Economy.TRAINING.size():
		return 0
	return Economy.TRAINING[pet.training]

func skill_text(pet: Dictionary) -> String:
	match pet.kind:
		"dewbun_egg": return "+%d watering points" % (Economy.DEWBUN_POINTS+2*pet.training)
		ELEPHANT: return "Growth time  −%ds" % pet.training
		MONKEY: return "%d extra crops per 10 harvests" % pet.training
		CUB: return "+%d%% incubation speed" % heat_percent(pet)
		DONKEY: return "Carries %d crops" % load_limit(pet)
	return "No farm job"

func heat_percent(pet: Dictionary) -> int:
	return Economy.HEAT_PERCENT + Economy.HEAT_PER_TIER*pet.training

func nest_heat(now: float) -> int:
	var i := awake_worker(CUB,now)
	return 0 if i<0 else heat_percent(nest.pets[i])

# Only work before the next morning can be accelerated by today's meal.
func hatch_duration(work: float, now: float) -> float:
	var bonus := nest_heat(now)/100.0
	var until_dawn := dawn+day_number(now)*DAY_SECONDS-now
	return work-bonus*minf(until_dawn,work/(1.0+bonus))

func incubation_time(now: float=Time.get_unix_time_from_system()) -> int:
	return 0 if nest.pets.is_empty() else ceili(hatch_duration(Economy.HATCH_SECONDS,now))

# Convert the old ETA back to unfinished work before applying a new rate.
func retime_egg(now: float, old_heat: int) -> void:
	if nest.ready<=now or old_heat==nest_heat(now):
		return
	var warm_time := minf(nest.ready,dawn+day_number(now)*DAY_SECONDS)-now
	var work: float = nest.ready-now+warm_time*old_heat/100.0
	nest.ready = now+hatch_duration(work,now)

func hatch_left(now: float) -> int:
	return maxi(0,ceili(nest.ready-now))

func remove_one(item: String) -> void:
	counts[item] -= 1
	if counts[item]==0 and slots.has(item):
		slots[slots.find(item)] = ""

# Nest, inventory and companion selection commit together.
func nest_action(action: String, value: String = "", now: float = Time.get_unix_time_from_system(), index: int = -1) -> String:
	var before := field_snapshot()
	var old_heat := nest_heat(now)
	if index>=nest.pets.size():
		return "Pet unavailable"
	var pet: Dictionary = companion() if index<0 else nest.pets[index]
	match action:
		"start":
			if nest.egg!="" or value not in EGGS or pet_index(value)>=0:
				return "Egg unavailable"
			var cost: int = Economy.UNLOCK[value]
			if gold()<cost:
				return "Not enough Gold"
			spending[value] = spending.get(value,0)+cost
			nest.egg = value
			if nest.pets.is_empty():
				hatch()
			else:
				nest.ready = now + hatch_duration(Economy.HATCH_SECONDS,now)
		"hatch":
			if nest.egg=="" or hatch_left(now)>0:
				return "No egg ready"
			hatch()
		"feed","feed_all":
			var meals := hungry(now)
			if action=="feed":
				if pet.is_empty() or fed(pet,now):
					return "Already fed today"
				meals = [pet]
			if meals.is_empty():
				return "All pets fed today"
			if counts[FOOD]<meals.size():
				return "Need %d Pet Food  ·  Buy more in the Shop" % meals.size()
			for target in meals:
				remove_one(FOOD)
				target.fed_day = day_number(now)
				target.grown = true
			work_fields(now)
		"upgrade":
			if pet.is_empty() or training_cost(pet)==0:
				return "No upgrade available"
			var cost := training_cost(pet)
			if gold()<cost:
				return "Not enough Gold"
			spending.pet_training = spending.get("pet_training",0)+cost
			pet.training += 1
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
	retime_egg(now,old_heat)
	return "" if commit_fields(before) else "Save failed. No changes made."

func hatch() -> void:
	var kind: String = nest.egg
	nest.active = nest.pets.size()
	nest.pets.append({"kind":kind,"name":SPECIES[kind],"grown":false,"fed_day":0,"training":0,"working":false,"bag":{}})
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

# The bar contains shortcuts. All player-owned stacks live in counts.
const ITEM_TAGS := {ROOT_SEED:"seed", BERRY_SEED:"seed", ROOT:"crop", BERRY:"crop",
	FOOD:"food"}
const ACCEPTS := {"dewbun_egg":[], CUB:[], ELEPHANT:["seed"], MONKEY:[], DONKEY:[]}
const JOBS := {"dewbun_egg":"Watering", CUB:"Incubation", ELEPHANT:"Planting", MONKEY:"Harvesting", DONKEY:"Delivery"}

func accepts(kind: String, item: String) -> bool:
	return counts.has(item) and ITEM_TAGS.get(item,"") in ACCEPTS.get(kind,[])

# Harvest and delivery bags receive crops from work, never from the Give button.
func can_store(kind: String, item: String) -> bool:
	return accepts(kind,item) or (kind in [MONKEY,DONKEY] and item in [ROOT,BERRY])

func inventory_items(query: String="", allowed: Array=[]) -> Array:
	query = query.strip_edges()
	var preferred := []
	var rest := []
	for item in counts:
		if counts[item]>0 and (query.is_empty() or NAMES[item].findn(query)>=0):
			if ITEM_TAGS.get(item,"") in allowed:
				preferred.append(item)
			else:
				rest.append(item)
	return preferred + rest

func shortcut(item: String) -> bool:
	if counts.get(item,0)<1:
		return false
	var old := slots.duplicate()
	if slots.has(item):
		slots[slots.find(item)] = ""
	else:
		slots[slots.find("") if slots.has("") else selected] = item
	if save():
		return true
	slots.assign(old)
	return false

func worker(kind: String) -> int:
	var i := pet_index(kind)
	return i if i>=0 and nest.pets[i].working else -1

func pet_level(pet: Dictionary) -> int:
	return 1 + int(pet.training)

func plant(i: int, seed: String, now: float) -> void:
	crops[i] = SEEDS[seed]
	planted[i] = now
	mark("plant_" + crops[i])

func water(i: int, now: float) -> void:
	watered[i] = grow_duration(i) * watering_percent(now) / 100.0

# Harvest before planting so a bed can start its next cycle immediately.
func work_fields(now: float) -> void:
	var planter := awake_worker(ELEPHANT,now)
	var collector := awake_worker(MONKEY,now)
	var sprinkler := awake_worker(EGGS[0],now)
	for i in planted.size():
		if collector>=0 and planted[i]>0 and remaining(i,now)==0:
			field_events.append({"kind":MONKEY,"bed":i,"crop":crops[i]})
			harvest(i,collector)
		if planted[i]==0 and planter>=0:
			var pet: Dictionary = nest.pets[planter]
			for seed in SEEDS:
				if pet.bag.get(seed,0)<Economy.SEED_COST:
					continue
				if needs_till[i]:
					needs_till[i] = false
					tilled[i] = Economy.HOE_SECONDS
				tilled[i] += pet.training
				plant(i,seed,now)
				field_events.append({"kind":ELEPHANT,"bed":i,"crop":crops[i]})
				pet.bag[seed] -= Economy.SEED_COST
				if pet.bag[seed]==0:
					pet.bag.erase(seed)
				break
		if sprinkler>=0 and planted[i]>0 and watered[i]==0 and remaining(i,now)>0:
			water(i,now)

func pet_action(index: int, action: String, item: String="", now: float=Time.get_unix_time_from_system()) -> bool:
	if index<0 or index>=nest.pets.size():
		return false
	var pet: Dictionary = nest.pets[index]
	if pet.kind not in FARM_PETS or action not in ["assign","give","take"]:
		return false
	if action=="take" and (pet.kind==DONKEY or not can_store(pet.kind,item)):
		return false
	if action=="give" and not accepts(pet.kind,item):
		return false
	if action=="give" and counts[item]<1 or action=="take" and pet.bag.get(item,0)<1:
		return false
	var before := field_snapshot()
	match action:
		"assign":
			var old_heat := nest_heat(now)
			pet.working = not pet.working
			retime_egg(now,old_heat)
		"give":
			remove_one(item)
			pet.bag[item] = pet.bag.get(item,0)+1
		"take":
			_add(item,1)
			pet.bag[item] -= 1
			if pet.bag[item]==0:
				pet.bag.erase(item)
	work_fields(now)
	return commit_fields(before)

# Animation cues are transient and only created by real work.
var field_events: Array = []

func collect_ready(now: float) -> bool:
	if awake_worker(MONKEY,now)<0:
		return false
	for i in planted.size():
		if planted[i]>0 and remaining(i,now)==0:
			var before := field_snapshot()
			work_fields(now)
			return commit_fields(before)
	return false

func field_snapshot() -> Dictionary:
	var before := {}
	for key in ["nest","counts","slots","crops","planted","tilled","needs_till","watered","goals","income","spending","new_reward","field_events"]:
		var value: Variant = get(key)
		before[key] = value.duplicate(true) if value is Array or value is Dictionary else value
	return before

func commit_fields(before: Dictionary) -> bool:
	if save():
		return true
	for key in before:
		set(key,before[key])
	return false

func cargo_size(pet: Dictionary) -> int:
	var bag: Dictionary = pet.bag
	return int(bag.get(ROOT,0))+int(bag.get(BERRY,0))

# Travel is the fraction of the path from the chest to Figgy. A loaded
# courier always heads home, even when the collector is taken off duty.
func advance_delivery(delta: float) -> bool:
	var courier := awake_worker(DONKEY)
	if courier<0:
		return false
	var pet: Dictionary = nest.pets[courier]
	var collector := awake_worker(MONKEY)
	var loading: bool = pet.bag.is_empty() and collector>=0 and not nest.pets[collector].bag.is_empty()
	var destination := 1.0 if loading else 0.0
	pet.travel = move_toward(pet.get("travel",0.0),destination,delta/Economy.TRIP_SECONDS)
	if pet.travel!=destination or (not loading and pet.bag.is_empty()):
		return false
	var before := field_snapshot()
	if loading:
		var source: Dictionary = nest.pets[collector].bag
		var space := load_limit(pet)
		for crop in source.keys():
			var amount := mini(space,source[crop])
			pet.bag[crop] = amount
			source[crop] -= amount
			if source[crop]==0:
				source.erase(crop)
			space -= amount
			if space==0:
				break
	else:
		for crop in pet.bag:
			_add(crop,pet.bag[crop])
		pet.bag.clear()
	return commit_fields(before)
