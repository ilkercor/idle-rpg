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

const LILAC := {"#":"392e58","L":"c7bafb","M":"9986d6","D":"7461af","P":"ffa9bb","W":"fff1de"}
const TOFFEE := {"#":"492b37","L":"d88d50","M":"ab613a","D":"813f36","P":"f68d84","W":"ffe8b3","G":"96d35f","g":"468150"}
const FAN := [
	"...######...",".##LLLLLL##.","#LLWWLLLLLM#","#LWWPPPPPLM#",
	"#LLPPPPPPLM#","#LPPPPPPPLM#","#LPPPPPPPLM#","#LPPPPPPLMM#",
	"#LLPPPPLMMM#",".#LPPPLMMM#.",".#LLLMMMMM#.","..#MMMMMM#..","...######..."]
const TUFT := [
	"....##.......##.....","...#LL#######LL#....","..#LLWWLLLLLLLLM#...",
	".#LLLLLLLMLLLLLLM#..","#MLLWWWWLLLWWWWLLM#.",".#LWWWWWWWWWWWWWLM#.",
	"#MLWW##WWWWWW##WWLM#","#LLWWW#WWWWWWW#WWLM#",".#LWW##WWWWWW##WWM#.",
	"#LLPPPWWW##WWWPPPLM#",".#LLWWWWWWWWWWWWLM#.","..#MLWWW#WW#WWWLM#..",
	".#MMLLWWW##WWWLLMM#.","..##MMLLLLLLLLMM##..","...#LLLWWWWWWLLL#...",
	"...#MLMWWWWWWMLM#...","....#MMWWWWWWMM#....",".....##########....."]
const CURL := [
	"..######..",".#LLWWLL#.","#LLMMMMML#","#LM####ML#","#LM#..#ML#",
	"#LM#.##ML#","#LM##LLMM#","#LM##MMM#.","#LM#.###..","#LM#......",
	"#LM#......","#LM#......","#LM#......","#LM#......",".#MMLLLLL#","..#MMMMMM#","...#######"]
const SPROUT := ["......####","..##.#GGG#",".#GG#gGG#.","..#Ggg##..","...##g#..."]
const TIP := Vector2(-12,-12)

static func trunk(c: CanvasItem, feet: Vector2, px: float, lift: float) -> void:
	var end := Vector2(-6,-6).lerp(TIP,lift)
	var points := PackedVector2Array()
	for n in 18:
		var point := Vector2(0,-10).bezier_interpolate(Vector2(0,-2),Vector2(end.x,-2),end,n/17.0)
		points.append(feet+point.round()*px)
	for layer in 3:
		var width := [5,3,1][layer] as int
		for point in points:
			c.draw_rect(Rect2((point-Vector2.ONE*width*px/2).round(),Vector2.ONE*width*px),Color(LILAC[["#","M","L"][layer]]))
	c.draw_rect(Rect2((feet+(end-Vector2(2,1))*px).round(),Vector2(4,1)*px),Color(LILAC.D))

static func farm_portrait(c: CanvasItem, kind: String, feet: Vector2, px: float, t: float, lift: float) -> void:
	var elephant := kind==Progress.ELEPHANT
	var ink := LILAC if elephant else TOFFEE
	var origin := (feet-Vector2(10,20)*px).round()
	var sway := roundf(sin(t*4))
	if not elephant:
		pixels(c,CURL,ink,origin+Vector2(16,1+sway)*px,px,true)
		pixels(c,SPROUT,ink,origin+Vector2(6,-4)*px,px)
	for side in 2:
		pixels(c,[".####.","#LWWM#",".####."],ink,origin+Vector2(3+8*side,17)*px,px)
		if elephant:
			pixels(c,FAN,ink,origin+Vector2(-6+20*side,1+sway)*px,px,side==1)
		else:
			pixels(c,EAR,ink,origin+Vector2(-3+18*side,3)*px,px)
	pixels(c,BODY if elephant else TUFT,ink,origin,px,false,fmod(t,3.2)>3.04)
	if elephant:
		trunk(c,feet,px,lift)
	else:
		pixels(c,[".gggggggggg.","gGGGGGGGGGGg",".gggggggGGg.","........gGGg"],ink,origin+Vector2(4,13)*px,px)

const ASH := {"#":"352737","L":"b4aab7","M":"81768b","D":"51465f","P":"f79999","W":"fff1ce",
	"A":"ca784a","B":"884235","Y":"ffce56","R":"dd5340","T":"44bbab"}
const LONG_EAR := ["###....","#LL#...","#LPL#..","#LPPL#.",".#MPPL#",".#MPPL#","..#MPL#","..#MML#","...###."]
const SADDLE := ["..#####..",".#YYYYY#.","#AAABAAA#","#YAAWAAW#","#BBAAABB#","#AAAYAAA#","#BBBYBBB#",".#######."]
const SNOUT := ["..######..",".#WWWWWW#.","#W#WWWW#W#","#WWWWWWWW#","#WWDWWDWW#",".#WWDDWW#.","..######.."]

static func donkey(c: CanvasItem, feet: Vector2, px: float, t: float, walking: bool=false, loaded: bool=false, left: bool=false) -> void:
	var step := sin(t*14) if walking else 0.0
	var base := (feet-Vector2(10,20)*px).round()
	var origin := base-Vector2(0,roundf(absf(step))*px)
	for side in 2:
		var stride := step if side==0 else -step
		pixels(c,[".####.","#LMMM#","#DDDD#",".####."],ASH,base+Vector2(3+8*side,16-roundf(maxf(0,stride)))*px,px)
		var ear_y := -7+roundf(sin(t*3+side))
		pixels(c,LONG_EAR,ASH,origin+Vector2(1+11*side,ear_y)*px,px,side==1)
	pixels(c,BODY,ASH,origin,px,false,fmod(t,3.2)>3.04)
	pixels(c,["..##.##.",".#DD#DD#","#DDDDDD#",".#DDDD#.","..#D##..","...#...."],ASH,origin+Vector2(6,-2)*px,px)
	pixels(c,SNOUT,ASH,origin+Vector2(5+(-1 if left else 1) if walking else 5,8)*px,px)
	pixels(c,["TTTTTTTTTT",".TT#YY#TT.","...#YW#...","....##...."],ASH,origin+Vector2(5,14)*px,px)
	for side in 2:
		var at := origin+Vector2(-4+19*side,11+roundf(step)*side)*px
		if loaded:
			pixels(c,["..T.TT..",".TTTT...","..#RY##.",".#RYRYY#",".#RRYYY#"],ASH,at-Vector2(0,4*px),px)
		pixels(c,SADDLE,ASH,at,px,side==1)

static func portrait(c: CanvasItem,kind: String, feet: Vector2, px: float, t: float, lift: float=0.0) -> void:
	if kind==Progress.DONKEY:
		donkey(c,feet,px,t)
		return
	if kind in [Progress.ELEPHANT,Progress.MONKEY]:
		farm_portrait(c,kind,feet,px,t,lift)
		return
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

const Paths = preload("res://paths.gd")
const POSTS := {
	Progress.EGGS[0]:Vector2(746,511), Progress.ELEPHANT:Vector2(1064,562),
	Progress.MONKEY:Vector2(904,680), Progress.CUB:Vector2(1392,470)
}
const CHEST := Rect2(323,352,72,59)
const WOOD := {"#":"392134","L":"ffc669","M":"c57439","D":"81412d","G":"ffe588","S":"fff7bb"}
const BOX := [
	"..############..",
	".#LLGLLLLLLGLL#.",
	"#LMMGMMMMMMGMML#",
	"#MMMGMMMMMMGMMM#",
	"#DDDGGGGGGGGDDD#",
	"#####GSSSG######",
	"#LMMGSG#GGSGMML#",
	"#MMMGGG#GGGGMMM#",
	"#DMDGDDGGDDGDMD#",
	"#DDDGDDDDDDGDDD#",
	"#MMMGMMMMMMGMMM#",
	".##############."]
var state: Progress
var clock := 0.0
var effects: Array = []

func play_work(events: Array) -> void:
	for event in events:
		effects.append({"kind":event.kind,"bed":event.bed,"crop":event.crop,"age":0.0})


# Follow the path south of the well and beds, from the chest to Figgy.
const DELIVERY_PATH := [Vector2(425,423),Vector2(507,541),Vector2(733,655),Vector2(843,680)]

func delivery_point(pet: Dictionary) -> Vector2:
	var distance: float = pet.get("travel",0)*delivery_length
	for i in range(1,DELIVERY_PATH.size()):
		var start: Vector2 = DELIVERY_PATH[i-1]
		var end: Vector2 = DELIVERY_PATH[i]
		var segment := start.distance_to(end)
		if distance<=segment:
			return start.lerp(end,distance/segment)
		distance -= segment
	return DELIVERY_PATH.back()

var delivery_length := 0.0

func _init() -> void:
	for i in range(1,DELIVERY_PATH.size()):
		delivery_length += DELIVERY_PATH[i-1].distance_to(DELIVERY_PATH[i])

func pet_at(point: Vector2) -> int:
	var courier := state.worker(Progress.DONKEY)
	if courier>=0 and point.distance_to(delivery_point(state.nest.pets[courier])-Vector2(0,24))<=34:
		return courier
	for kind in POSTS:
		if point.distance_to(POSTS[kind]-Vector2(0,24))<=35:
			return state.worker(kind)
	return -1

func _process(delta: float) -> void:
	for n in range(effects.size()-1,-1,-1):
		effects[n].age += delta
		if effects[n].age>=1.1 or not visible or state.awake_worker(effects[n].kind)<0:
			effects.remove_at(n)
	if visible:
		clock += delta
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(CHEST.position+Vector2(0,46),Vector2(72,9)),Color("321c3466"))
	pixels(self,BOX,WOOD,CHEST.position+Vector2(4,3),4)
	var glint := Vector2(379,353)
	var radius := maxf(0,sin(clock*3))*8
	draw_line(glint-Vector2(radius,0),glint+Vector2(radius,0),Color("fffabb"),3)
	draw_line(glint-Vector2(0,radius),glint+Vector2(0,radius),Color.WHITE,3)
	var courier := state.worker(Progress.DONKEY)
	if courier>=0:
		var carrier: Dictionary = state.nest.pets[courier]
		var at := delivery_point(carrier)
		var loaded: bool = not carrier.bag.is_empty()
		draw_set_transform(at,0,Vector2(1,0.32))
		draw_circle(Vector2.ZERO,26,Color("321c3477"))
		draw_set_transform(Vector2.ZERO)
		if state.fed(carrier):
			donkey(self,at,2.35 if carrier.grown else 2.0,clock,carrier.get("travel",0)>0,loaded,loaded)
		else:
			pet_pose(self,carrier,at,2.35 if carrier.grown else 2.0,clock,true)
	for kind in POSTS:
		var idx := state.worker(kind)
		if idx<0:
			continue
		var pet: Dictionary = state.nest.pets[idx]
		var feet: Vector2 = POSTS[kind]
		draw_set_transform(feet,0,Vector2(1,0.32))
		draw_circle(Vector2.ZERO,24,Color("321c3477"))
		draw_set_transform(Vector2.ZERO)
		if not state.fed(pet):
			pet_pose(self,pet,feet,2.35 if pet.grown else 2.0,clock,true)
			continue
		if kind==Progress.CUB:
			warmth(feet)
		var px := 2.5 if pet.grown else 2.1
		feet.y -= roundf(absf(sin(clock*3))*4)
		var lift := 0.0
		for effect in effects:
			if effect.kind==pet.kind:
				var age: float = effect.age
				lift = maxf(lift,smoothstep(0,0.15,age)*(1-smoothstep(0.5,0.9,age)))
		if pet.kind==Progress.MONKEY:
			feet.y -= lift*13
		portrait(self,pet.kind,feet,px,clock,lift)
		if kind==Progress.EGGS[0]:
			for k in 16:
				var phase := clock*1.35+k*0.14
				droplet(feet-Vector2(0,11*px),Paths.BEDS[floori(phase)%4]+Vector2(sin(k*3)*30,18),fmod(phase,1.0),true)
		elif pet.kind==Progress.ELEPHANT and pet.bag.is_empty() and lift==0:
			var at := feet-Vector2(0,74)
			draw_circle(at,16,Color("422536"))
			Art.icon(self,Progress.ROOT_SEED,at,1.5)
		for effect in effects:
			if effect.kind!=pet.kind:
				continue
			var bed: Vector2 = Paths.BEDS[effect.bed]
			if pet.kind==Progress.ELEPHANT:
				for k in 4:
					var t: float = (effect.age-0.16-0.065*k)/0.65
					if t>=0 and t<=1:
						droplet(feet+TIP*px,bed+Vector2(k*10-15,14),t,false)
			else:
				var t := smoothstep(0,1,effect.age)
				var pos := bed.lerp(feet-Vector2(0,24),t)-Vector2(0,80*sin(t*PI))
				Art.icon(self,effect.crop,pos,2.2*(1-smoothstep(0.8,1,t)))

func droplet(start: Vector2, target: Vector2, t: float, water: bool) -> void:
	var point := start.lerp(target,t)
	point.y -= 310*t*(1-t)
	draw_rect(Rect2(point.round(),Vector2(7,8)),Color("3684bf") if water else Color("783e23"))
	draw_rect(Rect2(point.round()+Vector2.ONE,Vector2(4,5)),Color("a7faff") if water else Color("ffdd75"))

func warmth(feet: Vector2) -> void:
	var pulse := sin(clock*2.6)
	var center := feet-Vector2(0,21)
	for ring in 4:
		draw_circle(center,56-8*ring+3*pulse,Color(1,0.64,0.19,0.045+0.012*pulse))
	for i in 3:
		var phase := fmod(clock*0.56+i*0.33,1.0)
		var at := center+Vector2((i-1)*25,-20-phase*34)
		for n in 7:
			var shift := roundf(2.5*sin(clock*3+n*0.8+i))
			var alpha := sin(phase*PI)*sin((n+1)*PI/8)*0.76
			draw_rect(Rect2((at+Vector2(shift,-n*3)).round(),Vector2(3,3)),Color(1,0.87,0.49,alpha))

static func zzz(c: CanvasItem, origin: Vector2, t: float) -> void:
	for i in 3:
		var phase := fmod(t*0.52+i/3.0,1.0)
		var alpha := sin(phase*PI)
		var pos := origin+Vector2(17*phase+sin(phase*TAU)*3,-phase*38)
		var px := roundi(12+9*phase)
		c.draw_string(ThemeDB.fallback_font,pos+Vector2(1,2),"Z",HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(0.15,0.1,0.25,alpha))
		c.draw_string(ThemeDB.fallback_font,pos,"Z",HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(1,0.96,0.77,alpha))

# One curled silhouette with species-specific ears, tails and markings.
const BACK := [
	"...########....","..#LLWWLLLL##..",".#LLWWLLLLLLM#.",
	"#LLLLLLLLLLLMM#","#LLLLLLLLLLLMM#","#LLLLLLLLLLLMM#",
	"#LLLWWWWLLLMMM#","#MLWWWWWWLMMMM#",".#MWWWWWWMMMM#.",
	"..#MMWWMMMMM#..","...#########..."]
const CHEEK := [
	".....########....","...##LLWWLLLL##..","..#LLWWLLLLLLLM#.",
	".#LLWLLLLLLLLLLM#",".#LLLLLLLLLLLLLM#","#LLLLLLLLLLLLLLM#",
	"#LL#LL#LLL#LL#LM#","#LLL##LLLLL##LLM#","#LPPPLWWWLLPPPLM#",
	".#LLLWW#WWWLLLMM#",".#MMLWWWWWWLLMM#.","..##MMMMMMMMM##..",
	"....#########...."]
const NAP_COLORS := {"dewbun_egg":PALETTE[0],"cindercub_egg":PALETTE[1],
	Progress.ELEPHANT:LILAC,Progress.MONKEY:TOFFEE,Progress.DONKEY:ASH}
const PAW := [".####.","#LWWM#",".####."]

static func rest_pose(c: CanvasItem, kind: String, feet: Vector2, px: float, t: float, loaded: bool) -> void:
	var ink: Dictionary = NAP_COLORS[kind]
	var head := (feet-Vector2(13,13)*px).round()
	var back := head+Vector2(12,2)*px
	var breath := roundf((1+sin(t*2.8))*px*0.4)
	if kind==Progress.MONKEY:
		pixels(c,CURL,ink,back+Vector2(8,-6)*px,px,true)
	elif kind=="cindercub_egg":
		pixels(c,FIRE,ink,back+Vector2(12,-2)*px,px)
	pixels(c,BACK,ink,back-Vector2(0,breath),px)
	pixels(c,PAW,ink,back+Vector2(8,8)*px,px)
	match kind:
		"dewbun_egg":
			pixels(c,BUN,ink,head+Vector2(-3,1)*px,px)
		Progress.ELEPHANT:
			pixels(c,FAN,ink,head+Vector2(-3,0)*px,px)
		Progress.DONKEY:
			pixels(c,LONG_EAR,ink,head+Vector2(-2,-4)*px,px)
			pixels(c,LONG_EAR,ink,head+Vector2(8,-5)*px,px,true)
			if loaded:
				pixels(c,[".TT.T..",".#YRRY#","#RYYRRY"],ink,back+Vector2(5,-2)*px,px)
			pixels(c,SADDLE,ink,back+Vector2(4,0)*px,px)
		_:
			pixels(c,EAR,ink,head+Vector2(-2,1)*px,px)
			pixels(c,EAR,ink,head+Vector2(10,0)*px,px)
			if kind==Progress.MONKEY:
				pixels(c,SPROUT,ink,head+Vector2(2,-4)*px,px)
	pixels(c,CHEEK,ink,head,px)
	pixels(c,PAW,ink,head+Vector2(9,10)*px,px)
	match kind:
		"dewbun_egg":
			pixels(c,BUN,ink,head+Vector2(13,1)*px,px,true)
		Progress.ELEPHANT:
			pixels(c,FAN,ink,head+Vector2(14,1)*px,px*0.82,true)
			pixels(c,["##.....###","#M#...#LL#","#LL###LLM#",".#MMMMMM#.","..######.."],ink,head+Vector2(0,8)*px,px)
		Progress.DONKEY:
			pixels(c,SNOUT,ink,head+Vector2(3,8)*px,px*0.8)
		Progress.MONKEY:
			pixels(c,["ggg.","gGGg",".gGG","..gg"],ink,head+Vector2(14,9)*px,px)

static func pet_pose(c: CanvasItem, pet: Dictionary, feet: Vector2, px: float, t: float, asleep: bool) -> void:
	if not asleep:
		portrait(c,pet.kind,feet,px,t)
		return
	rest_pose(c,pet.kind,feet,px,t,not pet.bag.is_empty())
	zzz(c,feet+Vector2(-9,-13)*px,t)
