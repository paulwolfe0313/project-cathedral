extends Node2D

const District = preload("district.gd")
const Room = preload("room.gd")
const Controls = preload("controls.gd")
const Edition = preload("res://scripts/player/trial_mode.gd")
var physical := false
var intake
var second
var arrival := ""
var protected_slot := false
var occupied := false
var recovered := false

func _enter_tree() -> void:
	physical = Edition.production(self)
	if has_meta(&"intake_campaign"): save_path = ""
	var launch := OS.get_cmdline_user_args()
	for arg in launch:
		if not arg.begins_with("--last-slot"): continue
		save_path = ""
		var n := arg.trim_prefix("--last-slot=")
		if "--trial" in launch and "--intake" in launch and n.is_valid_int() and n.length()<=8 and n.to_int()>0 and str(n.to_int())==n:
			var folder := "res://reviews/held_sea/4d5/lab/"+n
			if DirAccess.make_dir_recursive_absolute(folder)==OK: save_path = folder+"/character.json"
		return
	if save_path==Chronicle.SAVE and (Chronicle.review_run() or get_parent()!=get_tree().root):
		save_path = ""
		# A fixed laboratory slot is opt-in and cannot address a personal file.
		var args := OS.get_cmdline_user_args()
		if physical and "--trial" in args and "--intake-slot" in args:
			DirAccess.make_dir_recursive_absolute("res://reviews/held_sea/4d5/lab/1")
			save_path = "res://reviews/held_sea/4d5/lab/1/character.json"
@onready var hero := $Knight
@onready var camera: Camera2D = $Camera
@onready var hud := $HUD/Display
# Studio fixtures can replace the session script before it enters the tree.
@onready var sound := preload("res://scripts/audio/sound_stage.gd").new()
var foley := preload("res://scripts/audio/foley.gd").new()
var approach := preload("res://scripts/world/approach.gd").new()
@onready var orchestra := preload("res://scripts/audio/orchestra.gd").new()
var room
var current := ""
var flags := {}
var seen := {}
var survey := {}
var pins := {}
var found := ""
var high := true
var bound := "nave"
var mode := "play"
var notice := ""
var notice_time := 0.0
var intro := 0.0
var transition := 0.0
var fade := 0.0
var destination := ""
var ride := false
var foot := Vector2.ZERO
var track := Vector2.ZERO
var use_pad := false
const Opponent = preload("opponent.gd")
const TrialOpponent = preload("watch_trial.gd")
const Encounters = preload("encounters.gd")
const Effects = preload("effects.gd")
var fx
var foes: Array = []
var fallen := {}
var boss
var brass := 0
var freeze := 0.0
var shake := 0.0
var clean_view := false
var cleared := ""

const Gear = preload("arsenal.gd")
const Chronicle = preload("chronicle.gd")
var save_path := Chronicle.SAVE
var resume_data := {}
var items := ["blade"]
var gear := {"weapon":"blade","armor":"","relic":""}
var attributes := [0,0,0,0,0,0]
var skills := []
var zoom := 1.0
var pan := Vector2.ZERO
var page := 0
var cursor := 0
var selected := "B1"
var from_font := false
var previous := "title"
var settings := [true,true,true]
var victory_delay := 0.0
var save_failed := false
var closing_menu := false

func level() -> int:
	var result := 1
	for value in attributes:
		result += int(value)
	return result

func price() -> int:
	return 45+(level()-1)*20

func points() -> int:
	var amount := level()-1+int(flags.has("court_point"))
	for id in skills:
		amount -= Gear.cost(id)
	return amount

func save_now() -> void:
	save_failed = protected_slot or not Chronicle.write(save_path,self)
	if not save_failed and not save_path.is_empty():
		resume_data = Chronicle.load_slot(save_path)
		occupied = true
		recovered = false

func checkpoint_name() -> String:
	if bound=="lot47": return "Lot 47’s cell"
	if bound=="witness": return "the Witness Seal"
	return District.ROOMS[bound].name

func respawn(returning:=false) -> void:
	hero.rest()
	if bound in ["lot47","witness"]:
		enter("intake",bound)
		if returning and bound=="witness": intake.returned()
	else:
		enter(bound,"font")

func begin(resume: bool) -> void:
	from_font = false
	selected = "B1"
	zoom = 1.0
	if protected_slot: return
	var snap := resume_data.duplicate(true) if resume else {}
	if physical and not resume:
		snap = {"items":[],"gear":{"weapon":"","armor":"","relic":""},"flags":{"intake.lot":true},"bound":"lot47"}
		var args := OS.get_cmdline_user_args()
		var archive := has_meta("count_lab") or (Chronicle.review_run() and ("--prior-intake" in args or has_meta("prior_intake")))
		for arg in args:
			if arg.begins_with("--count=") and "--trial" in args: archive = true
		if not archive: snap.flags["last.revision"] = 1
	found = ""
	save_failed = false
	items = snap.get("items",["blade"])
	gear = snap.get("gear",{"weapon":"blade","armor":"","relic":""})
	attributes = snap.get("attributes",[0,0,0,0,0,0])
	skills = snap.get("skills",[])
	flags = snap.get("flags",{})
	high = snap.get("high",true)
	brass = int(snap.get("brass",0))
	seen = snap.get("seen",{})
	survey = snap.get("survey",{})
	pins = snap.get("pins",{})
	bound = snap.get("bound","nave")
	fallen.clear()
	shake = 0
	freeze = 0
	cleared = ""
	victory_delay = 0
	hero.flask_capacity = int(snap.get("capacity",0)) if flags.has("intake.lot") else 3
	Gear.apply_build(self)
	respawn()
	if current=="intake" and not intake.last: sound.one("lock",null,-6,.89)
	if not resume:
		if physical: second.fixture()
		save_now()
		if not physical: say("Explore west for the Foundry Key")
	elif recovered: say("Recovered the previous save")

func award(key: String) -> void:
	if not items.has(key):
		items.append(key)
	say("Found   /   "+Gear.ITEMS[key][1])
	found = key
	sound.one("take")
	if key in ["plate","tine","shears","great"] and not victory_delay: orchestra.sting("relic")

func equip(key: String) -> void:
	if not items.has(key):
		return
	var entry: Array = Gear.ITEMS[key]
	var slot: String = entry[0]
	if slot=="key":
		say("Use at the eastern gate")
		return
	if slot=="use":
		if key=="tonic":
			if hero.flask_capacity==0:
				say("Find an Amber Vial first")
				return
			if hero.flasks==hero.flask_capacity:
				say("Flasks already full")
				return
			hero.flasks = hero.flask_capacity
		else:
			if hero.health==hero.max_hp:
				say("Already at full health")
				return
			hero.health = hero.max_hp
		items.erase(key)
		cursor = maxi(0,cursor-1)
		say("Used   /   "+entry[1])
	else:
		if slot=="weapon": sound.one("wood" if key=="cudgel" else "draw_sword",null,-3 if gear[slot]==key else 0,.78 if gear[slot]==key else 1.05)
		else: sound.one("plate" if key=="plate" else "mail")
		gear[slot] = "" if gear[slot]==key else key
		say(("Removed" if gear[slot]=="" else "Equipped")+"   /   "+entry[1])
	Gear.apply_build(self)
	save_now()

func increase(i: int) -> void:
	if not from_font:
		say("Rest at a font to level up")
	elif brass<price():
		say("Need %d more brass" % (price()-brass))
	else:
		brass -= price()
		attributes[i] += 1
		orchestra.sting("level")
		Gear.apply_build(self)
		hero.rest()
		say("LEVEL %d   /   %s +1    •    +1 point" % [level(),Gear.ATTRIBUTES[i]])
		save_now()

func invest(key: String) -> void:
	if not Gear.eligible(key,skills):
		say("Already lit or missing a connection")
	elif points()<Gear.cost(key):
		say("Earn points by leveling at a font")
	else:
		skills.append(key)
		sound.one("rose")
		orchestra.sting("skill")
		Gear.apply_build(self)
		save_now()
		say("Lit   /   "+Gear.NODES[key][0])

func refund() -> void:
	if from_font:
		skills.clear()
		Gear.apply_build(self)
		save_now()
		say("Rose Window reset   /   Points returned")
	else:
		say("Rest at a font to refund points")

func book(number: int, resting:=false) -> void:
	from_font = resting
	mode = "book"
	cursor = 0
	page = number
	pan = Vector2.ZERO
	zoom = 1.0
	hud.turn_page()

func _menus() -> void:
	if mode=="play" and intake and intake.busy() and not Input.is_action_just_pressed("quit_game"): return
	if mode!="play":
		hud.navigate()
	else:
		if Input.is_action_just_pressed("quit_game"):
			mode = "pause"
			cursor = 0
		elif Input.is_action_just_pressed("pages"):
			book(0)
		else:
			for i in 4:
				if Input.is_action_just_pressed(["pack","stats","rose","atlas"][i]):
					book(i)
					return

func _move_glass(dir: Vector2) -> void:
	var start: Vector2 = Gear.NODES[selected][2]
	var best := INF
	var next := selected
	for id in Gear.NODES:
		var diff: Vector2 = Gear.NODES[id][2]-start
		var dot := dir.normalized().dot(diff.normalized())
		if dot<0.51:
			continue
		var score := diff.length()/(dot*dot)
		if score<best:
			best = score
			next = id
	selected = next
	var focus: Vector2 = Gear.NODES[selected][2]*zoom
	pan = focus.clamp(Vector2(-166,-112),Vector2(166,112))-focus

func _populate() -> void:
	boss = null
	foes.clear()
	fx = Effects.new()
	hero.art.debug = false
	fx.game = self
	fx.z_index = 7
	room.add_child(fx)
	var list: Dictionary = Encounters.POPULATION.get(current,{})
	for key in list:
		var uid: String = current+"."+key
		if fallen.has(uid) or flags.has("boss."+uid):
			continue
		var foe = new_opponent()
		foe.setup(self,uid,list[key])
		room.add_child(foe)
		foes.append(foe)

func defeated(foe) -> void:
	if intake and foe==intake.watch:
		intake.defeated()
		return
	fallen[foe.uid] = true
	brass += foe.base[7]
	sound.one("coin",foe.global_position,-6)
	if foe.boss:
		flags["boss."+foe.uid] = true
		cleared = foe.kind
		boss = null
		fx.traps.clear()
		fx.shots.clear()
		award("shears" if cleared=="pell" else "tine")
		victory_delay = 1.05
		save_now()
	else:
		say("+%d brass" % foe.base[7])

func new_opponent():
	if hero.variant>0:
		return TrialOpponent.new()
	return Opponent.new()

func _ready() -> void:
	if save_path==Chronicle.SAVE and (Chronicle.review_run() or get_tree().current_scene!=self):
		save_path = ""
	second = preload("res://scripts/count/second.gd").new()
	second.g = self
	add_child(second)
	add_child(sound)
	add_child(orchestra)
	orchestra.bind(self)
	foley.game = self
	Controls.install()
	# The small deduplicated pages are shared by every instance and room.
	for kind in Opponent.TITLES:
		Opponent.Motion.read_sheet(kind,TrialOpponent.REELS if hero.variant>0 else Opponent.Motion.PATH)
	hero.game = self
	# Decode the layered opening rig before the first cinematic frame.
	if physical: preload("res://scripts/player/soldier/last_baton.gd").readback()
	# Warm weapon and vial rig metadata on the title rather than a timed attack.
	hero.art.rig.select(1,false,true)
	hero.art.rig.select(1,true)
	hero.art.rig.select(1)
	enter("nave","font")
	occupied = Chronicle.occupied(save_path)
	resume_data = Chronicle.load_slot(save_path)
	protected_slot = occupied and resume_data.is_empty()
	recovered = not resume_data.is_empty() and not Chronicle.primary_ok(save_path)
	mode = "title"
	cursor = 1 if resume_data.is_empty() else 0
	hud.bind(self)
	get_window().title = "Project Cathedral"+("  |  No saves" if save_path.is_empty() else "")

func _input(event: InputEvent) -> void:
	if (not physical or save_path.is_empty()) and mode=="play" and event is InputEventKey and event.keycode==KEY_F7 and event.pressed and not event.echo:
		fx.geometry = not fx.geometry
		hero.art.debug = fx.geometry
		for foe in foes:
			foe.art.queue_redraw()
	if (not physical or save_path.is_empty()) and mode=="play" and event is InputEventKey and event.keycode==KEY_K and event.pressed and not event.echo:
		clean_view = not clean_view
		shake = 0.0
		say("Combat effects off" if clean_view else "Combat effects on")
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>0.55):
		use_pad = true
	elif event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		use_pad = false

func _exit_tree() -> void:
	approach.release()

func _process(_dt: float) -> void:
	approach.update()
	hero.visible = mode not in ["title","confirm"] and not (mode=="settings" and previous=="title")
	orchestra.follow(visible and hero.visible and mode!="credits" and not (mode=="book" and hud.return_to=="title"))

func playing() -> bool:
	return mode == "play" and freeze<=0 and not closing_menu

func say(message: String) -> void:
	found = ""
	notice = message
	notice_time = 2.5

func enter(place: String, anchor: String) -> bool:
	if not District.ROOMS.has(place) or not District.ROOMS[place].marks.has(anchor):
		return false
	second.unmount()
	sound.stop_spots()
	foley.reset()
	if room:
		remove_child(room)
		room.queue_free()
	intake = null
	current = place
	seen[current] = true
	room = Room.new()
	room.name = "Room"
	room.build(self,place)
	add_child(room)
	if hud.prefs: hud.prefs.apply_region(room.world)
	_populate()
	hero.place(room.marks[anchor]-Vector2(0,0.25))
	if place=="intake":
		intake = preload("res://scripts/intake/intake.gd").new()
		room.add_child(intake)
		intake.mount(self)
	hero.facing = 1 if hero.position.x < room.dim.x*0.55 else -1
	hero.get_node("Art").scale.x = hero.facing
	mode = "play"
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_bottom = int(room.dim.y)
	camera.limit_right = int(room.dim.x)
	$Sky.modulate = Color(room.spec.tint)
	intro = 0.0 if intake else 2.1
	notice_time = 0
	second.mount(anchor)
	if intake and intake.last:
		if intake.last.intro: mode = "collection"
		if anchor=="lot47" and not intake.has("subdued"):
			hero.facing = -1
			hero.art.scale.x = -1
	_track(0,true)
	approach.plan(self)
	return true

func blocked(key: String) -> String:
	if key=="intake" and current=="nave" and physical and not flags.has("intake.lot"): return ""
	if District.rule(current,key)=="intake.bridge" and not flags.has("intake.bridge"): return "Seat the bridge first"
	match District.rule(current,key):
		"gate":
			if not flags.has("gate"):
				return "Unlock with Foundry Key" if flags.has("loot.key") else "Locked   /   Key in Wax Market"
		"seal":
			if not flags.has("seal"):
				return "Cracked plaster   /   Strike"
		"high":
			if not high:
				return "Flooded   /   Ring bell to HIGH"
		"low":
			if high:
				return "Flooded   /   Ring bell to LOW"
		"lift":
			if not flags.has("lift"):
				return "Release lift brake" if current=="court" else "Brake in Countercourt"
	return ""

func prompt(key: String) -> String:
	if intake: return intake.prompt(key)
	if District.WING.has(current): return second.prompt(key)
	if key=="intake" and physical and not flags.has("intake.lot"): return "Read tag XLVII   ·   Prison landing"
	if key.is_empty():
		return ""
	if key == "font":
		return "Rest, level up & save"
	if key == "bell":
		return "Tide bell   /   Set " + ("LOW" if high else "HIGH")
	if key=="coat":
		return "Search the torn cloth"
	if not District.ROOMS.has(key):
		return "Open chest"
	var lock := blocked(key)
	if lock != "":
		return lock
	var lift := District.rule(current,key) == "lift"
	return ("Ride lift to " if lift else "Enter ") + District.ROOMS[key].name

func use(key: String) -> void:
	if key.is_empty():
		return
	if District.WING.has(current):
		second.use(key)
		return
	if intake and key!="nave":
		intake.use(key)
		return
	if hero.tuned: hero.interact_left = .18
	if key == "font":
		bound = current
		sound.one("font")
		orchestra.sting("rest")
		fallen.clear()
		var upgrade: bool = hero.flask_capacity==2 and flags.has("intake.vial")
		if upgrade:
			flags["intake.upgrade"] = true
			hero.flask_capacity = 3
		enter(current,"font")
		hero.rest()
		if bound=="court":
			flags.court_point = true
		book(1,true)
		say("Amber Vial expanded   ·   Three draughts" if upgrade else ("Font bound   /   Health and flasks restored" if hero.flask_capacity else "Font bound   /   Health restored"))
	elif key == "bell":
		sound.one("bell")
		high = not high
		say("HIGH   /   Lower culvert clear" if high else "LOW   /   Upper walk clear")
	elif not District.ROOMS.has(key):
		sound.one("chest",hero.global_position)
		flags["loot."+key] = true
		award(key)
	elif blocked(key) != "":
		var rule := District.rule(current,key)
		if rule=="gate" and flags.has("loot.key"):
			sound.one("lock")
			sound.one("gate")
			flags.gate = true
			say("East gate unlocked")
		elif rule=="lift" and current=="court":
			flags.lift = true
			say("Brake released   /   Loft lift available")
		else:
			sound.one("lock")
			say(blocked(key))
	else:
		if key=="intake" and current=="nave" and physical and not flags.has("intake.lot"):
			second.legacy()
		arrival = current
		hero._cancel()
		mode = "travel"
		destination = key
		ride = District.rule(current,key)=="lift"
		sound.one("gear" if ride else "door")
		transition = 1.25 if ride else 0.24
		foot = hero.position
	if mode!="travel":
		save_now()
	room.props.queue_redraw()

func break_seal() -> void:
	if current=="loft" and not flags.has("seal") and hero.position.distance_to(room.marks.cell)<69:
		sound.one("stonefall")
		orchestra.sting("secret")
		flags.seal = true
		save_now()
		room.props.queue_redraw()
		say("Plaster falls   /   A secret cell")

func _physics_process(delta: float) -> void:
	freeze = maxf(0,freeze-delta)
	shake = maxf(0,shake-delta)
	notice_time = maxf(0,notice_time-delta)
	intro = maxf(0,intro-delta)
	fade = maxf(0,fade-delta)
	if mode in ["travel","dead"]:
		transition -= delta
		if mode=="travel" and ride:
			hero.position.y = foot.y+(-1 if current=="court" else 1)*smoothstep(0.0,1.25,1.25-transition)*182
			_track(delta)
		if transition <= 0:
			if mode=="dead":
				fallen.clear()
				respawn(true)
			else:
				var first_visit := not seen.has(destination)
				enter(destination,current if arrival=="" else arrival)
				arrival = ""
				if first_visit and not District.WING.has(destination): orchestra.sting("region")
				fade = 0.16
				save_now()
		return
	if victory_delay>0 and playing():
		victory_delay -= delta
		if victory_delay<=0:
			mode = "victory"
			return
	if mode=="collection":
		intake.last.cinema(delta)
		return
	if mode=="cinema":
		second.cinema_step(delta)
		return
	var was_playing := mode=="play"
	_menus()
	if was_playing and mode!="play": hero.clear_intent()
	closing_menu = not was_playing and mode=="play"
	if not was_playing or not playing():
		return
	var sector := clampi(int(hero.position.x*6/room.dim.x),0,5)
	survey[current] = int(survey.get(current,0)) | (1 << sector)
	for pit in room.pits:
		if pit.has_point(hero.position):
			die()
			return
	if second.handle(delta):
		_track(delta)
		return
	if intake and intake.handle():
		_track(delta)
		return
	if victory_delay<=0 and Input.is_action_just_pressed("use") and hero.hurt<=0 and hero.rolling<=0 and hero.swing_time<=0 and hero.recovering<=0 and hero.healing<=0 and hero.charge<=0 and hero.fall_brace<=0:
		use(room.near(hero.position))
	_track(delta)

func die() -> void:
	hero._cancel()
	mode = "dead"
	transition = .96 if intake and intake.last and not intake.has("subdued") else 1.8

func _track(delta: float, snap := false) -> void:
	var half := Vector2(320,180) if DisplayServer.get_name()=="headless" else get_viewport_rect().size/2
	var target: Vector2 = hero.position-Vector2(0,94)
	if intake: target = intake.frame(target)
	if physical and settings[0] and not hud.prefs.values[4] and hero.has_method("drop_view"):
		target.y += hero.drop_view()
	var descending: bool = physical and hero.fall.active and hero.fall.distance>40
	if not descending and not snap and not hero.is_on_floor() and hero.ladder.is_empty() and mode=="play":
		target.y = clampf(track.y,hero.position.y-116,hero.position.y+52)
	target = target.clamp(half, (room.dim-half).max(half))
	track = target if snap else track.lerp(target,1-exp((-17 if descending else -10)*delta))
	camera.position = (track+Vector2(sin(shake*200),cos(shake*182))*shake*18*int(settings[0])).round()
	$Sky.position = ((track-half)*Vector2(0.84,0.83)).round()
