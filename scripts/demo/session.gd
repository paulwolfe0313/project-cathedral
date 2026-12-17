extends Node2D

const District = preload("district.gd")
const Room = preload("room.gd")
const Controls = preload("controls.gd")
@onready var hero := $Knight
@onready var camera: Camera2D = $Camera
@onready var hud := $HUD/Display
var room
var current := ""
var flags := {}
var seen := {}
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
	save_failed = not Chronicle.write(save_path,self)
	if not save_failed and not save_path.is_empty():
		resume_data = Chronicle.load_slot(save_path)

func begin(resume: bool) -> void:
	from_font = false
	selected = "B1"
	zoom = 1.0
	var snap := resume_data.duplicate(true) if resume else {}
	items = snap.get("items",["blade"])
	gear = snap.get("gear",{"weapon":"blade","armor":"","relic":""})
	attributes = snap.get("attributes",[0,0,0,0,0,0])
	skills = snap.get("skills",[])
	flags = snap.get("flags",{})
	high = snap.get("high",true)
	brass = int(snap.get("brass",0))
	seen = snap.get("seen",{})
	bound = snap.get("bound","nave")
	fallen.clear()
	shake = 0
	freeze = 0
	cleared = ""
	victory_delay = 0
	Gear.apply_build(self)
	hero.rest()
	enter(bound,"font")
	if not resume:
		save_now()
		say("Explore west for the Foundry Key")

func award(key: String) -> void:
	if not items.has(key):
		items.append(key)
	say("Found   /   "+Gear.ITEMS[key][1])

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
			if hero.flasks==3:
				say("Flasks already full")
				return
			hero.flasks = 3
		else:
			if hero.health==hero.max_hp:
				say("Already at full health")
				return
			hero.health = hero.max_hp
		items.erase(key)
		cursor = maxi(0,cursor-1)
		say("Used   /   "+entry[1])
	else:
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

func _menus() -> void:
	var ok := Input.is_action_just_pressed("accept") or Input.is_action_just_pressed("use")
	var back := Input.is_action_just_pressed("cancel") or Input.is_action_just_pressed("quit_game")
	var x := int(Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right"))-int(Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left"))
	var y := int(Input.is_action_just_pressed("south") or Input.is_action_just_pressed("ui_down"))-int(Input.is_action_just_pressed("north") or Input.is_action_just_pressed("ui_up"))
	var tab := Input.is_action_just_pressed("pages") or Input.is_action_just_pressed("next_tab")
	if mode=="title":
		cursor = posmod(cursor+y,4)
		if resume_data.is_empty() and cursor==1:
			cursor = 2 if y>=0 else 0
		if ok:
			match cursor:
				0:
					if not resume_data.is_empty():
						mode = "confirm"
						cursor = 0
					else:
						begin(false)
				1: begin(true)
				2:
					previous = mode
					mode = "settings"
					cursor = 0
				3: get_tree().quit()
	elif mode=="confirm":
		cursor = posmod(cursor+y,2)
		if back or (ok and cursor==0):
			mode = "title"
			cursor = 1
		elif ok:
			begin(false)
	elif mode=="pause":
		cursor = posmod(cursor+y,7)
		if back:
			mode = "play"
		elif ok:
			match cursor:
				0: mode = "play"
				1,2,3,4: book(cursor-1)
				5:
					previous = mode
					mode = "settings"
					cursor = 0
				6:
					save_now()
					if not save_failed:
						cursor = 1
						enter("nave","font")
						mode = "title"
	elif mode=="settings":
		cursor = posmod(cursor+y,4)
		if back or (ok and cursor==3):
			mode = previous
			cursor = 0
		elif ok or x:
			if cursor<3:
				settings[cursor] = not settings[cursor]
	elif mode=="victory":
		if back or ok:
			mode = "play"
	elif mode=="book":
		if back or (page<4 and Input.is_action_just_pressed(["pack","stats","rose","atlas"][page])):
			mode = "play"
			from_font = false
			return
		if tab or Input.is_action_just_pressed("prev_tab"):
			book(posmod(page+(1 if tab else -1),5),from_font)
			return
		if page==0:
			cursor = posmod(cursor+y,items.size())
			if ok:
				equip(items[cursor])
		elif page==1:
			cursor = posmod(cursor+y,6)
			if ok:
				increase(cursor)
		elif page==2:
			if ok:
				invest(selected)
			if Input.is_action_just_pressed("reset_tree"):
				refund()
			if Input.is_action_just_pressed("power") or Input.is_key_pressed(KEY_EQUAL):
				zoom = minf(1.65,zoom+0.16)
			if Input.is_action_just_pressed("drink") or Input.is_key_pressed(KEY_MINUS):
				zoom = maxf(0.62,zoom-0.16)
			var stick := Vector2.ZERO
			for device in Input.get_connected_joypads():
				var value := Vector2(Input.get_joy_axis(device,JOY_AXIS_RIGHT_X),Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y))
				if value.length()>stick.length():
					stick = value
			if stick.length()>0.3:
				pan -= stick*3
			if Input.is_action_pressed("stride"):
				pan -= Input.get_vector("move_left","move_right","north","south")*3
			elif x or y:
				_move_glass(Vector2(x,y))
			pan = pan.clamp(Vector2(-155,-110),Vector2(155,110))
	elif mode=="play":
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
	var focus: Vector2 = (Gear.NODES[selected][2]+Vector2(0,30))*zoom
	pan = focus.clamp(Vector2(-132,-87),Vector2(132,87))-focus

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
		var foe := Opponent.new()
		foe.setup(self,uid,list[key])
		room.add_child(foe)
		foes.append(foe)

func defeated(foe) -> void:
	fallen[foe.uid] = true
	brass += foe.base[7]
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

func _ready() -> void:
	if "--trial" in OS.get_cmdline_user_args():
		save_path = ""
	Controls.install()
	# The small deduplicated pages are shared by every instance and room.
	for kind in Opponent.TITLES:
		Opponent.Motion.read_sheet(kind)
	hero.game = self
	enter("nave","font")
	resume_data = Chronicle.load_slot(save_path)
	mode = "title"
	cursor = 0 if resume_data.is_empty() else 1
	get_window().title = "Project Cathedral  |  The Held Sea"+("  |  No saves" if save_path.is_empty() else "")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode==KEY_F7 and event.pressed and not event.echo:
		fx.geometry = not fx.geometry
		hero.art.debug = fx.geometry
		for foe in foes:
			foe.art.queue_redraw()
	if event is InputEventKey and event.keycode==KEY_K and event.pressed and not event.echo:
		clean_view = not clean_view
		shake = 0.0
		say("Combat effects off" if clean_view else "Combat effects on")
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>0.55):
		use_pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		use_pad = false

func _process(_dt: float) -> void:
	hero.visible = mode not in ["title","confirm"] and not (mode=="settings" and previous=="title")

func playing() -> bool:
	return mode == "play" and freeze<=0 and not closing_menu

func say(message: String) -> void:
	notice = message
	notice_time = 2.5

func enter(place: String, anchor: String) -> bool:
	if not District.ROOMS.has(place) or not District.ROOMS[place].marks.has(anchor):
		return false
	if room:
		remove_child(room)
		room.queue_free()
	current = place
	seen[current] = true
	room = Room.new()
	room.name = "Room"
	room.build(self,place)
	add_child(room)
	_populate()
	hero.place(room.marks[anchor]-Vector2(0,0.25))
	hero.facing = 1 if hero.position.x < room.dim.x*0.55 else -1
	hero.get_node("Art").scale.x = hero.facing
	mode = "play"
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_bottom = int(room.dim.y)
	camera.limit_right = int(room.dim.x)
	$Sky.modulate = Color(room.spec.tint)
	intro = 2.1
	notice_time = 0
	_track(0,true)
	return true

func blocked(key: String) -> String:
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
	if key == "font":
		bound = current
		fallen.clear()
		enter(current,"font")
		hero.rest()
		if bound=="court":
			flags.court_point = true
		book(1,true)
		say("Font bound   /   Health and flasks restored")
	elif key == "bell":
		high = not high
		say("HIGH   /   Lower culvert clear" if high else "LOW   /   Upper walk clear")
	elif not District.ROOMS.has(key):
		flags["loot."+key] = true
		award(key)
	elif blocked(key) != "":
		var rule := District.rule(current,key)
		if rule=="gate" and flags.has("loot.key"):
			flags.gate = true
			say("East gate unlocked")
		elif rule=="lift" and current=="court":
			flags.lift = true
			say("Brake released   /   Loft lift available")
		else:
			say(blocked(key))
	else:
		hero.healing = 0
		mode = "travel"
		destination = key
		ride = District.rule(current,key)=="lift"
		transition = 1.25 if ride else 0.24
		foot = hero.position
	if mode!="travel":
		save_now()
	room.props.queue_redraw()

func break_seal() -> void:
	if current=="loft" and not flags.has("seal") and hero.position.distance_to(room.marks.cell)<69:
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
				hero.rest()
				enter(bound,"font")
			else:
				enter(destination,current)
				fade = 0.16
				save_now()
		return
	if victory_delay>0 and mode=="play":
		victory_delay -= delta
		if victory_delay<=0:
			mode = "victory"
			return
	var was_playing := mode=="play"
	_menus()
	closing_menu = not was_playing and mode=="play"
	if not was_playing or not playing():
		return
	for pit in room.pits:
		if pit.has_point(hero.position):
			die()
			return
	if victory_delay<=0 and Input.is_action_just_pressed("use") and hero.hurt<=0 and hero.rolling<=0:
		use(room.near(hero.position))
	_track(delta)

func die() -> void:
	hero._cancel()
	mode = "dead"
	transition = 1.8

func _track(delta: float, snap := false) -> void:
	var half := Vector2(320,180) if DisplayServer.get_name()=="headless" else get_viewport_rect().size/2
	var target: Vector2 = hero.position-Vector2(0,94)
	if not snap and not hero.is_on_floor() and hero.ladder.is_empty() and mode=="play":
		target.y = clampf(track.y,hero.position.y-116,hero.position.y+52)
	target = target.clamp(half, (room.dim-half).max(half))
	track = target if snap else track.lerp(target,1-exp(-10*delta))
	camera.position = (track+Vector2(sin(shake*200),cos(shake*182))*shake*18*int(settings[0])).round()
	$Sky.position = ((track-half)*Vector2(0.84,0.83)).round()
