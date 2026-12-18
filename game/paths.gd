extends RefCounted

# Feet and interaction anchors are in world pixels. All input modes share this grid.
const STEP := 16
const BEDS := [Vector2(840,456), Vector2(968,456), Vector2(840,568), Vector2(968,568)]
const MARKET := Rect2(106,610,192,152)
const CENTER := Rect2(730,43,462,308)
const CENTER_DOOR := Vector2(968,360)
const TRAINING := Rect2(1146,616,440,220)
const TRAINING_GATE := TRAINING.position + Vector2(220,240)
const OBSTACLES := [
	Rect2(TRAINING.position+Vector2(48,-6),Vector2(344,46)),
	Rect2(TRAINING.position+Vector2(12,39),TRAINING.size-Vector2(24,52)),
	Rect2(MARKET.position + Vector2(0,58), Vector2(192,94)),
	Rect2(569,395,147,119),
	Rect2(194,514,126,80), Rect2(313,804,175,90),
	Rect2(1484,515,116,62),
	Rect2(44,334,142,29), Rect2(295,324,163,35), Rect2(531,312,165,34)
]
var grid := AStarGrid2D.new()

func _init() -> void:
	grid.region = Rect2i(0, 0, 105, 59)
	grid.cell_size = Vector2(STEP,STEP)
	grid.offset = Vector2(8,8)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var id := Vector2i(x,y)
			grid.set_point_solid(id, blocked(grid.get_point_position(id)))

func blocked(p: Vector2) -> bool:
	if p.x < 106 or p.x > 1540 or (p.y > 825 and not Rect2(1080,825,328,59).has_point(p)):
		return true
	if p.y < 338 and not Rect2(1392,284,142,72).has_point(p):
		return true
	for obstacle in OBSTACLES:
		if obstacle.has_point(p):
			return true
	return bed_at(p) >= 0

func bed_at(p: Vector2) -> int:
	for i in BEDS.size():
		if Rect2(BEDS[i] - Vector2(64,56), Vector2(128,112)).has_point(p):
			return i
	return -1

func cell(p: Vector2) -> Vector2i:
	return Vector2i((p / STEP).floor())

func can_step(p: Vector2) -> bool:
	var id := cell(p)
	return grid.region.has_point(id) and not grid.is_point_solid(id)

func route(start: Vector2, goal: Vector2) -> PackedVector2Array:
	# A blocked target (including a crop) is approached from its nearest reachable side.
	var dest := cell(goal)
	var best := INF
	var choice := dest
	for x in range(dest.x-6, dest.x+7):
		for y in range(dest.y-6, dest.y+7):
			var id := Vector2i(x,y)
			if not grid.region.has_point(id) or grid.is_point_solid(id):
				continue
			var p := grid.get_point_position(id)
			var cost := p.distance_to(goal) + 0.25 * p.distance_to(start)
			if cost < best:
				best = cost
				choice = id
	if best == INF:
		return PackedVector2Array()
	return grid.get_point_path(cell(start),choice)

const DELIVERY_PATH := [Vector2(425,423),Vector2(507,541),Vector2(733,655),Vector2(843,680)]

static func delivery_point(pet: Dictionary) -> Vector2:
	var delivery_length := 0.0
	for i in range(1,DELIVERY_PATH.size()):
		delivery_length += DELIVERY_PATH[i-1].distance_to(DELIVERY_PATH[i])
	var distance: float = pet.get("travel",0)*delivery_length
	for i in range(1,DELIVERY_PATH.size()):
		var start: Vector2 = DELIVERY_PATH[i-1]
		var end: Vector2 = DELIVERY_PATH[i]
		var segment := start.distance_to(end)
		if distance<=segment:
			return start.lerp(end,distance/segment)
		distance -= segment
	return DELIVERY_PATH.back()

const ROUTES := [
	[Vector2(339,478),Vector2(375,542),Vector2(358,609),Vector2(342,677),Vector2(341,743),Vector2(294,786),Vector2(227,795),MARKET.position+Vector2(55,202)],
	[Vector2(1074,646),Vector2(985,742),Vector2(752,746),Vector2(540,767),Vector2(379,790),MARKET.position+Vector2(166,196)]]

static func market_point(pet: Dictionary,seller: bool) -> Vector2:
	var route: Array = ROUTES[0 if seller else 1]
	var step := float(pet.get("travel",0))*(route.size()-1)
	var i := mini(floori(step),route.size()-2)
	return route[i].lerp(route[i+1],step-i)
