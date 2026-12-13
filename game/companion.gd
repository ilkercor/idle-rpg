extends Node2D

const Progress = preload("res://progress.gd")
const Art = preload("res://item_art.gd")
const BODY := [
	"......########......",
	"....##LLLLLLLL##....",
	"...#LLWWLLLLLLMM#...",
	"..#LLWWLLLLLLLLMM#..",
	"..#LLLLLLLLLLLLMM#..",
	".#LLLLLLLLLLLLLLMM#.",
	".#LLL##LLLLLL##LMM#.",
	".#LLLW#LLLLLLW#LMM#.",
	".#LLL##LWWWWL##LMM#.",
	".#LPPPLWW##WWLPPPM#.",
	"..#LLLWWWDDWWWLMM#..",
	"...#MMLWWWWWWLMM#...",
	"....#MMMMMMMMMM#....",
	"....#LLLWWWWLLM#....",
	"...#LMLWWWWWWLMM#...",
	"...#MMLWWWWWWLMM#...",
	"....#MMWWWWWWMM#....",
	".....##########....."]
const BUN := [
	"...###..","..#LLL#.",".#LLMLL#",
	".#LMMML#","#LLMDDL#","#LMMDDM#","#LMMDDM#","#LMDDDM#",
	"#LMDMM#.",".#LMM#..","..###..."]
const EAR := ["..####..",".#LLLL#.","#LLMMLL#","#LMDDML#","#LMDMML#",".#LMMM#.","..####.."]
const FIRE := ["....#...","...#L#..","..#WW#..",".#LWWL#.","#MLWWLM#","#MLLLLM#",".#MMMM#.","..####.."]
const PALETTE := [
	{"#":"273052","L":"a3f2ef","M":"50bcd3","D":"4774bb","W":"fff8da","P":"fa9caa"},
	{"#":"492434","L":"ffab54","M":"dd603a","D":"9e3e35","W":"fff1aa","P":"ff7361"}]

static func pixels(c: CanvasItem, rows: Array, ink: Dictionary, at: Vector2, px: float, mirror: bool=false, blink: bool=false) -> void:
	for y in rows.size():
		var line: String = rows[y]
		for x in line.length():
			var key := line[x]
			if key==".":
				continue
			if blink and y in [6,7,8] and x in [5,6,13,14]:
				key = "#" if y==7 else "L"
			var offset := Vector2(line.length()-1-x if mirror else x,y)
			c.draw_rect(Rect2(at+offset*px,Vector2.ONE*px),Color(ink[key]))

static func portrait(c: CanvasItem,kind: String, feet: Vector2, px: float, t: float) -> void:
	var bun := kind==Progress.EGGS[0]
	var colors: Dictionary = PALETTE[0 if bun else 1]
	var origin := (feet-Vector2(10,20)*px).round()
	var wiggle := roundf(sin(t*5.0))
	if not bun:
		pixels(c,FIRE,colors,origin+Vector2(16,7+wiggle)*px,px)
	for side in [0,1]:
		pixels(c,[".####.","#LWWM#",".####."],colors,origin+Vector2(3+8*side,17)*px,px)
		if not bun:
			pixels(c,EAR,colors,origin+Vector2(12*side,-2)*px,px)
	pixels(c,BODY,colors,origin,px,false,fmod(t,3.2)>3.04)
	if bun:
		for side in [0,1]:
			pixels(c,BUN,colors,origin+Vector2(-4+20*side,2+side*wiggle)*px,px,side==1)

var state: Progress
var trail: Array[Vector2] = []
var clock := 0.0
var hop := 0.0
var last := -1
var emoting := false

func follow(target: Vector2, delta: float) -> void:
	visible = state.nest.active>=0
	if not visible:
		return
	if last!=state.nest.active:
		last = state.nest.active
		position = target+Vector2(-44,10)
		trail.clear()
		clock = 0
	clock += delta
	if trail.is_empty() or trail.back().distance_to(target)>5:
		trail.append(target)
	var moving := false
	while trail.size()>1 and position.distance_to(trail[0])<4:
		trail.pop_front()
	if trail.size()>1 and (position.distance_to(target)>54 or trail.size()>14):
		position = position.move_toward(trail[0],delta*320)
		moving = true
	hop = absf(sin(clock*10))*8 if moving else 0.0
	queue_redraw()

func _draw() -> void:
	var pet := state.companion()
	if pet.is_empty():
		return
	draw_set_transform(Vector2.ZERO,0,Vector2(1,0.32))
	draw_circle(Vector2.ZERO,21,Color("321c3477"))
	draw_set_transform(Vector2.ZERO)
	portrait(self,pet.kind,Vector2(0,-roundf(hop)),2.6 if pet.grown else 2.0,clock)
	if not emoting and not pet.grown and fmod(clock,8)<3:
		var pt := Vector2(0,-65-hop)
		draw_circle(pt,20,Color("432737"))
		draw_circle(pt,17,Color("fff1cd"))
		Art.icon(self,Progress.FOOD[pet.kind],pt,1.5)
