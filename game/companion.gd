extends Node2D

const Battle = preload("res://expedition.gd")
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
	if Battle.slot(kind)>=0:
		battle_pet(c,kind,feet,px,t)
		return
	if kind in Progress.TRADERS:
		trader(c,kind,feet,px,t)
		return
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
	Progress.MONKEY:Vector2(904,680)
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
func delivery_point(pet: Dictionary) -> Vector2:
	return Paths.delivery_point(pet)

func pet_at(point: Vector2) -> int:
	var feeder := state.worker(Progress.CUB)
	if feeder>=0:
		var at: Vector2 = state.feeder.position(state.nest.get("breakfast",{}),Time.get_unix_time_from_system())
		if point.distance_to(at-Vector2(0,24))<=30: return feeder
	var nearest := -1
	var best := INF
	for pose in yard_layout(Time.get_unix_time_from_system()):
		if pose.mode=="march": continue
		var size: float = pose.scale
		var center: Vector2 = pose.at-Vector2(0,(6.5 if pose.mode=="sleep" else 10.0)*size)
		var distance := point.distance_to(center)
		if distance<maxf(22,13.5*size) and distance<=best:
			best = distance
			nearest = pose.index
	if nearest>=0: return nearest
	for kind in Progress.TRADERS:
		var index := state.worker(kind)
		if index>=0 and point.distance_to(market_point(state.nest.pets[index])-Vector2(0,24))<=32:
			return index
	var courier := state.worker(Progress.DONKEY)
	if courier>=0 and point.distance_to(delivery_point(state.nest.pets[courier])-Vector2(0,24))<=34:
		return courier
	for kind in POSTS:
		if point.distance_to(POSTS[kind]-Vector2(0,24))<=35:
			return state.worker(kind)
	return -1

func _process(delta: float) -> void:
	sale_time = maxf(0,sale_time-delta)
	for n in range(effects.size()-1,-1,-1):
		effects[n].age += delta
		if effects[n].age>=1.1 or not visible or state.awake_worker(effects[n].kind)<0:
			effects.remove_at(n)
	if visible:
		clock += delta
		queue_redraw()

func _draw() -> void:
	draw_party()
	draw_market()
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
			donkey(self,at,2.35,clock,carrier.get("travel",0)>0,loaded,loaded)
		else:
			pet_pose(self,carrier,at,2.35,clock,true)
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
			pet_pose(self,pet,feet,2.35,clock,true)
			continue
		var px := FIELD_SCALE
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

	draw_feeder()

func draw_feeder() -> void:
	if state.pet_index(Progress.CUB)<0: return
	var now := Time.get_unix_time_from_system()
	var job: Dictionary = state.nest.get("breakfast",{})
	var feet: Vector2 = state.feeder.position(job,now)
	var left := float(job.get("due",0))-now
	var walking: bool = left>state.feeder.PAUSE
	var bob := absf(sin(clock*(11 if walking else 3)))*(6 if walking else 2)
	draw_rect(Rect2(feet-Vector2(22,5),Vector2(44,8)),Color("321c3466"))
	portrait(self,Progress.CUB,feet-Vector2(0,bob),2.4,clock)
	var target: String = job.get("target","")
	if target=="wait":
		Art.icon(self,Progress.FOOD,feet-Vector2(0,75),2)
		return
	if target not in Progress.SPECIES: return
	pixels(self,SACK,MARKET_INK,feet+Vector2(-36,-31-bob),2.5)
	if walking or left<=0: return
	var pet: Dictionary = state.nest.pets[state.pet_index(target)]
	if state.fed(pet,now): return
	var end := feet-Vector2(0,26)
	if POSTS.has(target): end = POSTS[target]-Vector2(0,20)
	elif target in Progress.TRADERS: end = market_point(pet)-Vector2(0,20)
	elif target==Progress.DONKEY: end = delivery_point(pet)-Vector2(0,20)
	elif Battle.slot(target)>=0:
		for pose in yard_layout(now):
			if state.nest.pets[pose.index].kind==target: end = pose.at-Vector2(0,14)
	var t: float = clampf(1-left/state.feeder.PAUSE,0,1)
	var bowl := (feet-Vector2(20,32)).lerp(end,t)
	Art.icon(self,Progress.FOOD,bowl-Vector2(0,52*sin(t*PI)),2.2)

func droplet(start: Vector2, target: Vector2, t: float, water: bool) -> void:
	var point := start.lerp(target,t)
	point.y -= 310*t*(1-t)
	draw_rect(Rect2(point.round(),Vector2(7,8)),Color("3684bf") if water else Color("783e23"))
	draw_rect(Rect2(point.round()+Vector2.ONE,Vector2(4,5)),Color("a7faff") if water else Color("ffdd75"))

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
const NAP_COLORS := {Battle.TANK:MOSS,Battle.FIGHTER:FROST,Battle.HEALER:WOOL,Progress.ROCCO:RACCOON,Progress.NIBBY:SQUIRREL,"dewbun_egg":PALETTE[0],"cindercub_egg":PALETTE[1],
	Progress.ELEPHANT:LILAC,Progress.MONKEY:TOFFEE,Progress.DONKEY:ASH}
const PAW := [".####.","#LWWM#",".####."]

static func rest_pose(c: CanvasItem, kind: String, feet: Vector2, px: float, t: float, loaded: bool) -> void:
	var ink: Dictionary = special_ink(kind) if kind in Battle.SPECIAL else NAP_COLORS[kind]
	var head := (feet-Vector2(13,13)*px).round()
	var back := head+Vector2(12,2)*px
	var breath := roundf((1+sin(t*2.8))*px*0.4)
	if kind==Progress.ROCCO:
		pixels(c,TAIL,ink,back+Vector2(9,-5)*px,px)
	elif kind in [Progress.MONKEY,Progress.NIBBY]:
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
	if kind==Progress.NIBBY:
		pixels(c,PACK,ink,back+Vector2(5,0)*px,px)
	elif kind==Progress.ROCCO:
		pixels(c,["RRR","RRR","RYR","RRR","RRR"],ink,back+Vector2(4,6)*px,px)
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
		Battle.TANK:
			pixels(c,SPROUT,ink,head+Vector2(3,-5)*px,px)
		Battle.FIGHTER:
			pixels(c,["WW....WW",".WW..WW.","..WWWW..","...WW..."],ink,head+Vector2(4,1)*px,px)
		Battle.HEALER:
			pixels(c,FLOOF,ink,head+Vector2(4,-3)*px,px)
		Progress.MONKEY:
			pixels(c,["ggg.","gGGg",".gGG","..gg"],ink,head+Vector2(14,9)*px,px)

const CAP := ["..##########..",".#WWRRWWRRWW#.","#WWRRRRRRRRWW#","#WWWRRRRRRWWW#","#WWWWRRRRWWWW#",".#WWWWRRWWWW#.",".#PPPPPPPPPP#.","..##########.."]
const MEDIC_INK := {"#":"49243f","L":"fff3db","M":"e4b49c","D":"97556b","W":"ffffff","P":"fc8796","R":"db4669","Y":"ffcd62"}

static func medic(c: CanvasItem,feet: Vector2,px: float,t: float,asleep: bool=false) -> void:
	var at := (feet-Vector2(10,18)*px).round()
	for x in [0,11]: pixels(c,EAR,MEDIC_INK,at+Vector2(x,0)*px,px)
	pixels(c,BODY,MEDIC_INK,at,px,false,asleep or fmod(t,3.0)>2.8)
	pixels(c,CAP,MEDIC_INK,at+Vector2(3,-4)*px,px)
	pixels(c,["RRRRRRRRRR",".PPRYYRPP."],MEDIC_INK,at+Vector2(5,13)*px,px)

static func pet_pose(c: CanvasItem, pet: Dictionary, feet: Vector2, px: float, t: float, asleep: bool) -> void:
	if pet.kind==Progress.MEDIC:
		medic(c,feet,px,t,asleep)
		if asleep: zzz(c,feet+Vector2(-10,-14)*px,t)
		return
	if not asleep or pet.kind==Progress.CUB:
		portrait(c,pet.kind,feet,px,t)
		return
	rest_pose(c,pet.kind,feet,px,t,not pet.bag.is_empty())
	zzz(c,feet+Vector2(-9,-13)*px,t)

const MARKET := Paths.MARKET
const MARKET_INK := {"#":"422438","D":"813d32","M":"bb6736","L":"f4ad54","H":"ffda87",
	"R":"d4363d","r":"912139","P":"ff7353","W":"fff4cc","w":"e5b474",
	"G":"87ce43","g":"327038","Y":"ffd434","B":"694289","b":"be89e9"}
const CRATE := ["..g...Gg..",".gGg.Yg.g.","#RPYRRYPG#","#RRRPYRYR#",
	"#LHHHHHHL#","#MDMMMMDM#","#LMMMMMML#","#DDDDDDDD#","##########"]
const SACK := ["..#WwW#..","...#D#...","..#WWw#..",".#WWWWw#.","#WWggGww#","#WWgGwww#","#WwwgwwD#",".#wwwwD#.","..#####.."]

static func stall(c: CanvasItem) -> void:
	var at := MARKET.position
	var ink := MARKET_INK
	c.draw_rect(Rect2(at+Vector2(8,132),Vector2(178,20)),Color("42223866"))
	c.draw_rect(Rect2(at+Vector2(28,48),Vector2(124,58)),Color("683735"))
	for x in [5,36]:
		pixels(c,["####","#LM#","#LM#","#MD#","#LD#","#LM#","#MD#","#LM#","#LM#","#MD#","#LD#","#LM#","#MD#","#LM#","#MD#","#DD#"],ink,at+Vector2(x,12)*4,4)
	for i in 3:
		pixels(c,["##################################","#LHHHHLLLLLLLLHHHLLLLLLHHHHHLLLLL#","#MMMDMMMMMMDMMMMMMMDMMMMMMMMMDMMM#","#DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD#"],ink,at+Vector2(5,23+i*4)*4,4)
	for x in [5,35]:
		pixels(c,["#####","#LMM#","#LMD#","#LMM#","#LMD#","#LMM#","#LMD#","#LDD#","#####"],ink,at+Vector2(x,26)*4,4)
	for i in 3:
		var produce := ink
		if i==1:
			produce = ink.merged({"R":"724aa2","P":"cd90ee","Y":"a369cd"},true)
		elif i==2:
			produce = ink.merged({"R":"609830","P":"b7e657","Y":"a5cf39"},true)
		pixels(c,CRATE,produce,at+Vector2(7+10*i,16)*4,4)
	pixels(c,["#######################################","#HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH#","#LMMMMMMMMLLLLLMMMMMMMMMMLLLLMMMMMMMML#","#######################################"],ink,at+Vector2(3,24)*4,4)
	for i in 7:
		var stripe := [".######.",".#PPPP#.",".#PRRR#.",".#PRRR#.","#PRRPRR#","#PRRRRR#","#PRRRRR#","#PRRRRR#","#PPPPPP#","#rrrrrr#","#PRRRRR#","#PRRRRR#",".#RRRr#.","..####.."]
		var cloth := ink if i%2==0 else ink.merged({"P":"fffbee","R":"fff0bc","r":"d7a064"},true)
		pixels(c,stripe,cloth,at+Vector2(1+6*i,1)*4,4)
	pixels(c,["##########################################","#LHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHL#","#DMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMD#"],ink,at+Vector2(8,0),4)
	pixels(c,SACK,ink,at+Vector2(0,28)*4,4)
	pixels(c,CRATE,ink,at+Vector2(28,29)*4,4)
	pixels(c,["..#######..",".#LHHHHHL#.","#LMMYYYMMM#","#LMYHYRYMM#","#LMYYYYYMM#","#LMMYYYMMM#",".#DDDDDDD#.","..#######..","....#LM#...","....#MD#...","....#MD#...","....####..."],ink,at+Vector2(37,23)*4,4)

const RACCOON := {"#":"332536","L":"ada5aa","M":"767084","D":"443849","W":"fff0cf","P":"f6908d","R":"cf3042","Y":"ffcd54"}
const SQUIRREL := {"#":"502739","L":"efa454","M":"bd5d32","D":"80382d","W":"fff0c4","P":"fa8881","G":"8ccf52","g":"37885c","Y":"ffdc60"}
const TAIL := ["..#####..",".#LLWLL#.","#LWWWWLM#","#LWWWWLM#","#LMMMMMM#","#MMMMMMM#",".#WWWWW#.",".#WWWWW#.","..#MMM#..","..#MMM#..","..#WWWW#.","...#WWW#.","....#MM##",".....####"]
const PLUME := ["...######...",".##WWWWLL#..","#WWWLLLMLL#.","#WLLMMMMLL#.","#WLM#..#ML#.","#LLM#.##ML#.","#LLM##LLLM#.","#LLLMLLLM#..","#MLLLMMM#...",".#MLLLLM#...",".#MLLLLLM#..","..#MLLLLLM#.","...#MMLLLLM#","....##MMMMM#","......#####."]
const PACK := ["..#####..",".#ggGgg#.","#########","#GGGGGGg#","#gGGYGGg#","#gg###gg#","#GGGGGGg#","#ggggggg#",".#######."]
const MASK := ["..MMMM....MMMM..",".MDDDDM..MDDDDM.","MDD##DDWWDD##DDM","MDDW#DDWWDDW#DDM","MDD##DDWWDD##DDM",".PDDDDWWWWDDDDP."]

static func trader(c: CanvasItem,kind: String,feet: Vector2,px: float,t: float) -> void:
	var seller := kind==Progress.ROCCO
	var ink := RACCOON if seller else SQUIRREL
	var at := (feet-Vector2(10,20)*px).round()
	var blink := fmod(t,3.2)>3.04
	pixels(c,TAIL if seller else PLUME,ink,at+Vector2(-5 if seller else -8,3+roundf(sin(t*4)))*px,px)
	for side in 2:
		pixels(c,EAR,ink,at+Vector2(side*12,-2)*px,px)
		pixels(c,PAW,ink,at+Vector2(3+8*side,17)*px,px)
	pixels(c,BODY,ink,at,px,false,blink)
	if seller:
		pixels(c,MASK,ink,at+Vector2(2,4)*px,px,false,blink)
		if blink:
			pixels(c,["DDDDDD..DDDDDD","D####D..D####D","DDDDDD..DDDDDD"],ink,at+Vector2(3,6)*px,px)
		pixels(c,["#RRRRRRRRRRRR#",".#RRRRRRYRRR#.","..######RR##..","........#RR#..",".........##..."],ink,at+Vector2(3,13)*px,px)
	else:
		pixels(c,PACK,ink,at+Vector2(14,10)*px,px)
		pixels(c,[".Y..Y.","YWWWWY",".Y..Y."],ink,at+Vector2(7,10)*px,px)

var sale_time := 0.0

func market_point(pet: Dictionary) -> Vector2:
	return Paths.market_point(pet,pet.kind==Progress.ROCCO)

func draw_market_pet(pet: Dictionary) -> void:
	var at := market_point(pet)
	var travel := float(pet.get("travel",0))
	var walking := travel>0 and travel<1 and state.fed(pet)
	var bounce := roundf(absf(sin(clock*(11 if walking else 3)))*(6 if walking else 2))
	draw_rect(Rect2(at-Vector2(22,5),Vector2(44,8)),Color("321c3466"))
	pet_pose(self,pet,at-Vector2(0,bounce if state.fed(pet) else 0),2.2,clock,not state.fed(pet))
	if pet.kind==Progress.ROCCO:
		var cart := at+Vector2(18,-22)
		if not pet.bag.is_empty():
			pixels(self,CRATE,MARKET_INK,cart+Vector2(6,-14),3)
		pixels(self,["###############","#LHHHHHHHHHHHL#",".#MMDMMMMMDMM#.",".#LLLLLLLLLLL#.","..#DDDDDDDDD#..","...#########...","....#MMLM#.....","....#LDHL#.....","....#MMLM#.....",".....####......"],MARKET_INK,cart,3)
	elif not pet.bag.is_empty():
		pixels(self,SACK,MARKET_INK,at+Vector2(12,-39),2.6)

func draw_market() -> void:
	stall(self)
	for kind in Progress.TRADERS:
		var index := state.worker(kind)
		if index>=0:
			draw_market_pet(state.nest.pets[index])
	if sale_time>0:
		for i in 3:
			var phase := 1-sale_time
			var at := MARKET.position+Vector2(64+(i-1)*phase*68,153-90*sin(phase*PI)-phase*25)
			pixels(self,[".###.","#YYY#","#YHY#","#YYD#",".###."],MARKET_INK,at,3)

const MOSS := {"#":"203746","W":"fff5b8","L":"9add87","M":"4faf72","D":"227668","P":"ff976d","G":"b1ea5f","g":"498642"}
const FROST := {"#":"252343","W":"fff3e3","L":"94c8f5","M":"5287c6","D":"38508e","P":"f48799","R":"ed5254","Y":"ffcd57"}
const WOOL := {"#":"4a2949","W":"fffbe2","L":"ffe4de","M":"eea1b4","D":"a5538d","P":"ff86a3","G":"50dcaf","Y":"ffcf61"}
const SHELL := [".....######....","...##GgggGG##..","..#GGgDDGggG#..",".#GGgDDDDgggG#.","#GgggDDDDgDDg#.","#gDDGgggggDDg#.","#gDDgDDDDgggg#.","#ggggDDDDgDDg#.","#WGGGgggggggG#.",".#WWWWWWWWWW#..","..##########..."]
const POINT := ["##......","#L#.....","#LL#....","#LPL#...","#LPPM#..","#LPPPM#.","#LMMPPM#","#MMMMMM#"]
const FLOOF := ["..####..",".#WWWW#.","#WWWWLL#","#WWWLLL#","#LWLLLM#",".#LLLM#.","..####.."]
const HORN := ["..####..",".#YYYY#.","#YMMYYY#","#YM##MY#","#YYM#YY#",".#YYYMM#","..####.."]

static func battle_pet(c: CanvasItem,kind: String,feet: Vector2,px: float,t: float) -> void:
	if kind in Battle.SPECIAL:
		special_pose(c,kind,feet,px,t)
		return
	var at := (feet-Vector2(10,20)*px).round()
	var ink: Dictionary = special_ink(kind) if kind in Battle.SPECIAL else NAP_COLORS[kind]
	var wave := roundf(sin(t*4))
	for x in [3,11]:
		pixels(c,PAW,ink,at+Vector2(x,17)*px,px)
	match kind:
		Battle.TANK:
			pixels(c,SHELL,ink,at+Vector2(-5,7)*px,px)
		Battle.FIGHTER:
			pixels(c,["##......","#W##....","#WWW##..",".#WLML#.",".#LMMLL#","..#MMLL#","...####."],ink,at+Vector2(-4,9+wave)*px,px)
			for x in [0,12]:
				pixels(c,POINT,ink,at+Vector2(x,-4)*px,px,x==12)
		Battle.HEALER:
			for x in [-3,15]:
				pixels(c,FLOOF,ink,at+Vector2(x,10+wave)*px,px)
	pixels(c,BODY,ink,at,px,false,fmod(t,3.2)>3.05)
	match kind:
		Battle.TANK:
			pixels(c,SPROUT,ink,at+Vector2(5,-4)*px,px)
			pixels(c,[".######.","#GggggG#","#gDDDDg#","#GggggG#",".######."],ink,at+Vector2(-1,11)*px,px)
		Battle.FIGHTER:
			pixels(c,["WW....WW",".WW..WW.","..WWWW..","...WW..."],ink,at+Vector2(6,1)*px,px)
			pixels(c,["#RRRRRRRRRRRR#",".#RRRRYYRRRR#.","..####YY####..",".....####....."],ink,at+Vector2(3,13)*px,px)
		Battle.HEALER:
			for x in [0,6,12]:
				pixels(c,FLOOF,ink,at+Vector2(x,-3 if x==6 else -1)*px,px)
			for x in [-3,15]:
				pixels(c,HORN,ink,at+Vector2(x,2)*px,px,x==15)
			pixels(c,[".####.","#GWWG#","#WWWW#",".#GG#.","..##.."],ink,at+Vector2(7,13)*px,px)

const FIELD_SCALE := 2.5
const YARD := Paths.TRAINING.position
const Yard = preload("res://training_yard.gd")
# Depart through the front gate, then follow the west fence towards the cave.
const MARCH := [Paths.TRAINING_GATE,Vector2(1120,856),Vector2(1120,600),
	Vector2(1432,480),Vector2(1480,298),Vector2(1480,237)]

func draw_drill(i: int, at: Vector2) -> void:
	var floor_y := YARD.y+147
	var base := Vector2(at.x,floor_y)
	draw_rect(Rect2(base-Vector2(20,4),Vector2(40,8)),Color("82442a55"))
	match i:
		0:
			var age := fposmod(clock,2.4)-1.04
			if age<0 or age>0.42: return
			for side in [-1,1]:
				for n in 3:
					var dust := base+Vector2(side*(20+age*48+n*4),-sin(PI*age/0.42)*(6+4*n))
					draw_rect(Rect2(dust.round(),Vector2(5,4)),Color(1,0.95,0.72,1-age/0.42))
		1:
			# Painted low hurdle, seen end-on.
			var pole := YARD+Vector2(Yard.LANES[i],147)
			draw_rect(Rect2(pole-Vector2(6,4),Vector2(12,8)),Color("66372a"))
			draw_rect(Rect2(pole-Vector2(4,19),Vector2(8,20)),Color("643336"))
			for n in 4:
				draw_rect(Rect2(pole+Vector2(-2,-17+4*n),Vector2(4,4)),Color("fff1bf" if n%2 else "ec5844"))
		2:
			for n in 3:
				var angle := clock*2.3+n*TAU/3
				var glint := (at+Vector2(cos(angle)*39,-26+sin(angle)*31)).round()
				draw_rect(Rect2(glint-Vector2(6,2),Vector2(12,4)),Color("26b485"))
				draw_rect(Rect2(glint-Vector2(2,6),Vector2(4,12)),Color("26b485"))
				draw_rect(Rect2(glint-Vector2(2,2),Vector2(4,4)),Color("ffffbd"))

static func march_feet(i: int, elapsed: float) -> Vector2:
	var start := Yard.feet(i,true,0)
	var distance := 0.0
	var prev := start
	for p in MARCH:
		distance += prev.distance_to(p)
		prev = p
	var remaining := distance*clampf((elapsed-i*0.55)/(Battle.WALK-i*0.55),0,1)
	prev = start
	for p in MARCH:
		var segment := prev.distance_to(p)
		if remaining<=segment: return prev.move_toward(p,remaining)
		remaining -= segment
		prev = p
	return MARCH.back()

# Build one layout for rendering and touch selection, including reserves.
func yard_layout(now: float) -> Array:
	var sleepers := []
	var awake := []
	var result := []
	for index in state.nest.pets.size():
		var pet: Dictionary = state.nest.pets[index]
		var role := Battle.slot(pet.kind)
		if role<0 or state.producing(pet.kind) or not state.patient(pet.kind,now).is_empty():
			continue
		if state.deployed(pet.kind):
			var elapsed := now-float(state.dungeon.run.started)
			if elapsed<Battle.WALK:
				result.append({"index":index,"mode":"march","scale":FIELD_SCALE,"at":march_feet(role,elapsed)})
		elif state.fed(pet,now):
			awake.append(index)
		else:
			sleepers.append(index)
	for n in sleepers.size():
		var pose := Yard.sleeper(n,sleepers.size())
		pose.mode = "sleep"
		pose.index = sleepers[n]
		result.append(pose)
	# Start with one of each role where possible, regardless of hatch order.
	for lane in mini(3,awake.size()):
		for j in range(lane,awake.size()):
			if Battle.slot(state.nest.pets[awake[j]].kind)==lane:
				var previous: int = awake[lane]
				awake[lane] = awake[j]
				awake[j] = previous
				break
	for n in awake.size():
		var pose := Yard.active(n,awake.size(),clock)
		pose.index = awake[n]
		result.append(pose)
	result.sort_custom(func(a,b): return a.at.y<b.at.y)
	return result

func draw_party() -> void:
	for pose in yard_layout(Time.get_unix_time_from_system()):
		var pet: Dictionary = state.nest.pets[pose.index]
		var at: Vector2 = pose.at
		var t: float = clock+pose.index*0.6
		match pose.mode:
			"sleep":
				rest_pose(self,pet.kind,at,pose.scale,t,false)
				# Keep the sleep bubbles below the spectators.
				draw_set_transform(at-Vector2(12,11)*float(pose.scale),0,Vector2.ONE*0.55)
				zzz(self,Vector2.ZERO,t)
				draw_set_transform(Vector2.ZERO)
				continue
			"march":
				draw_rect(Rect2(at-Vector2(19,5),Vector2(38,8)),Color("39223d77"))
				at.y -= absf(sin(t*10))*6
			"train":
				draw_drill(pose.lane,at)
			"pair":
				draw_rect(Rect2(Vector2(at.x-18,YARD.y+143),Vector2(36,8)),Color("82442a55"))
				if pose.lane==1 and at.x<YARD.x+199:
					var star := YARD+Vector2(168,99)
					draw_rect(Rect2(star-Vector2(7,2),Vector2(14,4)),Color("ffb32e"))
					draw_rect(Rect2(star-Vector2(2,7),Vector2(4,14)),Color("fffbd2"))
		battle_pet(self,pet.kind,at,pose.scale,t)

# The six companions share the same pose anchors as the farm pets.
const COATS := [
	["b6eb68","619953","356140","ffa05b"],
	["64e4de","398fbd","345184","ffabb8"],
	["dbafff","9264d4","613e99","62f4fa"],
	["ffac58","e75a45","942f55","ffec65"],
	["d3f8ff","7ebce9","486298","67e0ec"],
	["aea2ee","645499","3e356a","ffcd4b"]]
const LEAF := ["....##","..##L#",".#LLM#","#LLMD#","#MMD#.","#DD#..","###..."]
const FIN := ["#......","#L##...","#LWW##.","#MMLLL#",".#LLMM#","..#MMD#","...###."]
const JEWEL := ["..#..",".#W#.","#WLY#","#LYM#",".#D#.","..#.."]
const DIADEM := ["#....#....#","#Y#.#W#.#Y#","#YY#YYY#YY#",".#YYWYYYY#.",".#########."]
const PLATE := ["##.....","#L##...","#WLL##.","#LLLMM#",".#MMMD#","..#DD#.","...##.."]

static func special_ink(kind: String) -> Dictionary:
	if kind==Progress.MEDIC: return {"#":"542236","W":"fffced","L":"ff91aa","M":"d84670"}
	var colors: Array = COATS[Battle.SPECIAL.find(kind)]
	return {"#":"25203e","L":colors[0],"M":colors[1],"D":colors[2],"Y":colors[3],"P":"ff8c94","W":"fff7e6"}

static func special_pose(c: CanvasItem,kind: String,feet: Vector2,px: float,t: float,shadow: bool=false) -> void:
	var ink := special_ink(kind)
	if shadow:
		for key in ink: ink[key] = "17132b"
	var at := (feet-Vector2(10,20)*px).round()
	var wave := roundf(sin(t*4))
	for side in 2:
		var flip := side==1
		var x := -3+side*19
		match kind:
			"briaruff":
				pixels(c,EAR,ink,at+Vector2(x,-1)*px,px)
				pixels(c,LEAF,ink,at+Vector2(3+side*8,-5+wave)*px,px,not flip)
			"tidewhim":
				pixels(c,FIN,ink,at+Vector2(x-1+side,2+wave)*px,px,flip)
				pixels(c,FIN,ink,at+Vector2(x-1+side,9-wave)*px,px,flip)
			"glimclaw":
				pixels(c,POINT,ink,at+Vector2(side*12,-4)*px,px,flip)
				pixels(c,JEWEL,ink,at+Vector2(x+1,8+wave)*px,px)
			"flaruffin":
				pixels(c,FIRE,ink,at+Vector2(x,7-wave)*px,px,flip)
				pixels(c,FIN,ink,at+Vector2(x,-1-wave)*px,px,flip)
			"rimepuff":
				pixels(c,FLOOF,ink,at+Vector2(x,0)*px,px)
				pixels(c,PLATE,ink,at+Vector2(x,10)*px,px,flip)
			"crowndusk":
				pixels(c,FIN,ink,at+Vector2(x-1,7+wave)*px,px,flip)
				pixels(c,POINT,ink,at+Vector2(12*side,-3)*px,px,flip)
		pixels(c,PAW,ink,at+Vector2(3+side*8,17)*px,px)
	pixels(c,BODY,ink,at,px,false,not shadow and fmod(t,3.2)>3.05)
	match kind:
		"briaruff":
			for side in 2: pixels(c,LEAF,ink,at+Vector2(4+side*6,11)*px,px,side==0)
			pixels(c,[".YY.","YWWY",".YY."],ink,at+Vector2(8,12)*px,px)
		"tidewhim":
			pixels(c,JEWEL,ink,at+Vector2(8,-3+wave)*px,px)
			pixels(c,["WW..WW..WW",".WWWWWWWW.","..MMMMMM.."],ink,at+Vector2(5,12)*px,px)
		"glimclaw":
			pixels(c,JEWEL,ink,at+Vector2(8,-1)*px,px)
			for side in 2: pixels(c,["Y.Y.Y","W.W.W"],ink,at+Vector2(3+side*8,16)*px,px)
		"flaruffin":
			pixels(c,FIRE,ink,at+Vector2(6,-5+wave)*px,px)
			pixels(c,["YYYY",".MM."],ink,at+Vector2(8,9)*px,px)
		"rimepuff":
			for x in [3,9]: pixels(c,FLOOF,ink,at+Vector2(x,11)*px,px)
			pixels(c,["Y.Y.Y",".YYY.","YYYYY",".YYY.","Y.Y.Y"],ink,at+Vector2(8,0)*px,px)
		"crowndusk":
			pixels(c,DIADEM,ink,at+Vector2(5,-4)*px,px)
			pixels(c,JEWEL,ink,at+Vector2(8,12)*px,px)
