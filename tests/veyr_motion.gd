extends SceneTree
# Draw the real Character Studio assembly. No session, slot or game boot.
const OUT := "res://reviews/held_sea/4d4/motion/"
const Studio := preload("res://scenes/tests/veyr_motion.tscn")
const Stage := preload("res://scripts/audio/sound_stage.gd")
const Forms := preload("res://scripts/player/forms.gd")
var s
var failed := 0
var gl := DisplayServer.get_name() != "headless"
var log_cels := []
var log_windows := []

func _initialize() -> void:
	call_deferred("exercise")

func check(good: bool, reason: String) -> void:
	if good: return
	failed += 1
	push_error(reason)

func snapshot() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func save_image(img: Image,key: String) -> void:
	check(img.save_png(OUT+key+".png")==OK,"capture "+key)

func save_data(name_: String, value) -> void:
	var file := FileAccess.open(OUT+name_+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(value,"\t"))
	file.close()

func exercise() -> void:
	check("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args(),"Only for isolated trials")
	if failed: quit(1); return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	s = Studio.instantiate()
	root.add_child(s)
	s.playing = false
	s.size = 1
	await process_frame
	if "--forms-only" not in OS.get_cmdline_user_args():
		await studies()
	if gl and "--studio-only" not in OS.get_cmdline_user_args():
		await forms()
	print("REHEARSALS cels ",log_cels.size(),"  windows ",log_windows.size(),"  failures ",failed)
	await Stage.close_session(self,mini(1,failed))

func studies() -> void:
	var keys := [[0,4,6,12,15,17,21],[2,4,6,8,10,12,15]]
	var sheets := []
	for n in 2: sheets.append(Image.create_empty(288*7,112*8,false,Image.FORMAT_RGBA8))
	for n in 16:
		s.select(n)
		s.size = 1
		s.mix = n % 5 + 3
		s.facing = 1
		s.backdrop = n % 3
		s.ornaments = n % 2 == 0
		var category := int(n>=8)
		var total := 0
		for i in s.durations.size():
			var take: bool = i in keys[category]
			s.show_cel(i,true)
			var actual: int = s.subject.pose
			check(s.subject.rig.production and s.subject.rig.index==1,"wrong body")
			check(s.piece.frame == (n%8)*s.durations.size()+i,"wrong sheet position")
			var expected: int
			if n>=8: expected = s.CASTS[n-8][i]
			elif i<10: expected = s.STAGE[i]
			else: expected = mini(s.LIMIT[n],s.MOTION[n]+i-10)
			check(actual==expected,"Expected body %d at study %d cel %d but saw %d"%[expected,n,i,actual])
			log_cels.append([n,s.NAMES[n],i,total,s.durations[i],s.subject.clip,actual,s.rack.scale.x,s.piece.frame])
			total += s.durations[i]
			if gl and take:
				var image := await snapshot()
				sheets[category].blit_rect(image,Rect2i(176,100,288,112),Vector2i(keys[category].find(i)*288,n%8*112))
			elif not gl: await process_frame
		for bg in 3:
			s.size = 2
			s.ornaments = bg != 0
			s.facing = -1
			s.backdrop = bg
			s.mix = -1
			s.show_cel(([11,9,10,10,11,11,13,10][n%8] if n>=8 else [11,12,15,15,16,16,15,13][n]))
			if gl:
				var view := await snapshot()
				save_image(view,"study_%02d_%d"%[n+1,bg])
	if gl:
		save_image(sheets[0],"fittings")
		save_image(sheets[1],"rites")
	save_data("studio_keys",log_cels)
	save_data("studio_audio",s.auditioned)
	for cue in s.SFX:
		for slot in [1,3]:
			check(s.sound.library.available(cue[slot]),"Unavailable cue "+str(cue[slot]))

func forms() -> void:
	var a = s.subject
	s.piece.hide()
	s.top.hide()
	s.rack.scale = Vector2.ONE
	s.rack.position = Vector2(176,100)
	s.bench.frame = 1
	a.position = Vector2(116,100)
	s.playing = false
	var guard := Image.create_empty(200*6,112*9,false,Image.FORMAT_RGBA8)
	var y := 0
	for slot in 9:
		if slot==8: a.kit.prisoner(true)
		else: a.kit.dress(slot)
		for j in 6:
			var clip: String = ["idle","roll","heavy","drink","brace","slide"][j]
			var phase: float = [.25,.46,.31,.545,.4,.5][j]
			a.sample(clip,phase)
			s.rack.scale.x = 1 if j%2==0 else -1
			s.rack.position.x = 320 - s.rack.scale.x*116
			var frame := await snapshot()
			guard.blit_rect(frame,Rect2i(220,100,200,112),Vector2i(j*200,y*112))
		y += 1
	save_image(guard,"outfits")
	var table := Image.create_empty(208*8,112*Forms.DATA.size(),false,Image.FORMAT_RGBA8)
	var trace := Image.create_empty(208*8,112*Forms.DATA.size(),false,Image.FORMAT_RGBA8)
	y = 0
	s.rack.position.x = 176
	s.rack.scale.x = 1
	for clip in Forms.DATA:
		a.kit.dress(0)
		var id := 6 if clip in ["cross","return","heavy","counter"] else 3 if clip in ["judgement","sundering","mercy","plunge"] else 1
		a.kit.selected[5] = id
		var limits := Forms.window(clip)
		var timing := float(Forms.DATA[clip][0])+Forms.windup_delta(id,clip)
		var check_poses := [0.0,.17,limits.x,limits.x+.085,limits.y-.06,limits.y,.8,.99]
		var tc := 0
		for phase in check_poses:
			a.sample(clip,phase)
			check(a.clip==clip, "Unavailable "+clip)
			log_windows.append([clip,id,phase,timing,a.pose,a.live_edge,limits.x,limits.y])
			a.debug = false
			var plain := await snapshot()
			a.debug = true
			var debug := await snapshot()
			table.blit_rect(plain,Rect2i(220,100,208,112),Vector2i(tc*208,y*112))
			trace.blit_rect(debug,Rect2i(220,100,208,112),Vector2i(tc*208,y*112))
			tc += 1
		y += 1
	save_image(table,"weapons")
	save_image(trace,"weapons_debug")
	save_data("form_keys",log_windows)
