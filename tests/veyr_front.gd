extends "res://tests/intake_slots.gd"
# The old capture uses --before only in this phase's private folder.
const DEST := "res://reviews/held_sea/4d4/"
var dir := DEST
var start_tick := 0
var before := false
var draws := 0
var just_booted := false

func picture(id: String) -> void:
	await wait_ticks(5)
	await RenderingServer.frame_post_draw
	print("VEY ",id," draw ",draws," tick ",Engine.get_physics_frames()-start_tick)
	check(root.get_texture().get_image().save_png(dir+id+".png")==OK,id)

func button(index: JoyButton) -> void:
	for down in [true,false]:
		var e := InputEventJoypadButton.new()
		e.button_index = index
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await wait_ticks(3)

func frame() -> void:
	if just_booted and draws==0:
		root.get_texture().get_image().save_png(dir+"first_frame.png")
	draws += 1

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args and DisplayServer.get_name()!="headless")
	before = "--before" in args
	if before: dir += "baseline/"
	DirAccess.make_dir_recursive_absolute(dir)
	RenderingServer.frame_post_draw.connect(frame)
	start_tick = Engine.get_physics_frames()
	just_booted = true
	await boot("")
	await picture("front")
	check(g.cursor==1 and not g.occupied,"New Game ready and no personal save")
	for j in 6:
		await wait_ticks(17 if before else 239)
		await picture("idle_"+str(j))
	if not before:
		g.set_meta("veyr_unlettered",true)
		g.hud.strip.visible = false
		await picture("unlettered")
		g.remove_meta("veyr_unlettered")
		g.hud.prefs.values[4] = 1
		await picture("still")
		await wait_ticks(48)
		await picture("still2")
		g.hud.prefs.values[4] = 0
	await button(JOY_BUTTON_DPAD_DOWN)
	await button(JOY_BUTTON_A)
	await picture("options")
	check(g.mode=="settings","controller selects Settings")
	await tap("next_tab")
	await picture("mixer")
	await tap("cancel")
	await wait_ticks(5)
	await tap("cancel")
	await wait_ticks(6)
	g.cursor = 3
	await tap("accept")
	await picture("bindings")
	check(g.mode=="book" and g.page==4,"controls from title")
	await tap("cancel")
	await wait_ticks(6)
	g.cursor = 4
	await tap("accept")
	await picture("credits")
	check(g.mode=="credits","credit branch")
	await tap("cancel")
	await wait_ticks(8)
	g.cursor = 1
	await tap("accept")
	await picture("opening")
	await wait_ticks(120)
	await picture("west")
	check(g.current=="intake" and not g.save_failed,"first enter from title")
	await tap("quit_game")
	await picture("break")
	g.cursor = 7
	await tap("accept")
	await picture("to_title")
	await tap("move_right")
	await tap("accept")
	await wait_ticks(20)
	check(g.mode=="title","return from pause")
	var lab := DEST+"saves/menu"+str(Time.get_ticks_usec())+str(OS.get_process_id())+"/"
	DirAccess.make_dir_recursive_absolute(lab)
	path = lab+"one.json"
	assert(not FileAccess.file_exists(path))
	await boot(path)
	await tap("accept")
	await wait_ticks(12)
	g.save_now()
	check(g.current=="intake" and not g.save_failed,"isolated fresh disk")
	await boot(path)
	await picture("valid")
	check(g.cursor==0 and not g.resume_data.is_empty(),"actual Continue available")
	await tap("south")
	await tap("accept")
	await picture("replace")
	check(g.mode=="confirm" and g.cursor==0,"safe cancel default")
	await tap("accept")
	await wait_ticks(4)
	check(g.mode=="title" and g.cursor==0,"replacement cancelled")
	await tap("accept")
	await picture("continued")
	check(g.current=="intake" and g.mode=="play","Continue")
	fixture(path,"{")
	await boot(path)
	await picture("recovered")
	check(g.recovered and not g.resume_data.is_empty(),"backup recovery")
	await finish()
