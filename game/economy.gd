extends RefCounted
# Active balance settings. Keep stable transaction IDs across balance changes.
# Starting wallet is empty. Each entry below is paid once per save.
const REWARDS := {"first_steps": 100, "gear_up": 100, "first_helper": 50}
# Upgrade cost = price below × CURRENT level. Each entry is a separate sink.
const UPGRADE_BASE := {
	"watering_can": 30,
	"sword": 30,
	"shield": 30,
	"helmet": 30,
	"chestplate": 30,
	"gloves": 30,
	"boots": 30,
}
const START_LEVEL := 1
const START_SEEDS := {"sunroot_seed": 6, "berrybean_seed": 3}
const HATCH_SECONDS := 30
const HEAT_PERCENT := 25
const HEAT_PER_TIER := 5
const DEWBUN_POINTS := 5
const GROW_SECONDS := 30
const SEED_COST := 1
const FIELD := "field"
const FIELD_COST := [60,150,350,750]
const FIELD_MAX := 5
const EXTRA_CHANCE_PER_LEVEL := 10
const LOAD_LIMIT := 4
const TRIP_SECONDS := 4.0
const BUY := {"sunroot_seed":2, "berrybean_seed":4, "pet_food":2}
const UNLOCK := {"dewbun_egg":30,"pippo_egg":35,"figgy_egg":50,"miso_egg":60,"cindercub_egg":25,"rocco_egg":100,"nibby_egg":150,"mosshell_egg":25,"fangsy_egg":30,"puffina_egg":30}
const CART := [5,10,15,25,40]
const MARKUP := [0,2,5,8,12]
const SEED_LOAD := [5,10,20,35,50]
const TRAINING := [20,40,60,80]
const SELL := {"sunroot":4, "berrybean":7}
# Hoe bonus in seconds. Water once per planting, after applying the hoe bonus.
const HOE_SECONDS := 3
const WATER_START_PERCENT := 5
const WATER_POINTS_PER_LEVEL := 2
const WATER_TOOL_CAP := 40
const WATER_TOTAL_CAP := 60
const STAT_PER_LEVEL := {"sword": 1, "shield": 1, "helmet": 1, "chestplate": 1, "gloves": 1, "boots": 1}

static func extra_chance(level: int) -> int:
	return (level-1)*EXTRA_CHANCE_PER_LEVEL

# The field level is also the largest possible harvest before Figgy's bonus.
static func harvest_amount(level: int, roll: int) -> int:
	return randi_range(2,level) if roll<extra_chance(level) else 1

static func cost(item: String, level: int) -> int:
	if item==FIELD:
		return FIELD_COST[level-1] if level>=1 and level<FIELD_MAX else 0
	return UPGRADE_BASE.get(item,0) * level

static func power(item: String, level: int) -> int:
	if item == "watering_can":
		return mini(WATER_TOOL_CAP, WATER_START_PERCENT + (level - START_LEVEL) * WATER_POINTS_PER_LEVEL)
	return STAT_PER_LEVEL.get(item,0) * level

static func water_percent(level: int, helper_points: int = 0) -> int:
	return mini(WATER_TOTAL_CAP, power("watering_can",level) + maxi(0,helper_points))

const BATTLE_UPGRADE := 15
const HEAL_PER_PET := 5

static func floor_reward(stage: int) -> int:
	var base := 2+floori(stage/10.0)
	return base*6 if stage%100==0 else (base*3 if stage%10==0 else base)
