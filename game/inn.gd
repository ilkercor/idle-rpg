extends RefCounted

# The three employees belong only to the inn. A level is also the number of tables.
const ROLES := ["chef","waiter","cashier"]
const NAMES := ["Biscuit","Sprig","Copper"]
const JOBS := ["Chef","Waiter","Cashier"]
const RESTORE := 1000
const TABLES := [250,500,900,1500,2400,3600,5200,7200]
const TRAIN := [150,400,900,1800]
const CAP := 8*3600

static func fresh() -> Dictionary:
	return {"level":0,"chef":0,"waiter":0,"cashier":0,"since":0.0,"progress":0.0}

static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	for key in fresh():
		var n = data.get(key)
		if not (n is float or n is int) or not is_finite(n) or n<0: return false
		if key not in ["since","progress"] and n!=floor(n): return false
	if data.level>9 or data.progress>=1: return false
	if data.level==0: return data.chef==0 and data.waiter==0 and data.cashier==0 and data.since==0 and data.progress==0
	for role in ROLES:
		if data[role]<1 or data[role]>5: return false
	return true

static func price(data: Dictionary,key: String) -> int:
	if data.level==0: return RESTORE if key=="restore" else 0
	if key=="level" and data.level<9: return TABLES[int(data.level)-1]
	if key in ROLES and data[key]<5: return TRAIN[int(data[key])-1]
	return 0

static func seconds(rank: int) -> int:
	return 60-10*(rank-1)

static func cycle(data: Dictionary) -> int:
	return seconds(data.chef)+seconds(data.waiter)

static func payout(data: Dictionary) -> int:
	return 4+int(data.cashier)

static func rate(data: Dictionary) -> float:
	return 3600.0*data.level*payout(data)/cycle(data)

static func preview(data: Dictionary,key: String) -> Dictionary:
	var next := data.duplicate()
	if price(data,key)==0: return next
	if key=="restore":
		next.level = 1
		for role in ROLES: next[role] = 1
	else:
		next[key] += 1
	return next

# Tables share a staggered payment clock. Retain fractional service on upgrades.
static func services(data: Dictionary,now: float) -> float:
	return data.progress+clampf(now-data.since,0,CAP)*data.level/cycle(data)

static func settle(data: Dictionary,now: float) -> int:
	if data.level==0 or now<=data.since: return 0
	var progress := services(data,now)
	var bills := floori(progress)
	data.progress = progress-bills
	data.since = now
	return bills*payout(data)
