extends RefCounted

const Battle = preload("res://expedition.gd")
const Paths = preload("res://paths.gd")
const ORIGIN := Paths.TRAINING.position
const LANES := [116,220,324]
const SEATS := [125,315,74,366,176,264]
const GRASS := [Vector2(22,209),Vector2(412,210),Vector2(12,62)]
const ROUND_TIME := 24.0
const CHANGE_TIME := 1.6

# The two benches flank the paw crest. Seats fill from the middle outwards.
static func bench(c: CanvasItem) -> void:
	for x in [48,238]:
		var p := ORIGIN+Vector2(x,-9)
		for post in [2,142]:
			c.draw_rect(Rect2(p+Vector2(post,0),Vector2(10,45)),Color("482335"))
			c.draw_rect(Rect2(p+Vector2(post+2,2),Vector2(6,40)),Color("ba6634"))
			c.draw_rect(Rect2(p+Vector2(post+2,2),Vector2(6,5)),Color("ffcc69"))
		for y in [6,17,27]:
			var top := p+Vector2(0,y)
			c.draw_rect(Rect2(top,Vector2(154,11)),Color("4a2331"))
			c.draw_rect(Rect2(top+Vector2(2,2),Vector2(150,6)),Color("bd6530"))
			c.draw_rect(Rect2(top+Vector2(2,2),Vector2(150,3)),Color("ffbb57"))
			for grain in [18,63,106]:
				c.draw_rect(Rect2(top+Vector2(grain+y%7,5),Vector2(14,2)),Color("984021"))
				c.draw_rect(Rect2(top+Vector2(grain+8,2),Vector2(20,2)),Color("ffda83"))
			for bolt in [6,146]:
				c.draw_rect(Rect2(top+Vector2(bolt,4),Vector2(3,3)),Color("663433"))
		for seat in [8,59,110]:
			var pad := p+Vector2(seat,21)
			c.draw_rect(Rect2(pad+Vector2(-2,2),Vector2(40,9)),Color("452339"))
			c.draw_rect(Rect2(pad,Vector2(36,10)),Color("155967"))
			c.draw_rect(Rect2(pad+Vector2(2,0),Vector2(32,6)),Color("139f91"))
			c.draw_rect(Rect2(pad+Vector2(4,0),Vector2(25,2)),Color("68e3b6"))
			c.draw_rect(Rect2(pad+Vector2(16,6),Vector2(4,3)),Color("ffcd62"))

static func sleeper(n: int, count: int) -> Dictionary:
	if n>=6:
		return {"at":ORIGIN+GRASS[n-6],"scale":1.9}
	var paired := n+3<count or n>=3
	var at := ORIGIN+Vector2(LANES[n%3],66)
	if paired:
		at += Vector2(-19,-3) if n<3 else Vector2(19,3)
	return {"at":at,"scale":1.55 if paired else 2.15}

# Each swap frees one lane and one seat. Both are reused by the incoming
# pet and the outgoing pet so those staying put keep their positions.
static func slot(n: int, count: int, turn: int) -> int:
	if count<=3: return n
	var steps := turn*mini(3,count-3)
	var ticket := steps+posmod(n-steps,count)
	if ticket<steps+3: return ticket%3
	return 3+(ticket-3)%(count-3)

static func feet(i: int, awake: bool, t: float) -> Vector2:
	var at := ORIGIN + Vector2(LANES[i],66 if not awake else 147)
	if not awake: return at
	match i:
		0:
			var phase := fposmod(t,2.4)
			if phase<0.32: at.y += 5*sin(PI*phase/0.32)
			elif phase<1.04:
				var u := (phase-0.32)/0.72
				at.y -= 84*u*(1-u)
		1:
			var swing := cos(t*2.8)
			at.x += 37*swing
			at.y -= 26*maxf(0,1-2.5*swing*swing)
		2:
			at.y -= 5+5*sin(t*3)
	return at.round()

static func pose(place: int, count: int, t: float) -> Dictionary:
	if place>=3:
		var seat := place-3
		var bob := 4*maxf(0,sin(t*3+seat)-0.6)
		if count>=2 and fposmod(t,ROUND_TIME)>14 and fposmod(t,ROUND_TIME)<19:
			bob += 4*absf(sin(t*6+seat))
		return {"at":ORIGIN+Vector2(SEATS[seat],18-roundf(bob)),"scale":1.72,"mode":"watch"}
	var at := feet(place,true,t)
	var phase := fposmod(t,ROUND_TIME)
	if count>=2 and place<2 and phase>=14 and phase<19:
		# Two short mirrored hops, touching paws at the apex.
		var blend := smoothstep(14,14.5,phase)*(1-smoothstep(18.5,19,phase))
		var hop := pow(maxf(0,sin((phase-14.5)*PI)),2)
		var target := ORIGIN+Vector2(LANES[place]+(1 if place==0 else -1)*24*hop,147-12*hop)
		return {"at":at.lerp(target,blend).round(),"scale":2.5,"mode":"pair"}
	return {"at":at,"scale":2.5,"mode":"train"}

static func active(n: int, count: int, t: float) -> Dictionary:
	var turn := floori(t/ROUND_TIME)
	var place := slot(n,count,turn)
	var result := pose(place,count,t)
	result.lane = place
	var elapsed := fposmod(t,ROUND_TIME)
	if turn==0 or count<=3 or elapsed>=CHANGE_TIME: return result
	var old := slot(n,count,turn-1)
	if old==place: return result
	var before := pose(old,count,t)
	var u := smoothstep(0,CHANGE_TIME,elapsed)
	var arc := sin(PI*u)
	var offset := Vector2(30 if place<3 else -30,-22)*arc
	result.at = (Vector2(before.at).lerp(result.at,u)+offset).round()
	result.scale = lerpf(before.scale,result.scale,u)
	result.mode = "swap"
	return result
