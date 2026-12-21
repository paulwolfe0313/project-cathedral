extends "res://tests/demo_harness.gd"
# Real GL timing, staged starts. Use a frame cap, never --fixed-fps for this pass.
var since := 0
var times: Array[float] = []
var calls := 0
var peaks := 0.0
var observing := false

func sample_post() -> void:
	if not observing: return
	var now := Time.get_ticks_usec()
	times.append((now-since)*.001)
	since = now

func begin_meter() -> void:
	times.clear()
	since = Time.get_ticks_usec()
	observing = true

func end_meter(label: String,j: int) -> void:
	observing = false
	var n := times.size()
	if n<1:
		check(false,"missing "+label)
		return
	var spent := 0.0
	var first := times[0]
	for dt in times: spent += dt
	times.sort()
	var mem := OS.get_static_memory_usage()/1048576.
	var tex := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.
	print("PROFILE ",label," ticks ",j," frames ",n," fps ",snappedf(1000*n/spent,.1)," first ",snappedf(first,.01)," median ",snappedf(times[n/2],.01)," p95 ",snappedf(times[floori(.95*n)],.01)," max ",snappedf(times[-1],.01)," static ",snappedf(mem,.1)," textures ",snappedf(tex,.1))

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(DisplayServer.get_name()!="headless" and "--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	RenderingServer.frame_post_draw.connect(sample_post)
	await wait_ticks(6)
	begin_meter()
	g = DEMO.instantiate()
	g.save_path=""
	root.add_child(g)
	p = g.hero
	await wait_ticks(75)
	end_meter("title",75)
	begin_meter()
	await tap("accept")
	await wait_ticks(118)
	end_meter("new",120)
	check(g.mode=="collection" and not g.save_path,"opening in memory")
	await tap("hush")
	await wait_ticks(8)
	var f = g.intake.last.guard
	p.place(Vector2(850,301.9))
	p.facing=-1
	p.invulnerable=0
	await wait_ticks(8)
	begin_meter()
	await tap("attack")
	await wait_ticks(38)
	end_meter("contact",40)
	check(f.hp<40,"accepted first hit")
	begin_meter()
	await wait_ticks(180)
	end_meter("fight",180)
	p.invulnerable=0
	p.hit(500,-1)
	begin_meter()
	await wait_ticks(106)
	end_meter("retry",106)
	check(g.mode=="play" and g.intake.last.guard.hp==40 and p.health==100,"ready after defeat")
	for key in ["keys","cudgel","service","subdued","dead","pass","gate","bridge"]:
		g.intake.remember(key)
	g.items=["cudgel"]
	g.gear.weapon="cudgel"
	g.Gear.apply_build(g)
	for j in 3:
		begin_meter()
		g.enter("nave","intake")
		await wait_ticks(64)
		end_meter("nave"+str(j),64)
		begin_meter()
		g.enter("intake","lot47")
		await wait_ticks(92)
		end_meter("intake"+str(j),92)
	check(g.intake.last.guard.hp==0 and p.art.kit.selected[5]==6,"repeated loaded return")
	print("PEAK ",snappedf(OS.get_static_memory_peak_usage()/1048576.,.1))
	await finish()
