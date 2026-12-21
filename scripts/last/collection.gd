extends Node2D
# Room-owned stage. The clock runs only in collection mode. The six heard flags
# follow presentation, while the only physical checkpoint is the open wicket.
const PIER := preload("res://assets/environment/last/pier.png")
const PLATES := preload("res://assets/environment/last/locks.png")
const ARCADE := preload("res://assets/environment/last/landing.png")

func plates(n: Node2D) -> void:
	if n.view.x>1040 or n.view.y>320: return
	n.draw_texture(ARCADE,Vector2(542,102))
	# Return edge of the rear arcade behind the stair mouth.
	n.draw_texture_rect_region(PIER,Rect2(627,302,34,10),Rect2(21,238,34,10))
	n.draw_texture_rect_region(PIER,Rect2(542,48,101,354),Rect2(0,0,101,354))
	n.draw_texture_rect_region(PIER,Rect2(884,183,56,23),Rect2(112,6,56,23))
	# First half of the timeline turns the wards. The last five cuts move the hinge.
	for index in 2:
		var t: float = service if index==0 else i.door
		var frame := clampi(roundi(11*t),0,11)
		var x := GATE if index==0 else WICKET
		var uv := Vector2(frame%4*160+index*80,floori(frame/4.)*120)
		n.draw_texture_rect_region(PLATES,Rect2(x-25,186,80,120),Rect2(uv,Vector2(80,120)))
	# Broken shadow at the rear cell. Leave a pool of ochre on the bedding.
	if not n.actor_free and not i.has("service"): n._fire(Vector2(914,222),57,.42)

const Guard = preload("turnkey.gd")
const Cast = preload("cast.gd")
const Letter = preload("res://scripts/count/records.gd")
const Start := [40,187,309,438,802,901]
const End := [171,294,427,599,889,1022]
const GATE := 730
const WICKET := 861
const END := 1023
var i
var g
var p
var guard
var elapsed := 0
var beat := 0.0
var spoken := -1
var intro := false
var paused := false
var masked_x := 786.0
var masked_pose := "walk"
var masked_phase := 0.0
var service := 0.0
var pending_ring := 0
var local_voices: Array = []
var record_trace := false
var handoff := -1
var history: Array = []
var quiet := false
var order := -1
var track_input := false

func mount(wing) -> void:
	i = wing
	g = i.game
	p = g.hero
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3
	record_trace = "--last-trace" in OS.get_cmdline_user_args()
	if not i.has("mara"): i.mara_pos.x = 793
	guard = Guard.new()
	add_sibling(guard)
	guard.enlist(self)
	g.foes.append(guard)
	service = float(i.has("service"))
	if not i.has("service"): i.block("service",GATE,302)
	if not i.has("wicket"): i.block("wicket",WICKET,302)
	Input.joy_connection_changed.connect(pad_changed)
	for j in 6:
		if g.second.has("heard.collect"+str(j)+".1"): order = j
	if i.has("wicket"):
		i.door = 1
		i.shift = 1
		guard.start_duel()
		if not i.has("subdued"): ready_pose()
	else:
		intro = true
		p.set_story_lock(true)
		p.facing = -1
		p.art.scale.x = -1
		g.sound.duck = .40
		choreograph()

func ready_pose() -> void:
	p.facing = -1
	p.art.scale.x = -1
	p.invulnerable = 0.0
	p.velocity = Vector2.ZERO
	p.block_input_tick()
	p.move_and_collide(Vector2(0,.45))
	handoff = Engine.get_physics_frames()

func record(event: String,serial:=0) -> void:
	if not record_trace: return
	var row := [Engine.get_physics_frames()-handoff,event,serial,guard.age,guard.face,
		snappedf(p.position.x-guard.position.x,.1),p.health,guard.hp,snappedf(guard.poise,.01),
		snappedf(p.stamina,.1),p.form,p.hurt,p.invulnerable,p.rolling,guard.state,g.track,i.barriers.keys()]
	history.append(row)
	print("EXCHANGE ",row)

func sound(key: String,volume: float,pitch: float,where:=Vector2.INF) -> void:
	var node = g.sound.one(key,guard.position if not where.is_finite() else where,volume,pitch)
	if intro and node: local_voices.append([node,node.stream])

func mute_actors(stop: bool) -> void:
	for pair in local_voices:
		var actor = pair[0]
		if not is_instance_valid(actor) or actor.stream!=pair[1]: continue
		actor.stream_paused = false if stop else paused
		if stop: actor.stop()
	if stop: local_voices.clear()

func pause_scene(value: bool) -> void:
	if not intro: return
	paused = value
	mute_actors(false)

func pad_changed(_id: int,connected: bool) -> void:
	if not connected: pause_scene(true)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and intro and is_inside_tree() and get_tree().current_scene==g:
		pause_scene(true)

func cinema(dt: float) -> void:
	if Input.is_action_just_pressed("quit_game"):
		pause_scene(not paused)
		return
	if paused:
		if Input.is_action_just_pressed("accept"): pause_scene(false)
		return
	if Input.is_action_just_pressed("hush"):
		finish_intro()
		return
	var prior := elapsed
	if Input.is_action_just_pressed("accept") and spoken>=0:
		beat = float(End[spoken])
	else:
		beat += dt*60.0*(.60 if g.second.slow and spoken>=0 else 1.0)
	elapsed = floori(beat+.0001)
	if elapsed>=END:
		finish_intro()
		return
	p.art.sample("idle",fposmod(elapsed/97.0,1))
	spoken = -1
	for j in 6:
		if elapsed>=Start[j] and elapsed<End[j]:
			spoken = j
			if j!=order:
				order = j
				g.second.remember("heard.collect"+str(j)+".1")
				i.words.last = "collect"+str(j)
				record("line "+str(j))
			break
	choreograph()
	if elapsed!=prior and elapsed-prior<=2:
		for j in range(prior+1,elapsed+1):
			match j:
				1: sound("gear",-12,.72,Vector2(568,200))
				12: sound("breath",-10,1.06,i.mara_pos)
				30,83,136,206,259,335,468: sound("cloth",-8,.91,Vector2(masked_x,302))
				39,113,222,316,504,646,687,715: sound("chain",-9,1.43)
				20,62,105,147,195,228,279,328,491,545,657,683,709,795: sound("stone",-6,.93)
				621: sound("leather",-3,.79)
				725: sound("chain",-3,.9)
				744: sound("gear",-4,1.11)
				755: sound("metal",-5,1.17)
				769: sound("lock",-2,.91)
				779: sound("door",-5,1.24)
				796: sound("iron",-5,.87)
				888: sound("wood",-7,1.08)
	g._track(dt)
	queue_redraw()

func choreograph() -> void:
	# The service grille is withdrawn for the escort. It drops behind the return.
	var first := minf(elapsed,340)
	var walk := first*.38+clampf(elapsed-467,0,133)*.41
	masked_x = 785-walk
	masked_pose = "walk"
	masked_phase = fposmod(walk/32.,1)
	if elapsed>=340 and elapsed<467:
		masked_pose = "listen" if elapsed<399 else "order"
		masked_phase = (elapsed-340)/59. if elapsed<399 else (elapsed-399)/68.
	if elapsed>=600:
		masked_x -= (elapsed-600)*1.24
		masked_phase = fposmod((walk+(elapsed-600)*1.24)/32.,1)
	var gx := 840-first*.38
	var direction := -1
	var action := "walk"
	var t := fposmod((840-gx)/40.0,1)
	if elapsed>=340:
		action = "listen"
		t = (elapsed-340)/266.
	if elapsed>=606 and elapsed<641:
		action = "turn"
		t = (elapsed-606)/35.
	if elapsed>=641:
		direction = 1
		gx = lerpf(710.8,841,clampf((elapsed-641)/84.,0,1))
		action = "walk"
		t = fposmod((gx-711)/40.0,1)
	if elapsed>=725:
		action = "key"
		t = (elapsed-725)/25.0
	if elapsed>=750:
		action = "unlock"
		t = (elapsed-750)/43.0
	if elapsed>=793:
		action = "retreat"
		t = clampf((elapsed-793)/35.,0,1)
		gx -= 20*t
	if elapsed>=828:
		action = "wait"
		t = fposmod((elapsed-828)/97.,1)
	guard.play_at(gx,direction,action,t)
	service = 1.-smoothstep(676,713,elapsed)
	i.shift = smoothstep(725,750,elapsed)
	i.door = clampf((elapsed-749)/46.,0,1)
	if elapsed>=790: i.release("wicket")
	if not i.has("mara"): i.mara_pos.x = 801.0-8.0*smoothstep(640,790,elapsed)

func finish_intro() -> void:
	if not intro: return
	mute_actors(true)
	paused = false
	spoken = -1
	intro = false
	i.door = 1
	i.shift = 1
	service = 0
	i.release("wicket")
	i.remember("wicket")
	i.mara_pos.x = 793
	p.rest()
	p.set_story_lock(false)
	ready_pose()
	guard.start_duel()
	p.await_neutral = Input.get_axis("move_left","move_right")!=0 or Input.get_axis("north","south")!=0
	g.mode = "play"
	g.sound.duck = 0
	g.closing_menu = false
	g.freeze = 0
	g.camera.zoom = Vector2.ONE
	g._track(0,true)
	g.save_now()
	record("handoff")
	queue_redraw()

func knockout() -> void:
	i.remember("subdued")
	g.flags["last.rest_x"] = roundi(guard.position.x)
	g.flags["last.right"] = guard.face>0
	i.words.dismiss()
	g.save_now()

func near(at: Vector2) -> String:
	if not i.has("subdued") or guard.state!="down": return ""
	if not i.has("keys") and at.distance_to(guard.position)<43 and guard._clear(at-Vector2(0,19),guard.position-Vector2(0,8)):
		return "search"
	if not i.has("service") and absf(at.x-GATE)<43 and i.has("keys"):
		return "service"
	if at.x>933 and at.x<=990 and not g.second.has("slip"):
		return "fragment"
	if not i.has("keys"): return ""
	return "normal"

func use(id: String) -> void:
	if near(p.position)!=id: return
	match id:
		"search":
			i.begin(id,.51)
			p.facing = 1 if p.position.x<=guard.position.x else -1
			i.remember("keys")
			i.remember("cudgel")
			if not g.items.has("cudgel"): g.items.append("cudgel")
			g.gear.weapon = "cudgel"
			g.Gear.apply_build(g)
			p.sync_equipment()
			p.play_intake("take")
			sound("wood",-2,1.03)
			g.say("Wooden Baton equipped")
			g.found = "cudgel"
			pending_ring = 86
			g.save_now()
			guard.figure.queue_redraw()
		"service":
			i.begin(id,.81,"unlock",GATE)
			sound("metal",-4,1.22,p.position)
		"fragment":
			i.begin(id,1.2,"pull",967)
			sound("wood",-4,.8,p.position)

func animate(id: String,t: float,before: float) -> void:
	if id=="fragment":
		p.position.x = move_toward(p.position.x,943,2.7)
		i.pull = smoothstep(.23,.82,t)
		if before<.4 and i.phase>=.4: g.second.sound("drawer",p.position)
	if id=="search":
		p.position.x = move_toward(p.position.x,clampf(guard.position.x-12*p.facing,745,985),2.0)
		if before<.32 and i.phase>=.32: sound("chain",-2,1.34,p.position)
	if id=="service":
		p.position.x = move_toward(p.position.x,GATE+21,2.7)
		if before<.23 and i.phase>=.23: sound("lock",0,1.1,p.position)
		if before<.45 and i.phase>=.45: sound("gate",-5,1.22,p.position)
		service = t

func commit(id: String) -> void:
	if id=="service":
		i.remember("service")
		i.release("service")
		if not i.watch: i.add_watch()
		sound("iron",-5,.89,p.position)
		i.words.caption("Service stair   ·   West",1.35)
	if id=="fragment":
		g.second.remember("drawer")
		g.second.remember("slip")
		g.second.sound("paper")
		i.words.read("fragment")

func refresh() -> void:
	if pending_ring>0:
		pending_ring -= 1
		if pending_ring==0: g.say("Intake Keys acquired")
	if guard.age==35 and guard.state=="fall": sound("wood",-9,1.02,i.mara_pos)
	if guard.hp<=0: return
	# A paid swing or a valid wind-up counts. Refused inputs never do.
	if p.swing_time>0 and not p.heavy: i.remember("attempt_light")
	if p.charge>0 or (p.swing_time>0 and p.heavy): i.remember("attempt_heavy")
	if g.settings[2]: i.remember("seen.duel")

func _draw() -> void:
	if not intro or masked_x<558: return
	# The western pier hides the exit, including the trailing hem.
	Cast.paint(self,"mask",Vector2(masked_x,302),-1,masked_pose,masked_phase)
	draw_texture_rect_region(PIER,Rect2(542,48,90,354),Rect2(0,0,90,354))
