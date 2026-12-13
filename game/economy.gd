extends RefCounted
# Active balance settings. Keep stable transaction IDs across balance changes.
# Starting wallet is empty. Each entry below is paid once per save.
const REWARDS := {"first_steps": 100, "gear_up": 100}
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
const HARVEST_CROP := 1
const LOAD_LIMIT := 4
const TRIP_SECONDS := 4.0
const BUY := {"sunroot_seed":2, "berrybean_seed":4, "pet_food":2}
const UNLOCK := {"dewbun_egg":30,"pippo_egg":35,"figgy_egg":50,"miso_egg":60,"cindercub_egg":25}
const TRAINING := [20,40,60,80]
const SELL := {"sunroot":4, "berrybean":7}
# Hoe bonus in seconds. Water once per planting, after applying the hoe bonus.
const HOE_SECONDS := 3
const WATER_START_PERCENT := 5
const WATER_POINTS_PER_LEVEL := 2
const WATER_TOOL_CAP := 40
const WATER_TOTAL_CAP := 60
const STAT_PER_LEVEL := {"sword": 1, "shield": 1, "helmet": 1, "chestplate": 1, "gloves": 1, "boots": 1}

static func cost(item: String, level: int) -> int:
	return UPGRADE_BASE.get(item,0) * level

static func power(item: String, level: int) -> int:
	if item == "watering_can":
		return mini(WATER_TOOL_CAP, WATER_START_PERCENT + (level - START_LEVEL) * WATER_POINTS_PER_LEVEL)
	return STAT_PER_LEVEL.get(item,0) * level

static func water_percent(level: int, helper_points: int = 0) -> int:
	return mini(WATER_TOTAL_CAP, power("watering_can",level) + maxi(0,helper_points))
