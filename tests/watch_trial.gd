extends "res://tests/demo_harness.gd"

const STUDIO := preload("res://scenes/tests/enemy_studio.tscn")
const TRIAL := preload("res://scripts/demo/watch_trial.gd")
const MOTION := preload("res://scripts/demo/foe_motion.gd")
const DISTANCE := {"guardian":62,"sentinel":43,"archer":147,"penitent":73,"halberdier":90,
	"sister":129,"hound":84,"wraith":140,"pell":80,"antler":154}
const OUT := "res://reviews/held_sea/4d1/watch/"
var studio
var clips := 0
var cells := 0
var attempts := 0
var film := false
var pending := ""

func _initialize() -> void:
	run.call_deferred()

func expose() -> void:
	if pending!="":
		assert(root.get_texture().get_image().save_png(OUT+pending+".png")==OK)
		pending = ""

func load_studio(version: int) -> void:
	if is_instance_valid(studio):
		studio.queue_free()
		await wait_ticks(4)
	studio = STUDIO.instantiate()
	studio.set_meta(&"trial_variant",version)
	root.add_child(studio)
	studio.safe = false
	studio.set_process(false)
	studio.guide.visible = false
	studio.effects = false
	g = studio.game
	p = studio.player
	await wait_ticks(4)
	check(g.save_path=="" and g.hud.prefs.path=="" and p.variant==version,"disposable studio %d"%version)

func setup(id: String, dist: int, side := 1, x := 386) -> void:
	var room: String = {"pell":"kiln","antler":"weir"}.get(id,"market")
	studio.encounter(id,room,x,x+side*dist)
	p.invulnerable = 0
	p.last_roll = 0
	g.fade = 0
	g.notice_time = 0
	g.fx.visible = true
	assert(not p.inspect_safe)

func covers_ink(pic: Image, anchor: Vector2, point: Vector2, radius: int) -> bool:
	var center := Vector2i(point+anchor)
	var r := Rect2i(center,Vector2i.ONE).grow(radius).intersection(Rect2i(Vector2i.ZERO,pic.get_size()))
	for y in range(r.position.y,r.end.y):
		for x in range(r.position.x,r.end.x):
			if pic.get_pixel(x,y).a>.5: return true
	return false

func inspect_tags(id: String) -> void:
	studio.select(id)
	var f = studio.foe
	var m = f.motion
	var baseline := MOTION.read_sheet(id)
	if p.variant==1:
		check(f.trial_art and m.data.marks==baseline.marks and m.data.texture!=baseline.texture,id+" B uses A markers and comparison art")
		return
	var path := TRIAL.REELS+id
	var frames = JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	var page := Image.new()
	var full := Image.new()
	assert(page.load_png_from_buffer(FileAccess.get_file_as_bytes(path+".page.png"))==OK)
	assert(full.load_png_from_buffer(FileAccess.get_file_as_bytes(path+".png"))==OK)
	var ok: bool = f.trial_art and m.data.texture!=baseline.texture
	var matching := true
	var opaque := true
	for tag in frames.meta.frameTags:
		studio.choose(tag.name)
		var slot: Dictionary = m.data.tags[tag.name]
		clips += 1
		ok = ok and tag.from==slot.start and tag.to-tag.from+1==slot.count
		for i in slot.count:
			m.seek(tag.name,float(slot.times[i])/slot.ms)
			studio._preview()
			var row: Dictionary = frames.frames[slot.start+i]
			var r: Dictionary = row.frame
			var raw := full.get_region(Rect2i(r.x,r.y,r.w,r.h))
			var packed := page.get_region(Rect2i(m.cell))
			matching = matching and raw.get_region(raw.get_used_rect()).get_data()==packed.get_data()
			var live: bool = tag.name in m.data.moves and i>=7 and i<11
			ok = ok and m.local==i and m.active==live and slot.times[i+1]-slot.times[i]==row.duration
			if live and tag.name not in f.SHOTS and tag.name not in f.SPELLS:
				for socket in [m.hilt,m.tip]:
					if not covers_ink(packed,m.anchor,socket,int(f.contact_radius())):
						print("NO INK ",id," ",tag.name," ",i," ",socket)
						opaque = false
			cells += 1
	check(ok and matching,id+" all studio clips, durations, active flags and pixel identity against trial exports")
	check(opaque,id+" melee sockets within contact radius of ink in all active cels")

func spar(id: String, evade: bool) -> Array:
	setup(id,DISTANCE[id])
	var enemy = studio.foe
	var original_hp: int = enemy.hp
	var tell := -1
	var release := -1
	var contact := -1
	var recover := -1
	var evasion := -1
	var punish := -1
	var attack := -1
	var first := ""
	var side := 0
	var trace := []
	var locked := true
	var short: bool = id in ["archer","sister","wraith"]
	var at_recovery := false
	for i in 300:
		var warning: bool = enemy.state=="tell"
		var gap: float = enemy.position.x-p.position.x
		var dodge: bool = evade and evasion<0 and warning and enemy.timer<(.035 if short else (.16 if id=="sentinel" else .075))
		if dodge: evasion = i
		var run: bool = evade and evasion>0 and p.rolling<=0 and i>evasion and attack<0
		var cut: bool = run and absf(gap)<=46 and enemy.state=="recover" and p.hurt<=0
		if cut: attack = i
		set_button("roll",dodge)
		set_button("move_left",run and gap<0 and (absf(gap)>36 or p.facing>0 or cut))
		set_button("move_right",run and gap>0 and (absf(gap)>36 or p.facing<0 or cut))
		set_button("attack",cut)
		at_recovery = enemy.state=="recover"
		await physics_frame
		trace.append([enemy.state,enemy.move,enemy.position,enemy.hp,p.position,p.health,p.facing,p.form])
		if enemy.state=="tell" and tell<0:
			tell = i
			first = enemy.move
			side = enemy.face
		if enemy.state in ["tell","strike"] and recover<0:
			locked = locked and side==enemy.face and enemy.motion.active==(enemy.state=="strike")
			if film and evade and enemy.state=="tell" and enemy.motion.local==4: pending = id+"_tell"
		if enemy.state=="strike" and release<0: release = i
		if enemy.state=="recover" and recover<0: recover = i
		if film and evade and release>0 and i==release+6: pending = id+"_roll"
		if contact<0 and p.health<p.max_hp: contact = i
		if enemy.hp<original_hp:
			punish = i
			if film and evade: pending = id+"_punish"
			break
		if recover>=0 and i>recover+34: break
	for key in ["move_right","move_left","roll","attack"]: set_button(key,false)
	if film: await wait_ticks(1)
	print("BOUT ",p.variant," ",id," ",first," evade ",evade," tell ",tell," release ",release," recover ",recover," roll ",evasion," hit ",contact," retaliate ",attack," damage ",punish," hp ",p.health," enemy ",enemy.hp," window ",at_recovery)
	check(locked and tell>=0 and release>tell and recover>release and not p.inspect_safe,id+" real AI facing and all stages, evade "+str(evade))
	if evade:
		check(evasion>0 and contact<0 and punish>recover and at_recovery,id+" clean dodge and real recovery punish")
	elif p.variant==3:
		check(contact>=0,id+" standing still receives the opening attack")
	return trace

func phase_two(id: String) -> void:
	setup(id,95 if id=="pell" else 68)
	var f = studio.foe
	await wait_ticks(14)
	check(f.active and g.boss==f and f.state=="intro",id+" natural boss entrance")
	f.receive(ceili(f.maximum*.57),.1)
	var hp: int = f.hp
	var turned := false
	var warning := ""
	var release := -1
	var counter := -1
	var evade := -1
	var inside := false
	var fan := 0
	for tick in 360:
		if f.state=="transform":
			turned = turned or f.motion.clip=="transform"
			if film and f.motion.local==6: pending = id+"_turn"
		if f.state=="tell" and warning=="":
			warning = f.move
		if f.state=="strike" and release<0:
			release = tick
			fan = g.fx.shots.size()
		if film and f.state=="tell" and f.motion.local==5: pending = id+"_second"
		var dodge: bool = f.state=="tell" and f.timer<.07 and id=="pell" and evade<0
		if dodge: evade = tick
		# At short range the needle fan can be punished from the center lane.
		var close: bool = f.state=="recover" and counter<0 and p.rolling==0 and (id=="pell" or tick-release>=30)
		var gap: float = f.position.x-p.position.x
		var strike: bool = close and absf(gap)<(72 if id=="antler" else 45)
		if strike: counter = tick
		set_button("roll",dodge)
		set_button("move_left",close and gap<0)
		set_button("move_right",close and gap>0 and id=="pell")
		set_button("attack",strike)
		inside = f.state=="recover"
		await physics_frame
		if f.hp<hp or tick>release+90 and release>=0: break
	for key in ["roll","move_left","move_right","stride","attack"]: set_button(key,false)
	print("OUTCOME ",id," phase ",f.phase," move ",warning," release ",release," counter ",counter," health ",p.health," damage ",hp-f.hp," recovery ",inside," fan ",fan)
	check(turned and f.phase==2 and g.boss==f and warning==("shears" if id=="pell" else "needles") and (id=="pell" or fan==6),id+" transform and phase-two attack")
	check(p.health==p.max_hp and inside and f.hp<hp and not p.inspect_safe,id+" phase two unhurt and punished before recovery ends")

func directed(id: String, tag: String, side: int) -> void:
	# The drill chooses the move and spacing. AI runs its own tell, release,
	# contacts and recovery on the normal 60 Hz clock with an unprotected hero.
	var d: int = {"arrow":130,"fire":134,"star":114,"chime":119,"dash":117,
		"bash":36,"hook":40,"bite":39,"snap":38,"grab":35,"low":69,
		"pounce":83,"rush":199,"shears":87,"cut":47}.get(tag,DISTANCE[id])
	# Wraith's upward cast intersects the underside of the west shop deck.
	# Move the two mirrored release samples into open air.
	setup(id,d,side,610 if id=="wraith" else 386)
	var f = studio.foe
	f.face = -side
	f.move = tag
	f.aim = p.regions()[1].get_center()
	if f.boss:
		f.active = true
		g.boss = f
		if id=="antler":
			f.phase = 2
			f._mirror_pattern()
	f.change_state("tell",.62)
	var hits := 0
	var active := 0
	var previous := 100
	var ok := true
	var shot := false
	var markers := {}
	var ground := 0.0
	for i in 97:
		await physics_frame
		if f.state=="recover": break
		hits += int(p.health<previous)
		previous = p.health
		if f.state=="tell":
			ok = ok and not f.motion.active and not f.has_contact(f.hit_zone())
		if f.state=="strike":
			active += 1
			markers[f.motion.local] = true
			var row: Array = f.motion.data.marks[f.motion.index]
			var visible := Vector2(row[6],row[7])*Vector2(-side,1)
			var edge: PackedVector2Array = f.attack_edge()
			ok = ok and f.motion.active and f.face==-side and (edge[1]-f.position).is_equal_approx(visible)
			if active==1 and tag in f.SHOTS:
				shot = g.fx.shots.size()==1 and g.fx.shots[0][0].is_equal_approx(edge[1])
				if not shot: print("MORE missed launch ",id," ",g.fx.shots," ",edge[1])
			if f.volley and tag in ["slam","crush"] and ground==0:
				ground = f.motion.tip.y
	print("FORCE ",id," ",tag," face ",-side," active ",active," hits ",hits," marker ",markers.keys()," floor ",ground)
	var injury := hits<=1 if tag in f.SHOTS or tag in f.SPELLS else hits==1
	check(ok and active>0 and markers.size()==4 and f.state=="recover" and not f.motion.active
		and injury and (tag not in f.SHOTS or shot) and (tag not in ["slam","crush"] or (ground<0 and ground>=-14)),
		id+" "+tag+" side "+str(side)+" active markers and clean release")
	attempts += 1

func encounters() -> void:
	for drill in [3,4]:
		studio.practice(drill)
		p.invulnerable = 0
		await wait_ticks(113)
		check(p.health==100 and not p.inspect_safe and studio.shutter.impacts>0 and (studio.foe.cycle==0 if drill==3 else studio.screen_raised),"C cover drill "+str(drill+1))
	setup("archer",164)
	var f = studio.foe
	await wait_ticks(8)
	Input.action_press("move_right")
	await wait_ticks(10)
	var early: Vector2 = f.aim
	await wait_ticks(6)
	var fixed: Vector2 = f.aim
	await wait_ticks(12)
	Input.action_release("move_right")
	check(f.state=="tell" and early.x>386 and fixed.x>early.x and f.aim==fixed and p.position.x>fixed.x+12,"torso tracking stops for the final 45 percent")
	setup("guardian",64)
	f = studio.foe
	f.change_state("chase",0)
	f.receive(1,.01)
	check(f.motion.clip=="hurt" and f.state=="chase","small hit recoils without interrupt")
	f.receive(1,30)
	check(f.motion.clip=="stagger" and f.opening>0,"posture buckle and critical opening")
	f.receive(f.maximum+1,1)
	await wait_ticks(52)
	check(f.motion.clip=="corpse" and not f.is_physics_processing(),"mace grounded in terminal defeat")
	setup("guardian",45)
	f = studio.foe
	p.place(Vector2(486,353.8))
	p.invulnerable = 0
	await wait_ticks(86)
	check(p.health==p.max_hp and f.cycle==0 and not p.inspect_safe,"upper Market deck separates mace from player")
	studio.testing = false
	g.enter("sump","court")
	p.place(Vector2(1440,659.8))
	p.invulnerable = 0
	p.rest()
	var seen := {}
	var alone := true
	for tick in 260:
		await physics_frame
		var attacking := 0
		for enemy in g.foes:
			if enemy.kind=="hound" and enemy.state in ["tell","strike"]:
				seen[enemy.uid] = true
				attacking += 1
		if attacking>1: alone = false
	check(alone and seen.size()==2 and p.health<p.max_hp and not p.inspect_safe,"live Sump pair alternates attacks without inspection immunity")

func run() -> void:
	assert("--trial" in OS.get_cmdline_user_args())
	film = "--watch-capture" in OS.get_cmdline_user_args()
	if film:
		assert(DisplayServer.get_name()!="headless")
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
		RenderingServer.frame_post_draw.connect(expose)
		process_frame.connect(func(): RenderingServer.call("set_render_loop_enabled",pending!=""))
	var trace := {}
	for version in [0,1,3]:
		if film and version<3: continue
		await load_studio(version)
		for id in DISTANCE:
			if version!=0 and not film: inspect_tags(id)
			elif version==0: studio.select(id)
			await wait_ticks(1)
			if version<3:
				var sequence: Array = await spar(id,false)
				if version==0: trace[id] = sequence
				else:
					for i in mini(trace[id].size(),sequence.size()):
						if sequence[i]!=trace[id][i]:
							print("MORE diff ",id," tick ",i," ",trace[id][i]," vs ",sequence[i])
							break
					check(sequence==trace[id],id+" A/B AI, damage and positions identical")
			else:
				await spar(id,false)
				await spar(id,true)
	for id in ["pell","antler"]: await phase_two(id)
	if not film:
		check(clips==170 and cells==1676,"170 enemy tags and 1676 cels")
		for id in DISTANCE:
			for tag in MOTION.read_sheet(id).moves:
				for side in [-1,1]: await directed(id,tag,side)
		check(attempts==64,"32 attacks and abilities in both directions")
		await encounters()
	finish()
