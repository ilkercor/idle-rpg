extends Node2D

const Art = preload("res://item_art.gd")
const Paths = preload("res://paths.gd")
const Progress = preload("res://progress.gd")
var state: Progress
var selected := -1
var flash := [0.0,0.0,0.0,0.0]

func pulse(i: int) -> void:
	flash[i] = 1.0

func _process(delta: float) -> void:
	for i in 4:
		if flash[i] > 0.0:
			flash[i] = maxf(0,flash[i]-delta*2)
			queue_redraw()

func box(x: float,y: float,w: float,h: float,ink: String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(ink))

func _draw() -> void:
	var now := Time.get_unix_time_from_system()
	var rng := RandomNumberGenerator.new()
	rng.seed = 794
	for i in 4:
		draw_set_transform(Paths.BEDS[i])
		box(-61,-43,122,99,"43322980")
		box(-57,-48,114,97,"482b25")
		box(-54,-45,108,89,"b9753f")
		box(-53,-45,106,4,"ffcf7a")
		box(-49,-40,98,80,"653528")
		var wet := state.watered[i] > 0
		box(-46,-33,94,72,"56363c" if wet else "87452c")
		for y in [-28,-5,18]:
			box(-42,y,84,9,"653428")
			box(-42,y+9,84,3,"79505b" if wet else "a96136")
			if state.tilled[i] > 0:
				box(-42,y-4,84,4,"f5b659")
			if wet:
				for x in [-31,2,28]:
					box(x,y+3,6,3,"8ad8e0")
		for n in 75:
			box(rng.randi_range(-44,39),rng.randi_range(-34,34),rng.randi_range(2,6),3,
				["b56b40","d88b4d","4e2d28","6e3624"][rng.randi_range(0,3)])
		for x in [-56,44]:
			for y in [-49,34]:
				box(x-2,y-2,16,18,"462729")
				box(x,y,12,14,"ae6533")
				box(x,y,12,7,"ffd683")
				box(x+3,y+2,6,3,"d18c46")
		if state.needs_till[i]:
			box(-24,-24,48,48,"482b25")
			box(-22,-22,44,44,"ffcd74")
			box(-19,-19,38,38,"443145")
			Art.icon(self,Progress.HOE,Vector2.ZERO,2)
		if state.planted[i] > 0:
			var left: int = state.remaining(i, now)
			for x in [-22,18]:
				for y in [-10,22]:
					draw_set_transform(Paths.BEDS[i]+Vector2(x,y))
					plant(left, state.crops[i] == Progress.BERRY)
			draw_set_transform(Paths.BEDS[i])
			if left > 0:
				if not wet:
					Art.icon(self,Progress.CAN,Vector2(41,-34),1.6)
				box(-36,29,72,8,"422431")
				box(-34,31,68*clampf((now-state.planted[i])/state.grow_duration(i),0.0,1.0),4,"c9fa67")
		if selected == i:
			for x in [-1,1]:
				for y in [-1,1]:
					var edge := Vector2(60*x,52*y)
					draw_polyline(PackedVector2Array([edge-Vector2(17*x,0),edge,edge-Vector2(0,17*y)]),Color("fffaab"),5)
		if flash[i] > 0:
			for n in 8:
				var pt: Vector2 = Vector2.from_angle(n*PI/4)*(75-flash[i]*48) - Vector2(0,30*(1-flash[i]))
				draw_circle(pt,4*flash[i],Color("ffef83"))

func plant(left: int, berry: bool) -> void:
	var tall: bool = left < state.GROW_SECONDS/2
	var height := 22 if tall else 13
	box(-11,-5,25,7,"492326")
	if berry:
		box(-2,-height-2,5,height,"205b47")
		for side in [-1,1]:
			var x := -15 if side < 0 else 0
			box(x,-height,15,9,"143940")
			box(x+2,-height-2,12,7,"35945d")
			box(x+3,-height-3,9,3,"7ee080")
		if tall:
			box(-5,-height-9,11,11,"25784c")
			box(-3,-height-10,7,6,"93eb82")
			box(-3,-height-12,5,4,"ffafd4")
		if left == 0:
			for pt in [Vector2(-12,-16),Vector2(2,-17),Vector2(-5,-10)]:
				box(pt.x-1,pt.y-1,13,12,"4d2038")
				box(pt.x,pt.y,10,9,"ba2867")
				box(pt.x,pt.y,9,6,"ff5797")
				box(pt.x+2,pt.y+1,4,3,"ffe0db")
		return
	if left == 0:
		box(-11,-14,22,14,"742e1d")
		box(-8,-18,16,20,"f08121")
		box(-10,-14,18,10,"ffbd27")
		box(-7,-13,7,5,"fff698")
	box(-2,-height,5,10,"214c27")
	for side in [-1,1]:
		var x := -16 if side < 0 else 0
		box(x,-height-5,16,10,"153c29")
		box(x+2,-height-7,12,8,"6aad25")
		box(x+3,-height-7,10,3,"caf450")
	if tall:
		box(-4,-height-14,10,12,"286532")
		box(-3,-height-15,7,10,"a3dd41")
