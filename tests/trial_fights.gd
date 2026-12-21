extends "res://tests/demo_harness.gd"

# Inject before each 60 Hz physics update, sample on its completion. Rendering
# is optional and does not advance the scenario or supply its clock.
const ENEMY := preload("res://scenes/tests/enemy_studio.tscn")
const FITTING := preload("res://scenes/tests/character_studio.tscn")
const OUT := "res://reviews/held_sea/4d5/regression/proof/"
const ACTIONS := ["attack","power","critical","jump","north","south","drink",
	"move_left","move_right","stride","step","roll","use","grip"]
const FORMS := {"cross":"l","return":"ll","thrust":"lll","heavy":"h","rake":"lh",
	"judgement":"llh","reprise":"hl","sundering":"hh","running_cut":"l","pierce":"h",
	"counter":"l","rise":"l","plunge":"h","air_cut":"l","mercy":"hq"}
const FILMS := ["guardian","mistake","brake","critical","vial","thrust","sundering",
	"knife","great","shears","tine","bare","guide","roll","looks","jump","ladder","grip",
	"bell","death","interruption","charged","counter","air_cut","plunge","rise","pierce","running_cut","judgement","rake","reprise","heavy_miss"]

class ScaleMarks extends Node2D:
	func _draw() -> void:
		for x in range(0,760,8):
			var length := 8 if x%40==0 else 4
			draw_rect(Rect2(x,481,1,length),Color("f6cb6d" if length==8 else "afc0c9"))
			if length==8:
				draw_string(ThemeDB.fallback_font,Vector2(x-9,499),str(x),HORIZONTAL_ALIGNMENT_LEFT,-1,9)

var version := 0
var studio
var target
var film := false
var jobs: Array[int] = []
var suffix := ""
var compact := false
var pickup_brake := false
var pending := ""
var base := ""
var rows: FileAccess
var results: FileAccess
var trace := PackedStringArray()
var input_trace := PackedStringArray()
var snapshots := 0

func _initialize() -> void:
	run.call_deferred()

func open_table(name: String, header: String) -> FileAccess:
	var f := FileAccess.open(base+name+suffix+".csv",FileAccess.WRITE)
	assert(f!=null)
	f.store_line(header)
	return f

func slate(id: String,i: int) -> void:
	if not film or id not in FILMS: return
	if pickup_brake and id!="brake": return
	if compact and id not in ["roll","guardian","mistake","brake"]: return
	if i==0: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base+id))
	assert(pending=="")
	pending = base+id+"/%03d.png"%i

func expose() -> void:
	if pending=="": return
	var shot := root.get_texture().get_image()
	assert(shot.get_size()==Vector2i(640,360))
	if jobs.size()>=8: WorkerThreadPool.wait_for_task_completion(jobs.pop_front())
	jobs.append(WorkerThreadPool.add_task(store_image.bind(shot,pending)))
	snapshots+=1
	pending = ""

static func store_image(shot: Image,path: String) -> void:
	var result := shot.save_png(path)
	assert(result==OK)

func controls(keys: Array) -> void:
	for action in ACTIONS:
		set_button(action,action in keys)

func sample(id: String,i: int,keys: Array) -> void:
	var edge: PackedVector2Array = p.edge()
	var tip: Vector2 = edge[1] if edge.size()>1 else p.position
	var start: Vector2 = edge[0] if edge.size()>1 else p.position
	var toe: Vector2 = p.art.rig.joint(p.art.pose,"front_foot")
	var heel: Vector2 = p.art.rig.joint(p.art.pose,"rear_foot")
	var cel: int = p.art.pose-p.art.first_pose+1
	var inputs := "+".join(keys)
	var step := "%s,%d,%s,%.3f,%.3f,%.3f,%s,%.3f,%.3f,%d,%.3f,%s,%s,%d,%d,%d,%s,%d,%.3f,%.3f,%.3f"%[
		id,i,inputs,p.position.x,p.position.y,p.velocity.x,p.facing,p.rolling,p.invulnerable,
		p.health,p.stamina,p.queued,p.form,int(p.active_contact()),p.struck.size(),target.hp,
		target.state,target.motion.local,target.position.x,p.recovering,g.freeze]
	trace.append(step)
	input_trace.append("%s,%d,%s"%[id,i,inputs])
	rows.store_line(step+",%s,%d,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.3f,%s,%d,%d,%s"%[
		p.art.clip,cel,start.x,start.y,tip.x,tip.y,p.position.x+p.facing*toe.x,
		p.position.x+p.facing*heel.x,p.swing_time,p.attack_phase(),p.flasks,int(target.opening>0),p.art.rig.support])

func setup(distance: int, weapon: String="blade",kind: String="guardian",effects:=false) -> void:
	controls([])
	studio.safe = false
	studio.effects = effects
	studio.geometry = false
	g.gear.weapon = weapon
	g.Gear.apply_build(g)
	studio.encounter(kind,"market",365,365+distance)
	target = studio.foe
	p.invulnerable = 0
	p.last_roll = 0
	p.art.debug = false
	g.notice_time = 0
	g.fade = 0
	g.fx.visible = true
	assert(not p.inspect_safe and g.save_path=="" and g.hud.prefs.path=="")

func duel_form(id: String,away:=false,weapon: String="blade",label: String="") -> void:
	var name := label if label!="" else id
	if away: name += "_miss"
	var distance: int = {"pierce":121,"running_cut":105,"counter":135,
		"plunge":17,"air_cut":30,"rise":20,"mercy":33}.get(id,35)
	if weapon=="": distance = 20
	setup(330 if away else distance,weapon,"halberdier" if id=="mercy" else "guardian",id=="mercy")
	if label=="guide":
		var event := InputEventKey.new()
		event.keycode = KEY_F7
		event.pressed = true
		g._input(event)
		check(p.art.debug and g.fx.geometry,"F7 activates both overlays")
	var command: String = FORMS[id]
	var start: int = {"running_cut":17,"pierce":17,"counter":21,"air_cut":8,"plunge":13}.get(id,5)
	var next := 0
	var first := -1
	var last := -1
	var thaw := -1
	var impact := -1
	var count := 0
	var hp: int = target.hp
	var ticks := 108 if id in ["mercy","judgement","sundering"] else 84
	var played := []
	var events := []
	var charge_end := 40 if name=="charged" else -1
	for i in ticks:
		var keys := []
		if id in ["running_cut","pierce"] and i<=start+1: keys.append_array(["stride","move_right"])
		if id=="counter" and i==3: keys.append("roll")
		if id in ["plunge","air_cut"] and i>=4 and i<=start: keys.append("jump")
		if id=="rise" and i in [start,start+1]: keys.append("north")
		if next<command.length():
			var follow: bool = next>0 and played.size()==next and p.swing_time>0 and p.swing_time<.085 and g.playing()
			# An unconnected heavy in the timing trial owes its full miss
			# recovery. An input at .08 s of swing + .12 s of miss is too early.
			if p.tuned and p.form=="heavy" and p.missed and next>0 and played.size()==next:
				follow = p.pending_lock()<=p.buffer_seconds and g.playing()
			if command[next]=="q": follow = p.critical_target()==target and g.playing()
			if i==start or follow:
				keys.append({"l":"attack","h":"power","q":"critical"}[command[next]])
				events.append(i)
				next+=1
		if i>start and i<charge_end: keys.append("power")
		controls(keys)
		slate(name,i)
		await physics_frame
		sample(name,i,keys)
		if p.swing_time>0 and p.form not in played: played.append(p.form)
		if p.form==id:
			if p.active_contact():
				if first<0: first = i
				last = i
			if hp>target.hp:
				count+=1
				impact = i
			if thaw<0 and p.swing_time<=0 and p.recovering<=0: thaw = i
		hp = target.hp
	controls([])
	var ok := first>=0 and count==(0 if away else 1)
	var detail := "%s %s %s active %d-%d impact %d hits %d free %d HP %d/%d"%[
		name,str(events),str(played),first,last,impact,count,thaw,p.health,hp]
	check(ok,detail)
	results.store_csv_line(PackedStringArray([name,str(events),str(played),str(first),str(last),str(impact),str(count),str(thaw),str(p.health),str(hp)]))

func challenge(id: String) -> void:
	var sprint := id in ["guardian","mistake"]
	setup(175 if sprint else 355,"blade","guardian",sprint)
	if id in ["brake","roll"]:
		var ruler := ScaleMarks.new()
		ruler.z_index = 22
		g.room.add_child(ruler)
	if id=="vial": p.health = 42
	var start := -1
	var release := -1
	var impact := -1
	var punish := false
	var clips := []
	var length: int = {"roll":52,"vial":96,"brake":145}.get(id,158)
	for i in length:
		var keys := []
		match id:
			"brake":
				if i>=6 and i<42: keys.append_array(["step","move_right"])
				if i>=52 and i<87: keys.append_array(["stride","move_right"])
				if i>=87 and i<115: keys.append("move_left")
			"vial":
				if i==4: keys.append("drink")
			"roll":
				if i==9: keys.append("roll")
			_:
				if i<19: keys.append_array(["stride","move_right"])
				if i==(95 if id=="guardian" else 112): keys.append("roll")
				if i>=115 and i<121: keys.append("move_left")
				if i==120: keys.append("attack")
		controls(keys)
		slate(id,i)
		await physics_frame
		sample(id,i,keys)
		if target.state=="tell" and start<0: start = i
		if target.state=="strike" and release<0: release = i
		if target.hp<target.maximum and impact<0:
			impact = i
			punish = target.state=="recover"
		if p.art.clip not in clips: clips.append(p.art.clip)
	controls([])
	if sprint:
		check((p.health==100 and punish) if id=="guardian" else p.health<100,
			"%s tell %d strike %d punish %d HP %d/%d %s"%[id,start,release,impact,p.health,target.hp,str(clips)])
	elif id=="brake": check("step" in clips and "walk" in clips and "run" in clips and p.facing==-1 and p.velocity.x==0,"brake, run and reverse "+str(clips))
	elif id=="vial": check(p.health==88 and p.flasks==2 and p.healing==0,"single sip")
	else: check("roll" in clips and p.velocity.x==0,"return to stillness after roll")

func spend_vial() -> void:
	# Let the real mace arrive before the mouth contact.
	setup(58,"blade","guardian",true)
	p.health = 75
	var flasks: int = p.flasks
	var sip := false
	var hurt := false
	var lethal := false
	for i in 108:
		var keys := ["drink"] if i==35 else []
		controls(keys)
		slate("interruption",i)
		await physics_frame
		sample("interruption",i,keys)
		sip = sip or p.healing>0
		hurt = hurt or p.art.clip=="hurt"
		lethal = lethal or p.health<=0
	check(sip and hurt and not lethal and p.flasks==flasks and p.healing==0 and p.health<75,
		"Guardian interrupts the drink before charge loss")

func rear() -> void:
	setup(40,"blade","sentinel",true)
	target.face = 1
	var hit := false
	var available := false
	var clips := []
	for i in 70:
		var keys := ["step","move_right"] if i<7 else []
		if i==6:
			available = p.critical_target()==target
			keys.append("critical")
		controls(keys)
		await physics_frame
		sample("rear",i,keys)
		hit = hit or (p.form=="mercy" and target.hp<target.maximum)
		if not p.art.clip in clips: clips.append(p.art.clip)
	check(available and hit,"rear approach against live Sentinel "+str(clips))

func fitting() -> void:
	studio.queue_free()
	await wait_ticks(3)
	var wardrobe = FITTING.instantiate()
	wardrobe.set_meta(&"trial_variant",version)
	root.add_child(wardrobe)
	g = wardrobe.game
	p = wardrobe.actor
	check(g.save_path=="" and g.hud.prefs.path=="" and p.art.kit.SLOTS.size()==10,"disposable 10-slot fitting")
	for look in 8:
		wardrobe.kit.dress(look)
		wardrobe.play()
		var ok := true
		for dir in [1,-1]:
			p.place(Vector2(652,499.85))
			p.rest()
			p.invulnerable = 0
			p.facing = dir
			await wait_ticks(4)
			var visible_edge := false
			var charged := false
			var proper_return := false
			var roll := false
			var sip := false
			p.health -= 12
			for i in 145:
				var keys := []
				if i==4: keys.append("roll")
				if i==32: keys.append("attack")
				if i==63: keys.append("drink")
				controls(keys)
				if i in [1,14,25,42,105,130]:
					slate("looks",look*12+(0 if dir>0 else 6)+[1,14,25,42,105,130].find(i))
				await physics_frame
				visible_edge = visible_edge or (p.active_contact() and p.edge().size()==2)
				roll = roll or p.art.clip=="roll"
				sip = sip or p.art.clip=="drink"
				charged = charged or p.flasks==2
				proper_return = proper_return or (i>140 and p.art.clip=="idle")
				if p.art.kit.selected!=wardrobe.kit.LOOKS[look] or p.facing!=dir: ok = false
			ok = ok and visible_edge and proper_return and roll and charged and sip
		check(ok,"fitting look %d both directions, roll, armed counter, sip and return"%look)
		wardrobe.play()
	wardrobe.queue_free()
	await wait_ticks(3)

func fixed_guard() -> void:
	# Remove variation in approach distance. Both actors start in mace range.
	setup(62)
	var tell := -1
	var release := -1
	var impact := -1
	var punish := false
	for i in 139:
		var keys := []
		if i==48: keys.append("roll")
		if i>=68 and i<=76: keys.append("move_left")
		if i==76: keys.append("attack")
		controls(keys)
		await physics_frame
		sample("fixed_slam",i,keys)
		if target.state=="tell" and tell<0: tell = i
		if target.state=="strike" and release<0: release = i
		if target.hp<target.maximum and impact<0:
			impact = i
			punish = target.state=="recover"
	check(tell>=0 and release>tell and p.health==100 and punish and p.facing<0,
		"fixed slam, tell %d release %d punish %d HP %d/%d"%[tell,release,impact,p.health,target.hp])

func campaign() -> void:
	g = DEMO.instantiate()
	g.save_path = ""
	g.set_meta(&"trial_variant",version)
	root.add_child(g)
	g.begin(false)
	p = g.hero
	g.notice_time = 0
	g.intro = 0
	await wait_ticks(6)
	check(g.save_path=="" and g.hud.prefs.path=="" and not p.inspect_safe,"populated campaign with disposable state")
	# Record the jump under normal gravity from a stationary start.
	var clips := []
	for i in 72:
		controls(["jump"] if i>=4 and i<40 else [])
		slate("jump",i)
		await physics_frame
		if not p.art.clip in clips: clips.append(p.art.clip)
	check("jump" in clips and "apex" in clips and "fall" in clips and "land" in clips and p.is_on_floor(),"jump loop "+str(clips))
	p.place(Vector2(453,499.8))
	g._track(0,true)
	p.invulnerable = 0
	var climbed := false
	var dismounted := false
	var dropped := false
	for i in 167:
		var keys := []
		if i>=3 and i<103: keys.append("north")
		if i in [111,112,113]: keys.append_array(["south","jump"])
		controls(keys)
		slate("ladder",i)
		await physics_frame
		climbed = climbed or p.art.clip=="ladder"
		dismounted = dismounted or (p.position.y<303 and p.ladder.is_empty() and p.is_on_floor())
		dropped = dropped or (p.dropping>0 and p.position.y>303)
	check(climbed and dismounted and dropped and p.position.y>495,"ladder climb, dismount and drop onto solid ground")
	g.enter("court","loft")
	p.place(Vector2(711,479.8))
	p.invulnerable = 0
	g._track(0,true)
	var held := false
	for i in 74:
		var keys := []
		if i>=5 and i<=37: keys.append_array(["grip","move_right"])
		if i==34: keys.append("jump")
		controls(keys)
		slate("grip",i)
		await physics_frame
		held = held or g.room.world.rope.held
	check(held and not g.room.world.rope.held and p.position.x>720,"charged grip jump and release")
	g.enter("nave","font")
	p.place(Vector2(1080,499.8))
	p.invulnerable = 0
	g._track(0,true)
	var high: bool = g.high
	for i in 32:
		controls(["use"] if i==4 else [])
		slate("bell",i)
		await physics_frame
	check(g.high!=high and g.current=="nave","bell interaction flips tide")
	g.enter("market","nave")
	p.place(Vector2(493,479.8))
	p.invulnerable = 0
	p.health = 1
	g._track(0,true)
	var fell := false
	for i in 193:
		slate("death",i)
		await physics_frame
		fell = fell or p.art.clip=="death"
	check(fell and g.current=="nave" and g.mode=="play" and p.health==p.max_hp and p.art.clip=="idle","live enemy defeat, death pose and font respawn")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args)
	for i in 4:
		if "--proof-%d"%i in args: version = i
	film = "--film" in args
	compact = "--compact" in args
	pickup_brake = "--pickup-brake" in args
	if "--rate30" in args: suffix = "_30"
	if "--rate120" in args: suffix = "_120"
	base = OUT+str(version)+"/"
	if "--archive-4d4" in args: base = "res://reviews/held_sea/4d4/regression/proof/"+str(version)+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
	rows = open_table("ticks","trial,tick,buttons,x,y,vx,facing,roll,protection,hp,stamina,buffer,form,active,targets,enemy_hp,enemy_state,enemy_cel_zero_based,enemy_x,recovery,freeze,clip,cel,edge_x,edge_y,tip_x,tip_y,front_foot,rear_foot,swing,phase,flasks,opening,support")
	results = open_table("contact","trial,input_ticks,sequence,first_active,last_active,hit_tick,contacts,first_free,hp,enemy_hp")
	if film:
		assert(DisplayServer.get_name()!="headless")
		RenderingServer.frame_post_draw.connect(expose)
		# The simulation still runs at 60 Hz during non-camera assertions.
		if RenderingServer.has_method("set_render_loop_enabled"):
			process_frame.connect(func(): RenderingServer.call("set_render_loop_enabled",pending!=""))
	studio = ENEMY.instantiate()
	studio.set_meta(&"trial_variant",version)
	root.add_child(studio)
	studio.set_process(false)
	studio.guide.visible = false
	g = studio.game
	p = studio.player
	await wait_ticks(6)
	check(p.variant==version and Engine.physics_ticks_per_second==60 and g.save_path=="" and g.hud.prefs.path=="","60 Hz isolated trial")
	for drill in ["roll","guardian","mistake","brake","vial"]: await challenge(drill)
	for id in FORMS:
		await duel_form(id,false,"blade","critical" if id=="mercy" else "")
		if id!="mercy": await duel_form(id,true)
	for weapon in ["","knife","great","tine","shears"]:
		await duel_form("cross",false,weapon,weapon if weapon!="" else "bare")
	await duel_form("heavy",false,"blade","charged")
	await duel_form("cross",false,"blade","guide")
	await spend_vial()
	await rear()
	await fixed_guard()
	await fitting()
	await campaign()
	for job in jobs: WorkerThreadPool.wait_for_task_completion(job)
	rows.close()
	results.close()
	print("PROOF ",version," inputs ",";".join(input_trace).sha256_text()," trace ",";".join(trace).sha256_text()," frames ",snapshots)
	await finish()
