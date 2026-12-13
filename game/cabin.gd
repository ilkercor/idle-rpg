extends Node2D

const CENTER := Vector2(640,360)
const ROOM := Rect2(280,120,720,480)
const BED := Rect2(335,230,120,231)
const DOOR := Rect2(567,544,146,56)
const PILLOW := Vector2(491,363)
const ENTRY := Vector2(640,534)
const FLOOR := Rect2(485,335,438,202)
var daylight := 0.0:
	set(value):
		daylight = value
		if material:
			material.set_shader_parameter("daylight",value)

func floor_point(p: Vector2) -> Vector2:
	return p.clamp(FLOOR.position,FLOOR.end)

func _ready() -> void:
	var light := ShaderMaterial.new()
	light.shader = preload("res://cabin.gdshader")
	material = light
	light.set_shader_parameter("daylight",daylight)

func _draw() -> void:
	draw_rect(Rect2(-4000,-4000,8000,8000),Color("191320"))
	draw_texture_rect(preload("res://art/cabin.png"),ROOM,false)
