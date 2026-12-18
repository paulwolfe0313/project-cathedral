extends SceneTree
## Local authoring checks. Read-only and independent of saves, GPU and private media.
## godot --headless --script res://tests/intake_art.gd -- --trial --intake
const BASE := "res://assets/environment/intake/"
const SOURCE := "res://art_source/environment/intake/"
const SHEETS := {
	"ninth": Vector2i(2240,1000),
	"beyond": Vector2i(960,500),
	"rigging": Vector2i(640,384),
	"returns": Vector2i(640,256),
	"mara": Vector2i(1152,64)
}
var checks := 0
var failures := 0

func check(ok: bool,what: String) -> void:
	checks += 1
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",what)

func _initialize() -> void:
	for key: String in SHEETS:
		var file := BASE+key
		var meta = JSON.parse_string(FileAccess.get_file_as_string(file+".json"))
		var image := Image.new()
		var dimensions: Vector2i = SHEETS[key]
		var texture := load(file+".png") as Texture2D
		var options := ConfigFile.new()
		check(FileAccess.file_exists(SOURCE+key+".aseprite"),key+" editable source present")
		check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(file+".png"))==OK and
				image.get_size()==dimensions and texture and texture.get_size()==Vector2(dimensions),
				key+" PNG matches imported dimensions")
		check(options.load(file+".png.import")==OK and options.get_value("params","compress/mode",-1)==0 and
				options.get_value("params","mipmaps/generate",true)==false,key+" lossless without mipmaps")
		check(meta is Dictionary and meta.meta.image==key+".png" and
				meta.meta.size.w==dimensions.x and meta.meta.size.h==dimensions.y and
				meta.frames.size()==(18 if key=="mara" else 1) and meta.meta.layers.size()>=4 and
				not meta.meta.layers.any(func(layer): return layer.name.begins_with("Guide") or layer.name.begins_with("Registry")),
				key+" layered export, expected grid, hidden guides absent")
		if key=="mara" and failures==0: check_mara(meta,image)
	print("INTAKE ART · %d passed, %d failed" % [checks-failures,failures])
	quit(1 if failures else 0)

func check_mara(meta: Dictionary,image: Image) -> void:
	var tags: Array = meta.meta.frameTags.map(func(tag): return [tag.name,int(tag.from),int(tag.to)])
	check(tags==[["listen",0,3],["service_walk",4,11],["haul",12,17]],"Mara tag boundaries")
	var all: Array[PackedByteArray] = []
	var coordinates := true
	var timing := true
	var feet := true
	for n in 18:
		var frame: Dictionary = meta.frames[n]
		var r: Dictionary = frame.frame
		var region := Rect2i(n*64,0,64,64)
		coordinates = coordinates and not frame.trimmed and not frame.rotated and Rect2i(r.x,r.y,r.w,r.h)==region
		timing = timing and frame.duration==(250 if n<4 else 42 if n<12 else 120)
		var cel := image.get_region(region)
		var used := cel.get_used_rect()
		feet = feet and used.end.y==60 and used.position.y>=6 and used.size.y>=48
		if not all.has(cel.get_data()): all.append(cel.get_data())
	check(coordinates,"Untrimmed unrotated Mara cels")
	check(timing,"Listen, service walk and haul timing")
	check(feet,"All Mara poses plant one foot at row 59 on the y60 pivot")
	check(all.size()==18,"Eighteen distinct visible Mara cels")
