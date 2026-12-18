extends Node2D

const Paths = preload("res://paths.gd")
const MEADOW = preload("res://art/meadow.png")
const CLINIC = preload("res://art/clinic.png")

const Yard = preload("res://training_yard.gd")
const YARD = preload("res://art/training_yard.png")

# Cover the disused construction site behind the clinic.
const LAWN := [
	Vector2(736,220),Vector2(754,174),Vector2(836,150),Vector2(912,156),
	Vector2(949,137),Vector2(1075,134),Vector2(1090,170),Vector2(1163,199),
	Vector2(1181,240),Vector2(1165,292),Vector2(1140,310),Vector2(1100,322),
	Vector2(1040,330),Vector2(1004,323),Vector2(945,326),Vector2(906,331),
	Vector2(861,322),Vector2(820,318),Vector2(764,299),Vector2(741,259)]

# Clear the old egg pen using the uninterrupted meadow south of it.
const CLEARING := [
	Vector2(1090,492), Vector2(1095,448), Vector2(1128,430), Vector2(1127,401),
	Vector2(1150,365), Vector2(1216,335), Vector2(1256,327), Vector2(1297,337),
	Vector2(1344,382), Vector2(1478,382), Vector2(1512,461), Vector2(1498,500),
	Vector2(1434,518), Vector2(1356,513), Vector2(1306,528), Vector2(1281,507),
	Vector2(1150,510)]
# Continue the road where the old roof overlapped its southern edge.
const ROAD := [
	Vector2(1170,348),Vector2(1212,333),Vector2(1260,323),Vector2(1300,330),
	Vector2(1312,346),Vector2(1260,354),Vector2(1192,362),Vector2(1172,358)]
const STUMP := [
	Vector2(1260,854),Vector2(1328,786),Vector2(1397,792),Vector2(1444,852),
	Vector2(1402,881),Vector2(1290,870)]

func patch(points: Array, sample: Vector2) -> void:
	var vertices := PackedVector2Array()
	var uv := PackedVector2Array()
	for point in points:
		vertices.append(point)
		uv.append((point+sample)/MEADOW.get_size())
	draw_colored_polygon(vertices,Color.WHITE,uv,MEADOW)

func _ready() -> void:
	# The clinic's eaves occlude the inn path and guests, below the player.
	var clinic := Sprite2D.new()
	clinic.name = "PetCenter"
	clinic.texture = CLINIC
	clinic.position = Paths.CENTER.get_center()
	clinic.scale = Paths.CENTER.size / CLINIC.get_size()
	clinic.z_index = 1
	add_child(clinic)

func _draw() -> void:
	# Continue the canopy into the strip behind the top controls.
	draw_set_transform(Vector2.ZERO,0,Vector2(1,-1))
	draw_texture_rect_region(MEADOW,Rect2(0,0,1672,96),Rect2(0,0,1672,30))
	draw_set_transform(Vector2.ZERO)
	patch(LAWN,Vector2(112,422))
	patch(CLEARING,Vector2(-62,220))
	patch(ROAD,Vector2(132,-9))
	patch(STUMP,Vector2(-180,-170))
	draw_texture_rect(YARD,Paths.TRAINING,false)
	Yard.bench(self)
