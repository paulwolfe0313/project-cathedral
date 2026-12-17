extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/torch_art.gd

const BASE := "res://assets/environment/props/gothic_torch"
const PREVIEW := "res://scenes/tests/torch_preview.tscn"
const LAYERS := ["Ironwork", "Metal_Highlights", "Flame_Outer", "Flame_Inner",
	"Flame_Core", "Embers", "Smoke"]

var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", description)


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _check_sheet() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(BASE + ".json"))
	var sheet := Image.new()
	var frames := load(BASE + "_frames.tres") as SpriteFrames
	_check(sheet.load_png_from_buffer(FileAccess.get_file_as_bytes(BASE + ".png")) == OK
		and sheet.get_size() == Vector2i(256,48), "256 x 48 PNG")
	_check(sheet.get_format() == Image.FORMAT_RGBA8 and sheet.get_pixel(0,0).a == 0.0
		and sheet.detect_alpha() == Image.ALPHA_BLEND, "RGBA transparency and translucent smoke")
	_check(data.frames is Array and data.frames.size() == 8, "eight JSON array entries")
	_check(data.meta.layers.map(func(entry): return entry.name) == LAYERS, "seven named layers")
	var tag: Dictionary = data.meta.frameTags[0]
	_check(tag.name == "burn" and tag.from == 0 and tag.to == 7 and tag.direction == "forward",
		"burn tag spans frames 0 through 7")
	_check(frames != null and frames.has_animation(&"burn") and frames.get_frame_count(&"burn") == 8,
		"SpriteFrames loads with eight frames")
	if failures > 0:
		return
	var fps := frames.get_animation_speed(&"burn")
	_check(frames.get_animation_loop(&"burn") and is_equal_approx(fps,10.0), "looping burn at 10 fps")
	var pixels: Array[PackedByteArray] = []
	var mount := sheet.get_region(Rect2i(0,24,32,24)).get_data()
	var stationary := true
	var regions_ok := true
	var timing_ok := true
	for i in 8:
		var r: Dictionary = data.frames[i].frame
		var region := Rect2i(i*32,0,32,48)
		var frame := frames.get_frame_texture(&"burn",i) as AtlasTexture
		regions_ok = regions_ok and Rect2i(r.x,r.y,r.w,r.h) == region and frame.region == Rect2(region) \
			and frame.atlas.resource_path == BASE + ".png" and frame.filter_clip
		timing_ok = timing_ok and data.frames[i].duration == 100 \
			and is_equal_approx(frames.get_frame_duration(&"burn",i)/fps,0.1)
		var image := sheet.get_region(region)
		stationary = stationary and image.get_region(Rect2i(0,24,32,24)).get_data() == mount
		if not pixels.has(image.get_data()):
			pixels.append(image.get_data())
	_check(pixels.size() == 8, "eight distinct rendered frames")
	_check(stationary, "fixed metal mounting")
	_check(regions_ok, "JSON and Godot atlas regions match the horizontal grid")
	_check(timing_ok, "all frame durations preserved at 100 ms")


func _run() -> void:
	_check_sheet()
	if failures or change_scene_to_file(PREVIEW) != OK:
		quit(1)
		return
	await scene_changed
	var preview := current_scene
	var native: AnimatedSprite2D = preview.get_node("Native")
	var detail: AnimatedSprite2D = preview.get_node("Detail")
	_check(native.scale == Vector2.ONE and detail.scale == 4*Vector2.ONE, "1x and 4x scales")
	_check(preview.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "nearest filtering")
	var seen := {}
	var synchronized := true
	var wrapped := false
	var previous := native.frame
	for i in 72:
		await process_frame
		seen[native.frame] = true
		synchronized = synchronized and native.frame == detail.frame
		wrapped = wrapped or (previous == 7 and native.frame == 0)
		previous = native.frame
	_check(synchronized and seen.size() == 8 and wrapped, "synchronized playback including loop boundary")
	_key(KEY_L)
	_check(not preview.lit and preview.lights.all(func(light): return not light.enabled), "unlit inspection")
	_key(KEY_L)
	_check(preview.lit and preview.lights.all(func(light): return light.enabled), "restore lighting")
	_key(KEY_SPACE)
	var stopped := native.frame
	for i in 10:
		await process_frame
	_check(not native.is_playing() and native.frame == stopped, "pause playback")
	_key(KEY_RIGHT)
	_check(native.frame == (stopped+1)%8 and native.frame == detail.frame, "step forward")
	_key(KEY_LEFT)
	_check(native.frame == stopped and detail.frame == stopped, "step backward")
	_key(KEY_SPACE)
	_check(native.is_playing(), "resume playback")
	print(checks, " checks, ", failures, " failed")
	quit(1 if failures else 0)
