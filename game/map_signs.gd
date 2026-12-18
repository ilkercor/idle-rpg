extends Node2D

const Paths = preload("res://paths.gd")
const BOARD = preload("res://art/roof_sign.png")
# Visible art inside the transparent sprite. The top 410 pixels form the plaque.
const SOURCE := Rect2(180,60,1812,624)
const SIGN_SCALE := 0.8
const FACE_HEIGHT := 52.0
const INN := "inn"
const CENTER := "center"
const SHOP := "shop"
const DUNGEON := "dungeon"
const INN_UPGRADE := "inn_upgrade"
const FARM := "farm"
const PLACEMENTS := {
	INN_UPGRADE: Rect2(318,246,150,76),
	FARM: Rect2(1032,404,164,76),
	INN: Rect2(445,42,120,72),
	CENTER: Rect2(Paths.CENTER.position+Vector2(126,9),Vector2(210,82)),
	SHOP: Rect2(Paths.MARKET.position+Vector2(17,-74),Vector2(142,78)),
	DUNGEON: Rect2(1212,148,184,78)
}

var lettering := FontVariation.new()

func _ready() -> void:
	lettering.base_font = ThemeDB.fallback_font
	lettering.variation_embolden = 0.8

func _notification(what: int) -> void:
	if what==NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw()

func caption(key: String) -> String:
	match key:
		INN: return tr("INN")
		CENTER: return tr("PET CENTER")
		SHOP: return tr("SHOP")
		INN_UPGRADE: return tr("INN ↑")
		FARM: return tr("FARM ↑")
		DUNGEON: return tr("DUNGEON")
	return ""

# Scale around the base so both posts stay planted on the roof.
static func sign_transform(r: Rect2) -> Transform2D:
	var base := Vector2(r.get_center().x,r.end.y)
	return Transform2D(0,Vector2.ONE*SIGN_SCALE,0,base*(1.0-SIGN_SCALE))

static func face(key: String) -> Rect2:
	var r: Rect2 = PLACEMENTS[key]
	return sign_transform(r)*Rect2(r.position,Vector2(r.size.x,FACE_HEIGHT))

static func hit(world: Vector2) -> String:
	for key in PLACEMENTS:
		if face(key).has_point(world):
			return key
	return ""

func text_size(text: String, width: float) -> int:
	var px := 26
	while px>8 and lettering.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
		px-=1
	return px

func _draw() -> void:
	for key in PLACEMENTS:
		var r: Rect2 = PLACEMENTS[key]
		draw_set_transform_matrix(sign_transform(r))
		# Keep the gold corners, bolts and posts intact on short signs.
		for section in [Vector3(0,396,46),Vector3(396,1020,r.size.x-92),Vector3(1416,396,46)]:
			var x := 0.0 if section.x==0 else (46.0 if section.x==396 else r.size.x-46)
			var src := SOURCE.position+Vector2(section.x,0)
			var dst := r.position+Vector2(x,0)
			draw_texture_rect_region(BOARD,Rect2(dst,Vector2(section.z,FACE_HEIGHT)),Rect2(src,Vector2(section.y,410)))
			if section.x!=396:
				draw_texture_rect_region(BOARD,Rect2(dst+Vector2(0,FACE_HEIGHT),Vector2(section.z,r.size.y-FACE_HEIGHT)),Rect2(src+Vector2(0,410),Vector2(section.y,214)))
		var text := caption(key)
		var px := text_size(text,r.size.x-48)
		var width := lettering.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		var at := (r.position+Vector2((r.size.x-width)/2,FACE_HEIGHT/2+px*0.36)).round()
		draw_string_outline(lettering,at+Vector2(0,1),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,5,Color("2b0e10"))
		draw_string(lettering,at+Vector2(0,2),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("ab5016"))
		draw_string(lettering,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("ffda72"))
