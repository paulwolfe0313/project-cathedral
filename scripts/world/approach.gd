extends RefCounted
# Warm adjacent art and long streams while exploring. At most one background request at a time.
const PATH := "res://assets/environment/"
var waiting: Array[String] = []
var retained := {}
var wanted := {}
var pending := ""
var recently_used := {}
var warmup := 0

func plan(game) -> void:
	if DisplayServer.get_name()=="headless": return
	recently_used.clear()
	warmup = 5
	wanted.clear()
	waiting.clear()
	var order: Array = game.room.doorways.duplicate()
	# The three prison approaches use a single backdrop per room, not the district
	# facade pair. The shortest return after death is straight up the folded stair.
	if game.current=="intake" and game.flags.has("intake.bridge"):
		order = ["ropewalk" if game.second.has("stair") else "office","cistern"]
	elif game.current=="intake": order = []
	elif game.current=="office": order = ["ropewalk","archive"]
	elif game.current=="ropewalk": order = ["yard","office"]
	elif game.current=="cistern": order = ["lift"]
	elif game.current=="lift": order = ["yard","cistern"] if game.second.has("freight") else ["cistern"]
	elif game.current=="yard": order = ["lift"] if game.second.has("dead") else []
	# Market and Loft share the western route. Put the early path first.
	if order.has("market"):
		order.erase("market")
		order.push_front("market")
	# Look one exit ahead on linear routes and limit the hub to two destinations.
	if order.size()>2: order.resize(2)
	for id in order:
		var paths := [PATH+"architecture/"+id+".png",PATH+"backgrounds/"+id+"_horizon.png"]
		if game.District.WING.has(id):
			paths = [PATH+"count/"+id+".png"]
			if game.current=="intake" and id==order[0]:
				for common in ["rig","crew","signatures","scales"]:
					paths.append(PATH+"count/"+common+".png")
			if id=="yard":
				paths.append("res://assets/characters/enemies/count/rusk.page.png")
			elif id=="cistern":
				paths.append("res://assets/characters/enemies/count/raker.png")
		if id=="market": paths.append(PATH+"architecture/market_row.png")
		for key in ["score."+id,id]:
			var row: Dictionary = game.sound.library.entries.get(key,{})
			if not row.is_empty(): paths.append("res://assets/audio/"+row.files[0])
		if id=="market":
			paths.append_array(["res://assets/audio/environment/weather/rain_01.mp3",
				"res://assets/audio/environment/weather/roof_01.mp3","res://assets/audio/environment/architecture/drain_01.mp3"])
		for path in paths:
			wanted[path] = true
			if not retained.has(path) and path!=pending and ResourceLoader.exists(path):
				waiting.append(path)
	for path in retained.keys():
		if not wanted.has(path):
			# Score selection follows enter() one process tick later.
			recently_used[path] = retained[path]
			retained.erase(path)

func update() -> void:
	if warmup>0:
		warmup -= 1
		return
	if not recently_used.is_empty(): recently_used.clear()
	if pending!="":
		var status := ResourceLoader.load_threaded_get_status(pending)
		if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
		if status==ResourceLoader.THREAD_LOAD_LOADED:
			var resource := ResourceLoader.load_threaded_get(pending)
			if wanted.has(pending): retained[pending] = resource
		pending = ""
	if waiting.is_empty(): return
	var path: String = waiting.pop_front()
	if ResourceLoader.has_cached(path):
		retained[path] = load(path)
	elif ResourceLoader.load_threaded_request(path)==OK:
		pending = path

func release() -> void:
	if pending!="": ResourceLoader.load_threaded_get(pending)
	pending = ""
	retained.clear()
