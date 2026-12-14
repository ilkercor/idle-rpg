extends RefCounted

const Progress = preload("res://progress.gd")
# Symbols are pixel rows. A paper packet and its harvest share a color family.
const PACKET := [
	"................",
	"...##########...",
	"..#VVVVVVVVVV#..",
	"..#HHHHHHHHHH#..",
	"...##########...",
	"...#LWWWWWWD#...",
	"..#LWWgggWWWD#..",
	"..#LWggyggWWD#..",
	"..#LWaabaaaWD#..",
	"..#LWaHaaabWD#..",
	"..#LWbaaabbWD#..",
	"..#LLWbbbWLLD#..",
	"..#DLLLLLLLDD#..",
	"..#VVVVVVVVVV#..",
	"...##########...",
	"................"]
const CARROT := [
	".........##..##.",
	"........#yg##yg#",
	"......###gg#yg#.",
	".....#yygggg##..",
	"......###g##gg#.",
	".....##aaab####.",
	"....#WHHaaab#...",
	"...#WHHbaaab#...",
	"...#HHaaaabb#...",
	"..#HHaaabb##....",
	"..#aaHabb#......",
	".#Habbb##.......",
	".#abb##.........",
	".#b##...........",
	"..#.............",
	"................"]
const FRUIT := [
	".........##.....",
	"....####.g#.....",
	"...#yygg#g####..",
	"....#ygggggyyy#.",
	".....###gggg##..",
	"...##aaa##aa##..",
	"..#aWHaaa#aHaa#.",
	"..#aHaaab#aabb#.",
	"..#aaabbba#bbb#.",
	"...#bb#aHaa###..",
	"....##aWHaaab#..",
	".....#aaaabbb#..",
	"......#bbbbb#...",
	".......#####....",
	"................",
	"................"]
const KIBBLE := [
	"................","..############..","..#HHHHHHHHHH#..","...#baaaaaab#...",
	"..#WWWWWWWWWW#..","..#WW##WW##WW#..","..#WW##WW##WW#..","..#W#WW##WW#W#..",
	"..#W#W####W#W#..","..#WW######WW#..","..#WW######WW#..","..#WWW####WWW#..",
	"..#aaaaaaaaaa#..","..#HHHHHHHHHH#..","..############..","................"]
const EGG := [
	"................","......####......",".....#WWWH#.....","....#WWHHaH#....",
	"...#WWWHaaaH#...","...#WHHHHaHH#...","..#WHaaHHHHHH#..","..#WHaaaHHHHa#..",
	"..#WHaaHHHaaa#..","..#WHHHHHHaaa#..","..#HHHHaaHHab#..","...#HHaaaHbb#...",
	"...#bHHHHHbb#...","....##bbbb##....","......####......","................"]
const GEAR_ART := {
	Progress.HOE: [
		"................",".........###....","........#WWH#...",".......#WWHHb#..",
		"......#WWHbbaa#.",".....#HHbb#aaab#",".....####..#aab#",".......#a#..#bb#",
		"......#ya#...##.",".....#ya#.......","....#ya#........","...#ya#.........",
		"..#ya#..........",".#ya#...........",".#a#............","..#............."],
	Progress.CAN: [
		"................",".......####.....","......#WWWH#....",".....#H#..#H#...",
		".##..#H#..#H#...",".#W#.##########.","..#H#WWWHHHH#a#.","..#HHHaaaaaa#.#.",
		"...#aHaWWaaa#.#.","....#HaWHaab#a#.","....#Haaaabb##..","....#Haabbbb#...",
		"....#HHHHHHH#...",".....#######....","................","................"],
	Progress.SWORD: [
		"............####","...........#WWW#","..........#WWHH#",".........#WWHH#.",
		"........#WWHH#..",".......#WWHH#...","...##.#WWHH#....","...#y#WWHH#.....",
		"...#yyWHH#......","....#yyH#.......","....#ayy#.......","...#a##yy#......",
		"..#a#..###......",".#y#............",".##.............","................"],
	Progress.SHIELD: [
		".......##.......",".....##yy##.....","..###yyyyyy###..",".#yyyHHHHHHyyy#.",
		".#yHHaaWWaaaay#.",".#yHaaaWWaaaay#.",".#yHaWWWWWWaay#.",".#yHaWWWWWWaby#.",
		".#yaaaaWWaabby#.","..#yaaaWWabby#..","..#ybaaaaabby#..","...#ybbaabby#...",
		"....#ybbbby#....",".....#ybby#.....","......#yy#......",".......##......."],
	Progress.HELMET: [
		"................","......####......","....##WyyH##....","...#WWHyyHHH#...",
		"..#WWHHyyHHaa#..","..#WHHHyyHaab#..",".#WHHHHyyHaaab#.",".#yyyyyyyyyyyy#.",
		".#Ha########ab#.",".#Ha#..yy..#ab#.",".#Ha#..yy..#ab#.",".#Haa#.yy.#aab#.",
		"..#ab#.##.#bb#..","..#ab#....#bb#..","...##......##...","................"],
	Progress.GLOVES: [
		"................",".....##.##......","..##.#W#WH###...","..#H##H#HH#Ha#..",
		"..#H##H#HH#Ha#..","..#Ha#H#HH#ab#..","..#HaHHHHHaab#..","..#aHHWWWHaa#.#.",
		"..#aHWWWHHa#HH#.","..#aHHHHHa#Ha#..","...#aaaabbaab#..","...#bbbbbbbb#...",
		"..#yyyyyyyyy#...","..#HHHHHHHaa#...","..#aaaaabbbb#...","...#########...."],
	Progress.BOOTS: [
		"................","..########......","..#WWWHHH#......","..#HHHaaa#......",
		"...#HHHab#......","...#HHHab#......","...#HHHab#......","...#HHaaab#.....",
		"...#yyyyyy#.....","..#HHHaaHH##....","..#HHHaaaWHH##..","..#aaaaaaaHHHa#.",
		"..#bbbbbbbbbbb#.","..####bbbbbbb##.","......#######...","................"],
	Progress.CHEST: [
		"................","...###....###...","..#WH######HW#..",".#WHa#bbbb#aHW#.",
		"#WHHaH####HaHHW#","#HHbaWWHHWWabHH#",".###aHWHHWHa###.","...#aHHyyHHa#...",
		"...#aHHyyHHa#...","...#aaHHHHaa#...","...#baaHHaab#...",
		"...#bbbaabbb#...","..#HHHyyyyHHH#..","..#aabbbbbbaa#..","...##########...","................"]
}
const DUNGEON := [
	".....######.....",
	"...##HH##HH##...",
	"..#Ha#HaaH#aH#..",
	".#Haab#bb#baaH#.",
	".#ab##XXXX##ba#.",
	"#HH#XbXbbXbX#HH#",
	"#aa#XbXbbXbX#aa#",
	"###XXXXXXXXXX###",
	"#Hy#XXXXXXXX#yH#",
	"#yWyXXXXXXXXyWy#",
	"#by#XXXXXXXX#yb#",
	"##D#XXXXXXXX#D##",
	"#Ha#XXXXXXXX#aH#",
	"#ab#XaaaaaaX#ba#",
	"####HHHHHHHH####",
	"...##########..."]

const STEEL := {"H":Color("9ed5e5"),"a":Color("508ab7"),"b":Color("37517b"),"y":Color("ffc653")}

const INK := {"#":Color("381f30"), "W":Color("fff5cd"), "L":Color("edba72"),
	"D":Color("a36846"), "g":Color("39814a"), "y":Color("add848")}
const SUN := {"V":Color("d77824"),"H":Color("ffdd64"),"a":Color("ff9225"),"b":Color("b64c28")}
const BERRY := {"V":Color("9f396a"),"H":Color("ff9fbd"),"a":Color("ec4e86"),"b":Color("982d67")}

static func icon(canvas: CanvasItem, item: String, center: Vector2, pixels: float) -> void:
	if item.is_empty():
		return
	var berry := item in [Progress.BERRY_SEED,Progress.BERRY]
	var palette := BERRY if berry else SUN
	var rows := PACKET if Progress.SEEDS.has(item) else (FRUIT if berry else CARROT)
	if item=="dungeon":
		rows = DUNGEON
		palette = {"H":Color("cfdae9"),"a":Color("8c8dbb"),"b":Color("585683"),"X":Color("17132b"),"y":Color("ff9a33")}
	if item==Progress.FOOD:
		rows = KIBBLE
		palette = {"H":Color("95efe1"),"a":Color("49bda8"),"b":Color("137473")}
	if item in Progress.EGGS:
		rows = EGG
		match item:
			"dewbun_egg": palette = STEEL
			Progress.Battle.TANK: palette = {"H":Color("f9e893"),"a":Color("66c88b"),"b":Color("25695a")}
			Progress.Battle.FIGHTER: palette = {"H":Color("fff3d2"),"a":Color("72a5dc"),"b":Color("344e94")}
			Progress.Battle.HEALER: palette = {"H":Color("ffeedc"),"a":Color("ffb2cc"),"b":Color("aa5586")}
			Progress.ELEPHANT: palette = {"H":Color("dacafa"),"a":Color("a48de2"),"b":Color("7865ad")}
			Progress.ROCCO: palette = {"H":Color("ffb89b"),"a":Color("ed6959"),"b":Color("683e55")}
			Progress.NIBBY: palette = {"H":Color("ffec9b"),"a":Color("dfa151"),"b":Color("995138")}
			Progress.DONKEY: palette = {"H":Color("ffe3ac"),"a":Color("ac9590"),"b":Color("65556a")}
			Progress.MONKEY: palette = {"H":Color("e6f693"),"a":Color("7dc065"),"b":Color("408257")}
	if GEAR_ART.has(item):
		palette = STEEL
		rows = GEAR_ART[item]
	var origin := (center-Vector2.ONE*8*pixels).round()
	for y in rows.size():
		var row: String = rows[y]
		var x := 0
		while x < row.length():
			var key := row[x]
			var end := x+1
			while end < row.length() and row[end] == key:
				end += 1
			if key != ".":
				var color: Color = palette.get(key,INK.get(key))
				canvas.draw_rect(Rect2(origin+Vector2(x,y)*pixels,Vector2(end-x,1)*pixels),color)
			x = end
