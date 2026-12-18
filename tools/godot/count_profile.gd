extends "res://tests/demo_harness.gd"
# Run in real time with a visible GL driver, VSync disabled and a 60 FPS cap.
var now := 0
var times: Array[float] = []
var version := ""
var worst := 0.0

func _initialize() -> void:
	run.call_deferred()

func begin_sample() -> void:
	times.clear()
	now = Time.get_ticks_usec()

func sample(label: String,n: int) -> void:
	for t in n:
		await RenderingServer.frame_post_draw
		var mark := Time.get_ticks_usec()
		times.append((mark-now)*.001)
		now = mark
	var first := times[0]
	times.sort()
	var fps: float = 1000*n/times.reduce(func(a,b): return a+b)
	var tex := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.0
	var used := OS.get_static_memory_usage()/1048576.0
	print("RUN ",label," frames ",n," fps ",snappedf(fps,.1)," first ",snappedf(first,.01)," median ",snappedf(times[n/2],.01)," p95 ",snappedf(times[floori(n*.95)],.01)," max ",snappedf(times[-1],.01)," static ",snappedf(used,.1)," tex ",snappedf(tex,.1))

func run() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	assert(DisplayServer.get_name()!="headless")
	begin_sample()
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	await sample("title",45)
	print("DISPLAY ",DisplayServer.window_get_size()," atlas ",p.art.rig.cache.keys())
	begin_sample()
	g.begin(false)
	await sample("new",120)
	begin_sample()
	Input.action_press("roll")
	await sample("dodge",35)
	Input.action_release("roll")
	g.intake.remember("keys")
	g.intake.remember("vial")
	p.flask_capacity = 2
	p.place(Vector2(830,919.8))
	g._track(0,true)
	await wait_ticks(6)
	begin_sample()
	g.use("witness")
	await sample("bind",99)
	var w = g.intake.watch
	for k in 1600:
		if w.lower: break
		await physics_frame
	p.place(Vector2(w.position.x-54,919.8))
	p.invulnerable = 0
	g._track(0,true)
	begin_sample()
	await sample("fight",176)
	begin_sample()
	p.invulnerable = 0
	p.hit(180,-1)
	await sample("death",146)
	g.flags["intake.bridge"] = true
	g.flags["count.stair"] = true
	for visit in 2:
		begin_sample()
		g.enter("nave","intake")
		await sample("nave"+str(visit),64)
		begin_sample()
		g.enter("intake","nave")
		await sample("intake"+str(visit),92)
	# Direct placements and damage only in this profiler. Victory films drive inputs.
	g.flags["intake.cudgel"] = true
	g.items.append("cudgel")
	g.gear.weapon = "cudgel"
	g.Gear.apply_build(g)
	p.rest()
	begin_sample()
	g.enter("ropewalk","office")
	await sample("ropewalk",75)
	p.place(Vector2(148,343.7))
	g._track(0,true)
	begin_sample()
	await sample("drop",91)
	print("DROP ",p.position," HP ",p.health)
	p.rest()
	begin_sample()
	g.enter("yard","ropewalk")
	await sample("camera",260)
	g.second.finish_intro()
	begin_sample()
	await sample("opener",105)
	begin_sample()
	g.second.rusk.receive(176,0.1)
	await sample("phase",198)
	print("PHASE ",g.second.rusk.phase)
	for j in 3:
		g.enter("intake","witness")
		p.rest()
		await wait_ticks(9)
		begin_sample()
		g.enter("yard","ropewalk")
		await sample("retry"+str(j),81)
	print("PEAK ",snappedf(OS.get_static_memory_peak_usage()/1048576.0,.1))
	await finish()
