extends RefCounted
const TYPES := ["Wizard","Knight","Merchant","Villager","Elf"]
const INK := {"#":"2c1c32","k":"553048","w":"fff4d5","s":"edaa76","p":"f8cf95","r":"ba4554","g":"efac39","y":"ffdf75","b":"8c5037","d":"54313b","t":"42b19a","a":"b4fbef","v":"9870e9","l":"cbb0ff","u":"593e9e","m":"94604a","h":"cc8753","c":"863f32","o":"f69340","f":"ffe4a5","i":"7394ac","j":"435674","x":"cbebeb","e":"34845a","n":"9fd045","z":"135761"}
const HATS := [
	["..........####..",".........#luuv#.","........#lvu###.",".......#lvuu#...","......#lvvuu#...",".....#lvvyuuu#..","....#lvvyyyuu#..","...#gggggggggg#.",".##ulvvvvvuuuu##","#luuuuuuuuuuuuu#",".##############."],
	["......#####.....",".....#rrroo#....","....#r##rr#.....",".......#r#......",".....######.....","...##xxxiij##...","..#xxixiiiijj#..","..#xiiiiiiiij#..",".#xixxxxxiiiij#.",".#jjjjggjjjjjj#.",".##iiijjjjjjii#."],
	["................","................","................",".....######.....","...##ffffhh##...","..#fhffffffhh#..",".#ffhhoohhhhhh#.",".#hfffoooofffh#.",".#hhfffgygffhh#.","..#hhhggtgggh#..","...##########..."],
	["................","................","................",".....######.....","....#yygggg#....","...#yygggggh#...","...#yggggggh#...","...#crrrrrrc#...",".##gyyyyygggh##.","#yggggggggggggh#",".##############."],
	["..##............","..#n###.........","...#enn##.......","....#ennn###....",".....#ennnne#...","....#nnneeeee#..","...#neeeeeezee#.","..#eeennneezzz#.","..#eegggggggee#.","..#ggyfffffygg#.","..#yffyyyyyyfy#."]]
const FACES := [
	["..#wwppppppww#..","..#wsp#pp#psw#..","..#wsppssppsw#..","..#wwwwwwwwww#..","...#wwwffwww#...","....#wwwwww#....",".....#wwww#.....","......#ww#......",".......##......."],
	["..#j########j#..","..#j##a##a##j#..","..#xi######ij#..","..#iiijjjjjij#..","...#x#i#i#ij#...","....#iiiijj#....",".....######....."],
	["..#ddppppppdd#..","..#dsp#pp#psd#..","..#dsppssppsd#..","..#dppddddppd#..","...#dddsddd##...","....#dddddd#....",".....######....."],
	["..#hhpppppphh#..","..#bsp#pp#psb#..","..#bpppsspppb#..","..#bsppppppsb#..","...#hppddpph#...","....#bssssb#....",".....######....."],
	["..#yfppppppfy#..","##fysp#pp#psyf##","#ppysppssppsypp#",".#sysppppppsys#.","..#ypppddpppy#..","..#yfssssssfy#..","..#yy######yy#.."]]
const COAT := ["....########....","...#LLHHHHMM#...","..#LLHHyHHMMM#..",".#L#HHggHHMM#M#.",".#H#LHHHHHMM#M#.",".#H#dddygddd#M#.",".#p#bbbgghbb#s#.","..##LLHHHHMM##..","..#LLHHHHHMMM#..","..#gggggggggg#..","...##########..."]
const COLORS := [["l","v","u"],["x","i","j"],["o","r","c"],["f","h","b"],["n","e","z"]]
const SPECIAL := [
	["....###..###....","..##www##www##..",".#wwwwwwwwwwww#.",".#wwwwwwwwwwww#.","..#wffwwwwffw#..","...#wwwwwwww#...","...#ffffffff#...","...##########..."],
	["..###......###..",".#wat#....#wat#.",".#wrt#....#wrt#.",".#art#....#art#.",".#att#....#att#.","..#tt#....#tt#..","..#aa######aa#..","..############.."],
	["..###......###..",".#foo######oof#.",".#oc#rrrrrr#co#.","..##rroooorr##..","..#rrrgyygrrr#..","..#rrrgyygrrr#..",".#gggggggggggg#.","..############.."]]
const STAFF := [
	["..#wwwwwwwwww#..",".#wwwwwwwwwwww#.",".#ww#wwwwww#ww#.",".#ww#wwddww#ww#.",".#wsswwwwwwssw#.","..#ffwwddwwff#..","...#ffffffff#...","..#rrrggggrrr#..",".#wwwwrrrwwwww#.",".#ff#w#ww#w#ff#.","..##wwwwwwww##..","...#ww#ww#ww#...","...##########..."],
	["..#aaaaaaaaaa#..",".#aaattttttaat#.",".#at#tttttt#tt#.",".#at#twwwwt#tt#.",".#trrwwddwwrrt#.","..#ttwwwwwwtt#..","...#tttttttt#...","..#wwrrggrrww#..",".#tzzwwrrwwzzt#.",".#at#zwwwwz#ta#.","..##zzgwwgzz##..","...#zzzggzzz#...","...##########..."],
	["..#oooffffooo#..",".#oofffoooffoo#.",".#fcddfoofddcf#.",".#fc#dfwwfd#cf#.",".#ooggwddwggoo#.","..#ooffffffoo#..","...#ccffffcc#...","..#ggrrrrrrgg#..",".#orrggyyggrro#.",".#fo#rrggrr#of#.","..##rrrggrrr##..","...#cccyyccc#...","...##########..."]]

# Bake the pixel rows once per variant. Walking feet, carried items and poses move independently.
static var atlas := {}
static func sprite(c: CanvasItem,id: String,rows: Array,at: Vector2,scale: float,ink: Dictionary=INK,flip: bool=false) -> void:
	if not atlas.has(id):
		var width := 0
		for row in rows: width = maxi(width,row.length())
		var img := Image.create(width,rows.size(),false,Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in rows[y].length():
				var key: String = rows[y][x]
				if key!=".": img.set_pixel(x,y,Color(ink[key]))
		atlas[id] = ImageTexture.create_from_image(img)
	var tex: Texture2D = atlas[id]
	var size := tex.get_size()*scale
	if flip: size.x *= -1
	c.draw_texture_rect(tex,Rect2(at.round(),size),false)

static func shadow(c: CanvasItem,feet: Vector2,px: float) -> void:
	for i in 3:
		c.draw_rect(Rect2(feet+Vector2(-8+i*2,i-2)*px,Vector2(16-i*4,1)*px),Color("28152566"))

static func guest(c: CanvasItem,kind: int,feet: Vector2,px: float,t: float,velocity: Vector2,seated: bool=false) -> void:
	var step := sin(t*11) if velocity.length_squared()>0 else 0.0
	var back := velocity.y < -absf(velocity.x)
	var side := signf(velocity.x) if absf(velocity.x)>absf(velocity.y) else 0.0
	var at := feet+Vector2(-8,-28-roundf(absf(step)*1.5)+int(seated)*3)*px
	if not seated:
		shadow(c,feet,px)
		for j in 2:
			var foot := feet+Vector2(-5+6*j+side*step*(2-4*j),-4-2*maxf(0,step*(1-2*j)))*px
			c.draw_rect(Rect2(foot,Vector2(4,4)*px),Color("392134"))
			c.draw_rect(Rect2(foot+Vector2(1,1)*px,Vector2(2,1)*px),Color("ac6050"))
	var ink := INK.duplicate()
	for j in 3: ink["LHM"[j]] = INK[COLORS[kind][j]]
	sprite(c,"coat%d"%kind,COAT,at+Vector2(0,15)*px,px,ink)
	var head := at+Vector2(side,roundf(sin(t*3)*0.55))*px
	if back:
		c.draw_rect(Rect2(head+Vector2(2,9)*px,Vector2(12,7)*px),Color(ink.M))
		c.draw_rect(Rect2(head+Vector2(3,10)*px,Vector2(9,5)*px),Color(ink.H))
	else:
		sprite(c,"face%d"%kind,FACES[kind],head+Vector2(0,10)*px,px)
	sprite(c,"hat%d"%kind,HATS[kind],head,px,INK,side<0)
	if kind==2 and not seated:
		sprite(c,"satchel",[".####.","#hggb#","#bbgb#",".####."],at+Vector2(10,20)*px,px)
	if kind==0 and not seated:
		sprite(c,"wand",["..a..",".ata.","..g..","..b..","..b..","..b..","..b..","..b..","..b..","..b..","..b..","..b.."],at+Vector2(-1,14+step)*px,px)

static func staff(c: CanvasItem,id: int,feet: Vector2,px: float,t: float) -> void:
	shadow(c,feet,px)
	for j in 2:
		c.draw_rect(Rect2(feet+Vector2(-5+6*j,-3-roundf(maxf(0,sin(t*9)*(1-2*j))))*px,Vector2(4,3)*px),Color("482639"))
	var at := feet+Vector2(-8,-23+roundf(sin(t*4+id)*0.65))*px
	sprite(c,"employee%d"%id,STAFF[id],at+Vector2(0,8)*px,px)
	sprite(c,"cap%d"%id,SPECIAL[id],at,px)
	if id==1:
		sprite(c,"tray",["..####...","..#ww#...","..####...","#########",".iyyyyyi."],at+Vector2(12,11)*px,px)
