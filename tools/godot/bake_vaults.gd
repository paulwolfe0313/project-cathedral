extends SceneTree

# Bake only the native stone and ornament. Transparent areas keep the
# scrolling sky, and the lights, water, ladders' collisions and props stay live.
const Room := preload("res://scripts/demo/room.gd")
const HERE := "res://assets/environment/vaults/"

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(HERE))
	for id in Room.District.ROOMS:
		var room := Room.new()
		var view := SubViewport.new()
		view.transparent_bg = true
		view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		room.build(null,id,true)
		view.size = Vector2i(room.dim)
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		view.add_child(room)
		await process_frame
		await RenderingServer.frame_post_draw
		var im := view.get_texture().get_image()
		var err := im.save_png(HERE+id+".png")
		print(id," ",im.get_size()," ",error_string(err))
		if err!=OK:
			quit(1)
			return
		view.queue_free()
	quit()
