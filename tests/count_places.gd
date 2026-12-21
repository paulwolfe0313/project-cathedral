extends SceneTree
# godot --headless --fixed-fps 60 --script res://tests/count_places.gd -- --trial --intake
# The new rooms are always mounted by the existing campaign. Independent
# exercises reset the player before issuing normal actions at the physics tick.
const Main = preload("res://scenes/demo/pilgrimage.tscn")
const Layout = preload("res://scripts/count/layout.gd")
var g
var h
var checks := 0
var errors := 0

func check(ok: bool,note: String) -> void:
	checks += 1
	if not ok: errors += 1
	print("PASS " if ok else "FAIL ",note)

func _initialize() -> void:
	if not "--trial" in OS.get_cmdline_user_args():
		print("Refusing without --trial")
		quit(2)
		return
	run.call_deferred()

func wait(n: int) -> void:
	for j in n: await physics_frame

func at(x: float,y: float) -> void:
	h.place(Vector2(x,y-.25))
	h.invulnerable = 0
	h.rest()
	g._track(0,true)
	await wait(3)

func walk(x: float,timeout:=250) -> void:
	var dir := signf(x-h.position.x)
	var action := "move_right" if dir>0 else "move_left"
	Input.action_press(action)
	for n in timeout:
		await physics_frame
		if dir*(x-h.position.x)<=3: break
	Input.action_release(action)
	await wait(9)

func step_up(x: float,target: float,ticks: int) -> void:
	await walk(x)
	Input.action_press("north")
	for t in ticks:
		await physics_frame
		if h.position.y<=target+.2 and h.ladder.is_empty(): break
	Input.action_release("north")
	await wait(5)

func floor_at(y: float) -> bool:
	return h.is_on_floor() and absf(h.position.y-y)<1.1

func platforms() -> void:
	g.enter("ropewalk","office")
	var q = g.second.place
	await walk(442)
	check(floor_at(218) and absf(h.position.x-q.deck_point.x)<42,"Step onto the service platform "+str(h.position))
	var lowest := h.position.y as float
	for t in 132:
		await physics_frame
		lowest = maxf(lowest,h.position.y)
	check(lowest<219 and h.position.x>594,"Service platform carries a stationary rider "+str(h.position))
	await walk(799)
	check(floor_at(218) and h.position.x>789,"Disembark east "+str(h.position))
	await walk(713)
	# Wait for the next east arrival after watching an entire reversal.
	for t in 480:
		await physics_frame
		if q.deck_point.x<=500: break
	for t in 480:
		await physics_frame
		if q.deck_point.x>=637: break
	await walk(642)
	check(floor_at(218) and absf(h.position.x-q.deck_point.x)<42,"Reboard from east "+str(h.position))
	for t in 227:
		await physics_frame
		if q.deck_point.x<454: break
	check(floor_at(218) and h.position.x<510,"Return trip on service platform "+str(h.position))
	await walk(301)
	check(g.room.near(h.position)=="office" and floor_at(218),"Reach office door in reverse")
	# Deliberately miss the moving platform. Catch the guaranteed fixed shelf.
	await at(545,218)
	await wait(58)
	check(floor_at(344) and h.health==h.max_hp,"A miss falls safely "+str(h.position))
	await step_up(763,218,94)
	check(floor_at(218) and h.health==h.max_hp,"Fixed route up to the vestibule "+str(h.position))
	await walk(1120)
	check(g.room.near(h.position)=="intake","Vestibule stair reached from the shelf")
	g.second.use("intake")
	await wait(72)
	check(q.stair==1 and g.second.has("stair"),"Washhouse stair lowers and latches")
	g.enter("ropewalk","intake")
	await wait(5)
	check(g.second.place.stair==1 and floor_at(218),"Stair returns open and supported")
	await at(457,218)
	await wait(10)
	Input.action_press("south")
	Input.action_press("jump")
	await wait(2)
	Input.action_release("south")
	Input.action_release("jump")
	await wait(49)
	check(floor_at(344) and h.health==h.max_hp,"Deliberate drop through moving platform "+str(h.position))
	g.enter("lift","cistern")
	q = g.second.place
	await walk(505)
	check(q.aboard() and floor_at(599),"Board lower lift")
	g.second.use(g.room.near(h.position))
	check(q.moving and not q.call_lift(),"No reversal during a live lift ride")
	var drift := 0.
	for n in 182:
		await physics_frame
		drift = maxf(drift,absf(h.position.y-q.deck_point.y))
	check(floor_at(300) and drift<4 and h.health==h.max_hp,"Lift to rack. Maximum car offset "+str(drift))
	await walk(256)
	check(floor_at(300) and not g.second.has("dead") and not g.second.intro,"Low approach reaches the rack without boss state")
	# Leave the empty car above. Come down the backup ladder and recall it.
	await walk(226)
	Input.action_press("south")
	await wait(162)
	Input.action_release("south")
	await wait(5)
	check(floor_at(600) and h.health==h.max_hp,"Ladder from landing to pit "+str(h.position))
	await walk(475)
	check(q.call_lift(),"Call down empty car")
	await wait(176)
	check(q.aboard() and floor_at(600),"Board recalled car "+str(h.position))
	await step_up(226,300,170)
	await walk(385)
	check(q.call_lift(),"Call up empty car")
	await wait(176)
	await walk(497)
	check(q.aboard() and q.call_lift(),"Ride down from landing")
	await wait(181)
	check(floor_at(599) and h.health==h.max_hp,"Descent safe and reusable")
	g.enter("lift","yard")
	await wait(6)
	check(g.second.place.deck_point.y==300,"Same car ready on upper entry")

func worker() -> void:
	g.enter("cistern","intake")
	var w = g.second.place.worker
	var height: bool = g.high
	g.second.cue_log.clear()
	await walk(902,550)
	check(h.health==h.max_hp and floor_at(344) and w.cycle==0 and absf(w.position.x-571)<1 and w.state=="idle",
		"Cross upper grating unseen while worker scrapes "+str(h.position))
	check(g.second.cue_log.any(func(row): return row[0]=="drain_rake"),"Work scrape plays near player")
	g.second.use("sluice")
	g.second.speech.dismiss()
	await wait(172)
	check(g.second.place.sluice==1 and height==g.high,"Local water drained independently of district tide")
	await walk(1180)
	check(h.health==h.max_hp and floor_at(492) and g.room.near(h.position)=="lift",
		"Dry route via maintenance treads "+str(h.position))
	await at(415,492)
	await wait(106)
	check(w.state=="tell" and w.position.x<550,"Recognizes player, shifts hands and closes on foot "+w.state)
	var checked_hit := false
	var first_hit := -1
	for tick in 103:
		var hp: int = h.health
		await physics_frame
		if h.health<hp:
			checked_hit = w.motion.active and w.motion.index in [29,30,31,32]
			first_hit = w.motion.index
	check(checked_hit and w.cycle==1,"Only the returning hook damages. First hit cel "+str(first_hit))
	check(g.second.cue_log.any(func(row): return row[0]=="drain_step") and
		g.second.cue_log.any(func(row): return row[0]=="drain_warn") and
		g.second.cue_log.any(func(row): return row[0]=="drain_hook"),"Wet steps, warning and hook events")
	g.enter("cistern","intake")
	w = g.second.place.worker
	await at(547,492)
	await walk(622,28)
	check(w.position.x-h.position.x>=16.49 and w.position.x-h.position.x<17,"Walking cannot cross the worker")
	await wait(96)
	check(w.cycle>0 and h.health==h.max_hp,"Safe inside the haft")
	Input.action_press("move_right")
	Input.action_press("roll")
	await physics_frame
	Input.action_release("roll")
	Input.action_release("move_right")
	await wait(31)
	check(h.position.x>w.position.x+17 and h.health==h.max_hp,"Roll past to supported exit")
	await walk(w.position.x+23)
	h.facing = -1
	var money: int = g.brass
	for t in 311:
		if t%9==0: Input.action_press("attack")
		if t%9==1: Input.action_release("attack")
		await physics_frame
		if w.hp==0: break
	Input.action_release("attack")
	check(w.hp==0 and h.health>0 and g.brass==money+10 and g.fallen.has("cistern.raker"),"Defeat with cudgel, one ordinary reward. Worker HP "+str(w.hp))
	await wait(60)
	check(w.motion.index==47 and w.state=="dead","Final collapse pose held")
	g.enter("cistern","intake")
	check(g.second.place.worker==null,"No duplicate on backtracking")

func assets() -> void:
	for key in Layout.ROOMS.keys()+["rig","crew","signatures","raker"]:
		var path := "characters/enemies/count/" if key=="raker" else "environment/count/"
		var base: String = "res://assets/"+path+key
		var dim := Vector2i(1024,512)
		if key in Layout.ROOMS: dim = Vector2i(Layout.ROOMS[key].size)
		if key=="signatures": dim = Vector2i(640,384)
		if key=="crew": dim = Vector2i(1536,192)
		if key=="raker": dim = Vector2i(1408,576)
		var opt := ConfigFile.new()
		var tex := load(base+".png") as Texture2D
		var meta = JSON.parse_string(FileAccess.get_file_as_string(base+".json"))
		check(FileAccess.file_exists("res://art_source/"+path+key+".aseprite") and tex and
			tex.get_size()==Vector2(dim) and opt.load(base+".png.import")==OK and
			opt.get_value("params","compress/mode",-1)==0 and not opt.get_value("params","mipmaps/generate",true),
			key+" master and imported size, lossless without mipmaps")
		check(meta.meta.image==key+".png" and meta.meta.layers.size()>=4 and
			meta.meta.size.w==dim.x and meta.meta.size.h==dim.y and
			not meta.meta.layers.any(func(l): return l.name.begins_with("Guide")),
			key+" layered export and guide exclusions")
		if key=="crew" or key=="raker":
			var tags: Array = meta.meta.frameTags.map(func(row): return [row.name,int(row.from),int(row.to)])
			var crew := [["haul",0,7],["listen",8,10],["withdraw",11,13],["show_card",14,17]]
			var rake := [["idle",0,7],["listen",8,11],["wade",12,19],["set",20,26],["reap",27,32],["haul",33,37],["break",38,41],["collapse",42,47]]
			check(tags==(rake if key=="raker" else crew),key+" timeline boundaries")
		if key=="raker":
			var points = JSON.parse_string(FileAccess.get_file_as_string(base+".points.json"))
			var good: bool = points.frames.size()==48 and points.pivot[0]==56 and points.pivot[1]==88
			for j in 48:
				var row: Array = points.frames[j]
				good = good and row.size()==17 and row[8]==(j>=29 and j<=32)
				good = good and maxf(row[14],row[16])==(-2 if j==45 else -1) and row[4]>row[6]
			check(good,"Rake contacts and sole markers including cel 45 stagger")

func run() -> void:
	assets()
	g = Main.instantiate()
	g.set_meta(&"intake_campaign",true)
	g.save_path = ""
	root.add_child(g)
	g.begin(false)
	h = g.hero
	h.flask_capacity = 2
	g.items = ["cudgel"]
	g.gear.weapon = "cudgel"
	g.Gear.apply_build(g)
	h.rest()
	check(g.physical and g.save_path=="","Real campaign on empty trial path")
	for key in ["office","archive","ropewalk","cistern","lift","yard"]:
		var peer: String = Layout.ROOMS[key].marks.keys()[0]
		if key=="yard": g.second.remember("dead")
		g.enter(key,peer)
		await wait(3)
		var art = g.second.place.painter
		var plate_path := "res://assets/environment/count/"+str(key)+".png"
		if key=="cistern":
			plate_path = "res://assets/environment/veyr/foundry.png"
			check(art and art.plate and art.plate.get_size()==Vector2(1240,572) and
				FileAccess.file_exists("res://art_source/environment/veyr/foundry.aseprite"),"Dry Foundry plate and editable source")
		check(art and art.plate and art.plate.resource_path==plate_path and
			art.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,key+" scene mounts its own nearest-filtered plate")
	g.flags.erase("count.dead")
	await platforms()
	await worker()
	print("COUNT PLACES · ",checks-errors," passed, ",errors," failed")
	g.queue_free()
	await process_frame
	await process_frame
	await process_frame
	quit(1 if errors else 0)
