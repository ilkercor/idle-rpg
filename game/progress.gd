extends RefCounted

const Care = preload("res://care.gd")
const Battle = preload("res://expedition.gd")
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
const GEAR := [SWORD,SHIELD] + ARMOR_PARTS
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
const ROCCO := "rocco_egg"
const NIBBY := "nibby_egg"
const MEDIC := Care.MEDIC
const TRADERS := [ROCCO,NIBBY]
const PET_ORDER := ["dewbun_egg",ELEPHANT,MONKEY,DONKEY,CUB,ROCCO,NIBBY,Battle.TANK,Battle.FIGHTER,Battle.HEALER]
const SPECIES := {MEDIC:"Mendingpaw","dewbun_egg":"Dewbun",CUB:"Toastuft",ELEPHANT:"Pippo",MONKEY:"Figgy",DONKEY:"Miso",ROCCO:"Tallywhisk",NIBBY:"Nibby",Battle.TANK:"Mossnug",Battle.FIGHTER:"Fangsy",Battle.HEALER:"Puffina",
	"briaruff":"Briaruff","tidewhim":"Tidewhim","glimclaw":"Glimclaw","flaruffin":"Flaruffin","rimepuff":"Rimepuff","crowndusk":"Crowndusk"}
# Keep the original egg IDs stable for saves, spending and active expeditions.
const OLD_DEFAULT_NAMES := {CUB:"Cindercub",Battle.TANK:"Mosshell",ROCCO:"Rocco"}
const FOOD := "pet_food"
const EGGS := ["dewbun_egg",CUB,ELEPHANT,MONKEY,DONKEY,ROCCO,NIBBY,Battle.TANK,Battle.FIGHTER,Battle.HEALER]
const NAMES := {
	Battle.TANK:SPECIES[Battle.TANK]+" Egg", Battle.FIGHTER:"Fangsy Egg", Battle.HEALER:"Puffina Egg",
	FOOD:"Pet Food", ROCCO:SPECIES[ROCCO]+" Egg", NIBBY:"Nibby Egg",
	"dewbun_egg":"Dewbun Egg", CUB:SPECIES[CUB]+" Egg", ELEPHANT:"Pippo Egg", MONKEY:"Figgy Egg", DONKEY:"Miso Egg",
	ROOT_SEED: "Sunroot seeds", BERRY_SEED: "Berrybean seeds",
	ROOT: "Sunroot", BERRY: "Berrybean", "": "Empty slot",
	SHIELD: "Shield", CAN: "Watering Can", SWORD: "Sword", HELMET: "Helmet",
	CHEST: "Chestplate", GLOVES: "Gloves", BOOTS: "Boots"
}
const QUEST_NAMES := {"first_steps":"First Steps", "first_helper":"First Helper", "gear_up":"Gear Up",
	"into_depths":"Into the Depths","piece_by_piece":"Piece by Piece","helping_paw":"A Helping Paw"}
const SUPPORT_QUESTS := ["into_depths","piece_by_piece","helping_paw"]
const TARGETS := {CHEST:2,HELMET:2}
const HELPER_TASKS := ["Hatch Pippo in the Pet Center", "Feed Pippo in Pets", "Let Pippo plant a seed"]
const TASKS := ["Plant Sunroot", "Equip Berrybean seeds", "Plant Berrybean", "Harvest both crops"]
const GOALS := ["plant_sunroot", "equip_berrybean", "plant_berrybean", "harvest_sunroot", "harvest_berrybean"]

var feeder = preload("res://feeding.gd").new()
var dungeon := Battle.fresh()
var battle_event := {}
var nest := {"pods":[],"basket":[],"forge":{},"pets":[],"active":-1}
var dawn := Time.get_unix_time_from_system()
var indoors := false
var in_center := false
const Inn = preload("res://inn.gd")
var in_inn := false
var inn := Inn.fresh()
var welcome_gold := 0
var manual := false
var planted: Array[float] = [0, 0, 0, 0]
var crops: Array[String] = ["","","",""]
var slots: Array[String] = [ROOT_SEED, BERRY_SEED, "", "", "", "", "", "", ""]
var counts := {FOOD:0,ROOT_SEED: Economy.START_SEEDS[ROOT_SEED], BERRY_SEED: Economy.START_SEEDS[BERRY_SEED], ROOT: 0, BERRY: 0}
var levels := {Economy.FIELD:Economy.START_LEVEL}
# Store actual payouts and outlays. Price edits never revalue earlier transactions.
var income := {}
var spending := {}
var tilled: Array[int] = [0,0,0,0]
var needs_till: Array[bool] = [false,false,false,false]
# Keep the watering bonus applied at planting time.
var watered: Array[float] = [0,0,0,0]
var pending_quests: Array[String] = []
var new_reward: int:
	get:
		var total := 0
		for key in pending_quests:
			total += income[key]
		return total
var selected := 0
var tasks_open := false
var goals: Array[String] = []
var path: String
var recovered := false
var load_failed := false

func _init(save_path: String = SAVE_PATH) -> void:
	for item in GEAR:
		levels[item] = Economy.START_LEVEL
	path = save_path

func advance_inn(now: float,checkpoint: bool=false) -> int:
	if inn.level==0 or now<=inn.since or (not checkpoint and Inn.services(inn,now)<1): return 0
	var before := {"inn":inn.duplicate(),"income":income.duplicate()}
	var amount := Inn.settle(inn,now)
	if amount>0: income.inn = income.get("inn",0)+amount
	return amount if commit_fields(before) else 0

func invest_inn(key: String,now: float=Time.get_unix_time_from_system()) -> String:
	var cost := Inn.price(inn,key)
	if cost==0: return "Unavailable"
	var before := {"inn":inn.duplicate(),"income":income.duplicate(),"spending":spending.duplicate()}
	var amount := Inn.settle(inn,now)
	if amount>0: income.inn = income.get("inn",0)+amount
	if gold()<cost:
		inn = before.inn
		income = before.income
		return "Need %d more Gold" % (cost-gold()-amount)
	inn = Inn.preview(inn,key)
	if key=="restore": inn.since = now
	spending.inn = spending.get("inn",0)+cost
	return "" if commit_fields(before) else "Save failed. No changes made."

func gold() -> int:
	var balance := 0
	for amount in income.values():
		balance += int(amount)
	for amount in spending.values():
		balance -= int(amount)
	return balance

func quest_done(key: String) -> bool:
	return dungeon.shards.has(MEDIC) if key=="into_depths" else income.has(key)

func medic_level() -> int:
	var i := pet_index(MEDIC)
	return 0 if i<0 else pet_level(nest.pets[i])

func medic_percent() -> int:
	return medic_level()*Care.CUT_PER_LEVEL

func medic_boost() -> Dictionary:
	var i := pet_index(MEDIC)
	if i<0 or nest.pets[i].fed_day==0: return {}
	return {"factor":1.0-medic_percent()/100.0,"until":dawn+nest.pets[i].fed_day*DAY_SECONDS}

# A zero balance after unlocking is also the permanent quest receipt.
func grant_return_shards() -> void:
	if dungeon.report.is_empty() or quest_done("into_depths"): return
	dungeon.shards[MEDIC] = Battle.COST
	dungeon.report.medic_reward = true

# A player can unlock a battle pet with loot while the first team is still
# away. Settle that objective as part of the same save as the first return.
func save_expedition() -> bool:
	if not dungeon.run.is_empty() or dungeon.report.is_empty() or quest_done("into_depths"):
		return save()
	var old_income := income.duplicate()
	var old_pending := pending_quests.duplicate()
	grant_return_shards()
	settle_tasks()
	if save(): return true
	income = old_income
	pending_quests = old_pending
	# Callers restore the entire dungeon snapshot on failure.
	return false

func available_quest(key: String) -> bool:
	match key:
		"into_depths": return quest_done(key) or nest.pets.any(func(p): return Battle.slot(p.kind)>=0)
		"piece_by_piece": return quest_done("into_depths")
		"helping_paw": return quest_done("piece_by_piece")
	return key=="first_steps" or income.has("first_steps")

func active_quest() -> String:
	for key in QUEST_NAMES:
		if available_quest(key) and not quest_done(key):
			return key
	return ""

func helper_progress() -> int:
	var i := pet_index(ELEPHANT)
	if i<0:
		return 0
	if goals.has("pippo_planted"):
		return 3
	return 2 if nest.pets[i].fed_day>0 else 1

func gear_progress() -> int:
	var total := 0
	for item in TARGETS:
		total += int(levels[item] >= TARGETS[item])
	return total

func settle_tasks() -> void:
	for key in QUEST_NAMES:
		if quest_done(key) or not available_quest(key):
			continue
		match key:
			"into_depths": continue
			"piece_by_piece":
				if not nest.pets.any(func(p): return p.kind==MEDIC or p.kind in Battle.SPECIAL): continue
			"helping_paw":
				if medic_level()<3: continue
			"first_steps":
				if done_count()!=TASKS.size(): continue
			"first_helper":
				if helper_progress()!=HELPER_TASKS.size(): continue
			"gear_up":
				if gear_progress()!=TARGETS.size(): continue
		income[key] = Economy.REWARDS[key]
		pending_quests.append(key)

func reward_notice() -> String:
	var title: String = QUEST_NAMES[pending_quests[0]] if pending_quests.size()==1 else "Quests"
	var message := "%s complete!  +%d Gold" % [title,new_reward]
	pending_quests.clear()
	return message

func defense() -> int:
	var total := power(SHIELD)
	for part in ARMOR_PARTS:
		total += power(part)
	return total

func power(item: String) -> int:
	return Economy.power(item,levels.get(item,0))

func at_limit(item: String) -> bool:
	if item==Economy.FIELD:
		return levels[item]>=Economy.FIELD_MAX
	return power(item) == Economy.power(item,levels[item]+1)

func price(item: String) -> int:
	return Economy.cost(item,levels.get(item,0))

func upgrade(item: String) -> bool:
	if item not in levels or at_limit(item):
		return false
	var amount := price(item)
	if amount <= 0 or gold() < amount:
		return false
	var previous := int(spending.get(item,0))
	spending[item] = previous + amount
	levels[item] += 1
	var old_income := income.duplicate()
	var pending_reward := pending_quests.duplicate()
	settle_tasks()
	if save():
		return true
	income = old_income
	pending_quests = pending_reward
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
		remove_stock(item,qty)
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
	var amount := Economy.harvest_amount(levels.field,randi_range(0,99))
	if collector<0:
		_add(crop,amount)
	else:
		var bag: Dictionary = nest.pets[collector].bag
		var figgy: Dictionary = nest.pets[collector]
		var tenths := int(figgy.get("crop_remainder",0)) + int(figgy.training)
		figgy.crop_remainder = tenths % 10
		var bonus := int(tenths>=10)
		bag[crop] = bag.get(crop,0)+amount+bonus
	mark("harvest_" + crop)
	crops[i] = ""
	planted[i] = 0
	tilled[i] = 0
	needs_till[i] = true
	watered[i] = 0

func restore(now: float=Time.get_unix_time_from_system()) -> void:
	var found_save := false
	for file_name in [path,path+".backup"]:
		if not FileAccess.file_exists(file_name):
			continue
		found_save = true
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(file_name))
		if data is Dictionary and _load_data(data):
			load_failed = false
			recovered = file_name != path
			grant_return_shards()
			# Resume event-driven jobs once, from the time the old save is opened.
			var resume_fields := false
			for pet in data.nest.pets:
				if pet.working or not fed(pet,now): continue
				if pet.kind in [ELEPHANT,EGGS[0]]: resume_fields = true
			if resume_fields:
				var before := field_snapshot()
				work_fields(now)
				if not commit_fields(before):
					push_warning("Could not save resumed pet jobs")
			settle_tasks()
			advance_dungeon(now)
			advance_center(now)
			welcome_gold = advance_inn(now,true)
			feeder.advance(self,now)
			return
	load_failed = found_save

func _positive_or_zero(n: Variant) -> bool:
	return (n is int or n is float) and is_finite(n) and n >= 0

func _number(n: Variant) -> bool:
	return _positive_or_zero(n) and n == int(n)

func _load_data(data: Dictionary) -> bool:
	if data.get("version")!=SAVE_VERSION or not _positive_or_zero(data.get("dawn")):
		return false
	if not Inn.valid(data.get("inn",Inn.fresh())) or not data.get("in_inn",false) is bool: return false
	if data.get("in_inn",false) and (data.get("inn",{}).get("level",0)==0 or data.get("indoors")==true or data.get("in_center")==true): return false
	if not data.get("in_center",false) is bool or (data.get("in_center",false) and data.get("indoors")==true): return false
	if not data.get("indoors") is bool or not data.get("manual") is bool:
		return false
	var times: Variant = data.get("planted")
	if not times is Array or times.size()!=4 or not times.all(_positive_or_zero):
		return false
	# Upgrade the previous single incubator without interrupting its timer.
	if data.get("nest") is Dictionary and not data.nest.has("pods") and data.nest.has("egg"):
		var old: Dictionary = data.nest
		if not _positive_or_zero(old.get("ready")) or (old.egg=="")!=(old.ready==0): return false
		old.pods = [] if old.egg=="" else [{"kind":old.egg,"ready":old.ready}]
		old.basket = []
		old.forge = {}
		old.erase("egg")
		old.erase("ready")
	if not valid_nest(data.get("nest")) or not _valid_inventory(data,times) or not _valid_economy(data,times):
		return false

	var expedition = data.get("dungeon",Battle.fresh())
	if not Battle.valid(expedition):
		return false
	var owns_medic: bool = data.nest.pets.any(func(p): return p.kind==MEDIC)
	if owns_medic != (expedition.get("shards",{}).get(MEDIC,-1)==0): return false
	var team: Array = expedition.get("team",Battle.TEAM)
	var fighters := []
	for pet in data.nest.pets:
		if Battle.slot(pet.kind)>=0: fighters.append(pet.kind)
	if not expedition.has("ward"):
		expedition.ward = []
		if expedition.get("heal_until",0)>0:
			for kind in team:
				if kind in fighters: Care.admit(expedition.ward,kind,0,expedition.heal_until)
		expedition.erase("heal_until")
	if not Care.valid_ward(expedition.ward,fighters): return false
	var forge: Dictionary = data.nest.forge
	if not forge.is_empty():
		if forge.get("worker") not in fighters: return false
		# Release obsolete assignments without invalidating the rest of the save.
		if forge.worker not in Battle.SPECIAL or forge.get("target",forge.worker)!=forge.worker:
			forge.clear()
		else:
			forge.erase("target")
	if not forge.is_empty():
		if not _positive_or_zero(forge.get("since")) or not _positive_or_zero(forge.get("progress")) or forge.progress>=Care.CYCLE: return false
		if not Care.patient(expedition.ward,forge.worker,0).is_empty(): return false
	for member in team:
		if member in Battle.SPECIAL and not data.nest.pets.any(func(p): return p.kind==member):
			return false
	if not expedition.run.is_empty():
		for i in Battle.TEAM.size():
			var level := int(expedition.run.levels[i])
			if level==0: continue
			var kind: String = team[i]
			if kind==forge.get("worker") or not Care.patient(expedition.ward,kind,0).is_empty(): return false
			if not data.nest.pets.any(func(p): return p.kind==kind and pet_level(p)==level):
				return false
	dungeon = expedition.duplicate(true)
	dungeon.best = int(dungeon.best)
	dungeon.team = team.duplicate()
	for record in [dungeon,dungeon.run,dungeon.report]:
		if not record.is_empty(): record.shards = integer_counts(record.get("shards",{}))
	if not dungeon.run.is_empty():
		dungeon.run.team = team.duplicate()
		dungeon.run.erase("until")
		for key in ["tick","round","floor","start","enemy_hp","wins","gold"]:
			dungeon.run[key] = int(dungeon.run[key])
		if dungeon.run.has("order"): dungeon.run.order = dungeon.run.order.map(func(n): return int(n))
		if dungeon.run.has("last"): dungeon.run.last = int(dungeon.run.last)
		for key in ["hp","levels"]:
			dungeon.run[key] = dungeon.run[key].map(func(n): return int(n))
	if not dungeon.report.is_empty():
		for key in ["floor","start","wins","elapsed","recovery","gold"]:
			dungeon.report[key] = int(dungeon.report[key])
	dawn = data.dawn
	indoors = data.indoors
	in_center = data.get("in_center",false)
	in_inn = data.get("in_inn",false)
	inn = data.get("inn",Inn.fresh()).duplicate()
	for key in Inn.ROLES+["level"]: inn[key] = int(inn[key])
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
	levels.field = int(data.levels.get(Economy.FIELD,Economy.START_LEVEL))
	income = integer_counts(data.income)
	spending = integer_counts(data.spending)
	nest = data.nest.duplicate(true)
	nest.active = int(nest.active)
	for pet in nest.pets:
		# Keep the v12 save field, but never restore a manual pause.
		pet.working = true
		if not pet.get("custom_name",false) and pet.name==OLD_DEFAULT_NAMES.get(pet.kind,""):
			pet.name = SPECIES[pet.kind]
		pet.erase("grown")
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
		if goal!="pippo_planted" and not GOALS.has(goal):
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
	var field_level = data.levels.get(Economy.FIELD,Economy.START_LEVEL)
	if not _number(field_level) or field_level<1 or field_level>Economy.FIELD_MAX:
		return false
	var balance := 0
	for key in data.income:
		if (not Economy.REWARDS.has(key) and not Economy.SELL.has(key) and key not in ["dungeon","inn"]) or not _number(data.income[key]):
			return false
		balance += int(data.income[key])
	for key in data.spending:
		if (key not in levels and key not in EGGS and key not in ["pet_training","healing","inn"] and not Economy.BUY.has(key)) or not _number(data.spending[key]):
			return false
		balance -= int(data.spending[key])
	return balance >= 0

func save() -> bool:
	if load_failed: return false
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"version": SAVE_VERSION, "dungeon":dungeon, "dawn":dawn, "indoors":indoors,"in_center":in_center,"inn":inn,"in_inn":in_inn, "nest": nest, "needs_till": needs_till, "levels": levels, "income": income,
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
	if not data.get("pods") is Array or not data.get("basket") is Array or not data.get("forge") is Dictionary: return false
	if data.pods.size()>Care.PODS or (not data.basket.is_empty() and data.pods.size()!=Care.PODS): return false
	var pending := []
	var last_ready := 0.0
	for pod in data.pods:
		if not pod is Dictionary or pod.get("kind") not in EGGS or pod.kind in pending: return false
		if not _positive_or_zero(pod.get("ready")) or pod.ready==0 or pod.ready<last_ready: return false
		last_ready = pod.ready
		pending.append(pod.kind)
	for kind in data.basket:
		if kind not in EGGS or kind in pending: return false
		pending.append(kind)
	if data.pets.is_empty():
		if data.get("active")!=-1:
			return false
	elif not _number(data.get("active")) or data.active>=data.pets.size():
		return false
	var kinds := []
	for pet in data.pets:
		if not pet is Dictionary or pet.get("kind") not in SPECIES:
			return false
		if not pet.get("working") is bool or not pet.get("bag") is Dictionary:
			return false
		if not _number(pet.get("fed_day")) or not _number(pet.get("training")) or (Battle.slot(pet.kind)<0 and pet.training>Economy.TRAINING.size()):
			return false
		if not _number(pet.get("crop_remainder",0)) or pet.get("crop_remainder",0)>=10:
			return false
		if pet.kind in pending or pet.kind in kinds or pet.kind not in JOBS:
			return false
		kinds.append(pet.kind)
		for item in pet.bag:
			if not can_store(pet.kind,item) or not _number(pet.bag[item]) or pet.bag[item]<1:
				return false
		if pet.kind in TRADERS and not valid_trade_settings(pet):
			return false
		if pet.kind==DONKEY or pet.kind in TRADERS:
			if not _positive_or_zero(pet.get("travel",0)) or pet.get("travel",0)>1 or cargo_size(pet)>load_limit(pet):
				return false
		if not pet.get("name") is String or pet.name.is_empty() or pet.name.length()>14:
			return false
	return feeder.valid(data.get("breakfast",{}),kinds)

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
	return i if i>=0 and (kind==CUB or fed(nest.pets[i],now)) else -1

func watering_percent(now: float=Time.get_unix_time_from_system()) -> int:
	var bonus := 0
	for pet in nest.pets:
		if pet.kind==EGGS[0] and fed(pet,now):
			bonus = maxi(bonus,Economy.DEWBUN_POINTS+2*pet.training)
	return Economy.water_percent(bonus)

func load_limit(pet: Dictionary) -> int:
	match pet.kind:
		ROCCO: return Economy.CART[int(pet.training)]
		NIBBY: return Economy.SEED_LOAD[int(pet.training)]
	return Economy.LOAD_LIMIT+int(pet.training)

func training_shards(pet: Dictionary) -> int:
	return 1 if pet.kind in Battle.SPECIAL else 0

func can_train(pet: Dictionary) -> bool:
	return training_cost(pet)>0 and not deployed(pet.kind) and gold()>=training_cost(pet) and dungeon.shards.get(pet.kind,0)>=training_shards(pet)

func training_cost(pet: Dictionary) -> int:
	if Battle.slot(pet.kind)>=0:
		return Economy.BATTLE_UPGRADE*pet_level(pet)
	if pet.kind not in JOBS or pet.training>=Economy.TRAINING.size():
		return 0
	return Economy.TRAINING[pet.training]

func skill_text(pet: Dictionary) -> String:
	var slot := Battle.slot(pet.kind)
	if slot>=0:
		var level := pet_level(pet)
		return "%d HP  ·  %d ATK  ·  %d DEF" % [Battle.max_hp(slot,level),Battle.attack(slot,level),Battle.defense(slot,level)]
	match pet.kind:
		MEDIC: return "−%d%% recovery time" % (Care.CUT_PER_LEVEL*pet_level(pet))
		"dewbun_egg": return "+%d watering points" % (Economy.DEWBUN_POINTS+2*pet.training)
		ELEPHANT: return "Growth time  −%ds" % pet.training
		MONKEY: return "%d extra crops per 10 harvests" % pet.training
		CUB: return "Feeding speed  ·  %d%%" % (100+Economy.FEEDER_SPEED_BONUS*pet.training)
		ROCCO: return "%d crops  ·  +%d%% sale price" % [load_limit(pet),Economy.MARKUP[pet.training]]
		NIBBY: return "Carries %d seeds" % load_limit(pet)
		DONKEY: return "Carries %d crops" % load_limit(pet)
	return "No farm job"

func incubation_time() -> int:
	return 0 if nest.pets.is_empty() else Economy.HATCH_SECONDS

func serve_meal(target: Dictionary,now: float) -> void:
	remove_stock(FOOD)
	if producing(target.kind):
		nest.forge.progress = forge_work(now)
		nest.forge.since = now
	target.fed_day = day_number(now)

func pod_for(kind: String) -> Dictionary:
	for pod in nest.pods:
		if pod.kind==kind: return pod
	return {}

func pending_egg(kind: String) -> bool:
	return nest.basket.has(kind) or not pod_for(kind).is_empty()

func hatch_left(now: float) -> int:
	return 0 if nest.pods.is_empty() else maxi(0,ceili(nest.pods[0].ready-now))

func remove_stock(item: String, amount: int=1) -> void:
	counts[item] -= amount
	if counts[item]==0 and slots.has(item):
		slots[slots.find(item)] = ""

# Nest, inventory and companion selection commit together.
func nest_action(action: String, value: String = "", now: float = Time.get_unix_time_from_system(), index: int = -1, approved_cost: int = 0) -> String:
	if action in ["feed","feed_all"] and not nest.forge.is_empty():
		if forge_work(now)>=Care.CYCLE and not advance_center(now): return "Save failed"
	var before := field_snapshot()
	var old_boost := medic_boost()
	if index>=nest.pets.size():
		return "Pet unavailable"
	var pet: Dictionary = companion() if index<0 else nest.pets[index]
	match action:
		"start":
			if pending_egg(value) or value not in EGGS or pet_index(value)>=0:
				return "Egg unavailable"
			var cost: int = Economy.UNLOCK[value]
			if gold()<cost:
				return "Not enough Gold"
			spending[value] = spending.get(value,0)+cost
			if nest.pets.is_empty():
				hatch(value)
			elif nest.pods.size()<Care.PODS:
				nest.pods.append({"kind":value,"ready":now+Economy.HATCH_SECONDS})
			else:
				nest.basket.append(value)
		"hatch":
			if not finish_eggs(now): return "No egg ready"
		"feed","feed_all":
			var meals := hungry(now)
			if action=="feed":
				if pet.is_empty() or fed(pet,now):
					return "Already fed today"
				meals = [pet]
			if meals.is_empty():
				return "All pets fed today"
			var missing := maxi(0,meals.size()-counts[FOOD])
			var cost: int = missing*Economy.BUY[FOOD]
			if cost!=approved_cost:
				return "Check the Pet Food cost first"
			if cost>gold():
				return "Not enough Gold"
			if missing>0:
				spending[FOOD] = spending.get(FOOD,0)+cost
				counts[FOOD] += missing
			for target in meals:
				serve_meal(target,now)
			work_fields(now)
		"upgrade":
			if not pet.is_empty() and deployed(pet.kind):
				return "Wait for the team to return before upgrading"
			if pet.is_empty() or training_cost(pet)==0:
				return "No upgrade available"
			var cost := training_cost(pet)
			if gold()<cost:
				return "Not enough Gold"
			var needed := training_shards(pet)
			if needed>0:
				if dungeon.shards.get(pet.kind,0)<needed: return "Need a matching shard"
				before.dungeon = dungeon.duplicate(true)
				dungeon.shards[pet.kind] -= needed
			spending.pet_training = spending.get("pet_training",0)+cost
			pet.training += 1
		_:
			return "Unknown action"
	if old_boost!=medic_boost():
		before.dungeon = dungeon.duplicate(true)
		Care.retime(dungeon.ward,now,old_boost,medic_boost())
	if action=="upgrade" and pet.kind==MEDIC: settle_tasks()
	return "" if commit_fields(before) else "Save failed. No changes made."

func hatch(kind: String) -> void:
	nest.active = nest.pets.size()
	add_pet(kind)

func finish_eggs(now: float) -> bool:
	var changed := false
	while not nest.pods.is_empty() and nest.pods[0].ready<=now:
		var pod: Dictionary = nest.pods.pop_front()
		hatch(pod.kind)
		changed = true
		if not nest.basket.is_empty():
			nest.pods.append({"kind":nest.basket.pop_front(),"ready":pod.ready+Economy.HATCH_SECONDS})
	return changed

func add_pet(kind: String) -> void:
	nest.pets.append({"kind":kind,"name":SPECIES[kind],"fed_day":0,"training":0,"working":true,"bag":{}})

func unlock_special(kind: String) -> String:
	if (kind!=MEDIC and kind not in Battle.SPECIAL) or pet_index(kind)>=0: return "Pet unavailable"
	var count := int(dungeon.shards.get(kind,0))
	if count<Battle.COST: return "Collect 6 matching shards"
	var before := field_snapshot()
	before.dungeon = dungeon.duplicate(true)
	dungeon.shards[kind] = count-Battle.COST
	add_pet(kind)
	settle_tasks()
	if commit_fields(before): return ""
	return "Save failed. Try again."

func select_member(kind: String) -> String:
	if not dungeon.run.is_empty(): return "Wait for the team to return"
	var slot := Battle.slot(kind)
	if slot<0 or pet_index(kind)<0: return "Pet unavailable"
	var old: String = dungeon.team[slot]
	dungeon.team[slot] = kind
	if save(): return ""
	dungeon.team[slot] = old
	return "Save failed. Try again."

func day_number(now: float) -> int:
	return 1+floori(maxf(0,now-dawn)/DAY_SECONDS)

func hour(now: float) -> float:
	return fmod(6.0+maxf(0,now-dawn)*24.0/DAY_SECONDS,24.0)

func sleep_to_dawn(now: float) -> bool:
	if not indoors:
		return false
	var old_run := dungeon.duplicate(true)
	Care.retime(dungeon.ward,now,medic_boost(),{})
	var old := dawn
	var times := planted.duplicate()
	var old_nest := nest.duplicate(true)
	if not nest.forge.is_empty():
		var work := forge_work(now)
		var target: String = nest.forge.worker
		dungeon.shards[target] = int(dungeon.shards.get(target,0))+floori(work/Care.CYCLE)
		nest.forge.progress = fmod(work,Care.CYCLE)
		nest.forge.since = now
	var skip := dawn+day_number(now)*DAY_SECONDS-now
	for i in planted.size():
		if planted[i]>0:
			planted[i] = maxf(1.0,planted[i]-skip)
	finish_eggs(now+skip)
	dawn -= skip
	for pod in nest.pods: pod.ready -= skip
	if save_expedition():
		return true
	dawn = old
	dungeon = old_run
	planted.assign(times)
	nest = old_nest
	return false

# The bar contains shortcuts. All player-owned stacks live in counts.
const ITEM_TAGS := {ROOT_SEED:"seed", BERRY_SEED:"seed", ROOT:"crop", BERRY:"crop",
	FOOD:"food"}
const ACCEPTS := {"dewbun_egg":[], CUB:[], ELEPHANT:["seed"], MONKEY:[], DONKEY:[]}
const JOBS := {MEDIC:"Infirmary","dewbun_egg":"Watering", CUB:"Feeding", ELEPHANT:"Planting", MONKEY:"Harvesting", DONKEY:"Delivery", ROCCO:"Selling", NIBBY:"Supply",Battle.TANK:"Tank",Battle.FIGHTER:"Fighter",Battle.HEALER:"Healer",
	"briaruff":"Tank","tidewhim":"Healer","glimclaw":"Fighter","flaruffin":"Fighter","rimepuff":"Tank","crowndusk":"Healer"}

func accepts(kind: String, item: String) -> bool:
	return counts.has(item) and ITEM_TAGS.get(item,"") in ACCEPTS.get(kind,[])

# Harvest and delivery bags receive crops from work, never from the Give button.
func can_store(kind: String, item: String) -> bool:
	return accepts(kind,item) or (kind==NIBBY and item in SEEDS) or (kind in [MONKEY,DONKEY,ROCCO] and item in [ROOT,BERRY])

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
	return pet_index(kind)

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
				mark("pippo_planted")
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
	if deployed(pet.kind) or producing(pet.kind): return false
	if pet.kind not in JOBS or action not in ["give","take"]:
		return false
	if action=="take" and (pet.kind==DONKEY or pet.kind in TRADERS or not can_store(pet.kind,item)):
		return false
	if action=="give" and not accepts(pet.kind,item):
		return false
	if action=="give" and counts[item]<1 or action=="take" and pet.bag.get(item,0)<1:
		return false
	var before := field_snapshot()
	match action:
		"give":
			remove_stock(item)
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
	for key in ["nest","counts","slots","crops","planted","tilled","needs_till","watered","goals","income","spending","pending_quests","field_events"]:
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
	var total := 0
	for amount in bag.values():
		total += int(amount)
	return total

# Travel is the fraction of the path from the chest to Figgy. A loaded
# courier always heads home, even when the collector is hungry.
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

# A negative reserve disables sales for that crop. Settings affect the next load.
const SALES := {"sunroot":-1,"berrybean":-1}
const SUPPLY := {"seed":ROOT_SEED,"minimum":4,"reserve":20}

func valid_trade_settings(pet: Dictionary) -> bool:
	var defaults := SALES if pet.kind==ROCCO else SUPPLY
	for key in defaults:
		var value = pet.get(key,defaults[key])
		if key=="seed":
			if value not in SEEDS:
				return false
		elif not (pet.kind==ROCCO and value==-1) and (not _number(value) or value>9999):
			return false
	return pet.get("minimum",1)>0 and _number(pet.get("change",0)) and pet.get("change",0)<100

func configure_trade(kind: String, key: String, value: Variant) -> bool:
	var index := pet_index(kind)
	if index<0 or kind not in TRADERS or key not in (SALES if kind==ROCCO else SUPPLY):
		return false
	var pet: Dictionary = nest.pets[index]
	var updated := pet.duplicate()
	updated[key] = value
	if not valid_trade_settings(updated):
		return false
	nest.pets[index] = updated
	if save():
		return true
	nest.pets[index] = pet
	return false

func sale_load(pet: Dictionary) -> Dictionary:
	var load_items := {}
	var space := load_limit(pet)
	for crop in SALES:
		var keep := int(pet.get(crop,-1))
		if keep>=0 and counts[crop]>keep:
			var amount := mini(space,counts[crop]-keep)
			load_items[crop] = amount
			space -= amount
			if space==0:
				break
	return load_items

func seed_order(pet: Dictionary) -> int:
	var planter := awake_worker(ELEPHANT)
	if planter<0:
		return 0
	var seed: String = pet.get("seed",SUPPLY.seed)
	if nest.pets[planter].bag.get(seed,0)>=pet.get("minimum",SUPPLY.minimum):
		return 0
	var budget := maxi(0,gold()-int(pet.get("reserve",SUPPLY.reserve)))
	return mini(load_limit(pet),counts[seed]+floori(float(budget)/Economy.BUY[seed]))

# Travel runs from 0 (chest or field) to 1 (stall). Finish paid trips
# while settings are open, but never take new stock or spend Gold.
func advance_market(kind: String, delta: float, editing: bool=false) -> bool:
	var index := awake_worker(kind)
	if index<0:
		return false
	var pet: Dictionary = nest.pets[index]
	var loaded: bool = not pet.bag.is_empty()
	var selling := kind==ROCCO
	var travel := float(pet.get("travel",0))
	if editing and not loaded:
		return false
	var order := seed_order(pet) if not selling and not loaded else 0
	var destination := 1.0 if (selling and loaded) or order>0 else 0.0
	pet.travel = move_toward(travel,destination,delta/Economy.TRIP_SECONDS)
	if pet.travel!=destination:
		return false
	if selling and not loaded:
		var goods := sale_load(pet)
		if goods.is_empty():
			return false
		var before := field_snapshot()
		pet.bag = goods
		for crop in goods:
			remove_stock(crop,goods[crop])
		return commit_fields(before)
	if not selling and not loaded and destination==0:
		return false
	var before := field_snapshot()
	if selling:
		for crop in pet.bag:
			var base := int(pet.bag[crop])*int(Economy.SELL[crop])
			var cents := int(pet.get("change",0))+base*(100+int(Economy.MARKUP[pet.training]))
			income[crop] = income.get(crop,0)+floori(cents/100.0)
			pet.change = cents%100
		pet.bag.clear()
	elif not loaded:
		var seed: String = pet.get("seed",SUPPLY.seed)
		var stock := mini(order,counts[seed])
		if stock>0:
			remove_stock(seed,stock)
		if order>stock:
			spending[seed] = spending.get(seed,0)+(order-stock)*Economy.BUY[seed]
		pet.bag[seed] = order
	else:
		var planter := pet_index(ELEPHANT)
		if planter<0:
			return false
		var bag: Dictionary = nest.pets[planter].bag
		for seed in pet.bag:
			bag[seed] = bag.get(seed,0)+pet.bag[seed]
		pet.bag.clear()
		work_fields(Time.get_unix_time_from_system())
	return commit_fields(before)

func deployed(kind: String) -> bool:
	var slot: int = dungeon.team.find(kind)
	return slot>=0 and not dungeon.run.is_empty() and dungeon.run.levels[slot]>0

func recovery_left(now: float) -> int:
	var left := 0
	for kind in dungeon.team:
		var patient := Care.patient(dungeon.ward,kind,now)
		if not patient.is_empty(): left = maxi(left,ceili(patient.end-now))
	return left

func party(now: float) -> Array:
	var result := []
	for kind in dungeon.team:
		var i := awake_worker(kind,now)
		result.append(0 if i<0 or producing(kind) or not Care.patient(dungeon.ward,kind,now).is_empty() else pet_level(nest.pets[i]))
	return result

func expedition_action(action: String, stage: int=0, now: float=Time.get_unix_time_from_system(), lineup: Array=[]) -> String:
	if not dungeon.run.is_empty():
		return "Team already away"
	var before := dungeon.duplicate(true)
	match action:
		"push","farm":
			var members := party(now)
			var team: Array = dungeon.team.duplicate()
			var order := []
			if not lineup.is_empty():
				members.fill(0)
				for kind in lineup:
					var role := Battle.slot(kind)
					var index := awake_worker(kind,now)
					if role<0 or role in order or index<0 or producing(kind) or not patient(kind,now).is_empty():
						return "Check your formation."
					order.append(role)
					team[role] = kind
					members[role] = pet_level(nest.pets[index])
			if members.max()==0: return "No ready fighters. Check Pets and Pet Center."
			if action=="push":
				stage = dungeon.best+1
			elif stage<1 or stage>dungeon.best:
				return "Clear this floor first"
			Care.discharge(dungeon.ward,now)
			dungeon.team = team
			dungeon.run = Battle.start(members,action,stage,now,team)
			if not lineup.is_empty():
				for i in 3:
					if i not in order: order.append(i)
				dungeon.run.order = order
				if action=="farm": dungeon.run.last = Battle.region_end(stage,dungeon.best)
		_:
			return "Unknown expedition action"
	if save_expedition():
		battle_event = {}
		return ""
	dungeon = before
	return "Save failed. No changes made."

func advance_dungeon(now: float) -> bool:
	var run: Dictionary = dungeon.run
	if run.is_empty() or now-run.started<run.tick+1:
		return false
	var before := dungeon.duplicate(true)
	var prior := int(run.gold)
	var event := Battle.advance(dungeon,now,medic_boost())
	var earned := int(run.gold)-prior
	var previous := int(income.get("dungeon",0))
	if earned>0:
		income.dungeon = previous+earned
	# Mid-floor ticks can be replayed from the most recent saved win.
	if (earned>0 or dungeon.run.is_empty()) and not save_expedition():
		dungeon = before
		if previous>0: income.dungeon = previous
		else: income.erase("dungeon")
		return false
	battle_event = event
	return true

func producing(kind: String) -> bool:
	return nest.forge.get("worker")==kind

func heal_patients(kinds: Array, now: float) -> String:
	if not in_center: return "Visit the Pet Center"
	if kinds.is_empty(): return "No patients"
	var checked := []
	for kind in kinds:
		if kind in checked or patient(kind,now).is_empty(): return "Patient list changed"
		checked.append(kind)
	var cost := Economy.HEAL_PER_PET*kinds.size()
	if gold()<cost: return "Not enough Gold"
	var prior: Array = dungeon.ward.duplicate(true)
	var old_spending := spending.duplicate()
	Care.discharge(dungeon.ward,now,kinds,medic_boost())
	spending.healing = spending.get("healing",0)+cost
	if save(): return ""
	dungeon.ward = prior
	spending = old_spending
	return "Save failed. No changes made."

func patient(kind: String,now: float=Time.get_unix_time_from_system()) -> Dictionary:
	return Care.patient(dungeon.ward,kind,now)

func discovered(kind: String) -> bool:
	return kind in Battle.SPECIAL and (pet_index(kind)>=0 or dungeon.shards.get(kind,0)>0)

func assign_forge(kind: String,now: float=Time.get_unix_time_from_system()) -> String:
	if not nest.forge.is_empty(): return "Slot occupied"
	if kind not in Battle.SPECIAL or pet_index(kind)<0: return "Unlock this pet with 6 dungeon shards first"
	if awake_worker(kind,now)<0: return "Feed a battle pet first"
	if deployed(kind) or not patient(kind,now).is_empty(): return "Pet unavailable"
	var prior := dungeon.ward.duplicate(true) as Array
	Care.discharge(dungeon.ward,now)
	nest.forge = {"worker":kind,"since":now,"progress":0.0}
	if save(): return ""
	nest.forge = {}
	dungeon.ward = prior
	return "Save failed"

func forge_work(now: float) -> float:
	var job: Dictionary = nest.forge
	if job.is_empty(): return 0
	var pet: Dictionary = nest.pets[pet_index(job.worker)]
	return job.progress+maxf(0,minf(now,dawn+pet.fed_day*DAY_SECONDS)-job.since)

func advance_center(now: float, release: bool=false) -> bool:
	var work := forge_work(now)
	var amount := floori(work/Care.CYCLE)
	if not release and amount==0 and (nest.pods.is_empty() or nest.pods[0].ready>now) and not dungeon.ward.any(func(p): return p.end<=now):
		return false
	var before := {"nest":nest.duplicate(true),"dungeon":dungeon.duplicate(true)}
	finish_eggs(now)
	Care.discharge(dungeon.ward,now)
	var job: Dictionary = nest.forge
	if amount>0:
		dungeon.shards[job.worker] = int(dungeon.shards.get(job.worker,0))+amount
		job.progress = work-amount*Care.CYCLE
		job.since = now
	if release: nest.forge = {}
	return commit_fields(before)
