extends SceneTree
## Build a SpriteFrames resource from an untrimmed Aseprite JSON array and PNG.
## godot --headless --script res://tools/godot/build_sprite_frames.gd -- res://assets/path.json

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("res://") or args[0].get_extension() != "json":
		push_error("Pass a project JSON path after --")
		quit(1)
		return
	var error := build(args[0])
	if not error.is_empty():
		push_error(error)
	quit(0 if error.is_empty() else 1)


func build(path: String) -> String:
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not data.get("frames") is Array or not data.get("meta") is Dictionary:
		return "Expected Aseprite JSON array metadata in " + path
	var frames: Array = data.frames
	var meta: Dictionary = data.meta
	if frames.is_empty() or not meta.has("image") or meta.get("frameTags", []).is_empty():
		return "No sheet, frames or animation tags in " + path
	var png := path.get_base_dir().path_join(meta.image)
	var settings := ConfigFile.new()
	if settings.load(png + ".import") != OK:
		return "Import the sheet in Godot before building frames: " + png
	if settings.get_value("params", "compress/mode") != 0 or settings.get_value("params", "mipmaps/generate"):
		return "Use lossless compression and disable mipmaps for " + png
	var sheet := load(png) as Texture2D
	if not sheet or sheet.get_size() != Vector2(meta.size.w, meta.size.h):
		return "Missing texture or incorrect dimensions: " + png

	var regions: Array[AtlasTexture] = []
	var bounds := Rect2(Vector2.ZERO, sheet.get_size())
	for i in frames.size():
		var entry: Dictionary = frames[i]
		var rect: Dictionary = entry.frame
		var region := Rect2(rect.x, rect.y, rect.w, rect.h)
		if entry.rotated or entry.trimmed or entry.duration <= 0 or not region.has_area() or not bounds.encloses(region):
			return "Invalid, trimmed or rotated frame %d in %s" % [i, path]
		var texture := AtlasTexture.new()
		texture.resource_scene_unique_id = "Frame_%03d" % i
		texture.atlas = sheet
		texture.region = region
		texture.filter_clip = true
		regions.append(texture)

	var result := SpriteFrames.new()
	result.remove_animation(&"default")
	for tag in meta.frameTags:
		var first := int(tag.from)
		var last := int(tag.to)
		var animation := StringName(tag.name)
		if animation == &"" or result.has_animation(animation) or first < 0 or last < first or last >= regions.size():
			return "Invalid or duplicate tag: " + str(tag)
		var sequence := range(first, last + 1)
		var direction: String = tag.direction
		if direction in ["reverse", "pingpong_reverse"]:
			sequence.reverse()
		if direction.begins_with("pingpong") and sequence.size() > 2:
			var backward := sequence.slice(1, -1)
			backward.reverse()
			sequence.append_array(backward)

		# Aseprite omits repeat for continuous loops. Positive repeat counts
		# become one finite animation containing that many passes.
		var repeats := int(tag.get("repeat", 0))
		result.add_animation(animation)
		result.set_animation_loop(animation, repeats == 0)
		var base_ms := float(frames[first].duration)
		result.set_animation_speed(animation, 1000.0 / base_ms)
		for pass_index in maxi(1, repeats):
			for i in sequence:
				result.add_frame(animation, regions[i], float(frames[i].duration) / base_ms)
	var destination := path.get_basename() + "_frames.tres"
	var status := ResourceSaver.save(result, destination)
	if status != OK:
		return "Could not save %s (%s)" % [destination, error_string(status)]
	print("Built ", destination, " with ", result.get_animation_names())
	return ""
