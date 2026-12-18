extends SceneTree

const Demo := preload("res://scenes/demo/pilgrimage.tscn")
var g

func _initialize() -> void:
	run.call_deferred()

func measure(id: String,anchor: String,x: int) -> void:
	var start := Time.get_ticks_usec()
	g.enter(id,anchor)
	if id=="market": g.room.world.set_profile("Storm",true)
	var loaded := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	var first := Time.get_ticks_usec()
	g.hero.place(Vector2(x,g.room.ground-.25))
	g._track(0,true)
	var times := []
	var textures := 0.0
	var peak := 0
	var near := 0
	for i in 205:
		var t := Time.get_ticks_usec()
		if i%56==0: Input.action_press("attack")
		if i%56==4: Input.action_release("attack")
		await RenderingServer.frame_post_draw
		if i>=13: times.append((Time.get_ticks_usec()-t)*.001)
		textures = maxf(textures,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.0)
		var onscreen := 0
		var engaged := 0
		for foe in g.foes:
			if foe.state in ["tell","strike","chase","guard","recover","retreat"]: engaged += 1
			if foe.position.distance_to(g.hero.position)<320: onscreen += 1
		near = maxi(near,onscreen)
		peak = maxi(peak,engaged)
	var elapsed := 0.0
	for ms in times:
		elapsed += ms
	times.sort()
	print("BENCH ",id," actors ",g.foes.size()," near ",near," engaged ",peak," FPS ",192000.0/elapsed," enter ",(loaded-start)*.001,
		" first ",(first-start)*.001," median ",times[96]," p95 ",times[182]," max ",times[-1],
		" >16.67 ",times.filter(func(ms): return ms>16.67).size()," used MiB ",OS.get_static_memory_usage()/1048576.0,
		" peak MiB ",OS.get_static_memory_peak_usage()/1048576.0," tex MiB ",textures)

func run() -> void:
	var startup := Time.get_ticks_usec()
	g = Demo.instantiate()
	g.save_path = ""
	root.add_child(g)
	g.begin(false)
	g.hero.inspect_safe = true
	await RenderingServer.frame_post_draw
	print("BENCH instantiate to first draw ",(Time.get_ticks_usec()-startup)*.001)
	for i in 90: await RenderingServer.frame_post_draw
	await measure("nave","font",216)
	await measure("market","nave",552)
	await measure("loft","nave",840)
	await measure("cell","loft",297)
	await measure("sump","weir",232)
	await measure("court","nave",1072)
	await measure("kiln","court",596)
	await measure("weir","sump",474)
	await measure("market","nave",1225)
	preload("res://scripts/audio/sound_stage.gd").close_session(self)
