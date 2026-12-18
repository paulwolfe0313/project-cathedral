extends "res://tests/demo_harness.gd"
# GL studio inventory, map legend and release tick. Fixtures never select a disk slot.
const DEST := "res://reviews/held_sea/4d4/"

func _initialize() -> void:
	run.call_deferred()

func record(id: String) -> void:
	await wait_ticks(4)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.get_size()==Vector2i(640,360) and img.save_png(DEST+id+".png")==OK,id+" native")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args and DisplayServer.get_name()!="headless")
	for id in ["character","enemy","environment","audio"]:
		var tool = load("res://scenes/tests/"+id+"_studio.tscn").instantiate()
		root.add_child(tool)
		if id=="audio": tool.choose("score.pell")
		if id=="environment": tool.visit(0)
		await wait_ticks(15)
		await record(id+"_studio")
		tool.queue_free()
		await wait_ticks(4)
	await start()
	check(g.save_path=="" and g.hud.prefs.path=="","no player slots")
	var d = g.second
	var chart = g.hud.book.chart
	check(chart.gate("intake","office")==-1 and chart.gate("intake","archive")==-1,"unseen branches hidden")
	for flag in ["keys","dead","gate","pass","bridge"]:
		g.flags["intake."+flag] = true
	g.book(3)
	await wait_ticks(5)
	check(chart.gate("intake","office")==27 and chart.gate("intake","cistern")==27,"open, unvisited")
	check(chart.gate("intake","ropewalk")==-1 and chart.gate("intake","archive")==-1,"secrets hidden on first crossing")
	d.remember("seen_hatch")
	check(chart.gate("intake","archive")==18,"obstruction investigated")
	g.mode="play"
	g.enter("office","intake")
	check(chart.gate("intake","office")==23,"office explored")
	g.enter("ropewalk","office")
	check(chart.gate("ropewalk","intake")==18,"folded stair")
	d.remember("stair")
	check(chart.gate("intake","ropewalk")==23,"unfolded stair")
	g.enter("cistern","intake")
	check(chart.gate("cistern","lift")==18,"flooded")
	d.remember("sluice")
	check(chart.gate("cistern","lift")==27,"drained")
	g.enter("lift","cistern")
	check(chart.gate("lift","yard")==18 and not d.has("introduced"),"rear seal")
	g.enter("yard","ropewalk")
	await wait_ticks(57)
	check(g.mode=="cinema","cinema before input")
	Input.action_press("hush")
	# Queue the input between frames, before Godot polls the first controllable
	# physics tick. A synthetic press inside physics_frame queues for the next poll.
	for i in 8:
		await process_frame
		if g.mode=="play": break
	Input.action_release("hush")
	var released := Engine.get_physics_frames()
	Input.action_press("roll")
	await process_frame
	Input.action_release("roll")
	print("FIRST LEGAL DODGE input tick ",released-d.handoff," running ",p.rolling," tick end ",Engine.get_physics_frames()-d.handoff," ready ",p.can_dodge())
	check(p.rolling>0 and released-d.handoff<=1,"first free dodge")
	g.enter("intake","lot47")
	d.remember("dead")
	d.remember("tally")
	d.remember("freight")
	d.remember("hatch")
	d.remember("shortcut")
	g.enter("archive","intake")
	check(chart.gate("archive","office")==18 and chart.gate("archive","intake")==23,"open hatch and locked rear bolt")
	d.remember("bolt")
	check(chart.gate("office","archive")==23 and chart.gate("yard","lift")==23,"two traversed routes")
	g.enter("intake","archive")
	g.book(3)
	await wait_ticks(36)
	await record("surveyed")
	await finish()
