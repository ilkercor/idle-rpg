extends RefCounted

# Original proportional lettering. Each number is one row of pixels.
# Row seven is the baseline. Two extra rows allow g, j, p, q and y to descend.
const GLYPHS := {
	"A":[14,17,17,31,17,17,17],"B":[30,17,17,30,17,17,30],"C":[15,16,16,16,16,16,15],
	"D":[30,17,17,17,17,17,30],"E":[31,16,16,30,16,16,31],"F":[31,16,16,30,16,16,16],
	"G":[15,16,16,23,17,17,15],"H":[17,17,17,31,17,17,17],"I":[7,2,2,2,2,2,7],
	"J":[7,1,1,1,1,17,14],"K":[17,18,20,24,20,18,17],"L":[8,8,8,8,8,8,15],
	"M":[33,51,45,45,33,33,33],"N":[17,25,25,21,19,19,17],"O":[14,17,17,17,17,17,14],
	"P":[30,17,17,30,16,16,16],"Q":[14,17,17,17,21,18,13],"R":[30,17,17,30,20,18,17],
	"S":[15,16,16,14,1,1,30],"T":[31,4,4,4,4,4,4],"U":[17,17,17,17,17,17,14],
	"V":[17,17,17,17,17,10,4],"W":[33,33,33,45,45,51,33],"X":[17,17,10,4,10,17,17],
	"Y":[17,17,10,4,4,4,4],"Z":[31,1,2,4,8,16,31],
	"a":[0,0,14,1,15,9,15],"b":[8,8,14,9,9,9,14],"c":[0,0,7,8,8,8,7],
	"d":[1,1,7,9,9,9,7],"e":[0,0,6,9,15,8,7],"f":[3,4,7,4,4,4,4],
	"g":[0,0,7,9,9,9,7,1,14],"h":[8,8,14,9,9,9,9],"i":[1,0,1,1,1,1,1],
	"j":[1,0,1,1,1,1,1,1,6],"k":[8,8,9,10,12,10,9],"l":[2,2,2,2,2,2,1],
	"m":[0,0,62,41,41,41,41],"n":[0,0,14,9,9,9,9],"o":[0,0,6,9,9,9,6],
	"p":[0,0,14,9,9,9,14,8,8],"q":[0,0,7,9,9,9,7,1,1],"r":[0,0,11,12,8,8,8],
	"s":[0,0,7,8,6,1,14],"t":[4,4,7,4,4,4,3],"u":[0,0,9,9,9,9,7],
	"v":[0,0,17,17,17,10,4],"w":[0,0,33,33,45,45,18],"x":[0,0,17,10,4,10,17],
	"y":[0,0,9,9,9,9,7,1,14],"z":[0,0,15,2,4,8,15],
	"0":[14,17,17,17,17,17,14],"1":[2,6,2,2,2,2,7],"2":[14,17,1,2,4,8,31],
	"3":[30,1,1,14,1,1,30],"4":[2,6,10,18,31,2,2],"5":[31,16,16,30,1,1,30],
	"6":[14,16,16,30,17,17,14],"7":[31,1,2,4,8,8,8],"8":[14,17,17,14,17,17,14],
	"9":[14,17,17,15,1,1,14],".":[0,0,0,0,0,0,1],",":[0,0,0,0,0,0,1,2],
	":":[0,0,1,0,0,1],"!":[1,1,1,1,1,0,1],"?":[14,17,1,2,4,0,4],
	"/":[1,1,2,2,4,4,8],"-":[0,0,0,15],"·":[0,0,0,1],"+":[0,4,4,31,4,4],
	"×":[0,17,10,4,10,17],"‹":[1,2,4,8,4,2,1],"›":[8,4,2,1,2,4,8],
	"&":[12,18,20,8,21,18,13],"%":[17,1,2,4,8,16,17],"'":[1,1],
}

var atlas: ImageTexture
var cells := {}

func _init() -> void:
	var img := Image.create(320,120,false,Image.FORMAT_RGBA8)
	var i := 0
	for key in GLYPHS:
		var rows: Array = GLYPHS[key]
		var width := 1
		while (1<<width)<=rows.max(): width+=1
		var pos := Vector2i(20*(i%16),20*floori(i/16.0))
		for y in rows.size():
			for x in width:
				if rows[y] & (1<<(width-1-x)):
					img.fill_rect(Rect2i(pos+Vector2i(x*2,y*2),Vector2i(3,2)),Color.WHITE)
		cells[key] = Rect2(Vector2(pos),Vector2(width*2+1,18))
		i+=1
	atlas = ImageTexture.create_from_image(img)

func write(h,text: String,center: Vector2,scale: float,ink: Color,limit: float,shadow:=false) -> void:
	var line := text.replace("−","-").replace("–","-")
	var width := 0.0
	for ch in line:
		if ch==" ": width+=6
		elif cells.has(ch): width+=cells[ch].size.x+2
		else:
			var px := roundi(scale*8)
			while px>10 and ThemeDB.fallback_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>limit: px-=1
			var font := ThemeDB.fallback_font
			var span := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
			h.draw_string(font,(center+Vector2(-span/2,px*0.34)).round(),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)
			return
	var unit := minf(scale*0.5,limit/maxf(1,width))
	var at := (center-Vector2(width/2,7)*unit).round()
	for ch in line:
		if ch==" ":
			at.x+=6*unit
			continue
		var src: Rect2 = cells[ch]
		var dest := Rect2(at.round(),(src.size*unit).round())
		if shadow: h.draw_texture_rect_region(atlas,Rect2(dest.position+Vector2(1,2),dest.size),src,Color("12121ae6"))
		h.draw_texture_rect_region(atlas,dest,src,ink)
		at.x+=(src.size.x+2)*unit
