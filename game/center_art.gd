extends Node2D

const Pet = preload("res://companion.gd")
const Art = preload("res://item_art.gd")
const Progress = preload("res://progress.gd")
const INK := {"#":"392338","D":"673442","M":"ae5d41","L":"ea9752","Y":"ffcd62","W":"fff5db","A":"8bfff3","T":"3bb6b6","B":"245574","P":"ff8ca8","R":"db4669","V":"a77df5","U":"644199"}
const POD := [
	".....#######.....","...##LYYWYYL##...","..#LLMMMMMMMLL#..","..###TTTTTTT###..",
	".#LAWWAAAAAAATL#.",".#LTWBBBBBBBBTL#.",".#LTA........TL#.",".#LTA........TL#.",
	".#LTA........TL#.",".#LT.........TL#.",".#LT.........TL#.",".#LT.........TL#.",
	".#LT.........TL#.",".#LT.........TL#.",".#LTTBBBBBBBTTL#.",".#MLTTTTTTTTTLM#.",
	"#LYLLMMMMMMMLLYL#","#MMDDDDYYYDDDDMM#",".###############."]
const BED := [
	"###.................###","#L###################L#","#Y#WWWWWWWWWWWWWWWWW#Y#",
	"#L#WAAAAAAAAAAAAAAAW#L#","#M#WWWWWWWWWWWWWWWWW#M#","#D###################D#",
	"#M#TTTTTTTTTTTTTTTTT#M#","#M#AAAAAAAAAAAAAAAAA#M#","#M#AAAAAAAAAAAAAAAAA#M#",
	"#L#WAAAAAAAAAAAAAAAW#L#","#M#TTTTTTTTTTTTTTTTT#M#","##LLLLLLLLLLLLLLLLLLL##",
	".#MMDDDDDDDDDDDDDDDMM#.",".###...............###."]
const BASKET := ["#####################","#YYYYYYYYYYYYYYYYYYY#",".#LMMMLMMMLMMMLMMML#.",".#MLLLMLLLMLLLMLLLM#.","..#MMMLMMMLMMMLMMM#..","..#LLLMLLLMLLLMLLL#..","...#MMMMMMMMMMMMM#...","....#############...."]
const CAP := ["..##########..",".#WWRRWWRRWW#.","#WWRRRRRRRRWW#","#WWWRRRRRRWWW#","#WWWWRRRRWWWW#",".#WWWWRRWWWW#.",".#PPPPPPPPPP#.","..##########.."]
const STONE := ["....##....","...#WW#...","..#WAVV#..",".#WAAVVU#.","#WAAVVVUU#","#AAVVVVUU#",".#AVVVUU#.","..#VVUU#..","...#UU#...","....##...."]
const PLINTH := ["...##############...","..#YYYYYYYYYYYYYY#..",".#LUUUVVVVVVVVUUUL#.",".#MYMMUUUUUUUUMMYM#.",".#MDMMDDDDDDDDMMDM#.","#LLLLLLLLLLLLLLLLLL#","####################"]

static func spot(i: int) -> Vector2:
	return Vector2(66+109*(i%3),204+103*floori(i/3.0))

static func patient_at(s: Progress,i: int,now: float) -> Dictionary:
	for p in s.dungeon.ward:
		if p.bed==i and p.start<=now and p.end>now: return p
	return {}

const ROOM := Rect2(152,88,976,516)
const ORIGIN := Vector2(176,148)
const ENTRY := Vector2(640,545)
const EXIT := Rect2(570,558,140,48)
const AISLE := Rect2(214,529,853,37)
const CENTER := Rect2(538,374,204,192)
const ZONES := {
	"Exit":EXIT,
	"Basket":Rect2(410,407,106,114),
	"Shards":Rect2(201,223,98,82),
	"Helper":Rect2(302,235,98,71),
	"Eggs":Rect2(191,198,326,320),
	"Forge":Rect2(531,206,218,161),
	"Ward":Rect2(762,197,330,324)
}
const STOPS := {"Exit":Vector2(640,564),"Eggs":Vector2(345,543),"Basket":Vector2(461,543),
	"Forge":Vector2(640,387),"Ward":Vector2(894,543),"Shards":Vector2(241,543),"Helper":Vector2(345,543)}
var state: Progress
var clock := 0.0

func station(p: Vector2) -> String:
	for key in ZONES:
		if ZONES[key].has_point(p):
			if key=="Helper" and state.pet_index(Progress.CUB)<0: return "Eggs"
			return key
	return ""

func nearby(p: Vector2) -> String:
	if p.y<443: return "Forge"
	if p.x<294: return "Shards"
	if p.x<400: return "Eggs"
	if p.x<514: return "Basket"
	if p.x>764: return "Ward"
	if p.distance_to(ENTRY)<71: return "Exit"
	return "Use"

func can_walk(p: Vector2) -> bool:
	return AISLE.has_point(p) or CENTER.has_point(p)

func steps(start: Vector2,p: Vector2,key: String) -> PackedVector2Array:
	var goal: Vector2 = STOPS.get(key,p)
	if not can_walk(goal):
		var area := CENTER if p.x>=538 and p.x<742 else AISLE
		goal = p.clamp(area.position,area.end-Vector2.ONE)
	var route := PackedVector2Array()
	if start.y<AISLE.position.y and not CENTER.has_point(goal): route.append(Vector2(start.x,ENTRY.y))
	elif goal.y<AISLE.position.y and not CENTER.has_point(start): route.append(Vector2(goal.x,ENTRY.y))
	route.append(goal)
	return route

func _process(delta: float) -> void:
	if visible:
		clock += delta
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-4000,-4000,8000,8000),Color("191320"))
	draw_texture_rect(preload("res://art/clinic_room.png"),ROOM,false)
	furniture(self,state,ORIGIN,clock,Time.get_unix_time_from_system())

static func placard(c: CanvasItem,pos: Vector2,text: String) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	var box := Rect2(pos-Vector2(width/2+9,12),Vector2(width+18,24))
	c.draw_rect(box.grow(2),Color("743d29"))
	c.draw_rect(box,Color("382438"))
	c.draw_string(font,(pos+Vector2(-width/2,5)).round(),text,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffecad"))

static func furniture(c: CanvasItem,s: Progress,origin: Vector2,t: float,now: float) -> void:
	c.draw_set_transform(origin,0,Vector2.ONE)
	for x in [175,753]:
		var carpet := Color("356361" if x==175 else "994c54")
		c.draw_rect(Rect2(x-156,157,312,217),Color("4c25396b"))
		c.draw_rect(Rect2(x-154,154,308,214),Color("743635"))
		c.draw_rect(Rect2(x-151,157,302,208),Color("e9b356"))
		c.draw_rect(Rect2(x-148,160,296,202),carpet)
		for y in range(162,360,8):
			c.draw_rect(Rect2(x-146,y,292,3),carpet.lightened(0.045))
		for j in range(-144,145,12):
			c.draw_rect(Rect2(x+j,368,6,6),Color("f3ca84"))
		for y in [164,357]:
			for j in range(-140,141,20):
				Pet.pixels(c,[".Y.","YMY",".Y."],INK,Vector2(x+j-3,y-3),2)
	Pet.pixels(c,PLINTH,INK,Vector2(36,121),4)
	Pet.pixels(c,STONE,INK,Vector2(56,85),4)
	placard(c,Vector2(76,143),"Shards")
	for i in 5:
		var pos := spot(i)
		c.draw_rect(Rect2(pos-Vector2(30,30),Vector2(60,60)),Color("254356"))
		Pet.pixels(c,POD,INK,pos-Vector2(34,38),4)
		if i<s.nest.pods.size():
			Art.icon(c,s.nest.pods[i].kind,pos+Vector2(0,2+sin(t*3+i)*2),2.7)
		var cot := pos+Vector2(578,8)
		Pet.pixels(c,BED,INK,cot-Vector2(46,28),4)
		var p := patient_at(s,i,now)
		if not p.is_empty():
			Pet.rest_pose(c,p.kind,cot+Vector2(-1,9),2.6,t,false)
			Pet.pixels(c,[".RR.","RRRR",".RR."],INK,cot+Vector2(20,-32-sin(t*3)*4),3)
		if i<s.nest.pods.size(): placard(c,pos+Vector2(0,49),"%ds" % maxi(0,ceili(s.nest.pods[i].ready-now)))
		if not p.is_empty(): placard(c,cot+Vector2(0,38),"%ds" % ceili(p.end-now))
	var basket := spot(5)
	for i in mini(3,s.nest.basket.size()):
		Art.icon(c,s.nest.basket[i],basket+Vector2((i-1)*22,-11-(i%2)*11),2.2)
	Pet.pixels(c,BASKET,INK,basket-Vector2(42,2),4)
	placard(c,basket+Vector2(0,43),"Queue %d" % s.nest.basket.size())
	placard(c,Vector2(175,60),"Egg shop")
	placard(c,Vector2(753,60),"Infirmary")
	placard(c,Vector2(860,310),"%d waiting" % maxi(0,s.dungeon.ward.size()-5))
	var cub := s.pet_index(Progress.CUB)
	if cub>=0:
		var helper: Dictionary = s.nest.pets[cub]
		Pet.pet_pose(c,helper,Vector2(175,147),2.6,t,not s.fed(helper,now) or not helper.working)
	else:
		Pet.pixels(c,Pet.FIRE,Pet.PALETTE[1],Vector2(155,96),5)
	# The resident medic is an NPC and never takes a party slot.
	var fur := {"#":"49243f","L":"fff3db","M":"e4b49c","D":"97556b","W":"ffffff","P":"fc8796"}
	for x in [724,758]: Pet.pixels(c,Pet.EAR,fur,Vector2(x,93),3)
	Pet.pixels(c,Pet.BODY,fur,Vector2(723,93),3,false,fmod(t,3.0)>2.8)
	Pet.pixels(c,CAP,INK,Vector2(732,82),3)
	Pet.pixels(c,["RRRRRRRRRR",".PPRYYRPP."],INK,Vector2(738,131),3)
	var job: Dictionary = s.nest.forge
	Pet.pixels(c,PLINTH,INK,Vector2(404,145),6)
	Pet.pixels(c,STONE,INK,Vector2(434,79+sin(t*3)*5),6)
	if not job.is_empty():
		for i in 6:
			var pos := Vector2(464,118)+Vector2.from_angle(t+i*TAU/6)*55
			c.draw_rect(Rect2(pos,Vector2(5,5)),Color("ffdc85"))
		var worker: Dictionary = s.nest.pets[s.pet_index(job.worker)]
		Pet.pet_pose(c,worker,Vector2(555,181),2.6,t,not s.fed(worker,now))
	var title := "Shard forge"
	if not job.is_empty():
		title = Progress.SPECIES[job.target]+"  ·  "+("%ds" % ceili(Progress.Care.CYCLE-s.forge_work(now)) if s.awake_worker(job.worker,now)>=0 else "Hungry")
	placard(c,Vector2(464,205),title)
	c.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
