extends SceneTree

# Run with a real renderer, --fixed-fps 60. The boot scene runs its ordinary
# controller, encounters, input buffers, stats and camera with an empty save path.
const DEST := "res://.godot/motion-review/"
const Studio := preload("res://scenes/tests/character_studio.tscn")
var g
var p
var count := 0
var take := ""
var clips := {}
var s

func _initialize() -> void:
	run.call_deferred()

func write_png(path: String) -> void:
	var im := root.get_texture().get_image()
	if im.get_size()!=Vector2i(640,360) or im.save_png(DEST+path+".png")!=OK:
		push_error("Expected native 640 x 360 frame "+path)
		quit(1)

func frames(n: int,inputs: Array=[]) -> void:
	for action in inputs:
		Input.action_press(action)
	for i in n:
		await RenderingServer.frame_post_draw
		if take!="":
			clips[s.clip if s else p.art.clip] = true
			if count%2==0:
				write_png(take+"/%03d" % (count/2))
			count += 1
	for action in inputs:
		Input.action_release(action)

func record(id: String) -> void:
	if take!="":
		print(take,"   frames ",ceili(count/2.0),"   ",clips.keys())
		var file := FileAccess.open(DEST+take+"/count.txt",FileAccess.WRITE)
		file.store_string(str(ceili(count/2.0)))
		file.close()
	count = 0
	take = id
	clips.clear()
	if take!="":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST+take))

func locomotion() -> void:
	record("nave")
	await frames(8)
	await frames(46,["move_right","step"])
	await frames(40,["move_right"])
	await frames(44,["move_right","stride"])
	await frames(10)
	await frames(52,["move_left","stride"])
	await frames(27,["move_left","jump"])
	await frames(28,["move_left"])
	await frames(3,["move_left","roll"])
	await frames(26,["move_left"])
	await frames(14)
	record("")

func attacks() -> void:
	g.enter("nave","font")
	p.place(Vector2(773,499.8))
	p.facing = 1
	p.rest()
	g.clean_view = true
	await frames(130)
	record("cuts")
	for facing in ["move_right","move_left"]:
		await frames(5,[facing])
		await frames(8)
		for i in 3:
			await frames(2,["attack"])
			await frames(15)
		await frames(12)
		await frames(27,["power"])
		await frames(33)
		await frames(10)
		if facing=="move_right":
			p.rest()
	record("")
	p.rest()
	await frames(12)
	record("aim")
	await frames(2,["north","attack"])
	await frames(28)
	await frames(17,["jump"])
	await frames(3,["south","attack"])
	await frames(35)
	await frames(14,["jump"])
	await frames(3,["attack"])
	await frames(38)
	record("")

func market() -> void:
	g.enter("market","nave")
	g.clean_view = true
	p.place(Vector2(677,479.8))
	p.rest()
	p.facing = -1
	g._track(0,true)
	var sentinel = g.foes[0]
	var states := {}
	await frames(4)
	record("sentinel")
	for i in 285:
		states[sentinel.state] = true
		var closing: bool = i>144 and sentinel.hp>0 and absf(sentinel.position.x-p.position.x)>40
		if closing:
			Input.action_press("move_left")
		if i>=153 and i%15==3 and sentinel.hp>0:
			Input.action_press("attack")
		await frames(1)
		Input.action_release("attack")
		Input.action_release("move_left")
	record("")
	print("Market ",states,"  Sentinel ",sentinel.hp,"  Keeper ",p.health)

func studio() -> void:
	g.queue_free()
	s = Studio.instantiate()
	root.add_child(s)
	p = s.actor
	s.focus()
	s.kit.dress(2)
	s.choose("cross")
	s.zoom = 2
	s.frozen = true
	s.phase = .47
	s.pins = true
	s.debug = true
	s.refresh()
	await frames(3)
	write_png("geometry")
	s.debug = false
	s.pins = false
	s.kit.dress(7)
	s.facing = -1
	s.refresh()
	await frames(3)
	write_png("mixed")
	s.help = true
	await frames(3)
	write_png("help")
	s.help = false
	s.mode = 0
	s.facing = 1
	s.choose("walk")
	s.slow = true
	record("study")
	await frames(96)
	for tag in ["cross","return","thrust","heavy"]:
		s.choose(tag)
		await frames(roundi(s.subjects[0].total_ms*.24))
	record("")

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	g = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	await frames(6)
	await frames(2,["accept"])
	await frames(138)
	if not g.playing() or g.save_path!="" or not g.resume_data.is_empty():
		push_error("Boot failed")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if not args or "hero" in args:
		await locomotion()
		await attacks()
	if not args or "enemy" in args:
		await market()
	if not args or "studio" in args:
		await studio()
	quit()
