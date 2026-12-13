extends Node2D

const Art = preload("res://item_art.gd")
const Progress = preload("res://progress.gd")
const DURATIONS := {Progress.HOE: 0.75, Progress.CAN: 0.95, Progress.SWORD: 0.48}
var item := ""
var equipped := ""
var active := ""
var elapsed := 0.0
var duration := 0.0
var side := 1.0

func equip(value: String) -> void:
	equipped = value
	if active.is_empty():
		display_item(value)

func display_item(value: String) -> void:
	if value != item:
		item = value
		queue_redraw()

# Actions only override the displayed item. Never mutate the selected inventory slot.
func play_action(value: String, target: Vector2) -> void:
	active = value
	elapsed = 0.0
	duration = DURATIONS.get(value,0.45)
	side = -1.0 if target.x < 0 else 1.0
	visible = true
	display_item(value)
	queue_redraw()

func update_pose(feet: Vector2, facing: int, bob: float, delta: float) -> void:
	if not active.is_empty():
		elapsed += delta
		if elapsed >= duration:
			active = ""
			display_item(equipped)
		queue_redraw()
	var working := not active.is_empty()
	var facing_side := side if working else (-1.0 if facing == 1 else 1.0)
	visible = working or facing != 3
	position = feet + Vector2(24 * facing_side,-34 + bob)

func _draw() -> void:
	if active.is_empty():
		Art.icon(self,item,Vector2.ZERO,1.5)
		return
	var t := clampf(elapsed/duration,0.0,1.0)
	var swing := smoothstep(0.18,0.49,t) - smoothstep(0.69,1.0,t)
	match active:
		Progress.HOE, Progress.SWORD:
			# Pivot at the grip, then follow through toward the target.
			var angle := -0.85 + swing * (2.05 if active == Progress.HOE else 1.90)
			draw_set_transform(Vector2(0,9*swing),angle*side,Vector2(side,1))
			Art.icon(self,item,Vector2(14,-14),3.0)
			draw_set_transform(Vector2.ZERO)
			if active == Progress.HOE and t > 0.46 and t < 0.87:
				var phase := (t-0.46)/0.41
				for i in 4:
					var pt := Vector2(side*(26+phase*(i*9-10)),27-14*sin(phase*PI)+i%2*5)
					draw_rect(Rect2(pt,Vector2(5,4)),Color("f1ba62") if i%2 else Color("955334"))
		Progress.CAN:
			var pour := smoothstep(0.0,0.28,t) - smoothstep(0.72,1.0,t)
			draw_set_transform(Vector2(0,-5*pour),0.68*side*pour,Vector2(-side,1))
			Art.icon(self,item,Vector2(-10,0),3.0)
			draw_set_transform(Vector2.ZERO)
			for i in 6:
				var phase := (t - 0.21 - 0.086*i)/0.29
				if phase >= 0 and phase <= 1:
					var pt := Vector2(side*(29+phase*(8+i%3*4)),5+phase*phase*31)
					draw_rect(Rect2(pt,Vector2(4,6)),Color("55bde8"))
					draw_rect(Rect2(pt,Vector2(3,2)),Color("ccfaff"))
		_:
			Art.icon(self,item,Vector2(5*side,-10*sin(t*PI)),1.8)
