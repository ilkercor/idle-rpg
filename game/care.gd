extends RefCounted

const BEDS := 5
const PODS := 5
const CYCLE := 300

# A bed's next admission uses the previous discharge time, even during offline play.
static func admit(ward: Array, kind: String, now: float, duration: float) -> void:
	var free := [now,now,now,now,now]
	for patient in ward:
		if patient.kind==kind: return
		var bed := int(patient.bed)
		free[bed] = maxf(free[bed],patient.end)
	var start: float = free.min()
	ward.append({"kind":kind,"bed":free.find(start),"start":start,"end":start+duration})

static func discharge(ward: Array, now: float, healed: Array=[]) -> void:
	var waiting := []
	for i in range(ward.size()-1,-1,-1):
		var patient: Dictionary = ward[i]
		if patient.end<=now or patient.kind in healed:
			ward.remove_at(i)
		elif patient.start>now and not healed.is_empty():
			waiting.push_front(ward.pop_at(i))
	for patient in waiting:
		admit(ward,patient.kind,now,patient.end-patient.start)

static func patient(ward: Array, kind: String, now: float) -> Dictionary:
	for p in ward:
		if p.kind==kind and p.end>now: return p
	return {}

static func valid_ward(ward: Variant, members: Array) -> bool:
	if not ward is Array: return false
	var seen := []
	var beds := [0,0,0,0,0]
	for p in ward:
		if not p is Dictionary or p.get("kind") not in members or p.kind in seen: return false
		for key in ["bed","start","end"]:
			var n = p.get(key)
			if not (n is float or n is int) or not is_finite(n) or n<0: return false
		if p.bed!=int(p.bed) or p.bed>=BEDS or p.end<=p.start or p.start<beds[int(p.bed)]: return false
		beds[int(p.bed)] = p.end
		seen.append(p.kind)
	return true
