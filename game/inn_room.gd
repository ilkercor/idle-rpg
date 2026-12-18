extends Node2D
const Art = preload("res://inn_pixels.gd")
const Traffic = preload("res://inn_traffic.gd")
const Inn = preload("res://inn.gd")
const TILL_COIN := Vector2(1090,242)
const ROOM := Rect2(64,88,1152,616)
const EXIT := Rect2(563,634,154,76)
const BG = preload("res://art/clinic_room.png")
const FARM = preload("res://art/meadow.png")
const MEAL := ["....oo.....","...oyo.....","..#ggogy#..",".#wgggggw#.","#xwwwwwwwx#",".#xxxxxxx#.","..#######.."]
const CANDLE := ["..y..",".ywy.","..o..",".www.",".wff.",".wff.","#ggg#"]
const KEG := ["..######..",".#hhhmmh#.","#hmmmbbmb#","#iiiiiiii#","#hmbbmbbm#","#hmbbmbbm#","#hmbbmbbm#","#iiiiiiii#","#hmbbmbbm#",".########."]
const POT := ["..########..","..#oyyygo#..","##xxxxxxxx##","#jiijjjjijj#",".#xijjjjjj#.",".#xijjjjjj#.","..#iijjjj#..","...######..."]
const TILL := ["...######...","...#gwwg#...","...#gyyg#...","..########..","..#gbmbbg#..",".#gggggggg#.",".#bybybyby#.","#gggggggggg#","#bbbgwwgbbb#","############"]
const MUG := ["..wwww...","..wffww..",".wwwwww..",".gyygg##.",".gyogbg#.",".gyogbg#.",".gyogg##.",".hgggh...","..###...."]
const ENTRY := Vector2(532,656)
const WALK_AREA := Rect2(109,273,1062,406)
const CELL := 8
var floor_grid := AStarGrid2D.new()

func _ready() -> void:
	floor_grid.region = Rect2i(0,0,160,90)
	floor_grid.cell_size = Vector2.ONE*CELL
	floor_grid.offset = Vector2.ONE*CELL/2
	floor_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	floor_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	floor_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	floor_grid.update()
	for y in 90:
		for x in 160:
			var id := Vector2i(x,y)
			floor_grid.set_point_solid(id,not clear_floor(floor_grid.get_point_position(id)))

func clear_floor(point: Vector2) -> bool:
	if not WALK_AREA.has_point(point): return false
	if point.x<265 or point.x>1015:
		if point.y<404 or (point.y>=512 and point.y<580): return false
	for i in 9:
		var d := point-Traffic.table(i)
		if absf(d.x)<88 and d.y>=-35 and d.y<52: return false
		if absf(d.x)<46 and d.y>=-63 and d.y<0: return false
	return true

func cell(point: Vector2) -> Vector2i:
	return Vector2i((point/CELL).floor())

func can_walk(point: Vector2) -> bool:
	return WALK_AREA.has_point(point) and not floor_grid.is_point_solid(cell(point))

func steps(start: Vector2,goal: Vector2) -> PackedVector2Array:
	var dest := cell(goal)
	var best := INF
	var target := cell(start)
	# A tap on furniture walks up to its closest accessible edge.
	for y in range(dest.y-16,dest.y+17):
		for x in range(dest.x-16,dest.x+17):
			var id := Vector2i(x,y)
			if not floor_grid.region.has_point(id) or floor_grid.is_point_solid(id): continue
			var point := floor_grid.get_point_position(id)
			var score := point.distance_to(goal)+0.06*point.distance_to(start)
			if score<best:
				best = score
				target = id
	return floor_grid.get_point_path(cell(start),target)

var state
var traffic := Traffic.new()
var frame_time := 0.0

func _process(delta: float) -> void:
	if state.inn.level==0: return
	frame_time += delta
	if frame_time<1.0/30: return
	var remaining: float = (1.0-Inn.services(state.inn,Time.get_unix_time_from_system()))*Inn.cycle(state.inn)/state.inn.level
	traffic.tick(state.inn,minf(frame_time,0.1),remaining)
	frame_time = 0.0
	if visible: queue_redraw()

func box(x: float,y: float,w: float,h: float,color: String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(color))

func timber(at: Vector2,w: int,h: int) -> void:
	var x := at.x
	var y := at.y
	box(x+4,y+10,w,h+4,"38182b72")
	box(x,y,w,h+8,"331a2b")
	box(x+3,y+4,w-6,h+1,"813d31")
	box(x+3,y+3,w-6,h-5,"bd683b")
	for j in range(4,h-4,12):
		box(x+4,y+j,w-8,2,"e69a51")
		box(x+4,y+j+9,w-8,2,"8d432d")
		box(x+12+(j*3)%(w-44),y+j+5,21,2,"a25132")
	for side in [x+5,x+w-10]:
		box(side,y+5,5,5,"ffcf69")
		box(side,y+h-10,5,5,"61312a")

func table(i: int,active: bool) -> void:
	var at := Traffic.table(i)
	var x := at.x
	var y := at.y
	var person: Dictionary = traffic.seats.get(i,{})
	box(x-72,y+4,144,46,"57243766")
	if not active:
		for side in [x-47,x+32]:
			box(side,y+5,15,30,"4e2931")
			box(side+3,y+8,6,24,"944b32")
		draw_set_transform(at,-0.13 if i%2 else 0.13)
		timber(Vector2(-60,-19),54,35)
		draw_set_transform(at,0.26 if i%2 else -0.23)
		timber(Vector2(5,-8),53,29)
		draw_set_transform(Vector2.ZERO)
		for j in 5:
			box(x-31+(i*12+j*43)%68,y+26+(j*9)%17,7+j,4,"824337")
		box(x-22,y-14,44,31,"47253a")
		box(x-19,y-11,38,25,"753e39")
		for j in 5:
			for d in [-1,1]: box(x-10+j*4,y-9+(j if d==1 else 4-j)*4,5,5,"ffbe68")
		return
	for side in [x-51,x+36]:
		box(side,y,15,43,"462332")
		box(side+3,y+4,6,35,"ac5a34")
	timber(Vector2(x-33,y-72),66,54)
	box(x-24,y-64,48,39,"952e44")
	if not person.is_empty() and person.route.is_empty():
		Art.guest(self,person.kind,at-Vector2(0,16),3,traffic.clock,Vector2.ZERO,true)
	timber(Vector2(x-70,y-24),140,50)
	box(x-25,y-21,50,54,"f5ce85")
	box(x-22,y-21,44,54,"b63845")
	for j in 5: box(x-20+9*j,y+28,5,7,"f2b85a")
	Art.sprite(self,"candle",CANDLE,at+Vector2(39,-37),3)
	Art.sprite(self,"mug",MUG,at+Vector2(-55,-21),2)
	if person.get("served",false):
		Art.sprite(self,"meal",MEAL,at+Vector2(-16,-17),3)
		for j in 2:
			var rise := fmod(traffic.clock*16+12*j,24)
			box(x-7+j*13+sin(rise/4)*3,y-24-rise,3,6,"fff3bcac")

func counter(x: float,y: float) -> void:
	for j in 3:
		box(x+4+j*48,y+25,47,47,"47202a")
		box(x+8+j*48,y+28,39,40,"8c402e")
		box(x+12+j*48,y+31,31,33,"b4572f")
		box(x+24+j*48,y+42,8,8,"ffc969")
	timber(Vector2(x,y),150,33)

func interior() -> void:
	box(-4000,-4000,8000,8000,"1b131f")
	draw_texture_rect(BG,ROOM,false,Color("ffecd9"))
	# Ruby runners, a brass tankard sign and two oak service counters.
	for x in [112,1020]:
		box(x,279,148,321,"632732")
		box(x+5,284,138,311,"ecaa56")
		box(x+9,288,130,303,"952d41")
		for j in 12:
			box(x+16,302+j*24,116,4,"b44540")
	for band in [[68,"482334"],[63,"f4ba52"],[58,"843834"],[53,"512235"]]:
		draw_circle(Vector2(640,181),band[0],Color(band[1]))
	Art.sprite(self,"mug",MUG,Vector2(596,136),10)
	var t := traffic.clock
	# Hearth set into the old timber wall.
	for j in 21:
		var half := minf(54,roundf(sqrt(maxf(0,54*54-pow(maxi(0,53-j*4),2)))))
		box(168-half,144+j*4,2*half,4,"49242a")
		if half>14: box(178-half,144+j*4,2*half-20,4,"291827")
	for j in 7:
		var x := 132+j*11
		var h := 13+floori(5*sin(t*7+j)+7*sin(j*2+t*4))+12
		box(x,219-h,10,h,"ce4322")
		box(x+2,227-h,7,h-8,"ff9020")
		box(x+3,214-h/3,5,h/3,"ffdf64")
	box(119,219,98,7,"64362e")
	box(115,218,106,3,"dca35b")
	Art.staff(self,0,Vector2(169,319),4,t)
	counter(94,319)
	Art.sprite(self,"pot",POT,Vector2(135,305),5)
	Art.sprite(self,"meal",MEAL,Vector2(204,310),3)
	Art.sprite(self,"candle",CANDLE,Vector2(109,302),3)
	for j in 3:
		var rise := fmod(t*29+15*j,44)
		box(149+14*j+sin(rise/5)*4,296-rise,5,9,"fff4b7ac")
	Art.staff(self,2,Vector2(1112,318),4,t)
	counter(1037,319)
	Art.sprite(self,"till",TILL,Vector2(1102,299),5)
	Art.sprite(self,"candle",CANDLE,Vector2(1160,300),3)
	for x in [116,175,1051,1102]:
		Art.sprite(self,"keg",KEG,Vector2(x,520),5)
	for i in 9:
		table(i,Traffic.ORDER.find(i)<state.inn.level)
	for person in traffic.seats.values():
		if not person.route.is_empty(): Art.guest(self,person.kind,person.at,3,t,person.v)
	for person in traffic.leaving: Art.guest(self,person.kind,person.at,3,t,person.v)
	Art.staff(self,1,traffic.waiter,3,t)
	var sale := t-traffic.payment
	if sale<1.5:
		for i in 3:
			var rise := sale-0.21*i
			if rise>0 and rise<1:
				var coin := TILL_COIN+Vector2(i*15,-48*rise-18*sin(PI*rise))
				draw_circle(coin,7,Color("934221"))
				draw_circle(coin,5,Color("ffcf37"))
				draw_rect(Rect2(coin-Vector2(2,4),Vector2(3,6)),Color("fff8a4"))
	var age := t-traffic.payment
	if age<2.2:
		var at := Vector2(1110,250-38*age)
		draw_string_outline(ThemeDB.fallback_font,at+Vector2(-55,0),"+%d Gold"%traffic.tip,HORIZONTAL_ALIGNMENT_CENTER,110,23,6,Color("4c2736"))
		draw_string(ThemeDB.fallback_font,at+Vector2(-55,0),"+%d Gold"%traffic.tip,HORIZONTAL_ALIGNMENT_CENTER,110,23,Color("ffdf66"))

# Sample a continuous stretch of the farm's dirt trail, including both grassy edges.
# The existing east-west road is already painted into the meadow.
const TRAIL_AT := Vector2(656,96)
const SAMPLE_X := [741,759,752,744,740,721,733,744,758,763,758,754,748,758,761,752]
var trail: Texture2D

func make_trail() -> Texture2D:
	var meadow := FARM.get_image()
	if meadow.is_compressed(): meadow.decompress()
	var patch := Image.create(132,265,false,Image.FORMAT_RGBA8)
	for y in patch.get_height():
		var u := y/18.0
		var n := floori(u)
		var sample := roundi(lerpf(SAMPLE_X[n],SAMPLE_X[n+1],u-n))
		var bend := smoothstep(201,265,y)
		var center := roundi(68+10*sin(y*0.019)-24*bend-26*(1.0-smoothstep(0,94,y)))
		var width := 0.88+0.49*smoothstep(0,190,y)
		for dx in range(-49,50):
			var x := center+dx
			if x<0 or x>=patch.get_width(): continue
			var ink := meadow.get_pixel(sample+roundi(dx/width),570+y)
			var light := lerpf(0.23,1.0,smoothstep(0,117,y))
			ink = ink.darkened(1.0-light)
			ink.a = smoothstep(0,46,y)*(1.0-smoothstep(245,264,y))*(1.0-smoothstep(31,48,absf(dx)))
			patch.set_pixel(x,y,ink)
	return ImageTexture.create_from_image(patch)

func exterior() -> void:
	if trail==null: trail = make_trail()
	draw_texture_rect(trail,Rect2(TRAIL_AT,trail.get_size()),false)
	# Replace the planks with a recessed doorway following the stone arch.
	for j in 26:
		var y := 211+j*4
		var half := minf(53,roundf(sqrt(maxf(0,54*54-pow(maxi(0,50-j*4),2)))))
		box(505-half,y,2*half,4,"391f29")
		if j>2: box(510-half,y,2*half-10,4,"60332a")
	draw_texture_rect_region(BG,Rect2(462,232,86,78),Rect2(312,40,478,432))
	for j in 6:
		var w := 29+j*3
		box(506-w,281+j*5,2*w,5,"882932")
		for side in [-1,1]: box(505+side*w,281+j*5,3,5,"f6b857")
	for x in [468,544]:
		box(x,236,5,46,"693328")
		box(x,237,2,44,"bc6636")
	box(458,229,90,6,"48202b")
	box(458,232,90,2,"9b5432")
	for x in [450,544]:
		box(x,248,16,63,"3a202a")
		box(x+3,250,10,60,"995131")
		for y in [254,294]: box(x,y,16,5,"e4aa48")
	for x in [474,529]:
		Art.sprite(self,"candle",CANDLE,Vector2(x,248),3)
	# Draw nearer walkers last without changing simulation order.
	var walkers := []
	for person in traffic.road:
		var lane: Array = Traffic.OUTBOUND if person.out else Traffic.INBOUND
		var at := Traffic.lane_point(lane,person.d)
		var direction := Traffic.lane_point(lane,person.d+2)-at
		if at.y<80: continue
		walkers.append([at,person,direction])
	walkers.sort_custom(func(a,b): return a[0].y<b[0].y)
	for walker in walkers:
		var person: Dictionary = walker[1]
		Art.guest(self,person.kind,walker[0],3,traffic.clock*person.speed/72.0,walker[2] if person.get("moving",true) else Vector2.ZERO)
	for j in 13:
		var canopy := Rect2(655+j*10,0,10,95+roundf(6*sin(j*1.4)))
		draw_texture_rect_region(FARM,canopy,canopy)
	# The hanging sign projects over the lane. Follow the tapered lower edge.
	for strip in [Rect2(655,171,67,77),Rect2(663,248,52,6),Rect2(675,254,31,5)]:
		draw_texture_rect_region(FARM,strip,strip)

func _draw() -> void:
	if state.in_inn: interior()
	elif state.inn.level>0: exterior()
