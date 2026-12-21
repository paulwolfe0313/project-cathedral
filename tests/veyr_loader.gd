extends "res://tests/demo_harness.gd"
# The small rear lift is a prop driven by the service clock. Sample actual GL output.
const DEST := "res://reviews/held_sea/4d4/motion/"
func _initialize() -> void:
	call_deferred("review")

func review() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	assert(DisplayServer.get_name()!="headless")
	await start()
	check(g.save_path.is_empty(),"isolated loader rehearsal")
	g.enter("ropewalk","office")
	p.place(Vector2(350,217.9))
	g._track(0,true)
	var area = g.second.place
	var table := Image.create_empty(128*8,112*4,false,Image.FORMAT_RGBA8)
	var prior := -1
	for tick in 540:
		await physics_frame
		if area.clock<.09: continue
		var frame := posmod(floori(area.clock*4),32)
		if frame==prior: continue
		prior = frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var from: Vector2i = Vector2i((root.canvas_transform * Vector2(451,78)).round())
		table.blit_rect(image,Rect2i(from,Vector2i(128,112)),Vector2i(frame%8*128,floori(frame/8.)*112))
		if frame in [3,12,17,24]:
			check(image.save_png(DEST+"loader_%d.png"%frame)==OK,"Lift stage "+str(frame))
		if frame==31: break
	check(prior==31 and table.save_png(DEST+"loader.png")==OK,"eight-second cycle")
	check(area.deck_point.x>=452 and area.deck_point.x<=638 and p.is_on_floor(),"deck and standing actor")
	await finish()
