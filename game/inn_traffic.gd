extends RefCounted
const Inn = preload("res://inn.gd")
const Art = preload("res://inn_pixels.gd")
const ENTRY := Vector2(602,682)
const EXIT := Vector2(682,700)
const TILL := Vector2(1030,412)
const KITCHEN := Vector2(262,364)
const ORDER := [4,1,7,3,5,0,2,6,8]
const SPEED := [66,59,78,72,89]
# Separate lanes for the two directions. Distances are measured from each lane's start.
const INBOUND := [Vector2(689,70),Vector2(708,139),Vector2(719,217),Vector2(706,305),Vector2(670,336),Vector2(558,336),Vector2(530,336),Vector2(530,305)]
const OUTBOUND := [Vector2(480,305),Vector2(480,374),Vector2(657,374),Vector2(714,366),Vector2(741,315),Vector2(759,217),Vector2(751,122),Vector2(735,70)]
var road := []
var seats := {}
var leaving := []
var clock := 0.0
var next_guest := 0.0
var serial := 0
var waiter := KITCHEN
var carrying := -1
var service_route := []
var customer := {}
var payment := -10.0
var tip := 0

static func table(i: int) -> Vector2:
	return Vector2(396+244*(i%3),319+134*floori(i/3.0))

static func lane_point(lane: Array,d: float) -> Vector2:
	for i in range(1,lane.size()):
		var length: float = lane[i-1].distance_to(lane[i])
		if d<=length: return lane[i-1].move_toward(lane[i],d)
		d -= length
	return lane.back()

static func length_of(lane: Array) -> float:
	var length := 0.0
	for i in range(1,lane.size()): length += lane[i-1].distance_to(lane[i])
	return length

var length_in := length_of(INBOUND)
var length_out := length_of(OUTBOUND)

func guest() -> Dictionary:
	var kind := serial%Art.TYPES.size()
	serial += 1
	return {"kind":kind,"speed":SPEED[kind],"d":0.0,"out":false,"at":ENTRY,"v":Vector2.ZERO,"route":[],"served":false,"age":0.0}

func free_table(level: int) -> int:
	for n in level:
		var i: int = ORDER[n]
		if seats.has(i): continue
		# One arrival per column keeps the turn behind each chair clear.
		var occupied := false
		for other in seats:
			if other%3==i%3 and not seats[other].route.is_empty(): occupied = true
		if not occupied: return i
	return -1

func arrive(person: Dictionary,i: int) -> void:
	var end := table(i)-Vector2(0,16)
	var aisle := end.x-99
	person.route = [Vector2(602,662),Vector2(aisle,662),Vector2(aisle,end.y),end]
	seats[i] = person

func walk(person: Dictionary,delta: float,others: Array) -> void:
	person.v = Vector2.ZERO
	if person.route.is_empty() or is_same(person,customer): return
	var target: Vector2 = person.route[0]
	if person.get("pause",0)>0:
		person.pause -= delta
		return
	# Wait at the edge of the cross aisle until a passing guest clears it.
	if person.at.y==662 and target.y<624:
		for other in leaving:
			if other.at.y==624 and absf(other.at.x-person.at.x)<90: return
	var next: Vector2 = person.at.move_toward(target,person.speed*1.65*delta)
	for other in others:
		if is_same(person,other): continue
		var gap := next.distance_squared_to(other.at)
		if gap<34*34 and gap<person.at.distance_squared_to(other.at): return
	person.v = target-person.at
	person.at = next
	if person.at==target:
		person.route.pop_front()
		if target==TILL:
			customer = person

func street(level: int,delta: float,pace: float) -> void:
	var limits := [length_in,length_out]
	var incoming := 0
	for person in road.duplicate():
		var lane := int(person.out)
		var available := free_table(level)
		if not person.out and available<0:
			limits[0] = minf(limits[0],length_in-112)
		var prior: float = person.d
		person.d = maxf(person.d,minf(limits[lane],person.d+person.speed*delta))
		person.moving = prior!=person.d
		limits[lane] = person.d-88
		if person.out and person.d>=length_out:
			road.erase(person)
		elif not person.out and person.d>=length_in and available>=0 and not seats.values().any(func(p): return p.at.distance_to(ENTRY)<42):
			road.erase(person)
			arrive(person,available)
		elif not person.out:
			incoming += 1
	if clock>=next_guest and road.size()<4 and incoming<2 and limits[0]>=0:
		road.append(guest())
		next_guest = clock+(12.0/level+1.2)/pace
	var ready := leaving.find_custom(func(p): return p.route.is_empty())
	if ready>=0 and road.size()<4 and limits[1]>=0:
		var person: Dictionary = leaving.pop_at(ready)
		person.d = 0.0
		person.out = true
		road.append(person)

func tick(data: Dictionary,delta: float,remaining: float) -> void:
	# Rebuild a service already underway when loading near a payment.
	if serial==0 and remaining<35.0:
		var diner := guest()
		diner.served = true
		diner.age = 8.0
		if remaining<8.0:
			diner.at = TILL
			diner.route = exit_route()
			customer = diner
			leaving.append(diner)
		else:
			diner.at = table(ORDER[0])-Vector2(0,16)
			seats[ORDER[0]] = diner
	clock += delta
	# Keep the single checkout lane moving at peak table and staff levels.
	var pace := maxf(1.0,16.0*data.level/Inn.cycle(data))
	var elapsed := delta*pace
	while elapsed>0:
		var step := minf(elapsed,0.04)
		move_guests(data,step,remaining*pace,pace)
		elapsed -= step

func move_guests(data: Dictionary,delta: float,remaining: float,pace: float) -> void:
	street(data.level,delta,pace)
	var others := leaving+seats.values()
	for person in leaving: walk(person,delta,others)
	for i in seats.keys():
		var person: Dictionary = seats[i]
		walk(person,delta,others)
		if not person.route.is_empty(): continue
		person.age += delta
		if not person.served and carrying<0 and waiter==KITCHEN and person.age>=Inn.seconds(data.chef)/12.0:
			carrying = i
			var lane := table(i).y+60
			service_route = [Vector2(KITCHEN.x,lane),Vector2(table(i).x-74,lane)]
		if person.served and person.age>=8.0 and (leaving.is_empty() or (leaving.size()==1 and leaving[0].route.size()<=3 and customer.is_empty())):
			# Time the walk so guests spend most of the service at their table.
			var distance: float = TILL.x-person.at.x+624-person.at.y+624-TILL.y
			if remaining>distance/(person.speed*1.65)+1.0: continue
			var aisle: float = table(i).x+99
			person.route = [Vector2(aisle,person.at.y),Vector2(aisle,624),Vector2(TILL.x,624),TILL]+exit_route()
			leaving.append(person)
			seats.erase(i)
	if service_route.is_empty(): return
	var target: Vector2 = service_route[0]
	var speed := 168.0*60/Inn.seconds(data.waiter)
	waiter = waiter.move_toward(target,speed*delta)
	if waiter!=target: return
	service_route.pop_front()
	if carrying>=0 and service_route.is_empty():
		service_route = [Vector2(KITCHEN.x,waiter.y),KITCHEN]
		seats[carrying].served = true
		seats[carrying].age = 0
		carrying = -1

func exit_route() -> Array:
	return [Vector2(1176,414),Vector2(1176,700),EXIT]

func paid(amount: int) -> void:
	customer.pause = 1.6
	customer = {}
	payment = clock
	tip = amount
