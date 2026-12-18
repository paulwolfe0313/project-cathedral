extends SceneTree
const DEMO := preload("res://scenes/demo/pilgrimage.tscn")
const POSITIONS := {"nave":652,"market":579,"loft":652,"cell":390,"sump":1050,"court":755,"kiln":445,"weir":640}

func _initialize() -> void:
	review.call_deferred()

func review() -> void:
	var g := DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	g.begin(false)
	g.hero.inspect_safe = true
	var dest := "res://.godot/audio-review/"
	var prefix := "before_" if "before" in OS.get_cmdline_user_args() else "after_"
	for id in POSITIONS:
		g.enter(id,g.District.ROOMS[id].marks.keys()[0])
		g.hero.place(Vector2(POSITIONS[id],g.room.ground-.2))
		g._track(0,true)
		g.intro = 0
		g.notice_time = 0
		g.fade = 0
		for j in 39: await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.get_size()==Vector2i(640,360))
		assert(image.save_png(dest+prefix+id+".png")==OK)
		print(prefix,id)
	preload("res://scripts/audio/sound_stage.gd").close_session(self)
