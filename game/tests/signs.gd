extends SceneTree

const Scene = preload("res://farm.tscn")
const Signs = preload("res://map_signs.gd")
const Progress = preload("res://progress.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		push_error(message)
		failures += 1

func run() -> void:
	var f = Scene.instantiate()
	var path := "user://sign-test-%d" % Time.get_ticks_usec()
	f.state = Progress.new(path)
	root.add_child(f)
	await process_frame
	var signs: Signs = f.get_node("Meadow/Signs")
	for key in Signs.PLACEMENTS:
		var rect: Rect2 = Signs.PLACEMENTS[key]
		var plaque := Signs.face(key)
		check(Signs.hit(plaque.get_center())==key and Signs.hit(rect.position+Vector2(4,4))=="","Scaled hit area "+key)
		check(plaque.size.is_equal_approx(Vector2(rect.size.x,Signs.FACE_HEIGHT)*0.8),"80 percent scale "+key)
		check(signs.text_size(signs.caption(key),rect.size.x-48)==26,"Full English size "+key)
	var translation := Translation.new()
	translation.locale = "tr"
	translation.add_message("PET CENTER","EVCİL HAYVAN MERKEZİ")
	var locale := TranslationServer.get_locale()
	TranslationServer.add_translation(translation)
	TranslationServer.set_locale("tr")
	var label := signs.caption(Signs.CENTER)
	var width: float = Signs.PLACEMENTS[Signs.CENTER].size.x-48
	var px := signs.text_size(label,width)
	check(label=="EVCİL HAYVAN MERKEZİ" and signs.lettering.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=width,"Long localized text fits")
	TranslationServer.set_locale(locale)
	TranslationServer.remove_translation(translation)
	for size in [Vector2i(1280,720),Vector2i(1600,720)]:
		root.size=size
		await process_frame
		for key in Signs.PLACEMENTS:
			var rect: Rect2 = Signs.PLACEMENTS[key]
			f.hero.position=Vector2(rect.get_center().x,736 if key==Signs.SHOP else 360)
			f.frame_camera()
			var face: Rect2 = f.get_canvas_transform()*Signs.face(key)
			var clear := Rect2(Vector2.ZERO,f.get_viewport_rect().size).encloses(face)
			for panel in [f.hud.switch_area(),f.hud.wallet(),f.hud.management.build_button(),f.hud.message_area(),f.hud.task_header(),f.hud.clock_area(),f.hud.management.button()]:
				if face.intersects(panel): clear=false
			check(clear,"Unobstructed %s at %s"%[key,size])
			f.walk_to(face.get_center())
			match key:
				Signs.FARM: check(f.hud.management.page=="farm","Open farm upgrades")
				Signs.INN_UPGRADE: check(f.hud.management.page=="inn" and f.route.is_empty(),"Open inn upgrades directly")
				Signs.INN: check(f.destination_text=="inn","Inn route")
				Signs.CENTER: check(f.destination_text=="clinic","Center route")
				Signs.DUNGEON: check(f.hud.management.page=="dungeon","Open Dungeon")
				Signs.SHOP: check(f.hud.shop_open,"Open Shop")
			f.cancel()
			f.hud.management.close()
			f.hud.show_shop(false)
	f.free()
	DirAccess.remove_absolute(path)
	print("SIGN TESTS: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
