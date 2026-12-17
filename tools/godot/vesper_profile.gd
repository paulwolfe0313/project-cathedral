extends SceneTree
# Cycle populated rooms and all five journal pages after the resources are warm.
const DEMO := preload("res://scenes/demo/pilgrimage.tscn")
var g
var pages := [[],[],[],[],[]]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	g.begin(false)
	g.items = g.Gear.ITEMS.keys()
	for k in g.District.ROOMS: g.seen[k] = true
	g.hero.inspect_safe = true
	for lap in range(-4,50):
		g.enter("market" if lap%2==0 else "loft","nave")
		g.intro = 0
		for i in 3: await RenderingServer.frame_post_draw
		for i in 5:
			var t := Time.get_ticks_usec()
			g.book(i)
			await RenderingServer.frame_post_draw
			if lap>=0: pages[i].append(.001*(Time.get_ticks_usec()-t))
			await RenderingServer.frame_post_draw
		g.mode = "play"
		for i in 4: await RenderingServer.frame_post_draw
		if lap in [-1,9,19,29,39,49]:
			print("LAP ",lap+1," nodes ",get_node_count()," orphan ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," static MiB ",OS.get_static_memory_usage()/1048576.0)
	for i in 5:
		var a: Array = pages[i]
		a.sort()
		print("PAGE ",i," median ",a[25]," p95 ",a[47]," max ",a[49])
	quit()
