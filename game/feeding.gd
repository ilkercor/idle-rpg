extends RefCounted

const Paths = preload("res://paths.gd")
const HOME := Vector2(504,464)
const SHOP := Vector2(216,792)
const PAUSE := 0.85
var paths: Paths
var trail := Curve2D.new()
var route_key := []

func valid(job: Variant,kinds: Array) -> bool:
	if not job is Dictionary: return false
	if job.is_empty(): return true
	if job.get("target") not in ["shop","home","wait","done"] and job.get("target") not in kinds: return false
	for key in ["day","x","y","tx","ty","start","due"]:
		var n = job.get(key)
		if not (n is float or n is int) or not is_finite(n) or n<0: return false
	return job.day==int(job.day) and job.start<=job.due and maxf(job.x,job.tx)<1680 and maxf(job.y,job.ty)<944

func destination(s,kind: String,now: float) -> Vector2:
	if kind==s.DONKEY or kind in s.TRADERS:
		var pet: Dictionary = s.nest.pets[s.pet_index(kind)]
		var at := Paths.delivery_point(pet) if kind==s.DONKEY else Paths.market_point(pet,kind==s.ROCCO)
		for offset in [Vector2(48,0),Vector2(-48,0),Vector2(0,48),Vector2(0,-48)]:
			if paths.can_step(at+offset): return at+offset
		return at
	if kind==s.EGGS[0]: return Vector2(752,568)
	if kind==s.MONKEY: return Vector2(856,696)
	if kind==s.ELEPHANT: return Vector2(1112,552)
	if kind==s.MEDIC or s.producing(kind) or not s.patient(kind,now).is_empty(): return Paths.CENTER_DOOR
	return Paths.TRAINING_GATE

func route(job: Dictionary) -> Curve2D:
	if paths==null: paths = Paths.new()
	var a := Vector2(job.x,job.y)
	var b := Vector2(job.tx,job.ty)
	if route_key!=[a,b]:
		route_key = [a,b]
		trail.clear_points()
		trail.add_point(a)
		if a!=b:
			for point in paths.route(a,b): trail.add_point(point)
			trail.add_point(b)
	return trail

func move(job: Dictionary,target: String,to: Vector2,at: float,speed: float) -> void:
	job.target = target
	job.x = job.tx
	job.y = job.ty
	job.tx = to.x
	job.ty = to.y
	job.start = at
	job.due = at+route(job).get_baked_length()/speed+PAUSE

func position(job: Dictionary,now: float) -> Vector2:
	if job.is_empty(): return HOME
	if now>=job.due-PAUSE: return Vector2(job.tx,job.ty)
	var path := route(job)
	var progress := clampf((now-job.start)/maxf(0.001,job.due-job.start-PAUSE),0,1)
	return path.sample_baked(progress*path.get_baked_length())

func status(job: Dictionary) -> String:
	match job.get("target",""):
		"shop": return "To market"
		"wait": return "Needs Gold"
		"home": return "Returning"
		"done": return "Round complete"
		"": return "Feeds at 6 AM"
		_: return "Feeding"

# The route and every purchase/meal share a save. Only the current day needs food.
func advance(s,now: float) -> bool:
	var index: int = s.pet_index(s.CUB)
	if index<0: return false
	var job: Dictionary = s.nest.get("breakfast",{})
	var day: int = s.day_number(now)
	var start: float = s.dawn+(day-1)*s.DAY_SECONDS
	var price: int = s.Economy.BUY[s.FOOD]
	var fresh: bool = job.get("day",0)!=day
	if not fresh:
		if job.target=="done" or now<job.due: return false
		if job.target=="wait" and s.counts[s.FOOD]==0 and s.gold()<price and not s.hungry(now).is_empty(): return false
	if paths==null: paths = Paths.new()
	var speed: float = 175.0*(1+s.Economy.FEEDER_SPEED_BONUS*s.nest.pets[index].training/100.0)
	var before: Dictionary = s.field_snapshot()
	before.dungeon = s.dungeon.duplicate(true)
	if fresh:
		if job.is_empty(): start = now
		job = {"day":day,"tx":HOME.x,"ty":HOME.y}
		s.nest.breakfast = job
		move(job,"shop",SHOP,start,speed)
	while now>=job.due:
		var at := float(job.due)
		if job.target=="home":
			job.target = "done"
			break
		if job.target=="wait":
			at = now
		elif job.target=="shop":
			var missing: int = maxi(0,s.hungry(now).size()-s.counts[s.FOOD])
			var buy := mini(missing,floori(float(s.gold())/price))
			if buy>0:
				s.spending[s.FOOD] = s.spending.get(s.FOOD,0)+buy*price
				s._add(s.FOOD,buy)
		else:
			var pet: Dictionary = s.nest.pets[s.pet_index(job.target)]
			if not s.fed(pet,now) and s.counts[s.FOOD]>0:
				var boost: Dictionary = s.medic_boost()
				s.serve_meal(pet,now)
				if boost!=s.medic_boost(): s.Care.retime(s.dungeon.ward,now,boost,s.medic_boost())
				s.work_fields(now)
		var hungry: Array = s.hungry(now)
		if hungry.is_empty():
			move(job,"home",HOME,at,speed)
		elif s.counts[s.FOOD]==0:
			if s.gold()<price:
				job.target = "wait"
				break
			move(job,"shop",SHOP,at,speed)
		else:
			var next: String = s.CUB
			var nearest := INF
			var here := Vector2(job.tx,job.ty)
			for pet in hungry:
				if pet.kind==s.CUB: continue
				var distance := here.distance_squared_to(destination(s,pet.kind,now))
				if distance<nearest:
					next = pet.kind
					nearest = distance
			move(job,next,here if next==s.CUB else destination(s,next,now),at,speed)
	return s.commit_fields(before)
