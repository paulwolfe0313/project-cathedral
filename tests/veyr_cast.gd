extends SceneTree
# Isolated gallery only. No campaign or save manager in this tree.
const DEST := "res://reviews/held_sea/4d4/cast/"
const Cast := preload("res://scenes/tests/veyr_cast.tscn")
const Sound := preload("res://scripts/audio/sound_stage.gd")
const PRIORITY := [16,0,4,20,8,12]
const TAGS := ["work","alert","prepare","commit","strike","recover"]
var total := 0
var failed := 0
var room

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	total += 1
	if not ok:
		failed += 1
		push_error(label)

func input_key(key: int,shift:=false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	event.shift_pressed = shift
	room._input(event)

func still(name: String) -> void:
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	check(shot.get_size()==Vector2i(640,360) and shot.save_png(DEST+name+".png")==OK,name+" native")
	if name.ends_with("_load"):
		for y in shot.get_height():
			for x in shot.get_width():
				var c := shot.get_pixel(x,y)
				var v := c.r*.2126+c.g*.7152+c.b*.0722
				shot.set_pixel(x,y,Color(v,v,v))
		check(shot.save_png(DEST+name.trim_suffix("_load")+"_value.png")==OK,name+" luma")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if "--trial" not in args:
		quit(2)
		return
	var film := "--cast-film" in args
	var glass := DisplayServer.get_name()!="headless"
	if glass: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	room = Cast.instantiate()
	root.add_child(room)
	room.set_process(false)
	room.sound.library.rng.seed = 444
	check(room.PEOPLE.data.size()==24,"24 designs")
	check(room.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"nearest")
	check(room.stage.get_size()==Vector2(2560,720),"eight plates")
	input_key(KEY_LEFT)
	check(room.display==23,"wrap")
	input_key(KEY_1)
	input_key(KEY_N,true)
	check(room.frame==31 and room.still,"step back")
	input_key(KEY_N)
	check(room.frame==0 and room.still,"step forward")
	input_key(KEY_DOWN)
	check(room.display==4 and not room.still,"family")
	input_key(KEY_M)
	room.seek(3900,true)
	check(room.heard.is_empty(),"mute")
	input_key(KEY_M)
	for i in 24:
		room.choose(i)
		var name: String = room.row.stem
		var expected := []
		if room.sound.library.available(room.row.audio_id):
			expected.append(room.row.audio_id)
		else:
			for beat in room.row.cues: expected.append(beat[1])
		check(room.duration==4000 and room.dates.size()==32,name+" timing")
		check(room.pose.get_size()==Vector2(2688,704),name+" untrimmed")
		var tags := []
		for tag in room.chart.meta.frameTags: tags.append(tag.name)
		check(tags==TAGS,name+" motion")
		for k in 32:
			var r: Dictionary = room.chart.frames[k].frame
			check(Rect2(r.x,r.y,r.w,r.h)==Rect2(k%8*336,k/8*176,336,176),name+" uv")
		var starts: int = room.sound.serial
		if glass and film:
			print("CAST ",name," draw ",Engine.get_frames_drawn())
			for j in 120:
				room.seek(j*1000./30.,true)
				await RenderingServer.frame_post_draw
		else:
			for j in 32: room.seek(room.dates[j],true)
		check(room.sound.serial==starts+expected.size(),name+" exact number of voices")
		check(room.heard==expected,"%s voices %s, expected %s"%[name,room.heard,expected])
		print("VOICES ",name," ",JSON.stringify(room.heard))
		if not glass or film: continue
		var sheet: Image = room.pose.get_image()
		for k in 32:
			var cel := sheet.get_region(Rect2i((k%8)*336,(k/8)*176,336,176))
			var bounds := cel.get_used_rect()
			check(bounds.has_area() and Rect2i(1,1,334,174).encloses(bounds),"%s frame %d clear border"%[name,k+1])
		input_key(KEY_W)
		room._process(1.65)
		check(room.frame==0 and room.work_only,name+" isolated work loop")
		input_key(KEY_W)
		room.clean = true
		room.seek(700.)
		await still(name)
		room.seek(2660.)
		await still(name+"_load")
		room.seek(3033.)
		await still(name+"_strike")
		room.clean = false
		if i in PRIORITY:
			room.seek(2660.)
			await still(name+"_studio")
			input_key(KEY_Z)
			input_key(KEY_G)
			input_key(KEY_C)
			await still(name+"_shape")
			input_key(KEY_G)
			input_key(KEY_C)
			await still(name+"_detail")
			input_key(KEY_Z)
		check(not room.matte and not room.close and room.hero.visible,name+" reset")
	if glass and not film:
		var lineup := Image.create(1280,1080,false,Image.FORMAT_RGBA8)
		for i in 6:
			room.proof(i)
			await RenderingServer.frame_post_draw
			var photo := root.get_texture().get_image()
			photo.convert(Image.FORMAT_RGBA8)
			lineup.blit_rect(photo,Rect2i(0,0,640,360),Vector2i(i%2*640,i/2*360))
		check(lineup.save_png(DEST+"lineup.png")==OK,"keyed sheet")
	room.sound.stop_spots()
	print("CAST ",total," checks, ",failed," failed")
	await Sound.close_session(self,1 if failed else 0)
