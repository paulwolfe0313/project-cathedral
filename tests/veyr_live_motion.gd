extends "res://tests/demo_harness.gd"
# Staged rehearsal in the campaign scenes. Starts from a fresh fileless run.
const DEST := "res://reviews/held_sea/4d4/motion/"
const Motion := preload("res://scripts/demo/foe_motion.gd")
const Raker := preload("res://scripts/count/raker.gd")
const Marks := preload("res://scripts/veyr/marks.gd")
var events := []
var screen := Node2D.new()
var actor
var clip := ""
var kind := ""
var stage := 0

func _initialize() -> void:
	call_deferred("exercise")

func shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	check(frame.get_size()==Vector2i(640,360) and frame.save_png(DEST+label+".png")==OK,label)
	events.append([label,Engine.get_physics_frames(),g.current,p.position.x,p.position.y,p.art.clip,p.art.pose,g.fx.contact_art.gesture,g.fx.contact_art.beat])

func place(x:int,y:int) -> void:
	p.place(Vector2(x,y-.25))
	p.facing = 1
	g._track(0,true)
	await wait_ticks(5)

func exercise() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	assert(DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	await start()
	check(g.save_path=="" and g.hud.prefs.path=="","isolated path")
	if "--sheets" not in OS.get_cmdline_user_args():
		await route()
		var data := FileAccess.open(DEST+"campaign.json",FileAccess.WRITE)
		data.store_string(JSON.stringify(events,"\t"))
		data.close()
	await samples()
	await finish()

func route() -> void:
	var room = g.intake
	await shot("cell")
	await place(939,302)
	for i in 110:
		await physics_frame
		if g.fx.contact_art.listening==7:
			await shot("listen")
			break
		await process_frame
	room.use("drawer")
	await wait_ticks(31)
	await shot("drawer")
	await wait_ticks(47)
	room.use("keys")
	await wait_ticks(27)
	await shot("keys")
	await wait_ticks(26)
	room.use("unlock")
	await wait_ticks(17)
	await shot("unlock")
	await wait_ticks(28)
	await place(837,302)
	room.words.read("wait")
	await wait_ticks(28)
	await shot("whisper")
	room.words.dismiss()
	await wait_ticks(21)
	await shot("mending")
	room.use("mara")
	await wait_ticks(17)
	await shot("rescue")
	await wait_ticks(33)
	room.words.dismiss()
	room.remember("keys")
	await place(830,920)
	await shot("seal_cold")
	room.use("witness")
	await wait_ticks(37)
	await shot("press")
	await wait_ticks(39)
	await shot("seal_bound")
	check(g.bound=="witness","persistent seal bound")
	room.words.dismiss()
	g.clean_view = true
	await wait_ticks(4)
	await shot("seal_clean")
	g.clean_view = false
	await wait_ticks(32)
	await place(374,920)
	room.use("cudgel")
	await wait_ticks(17)
	await shot("cudgel")
	await wait_ticks(20)
	await place(479,920)
	room.use("vial")
	await wait_ticks(21)
	await shot("vial")
	await wait_ticks(18)
	await place(600,920)
	await shot("linen")
	Input.action_press("stride")
	Input.action_press("move_right")
	await wait_ticks(14)
	Input.action_release("move_right")
	Input.action_press("move_left")
	for t in 13:
		await physics_frame
		if g.fx.contact_art.pivot==2: await shot("pivot")
	Input.action_release("move_left")
	Input.action_release("stride")
	await wait_ticks(12)
	p.invulnerable = 0
	p.hit(24,1)
	await wait_ticks(5)
	await shot("stagger")
	g.freeze = 0
	await wait_ticks(24)
	p.rest()
	g.enter("office","intake")
	await place(301,300)
	g.second.use("rubbing")
	await wait_ticks(12)
	await shot("rubbing")
	g.enter("cistern","intake")
	await place(878,344)
	g.second.use("sluice")
	await wait_ticks(11)
	await shot("spindle")
	g.second.speech.dismiss()
	await place(415,492)
	var seen := {}
	for j in 168:
		await physics_frame
		for e in g.foes:
			if e.uid=="cistern.raker" and e.motion.index==22 and not seen.has(22):
				seen[22] = true
				await shot("exchange")
			if e.uid=="cistern.raker" and e.motion.index==30 and not seen.has(30):
				seen[30] = true
				await shot("returning")
	g.enter("archive","intake")
	await place(439,300)
	g.second.use("pipe")
	await wait_ticks(8)
	await shot("knock")
	await wait_ticks(16)
	g.second.use("pipe")
	await wait_ticks(60)
	await shot("pipe")
	await wait_ticks(19)
	await shot("pipe_second")
	await wait_ticks(19)
	await shot("pipe_last")
	g.enter("yard","ropewalk")
	var times := [1.4,3.7,4.1,4.5,6.7,8.05,8.79,10.24,12.14,14.25,15.9]
	var labels := ["writing","shoe","guide","pin","hear","square","turn","number","question","command","lever"]
	for j in times.size():
		while g.second.intro and g.second.elapsed<times[j]: await physics_frame
		await shot(labels[j])
	while g.second.intro: await physics_frame
	for j in 158:
		await physics_frame
		var boss = g.second.rusk
		if boss.flying and boss.tick==boss.first_tick+1: await shot("release")
		if boss.state=="tell" and boss.elapsed==17: await shot("windup")

func samples() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 216
	root.add_child(layer)
	layer.add_child(screen)
	screen.draw.connect(_render)
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var parts := {
		"watchman":["march","lock","search","shield","turn","check","overhead","wrench","stagger","death"],
		"raker":["idle","listen","wade","set","reap","haul","break","collapse"],
		"rusk":["ledger","listen","recognize","order","brake","turn","march","check","drive","throw","hoist","lift","strain","free","stagger","death"]
	}
	for name_ in parts:
		kind = name_
		if kind=="raker": actor = Raker.Reel.new()
		else: actor = Motion.new(kind,"res://assets/characters/enemies/"+("watch_trial/" if kind=="watchman" else "count/"))
		var table := Image.create_empty(184*7,112*parts[kind].size(),false,Image.FORMAT_RGBA8)
		var idx := 0
		for tag in parts[kind]:
			clip = tag
			for frame in 7:
				stage = frame
				actor.seek(clip,[.02,.19,.32,.48,.6,.77,.98][frame])
				screen.queue_redraw()
				await RenderingServer.frame_post_draw
				table.blit_rect(root.get_texture().get_image(),Rect2i(200,100,184,112),Vector2i(frame*184,idx*112))
			idx += 1
		check(table.save_png(DEST+kind+".png")==OK,kind+" contact sheet")
	kind = "vfx"
	for group in 2:
		stage = group
		screen.queue_redraw()
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		check(frame.save_png(DEST+"contact_%d.png"%group)==OK,"contact "+str(group))

func _render() -> void:
	screen.draw_rect(Rect2(0,0,640,360),Color("192030"))
	if kind=="vfx":
		for y in 8:
			screen.draw_string(ThemeDB.fallback_font,Vector2(15,y*44+27),"VFX   %02d"%(stage*8+y+1),0,-1,11,Color("dfbb83"))
			for x in 6:
				var number := stage*8+y+1
				Marks.contact(screen,number,Vector2(131+92*x,34+y*44),5-x if number==14 else x)
		return
	screen.draw_rect(Rect2(200,200,184,1),Color("475169"))
	screen.draw_set_transform(Vector2(270,200))
	if kind=="raker":
		var n: int = actor.index
		if n<12 or clip=="set":
			Marks.stance(screen,n+8 if n<12 else n)
			screen.draw_set_transform(Vector2.ZERO)
			return
		screen.draw_texture_rect_region(Raker.SHEET,Rect2(-56,-88,176,96),Rect2(n%8*176,floori(n/8.)*96,176,96))
		if clip!="collapse": Marks.acting(screen,6,actor.tip,n%8 if clip=="idle" else 5)
		if clip in ["set","reap"]:
			var grips: Array = actor.marks[n]
			var a := clampi(n-20,0,7)
			Marks.acting(screen,4,Vector2(grips[9],grips[10]),a)
			Marks.acting(screen,4,Vector2(grips[11],grips[12]),7-a)
	else:
		actor.paint(screen)
		if kind=="watchman" and clip not in ["death","shield","overhead"]:
			var row: Array = actor.data.marks[actor.index]
			Marks.acting(screen,9,Vector2(row[9],row[10]),stage)
		if kind=="rusk" and clip in ["listen","recognize","order"]: Marks.acting(screen,5,actor.head,stage)
	screen.draw_set_transform(Vector2.ZERO)
