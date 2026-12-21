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

func move_mouse(row: int,click:=false) -> void:
	var pt := Vector2(97,140+27*row)+Vector2(g.hud.position)
	var m := InputEventMouseMotion.new()
	m.position = pt
	m.relative = Vector2(0,27)
	g.hud._input(m)
	await wait_ticks(2)
	if click:
		var b := InputEventMouseButton.new()
		b.position = pt
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = true
		g.hud._input(b)
		await wait_ticks(3)
		b.pressed = false
		g.hud._input(b)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args and DisplayServer.get_name()!="headless")
	before = "--before" in args
	if before: dir += "baseline/"
	if "--wide" in args: dir += "wide/"
	if "--double" in args: dir += "double/"
	print("INPUT detected pads ",Input.get_connected_joypads().size())
	DirAccess.make_dir_recursive_absolute(dir)
	RenderingServer.frame_post_draw.connect(frame)
	start_tick = Engine.get_physics_frames()
	just_booted = true
	await boot("")
	await picture("front")
	check(g.cursor==1 and not g.occupied,"New Game ready and no personal save")
	for j in 6:
		await wait_ticks(17 if before or dir!=DEST else 239)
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
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dir+"pressed.png")==OK,"pressed frame")
	await picture("options")
	check(g.mode=="settings","controller selects Settings")
	await tap("next_tab")
	await picture("mixer")
	await tap("cancel")
	await wait_ticks(5)
	await tap("cancel")
	await wait_ticks(6)
	check(g.cursor==2,"returned to selected option")
	await move_mouse(3,true)
	await picture("bindings")
	check(g.mode=="book" and g.page==4,"controls from title")
	await tap("cancel")
	await wait_ticks(6)
	check(g.cursor==3,"mouse controls branch restores focus")
	await move_mouse(5)
	check(g.cursor==5,"mouse hover selects Quit")
	await picture("quit_focus")
	await button(JOY_BUTTON_DPAD_UP)
	check(g.cursor==4,"pad retakes focus from pointer")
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
	g.second.large = true
	await picture("west_large")
	g.second.large = false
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
	var corrupt := lab+"bad.json"
	fixture(corrupt,"{")
	await boot(corrupt)
	await picture("protected")
	check(g.protected_slot and g.resume_data.is_empty(),"damaged slot protected")
	await tap("accept")
	check(g.mode=="title" and FileAccess.get_file_as_string(corrupt)=="{","no overwrite")
	await finish()
