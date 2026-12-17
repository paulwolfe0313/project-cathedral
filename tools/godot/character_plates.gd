extends SceneTree

# Render actual SoldierArt instances. Keep review captures outside imported assets.
const Art := preload("res://scripts/player/soldier/soldier_art.gd")
const Kit := preload("res://scripts/player/soldier/regalia.gd")
const DEST := "res://.godot/hero-review/"

func _initialize() -> void:
	run.call_deferred()

func plate(layout: int,side: int) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1408,724)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(view)
	var bg := ColorRect.new()
	bg.size = view.size
	bg.color = Color("10121e")
	view.add_child(bg)
	caption(view,"PROJECT  CATHEDRAL     /     THE  HELD  SEA",28,15,18,Color("e3bf84"))
	caption(view,"EQUIPMENT STUDY     /     %d PX     /     4x     /     %s" % [[48,56,64][layout],"RIGHT" if side==1 else "LEFT"],918,17,16,Color("9bc7c3"))
	for i in 8:
		var x := 13+(i%4)*348
		var y := 53+int(i/4.0)*329
		var tile := ColorRect.new()
		tile.size = Vector2(338,319)
		tile.position = Vector2(x,y)
		tile.color = Color("393b48") if i%2==0 else Color("2e3240")
		view.add_child(tile)
		var line := ColorRect.new()
		line.size = Vector2(338,1)
		line.position = Vector2(x,y+280)
		line.color = Color("7d746e")
		view.add_child(line)
		var art := Art.new()
		art.kit.dress(i)
		art.rig.select(layout)
		art.playing = false
		art.position = Vector2(x+(89 if side>0 else 249),y+280)
		art.scale = Vector2(4*side,4)
		view.add_child(art)
		var label: String = Kit.TIERS[i] if i<3 else Kit.MIXES[i-3]
		caption(view,"0%d    /    %s" % [i+1,label],x+16,y+286,17,Color("fff0dc"))
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := DEST+"contact_%d_%s.png" % [[48,56,64][layout],"right" if side>0 else "left"]
	var result := view.get_texture().get_image().save_png(path)
	print("PLATE ",path," ",result)
	view.queue_free()
	if result!=OK:
		quit(1)

func caption(view: SubViewport,t: String,x: int,y: int,n: int,color: Color) -> void:
	var line := Label.new()
	line.position=Vector2(x,y)
	line.text=t
	line.add_theme_font_size_override("font_size",n)
	line.add_theme_color_override("font_color",color)
	view.add_child(line)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	for size in 3:
		for facing in [1,-1]:
			await plate(size,facing)
	quit()
