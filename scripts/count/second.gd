extends Node
# Session-owned coordination. Room actors are transient, decisions stay on the character.
const Layout = preload("layout.gd")
const Officer = preload("rusk.gd")
const Places = preload("places.gd")
const Cues = preload("count_mix.gd")
const Dialogue = preload("speech.gd")
var g
var rusk
var place
var intro := false
var elapsed := 0.0
var paused := false
var replay := false
var seed_value := 47
var reinforce := false
var lab_whistle := -1
var lab_reveal := false
var entry := ""
var exit_requested := false
var shot := ""
var line := -1
var downbeat := false
var cue_log := []
var cry
var cry_clip
var tally_x := 318.0
var speech = Dialogue.new()
var pipe := -1.0
var taps := 0
var echo := 0
var clock := 0.0
var handoff := 0
var logs := []
var large := false
var slow := false
var token := Node2D.new()
const Records = preload("records.gd")

func _ready() -> void:
	Input.joy_connection_changed.connect(_pad_change)
	token.z_index = 5
	token.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	token.draw.connect(draw_token)
	add_child(token)

func _pad_change(_id: int,connected: bool) -> void:
	if intro and not connected: paused = true

func _input(e: InputEvent) -> void:
	if g.physical and e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_L: large = not large
		if e.keycode==KEY_P: slow = not slow
		if g.save_path.is_empty() and g.has_meta("count_lab"):
			if e.keycode==KEY_F2: g.begin(false)
			if e.keycode==KEY_F3:
				reinforce = not reinforce
				lab_whistle = int(reinforce)
				if rusk: rusk.call_enabled = reinforce
				g.say("Whistle   ·   "+("armed" if reinforce else "silent"))
			if e.keycode==KEY_F4:
				g.hero.drink_cancel_enabled = not g.hero.drink_cancel_enabled
				g.say("Drink cancel   ·   "+("on" if g.hero.drink_cancel_enabled else "off"))
			if e.keycode==KEY_F5:
				lab_reveal = true
				g.begin(false)
				lab_reveal = false

func draw_token() -> void:
	if g.current=="yard" and has("dead") and not has("tally"):
		Records.cut(token,tally_x-12,275,293,79,24,26)

func has(key: String) -> bool:
	return g.flags.has("count."+key)

func remember(key: String) -> void:
	g.flags["count."+key] = true

func sound(key: String,pos: Variant=null) -> void:
	if not g or not is_instance_valid(g.sound): return
	Cues.play(self,key,pos)

func stop_cry() -> void:
	if is_instance_valid(cry) and cry.stream==cry_clip: cry.stop()
	cry = null
	cry_clip = null

func legacy() -> void:
	for key in ["lot","keys","pass","gate","bridge","clothes","vial","upgrade"]:
		g.flags["intake."+key] = true
	remember("legacy")
	sound("paper")

func fixture() -> void:
	var args := OS.get_cmdline_user_args()
	if not g.save_path.is_empty() or ("--trial" not in args and not g.has_meta("count_lab")): return
	entry = "retry" if g.has_meta("count_lab") else ""
	for arg in args:
		if arg.begins_with("--count="): entry = arg.trim_prefix("--count=")
		if arg.begins_with("--seed="): seed_value = arg.trim_prefix("--seed=").to_int()
	if lab_reveal: entry = "yard"
	reinforce = "--reinforce" in args and entry in ["yard","retry"]
	if g.has_meta("count_lab") and lab_whistle>=0: reinforce = bool(lab_whistle)
	if entry not in ["drained","fall","safe","yard","retry","return","office","ropewalk","cistern","lift","archive","wash","victory"]: return
	for key in ["keys","cudgel","vial","bound","dead","pass","gate","bridge"]:
		g.flags["intake."+key] = true
	g.gear.weapon = "cudgel"
	g.items = ["cudgel"]
	g.hero.flask_capacity = 2
	g.bound = "witness"
	g.Gear.apply_build(g)
	g.hero.rest()
	for key in ["drawer","keyring"]: remember(key)
	if entry not in ["office","ropewalk","fall","safe"]: remember("stair")
	if entry in ["drained","lift"]: remember("sluice")
	if entry in ["retry","return","archive","victory"]: remember("introduced")
	if entry in ["return","archive","victory"]: remember("dead")
	if entry in ["return","archive"]: remember("tally")
	match entry:
		"fall","safe":
			g.enter("ropewalk","office")
			g.hero.place(Vector2(217,217.75 if entry=="fall" else 343.75))
			g._track(0,true)
		"yard","retry","victory": g.enter("yard","ropewalk")
		"drained": g.enter("intake","shelf")
		"archive":
			remember("hatch")
			g.enter("archive","intake")
		"return": g.enter("intake","archive")
		"wash": g.enter("intake","witness")
		"lift": g.enter("lift","cistern")
		"ropewalk": g.enter("ropewalk","office")
		_: g.enter(entry,"intake")

func unmount() -> void:
	if g.hero.has_method("set_story_lock") and intro: g.hero.set_story_lock(false)
	paused = false
	exit_requested = false
	intro = false
	downbeat = false
	clock = 0
	elapsed = 0
	shot = ""
	line = -1
	pipe = -1
	taps = 0
	echo = 0
	token.queue_redraw()
	place = null
	rusk = null
	tally_x = 318
	speech.dismiss()
	speech.last = ""
	stop_cry()
	g.camera.zoom = Vector2.ONE
	g.camera.offset = Vector2.ZERO
	g.sound.duck = 0

func mount(anchor: String) -> void:
	speech.g = g
	if not g.physical: return
	if g.intake and has("legacy") and not has("legacy_tag"):
		remember("legacy_tag")
		g.intake.words.read("visitor")
	if g.intake and not g.intake.last and g.intake.has("keys"):
		remember("drawer")
		remember("keyring")
	token.queue_redraw()
	if not Layout.ROOMS.has(g.current): return
	place = Places.new()
	g.room.add_child(place)
	place.mount(g)
	if g.current!="yard": return
	g.intro = 0
	if anchor=="lift" and not has("dead"):
		g.enter("lift","yard")
		return
	rusk = Officer.new()
	g.room.add_child(rusk)
	g.foes.append(rusk)
	rusk.setup(g)
	if has("dead"): return
	g.mode = "cinema"
	intro = true
	replay = has("introduced")
	logs.clear()
	event("locked")
	g.hero.clear_intent()
	g.hero.set_story_lock(true)
	g.hero.facing = 1
	rusk.cinema("brake" if replay else "ledger",0.0)

func event(key: String) -> void:
	var at := Engine.get_physics_frames()
	logs.append([key,at])
	if "--trial" in OS.get_cmdline_user_args(): print("WEIGH ",key," ",at)

func _notification(what: int) -> void:
	# Real trial windows also pause. Movie and SceneTree drivers own their focus explicitly.
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and intro and is_inside_tree() and get_tree().current_scene==g:
		paused = true

func cinema_step(dt: float) -> void:
	if Input.is_action_just_pressed("quit_game"):
		paused = not paused
	if paused:
		if Input.is_action_just_pressed("accept"): paused = false
		return
	# A transition can arrive after a last sprint. Let the original stamina clock
	# recover before releasing the first throw. Never change HP or flasks.
	var hero = g.hero
	hero.recovery = maxf(0,hero.recovery-dt)
	if hero.recovery==0:
		hero.stamina = minf(hero.max_sp,hero.stamina+hero.stamina_rate*dt)
		if hero.stamina>=hero.Forms.EXHAUSTION: hero.exhausted = false
	if not hero.is_on_floor():
		hero.velocity = Vector2(0,22)
		hero.move_and_slide()
		hero.velocity = Vector2.ZERO
	var skip := Input.is_action_just_pressed("hush")
	if skip or exit_requested:
		finish_intro()
		return
	if not replay and line>=0 and Input.is_action_just_pressed("accept"):
		elapsed = [9.91,11.59,13.85,14.94][line]
	elapsed += dt*(.64 if slow and line>=0 else 1.)
	if replay:
		rusk.cinema("brake",1.)
		if elapsed>=.30: finish_intro()
		return
	var beat := "ledger"
	var t := elapsed/3.
	if elapsed>=14.95:
		beat = "brake"
		t = (elapsed-14.95)/1.65
	elif elapsed>=13.65:
		beat = "order"
		t = (elapsed-13.65)/1.3
	elif elapsed>=9:
		beat = "recognize"
		t = (elapsed-9)/4.65
	elif elapsed>=6:
		beat = "listen"
		t = (elapsed-6)/3.
	elif elapsed>=3:
		beat = "demo"
		t = (elapsed-3)/3.
	if shot!=beat:
		shot = beat
		event(beat)
		if beat=="listen": sound("keys",g.hero.position)
	rusk.cinema(beat,clampf(t,0.,1.))
	var current := -1
	for k in 4:
		if elapsed>=[8.54,9.92,11.60,13.86][k] and elapsed<[9.8,11.55,13.76,14.95][k]: current = k
	if current!=line and current>=0:
		g.sound.duck = .34
		event("speech"+str(current))
		remember("heard.rusk"+str(current))
		remember("noticed")
	line = current
	if elapsed>=15.46 and not downbeat:
		downbeat = true
		event("score")
	if not g.hud.prefs.values[4]:
		var close := smoothstep(1.1,3.,elapsed)*(1.-smoothstep(14.6,16.5,elapsed))
		g.camera.zoom = Vector2.ONE*(1.+.075*close)
		g.camera.position = Vector2(320+17*close,180+10*close).round()
	if elapsed>=16.6: finish_intro()

func finish_intro() -> void:
	if not intro: return
	if not g.hero.is_on_floor() or g.hero.exhausted or g.hero.stamina<g.hero.roll_cost:
		exit_requested = true
		return
	intro = false
	paused = false
	g.camera.zoom = Vector2.ONE
	g._track(0,true)
	line = -1
	g.sound.duck = 0
	if not has("introduced"):
		remember("introduced")
		g.save_now()
	g.hero.set_story_lock(false)
	g.mode = "play"
	g.closing_menu = false
	downbeat = true
	handoff = Engine.get_physics_frames()
	event("control")
	rusk.start(seed_value,reinforce)

func rusk_dead(at: Vector2) -> void:
	tally_x = clampf(at.x,105,548)
	downbeat = false
	remember("dead")
	token.queue_redraw()
	g.fx.shots.clear()
	g.fx.traps.clear()
	g.save_now()
	event("victory")

func near(at: Vector2) -> String:
	if g.current=="yard":
		if not has("dead"): return ""
		if not has("tally") and absf(at.x-tally_x)<41: return "tally"
	if g.current=="lift":
		if absf(at.y-300)<12 and at.x>=370 and at.x<550: return "call_top"
		if absf(at.y-600)<12 and at.x>=430 and at.x<550: return "call_low"
	var best := 42.
	var result := ""
	for id in g.room.marks:
		var d := at.distance_to(g.room.marks[id])
		if d<best:
			best = d
			result = id
	return result

func prompt(id: String) -> String:
	var pair: String = g.current+"/"+id
	match pair:
		"office/archive": return "Count Room" if has("bolt") else "Bolted from the other side"
		"archive/office": return "Receiving Office" if has("bolt") else "Release the office bolt"
		"yard/lift": return "Freight landing" if has("freight") else "Fit XLVII to the freight seal" if has("tally") else "Take Rusk’s tally first"
		"lift/yard": return "Weigh Yard" if has("freight") else "Seal   ·   Requires Rusk’s tally"
		"lift/cistern": return "Bell Foundry"
		"ropewalk/intake": return "Descend to the Witness Seal" if has("stair") else "Release the stair to the Witness Seal"
		"ropewalk/yard": return "Cross the brass seam   ·   Weigh Yard"
		"cistern/lift": return "Lift Pit" if has("sluice") else "Screen shut   ·   Find the handwheel"
		"cistern/shortcut": return "Linen Hall shelf" if has("shortcut") else "Barred under the Linen Hall"
		"cistern/sluice": return "Inspect the raised dust screen" if has("sluice") else "Turn the screen wheel"
	if id in ["call_top","call_low"]: return place.lift_prompt()
	if Layout.ROOMS.has(id): return Layout.ROOMS[id].name
	return {"intake":"Return to the cells","strips":"Lift the name strips","tally":"Take the brass tally   ·   XLVII","rubbing":"Take a rubbing","manifest":"Compare the two thumbprints","pipe":"Tap the speaking pipe"}.get(id,"")

func go(id: String,anchor: String="") -> void:
	g.hero._cancel()
	g.arrival = g.current if anchor=="" else anchor
	g.destination = id
	g.mode = "travel"
	g.transition = .24
	g.ride = false
	g.sound.one("door")

func use(id: String) -> void:
	if id=="" or not g.hero.is_on_floor() or (g.current=="yard" and not has("dead")): return
	if id=="yard" and g.current=="ropewalk" and not g.hero.story_ready(): return
	var pair: String = g.current+"/"+id
	match pair:
		"office/archive":
			if not has("bolt"):
				g.sound.one("lock",g.hero.position,-4,.66,.5)
				return speech.read("barred")
		"archive/office":
			if not has("bolt"): return earn("bolt","lock","Office stair unbolted")
		"yard/lift","lift/yard":
			if not has("freight"):
				if not has("tally"): return speech.read("seal")
				return earn("freight","gate","The upper gate stands open")
		"ropewalk/intake":
			if not has("stair"): return earn("stair","gear","Service stair lowered   ·   Both ways")
		"cistern/lift":
			if not has("sluice"): return speech.read("flood")
		"cistern/shortcut":
			if has("shortcut"): go("intake","shelf")
			else: speech.read("latch")
			return
		"cistern/sluice":
			if not has("sluice"): earn("sluice","sluice_flow","Both dust screens lift   ·   Linen Hall shelf exposed")
			speech.read("sluice")
			return
	match id:
		"call_top","call_low": place.call_lift()
		"tally":
			if has("dead") and not has("tally"): earn("tally","stamp","XLVII   ·   The seal and the hatch")
		"pipe":
			if pipe>=0: return
			sound("pipe",g.hero.position)
			taps += 1
			if taps==2:
				taps = 0
				pipe = 0
				echo = 0
		"manifest","strips","rubbing":
			remember("proof" if id=="manifest" else id)
			sound("paper")
			speech.read("aligned" if id=="manifest" and has("slip") else id)
			g.save_now()
		_: go(id)

func earn(key: String,cue: String,note: String) -> void:
	remember(key)
	if key in ["freight","hatch"]:
		g.sound.one("ring",g.hero.position,-4,1.29)
		g.sound.one("metal",g.hero.position,-6,.79)
	token.queue_redraw()
	sound(cue,g.hero.position)
	g.say(note)
	g.save_now()

func handle(dt: float) -> bool:
	if not g.physical: return false
	clock += dt
	if g.current=="yard" and has("dead") and not has("final_knocks") and rusk and rusk.elapsed>=48:
		if not has("stamp_seen"):
			remember("stamp_seen")
			clock = 0
		if clock>1.4:
			sound("reply",Vector2(526,300))
			get_tree().create_timer(.32,false).timeout.connect(func():
				if g.current=="yard" and has("dead"): sound("reply",Vector2(526,300)))
			speech.caption("Two knocks below the yard",1.6)
			remember("final_knocks")
			g.save_now()
	if pipe>=0:
		pipe += dt
		if pipe>=.89+echo*.31:
			echo += 1
			sound("reply",Vector2(458,300))
			speech.caption("Below the cage   ·   "+"• ".repeat(echo),1.65)
			if echo==3:
				pipe = -1
				remember("reply")
				g.save_now()
	if not place: return false
	speech.update(dt)
	return speech.handle()
