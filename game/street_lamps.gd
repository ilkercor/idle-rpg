extends Node2D

const Pixels = preload("res://companion.gd")
# Feet sit on the grass beside the paths, outside the interaction areas.
const POSTS := [Vector2(171,405), Vector2(444,602), Vector2(553,444),
	Vector2(667,699), Vector2(1245,408)]
const INK := {"#":"362335","s":"69505a","S":"a68574","b":"86462d","B":"cb7636",
	"h":"ffbd55","r":"b3472b","R":"f58238","w":"fff1ac","a":"ffb131","g":"628642"}
const LAMP := [
	"......##......",
	".....#hh#.....",
	"......##......",
	"....##RR##....",
	"...#hRRRrr#...",
	"..#hRRrrrrr#..",
	".#hRRrrrrrrr#.",
	"##############",
	".#BhBBBBBBb##.",
	"..#aaaaaaa#s#.",
	"..#awwwwaw#s#.",
	"..#awwwwaw#s#.",
	"..#awwwwaw#s#.",
	"..#awwwwaw#s#.",
	"..#aaaaaaa#s#.",
	".############.",
	"..#hBBBBbb#...",
	"...##sSs##....",
	"....#hBb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	".....#Bb#.....",
	"....##bb##....",
	"...#ShBBbs#...",
	"...#SSssss#...",
	"..#SSSsssss#..",
	".g##########g."]
const HEIGHT := 120
const GLASS := Vector2(0,36-HEIGHT)
var lights: Array[PointLight2D] = []
var halos: Array[Sprite2D] = []

func _ready() -> void:
	var falloff := GradientTexture2D.new()
	falloff.width = 256
	falloff.height = 256
	falloff.fill = GradientTexture2D.FILL_RADIAL
	falloff.fill_from = Vector2(0.5,0.5)
	falloff.fill_to = Vector2(1,0.5)
	falloff.gradient = Gradient.new()
	falloff.gradient.offsets = PackedFloat32Array([0,0.24,0.55,1])
	falloff.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.73),Color(1,1,1,0.26),Color(1,1,1,0)])
	var glow := CanvasItemMaterial.new()
	glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for feet: Vector2 in POSTS:
		var light := PointLight2D.new()
		light.texture = falloff
		light.position = feet + Vector2(0,-24)
		light.scale = Vector2(1.5,1.1)
		light.color = Color("ffb459")
		add_child(light)
		lights.append(light)
		var halo := Sprite2D.new()
		halo.texture = falloff
		halo.material = glow
		halo.position = feet + GLASS
		halo.scale = Vector2.ONE*0.42
		add_child(halo)
		halos.append(halo)

func set_daylight(sun: float) -> void:
	var warmth := 1.0-smoothstep(0.05,0.85,sun)
	for light in lights:
		light.enabled = warmth>0
		light.energy = 0.85*warmth
	for halo in halos:
		halo.visible = warmth>0
		halo.modulate = Color("ffae43",0.65*warmth)

func _draw() -> void:
	for feet: Vector2 in POSTS:
		draw_set_transform(feet,0,Vector2(1,0.27))
		draw_circle(Vector2.ZERO,24,Color("301a3366"))
		draw_set_transform(Vector2.ZERO)
		Pixels.pixels(self,LAMP,INK,feet-Vector2(21,HEIGHT),3)
