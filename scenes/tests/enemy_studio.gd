extends Node

const Demo := preload("res://scenes/demo/pilgrimage.tscn")
const Foe := preload("res://scripts/demo/opponent.gd")
const Wanderer := preload("res://scripts/player/soldier/soldier_art.gd")
const ROOMS := ["","nave","market","loft","cell","sump","court","kiln","weir"]
const ANCHORS := ["","font","nave","nave","loft","court","font","court","sump"]
const AMBER := Color("f3c683")
const SEA := Color("90d6ce")
const TEXT := Color("c6ccd5")
const PANEL := Color("0c1019f6")

class Arena extends "res://scripts/demo/session.gd":
	func _menus() -> void:
		pass
	func use(_key: String) -> void:
		pass

@onready var guide := $Guide
@onready var stage: Node2D = $Guide/Stage
@onready var ui: Node2D = $Guide/Overlay
var game
var player
var foe
var reference
var names: Array = Foe.TITLES.keys()
var id := "sentinel"
var clip := "cut"
var facing := 1
var testing := false
var safe := true
var geometry := false
var effects := true
var compare := true
var paused := false
var slow := false
var zoom := 3
var backdrop := 0
var elapsed := 0.0
var room_id := "nave"

func _ready() -> void:
	game = Demo.instantiate()
	game.set_script(Arena)
	game.save_path = ""
	add_child(game)
	# Use an empty district fixture. Production New Game belongs to Pilgrimage.
	game.begin(game.physical)
	player = game.hero
	reference = Wanderer.new()
	reference.kit.dress(0)
	stage.add_child(reference)
	stage.draw.connect(_backcloth)
	ui.draw.connect(_overlay)
	get_window().title = "Project Cathedral  |  Enemy Studio"
	select(id)

func _clear_arena() -> void:
	for enemy in game.foes:
		enemy.queue_free()
	game.foes.clear()
	game.boss = null
	game.freeze = 0
	game.victory_delay = 0
	game.shake = 0
	game.clean_view = not effects
	game.fx.geometry = geometry
	game.fx.enabled = effects

func select(actor: String) -> void:
	testing = false
	drill = -1
	stage.visible = true
	id = actor
	if is_instance_valid(foe): foe.queue_free()
	game.enter(ROOMS[backdrop] if backdrop else "nave",ANCHORS[backdrop] if backdrop else "font")
	_clear_arena()
	game.mode = "inspect"
	game.visible = backdrop>0
	stage.queue_redraw()
	game.hud.visible = false
	game.fx.visible = false
	player.art.visible = false
	foe = game.new_opponent()
	foe.setup(game,"study",[id,0,-500,500])
	foe.set_physics_process(false)
	foe.collision_layer = 0
	foe.collision_mask = 0
	stage.add_child(foe)
	zoom = 1 if foe.boss else (2 if id in ["guardian","halberdier"] else 3)
	choose(foe.motion.data.moves[0])
	_layout()

func _layout() -> void:
	reference.scale = Vector2(zoom,zoom)
	reference.visible = compare
	reference.position = Vector2(118,265)
	foe.position = Vector2(382 if compare else 320,265)
	foe.scale = Vector2(zoom,zoom)
	foe.face = facing

func choose(tag: String) -> void:
	clip = tag
	elapsed = 0
	foe.motion.seek(clip,0)
	_preview()

func _preview() -> void:
	var m = foe.motion
	foe.state = "idle"
	foe.move = clip
	foe.time = elapsed*.001
	foe.home_y = foe.position.y
	foe.phase = 1
	foe.aim = foe.position+Vector2(facing*62,-22)
	foe.last_tip = foe.world_at(m.tip)
	if clip in m.data.moves:
		foe.state = "strike" if m.active else ("tell" if m.local<7 else "recover")
		foe.duration = 1
		foe.timer = 1-m.local/7.0
	foe.art.queue_redraw()

func encounter(actor: String,room: String,x: int,enemy_x: int) -> void:
	testing = true
	id = actor
	if stage.get_child_count()>1:
		stage.get_child(1).queue_free()
	stage.visible = false
	room_id = room
	game.visible = true
	game.hud.visible = true
	player.art.visible = true
	game.flags.clear()
	game.fallen.clear()
	game.enter(room,ANCHORS[ROOMS.find(room)])
	_clear_arena()
	player.place(Vector2(x,game.room.ground-.2))
	player.facing = 1 if x<enemy_x else -1
	player.rest()
	player.inspect_safe = safe
	foe = game.new_opponent()
	foe.setup(game,"trial."+actor,[actor,enemy_x,66,game.room.dim.x-66])
	game.room.add_child(foe)
	game.foes.append(foe)
	game.intro = 0
	game._track(0,true)

const Screen := preload("res://scripts/demo/cover.gd")
const DRILLS := ["Commitment   /   repeat light attacks","Patience   /   cut, roll, punish","Break   /   heavy then Q or R3","Cover   /   T fires test volley","Flight   /   screen rises after release","Buffer   /   mash one action"]
var drill := -1
var shutter
var screen_raised := false

func practice(which: int) -> void:
	drill = which
	safe = false
	screen_raised = false
	var actor: String = ["guardian","guardian","halberdier","archer","archer","guardian"][which]
	var gap: int = [62,62,33,218,218,74][which]
	encounter(actor,"market",363,363+gap)
	player.invulnerable = 0
	if which in [3,4]:
		shutter = Screen.new()
		shutter.mount(Vector2(443,game.room.ground+(-39 if which==3 else 44)),Vector2(14,78),"wood")
		game.room.add_child(shutter)
		if which==3:
			var deck := Screen.new()
			deck.mount(Vector2(362,game.room.ground-82),Vector2(89,7),"metal")
			game.room.add_child(deck)
			volley()

func volley() -> void:
	var mark := Vector2(363,game.room.ground-23)
	for at in [mark+Vector2(187,0),mark-Vector2(0,206)]:
		game.fx.arrow(at,mark,18)

func _physics_process(_delta: float) -> void:
	if testing and drill==4 and is_instance_valid(shutter) and not screen_raised and not game.fx.shots.is_empty():
		screen_raised = true
		shutter.position.y = game.room.ground-39

func reset() -> void:
	if drill>=0:
		practice(drill)
		return
	var room: String = {"pell":"kiln","antler":"weir"}.get(id,"nave")
	var d: int = {"pell":162,"antler":220,"sister":154,"archer":161,"wraith":119,
		"hound":81,"halberdier":94,"penitent":101}.get(id,116)
	encounter(id,room,390,390+d)

func _process(dt: float) -> void:
	ui.queue_redraw()
	if testing:
		if not is_instance_valid(foe) or game.current!=room_id:
			reset()
		return
	if not paused:
		var t: Dictionary = foe.motion.data.tags[clip]
		elapsed = fposmod(elapsed+dt*(250 if slow else 1000),float(t.ms))
		foe.motion.seek(clip,elapsed/t.ms)
		_preview()
	reference.playing = not paused

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode>=KEY_1 and e.keycode<=KEY_6:
		practice(e.keycode-KEY_1)
		return
	if testing and e.keycode==KEY_T and drill==3:
		volley()
		return
	match e.keycode:
		KEY_ESCAPE:
			if testing: select(id)
			else: get_tree().quit()
		KEY_P:
			if testing: select(id)
			else: reset()
		KEY_I:
			safe = not safe
			player.inspect_safe = safe
		KEY_R:
			if testing: reset()
			else: choose(clip)
		KEY_V:
			effects = not effects
			game.clean_view = not effects
			game.fx.enabled = effects
		KEY_G:
			geometry = not geometry
			game.fx.geometry = geometry
		_:
			if testing: return
			match e.keycode:
				KEY_LEFT,KEY_RIGHT:
					select(names[posmod(names.find(id)+(1 if e.keycode==KEY_RIGHT else -1),names.size())])
				KEY_UP,KEY_DOWN:
					var tags: Array = foe.motion.data.tags.keys()
					choose(tags[posmod(tags.find(clip)+(1 if e.keycode==KEY_DOWN else -1),tags.size())])
				KEY_SPACE: paused = not paused
				KEY_T: slow = not slow
				KEY_F: facing *= -1
				KEY_C: compare = not compare
				KEY_Z: zoom = zoom%4+1
				KEY_N:
					paused = true
					foe.motion.step(-1 if e.shift_pressed else 1)
					elapsed = foe.motion.data.tags[clip].times[foe.motion.local]
				KEY_B:
					backdrop = (backdrop+1)%ROOMS.size()
					var previous := clip
					select(id)
					choose(previous)
	if not testing:
		_layout()
		_preview()

func _label(x: int,y: int,value: String,tone: Color=TEXT,pixels: int=11) -> void:
	ui.draw_string(ThemeDB.fallback_font,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,tone)

func _backcloth() -> void:
	if backdrop!=0: return
	for row in 52:
		var glow := sin(PI*row/52.0)
		stage.draw_rect(Rect2(0,42+row*5,640,5),Color("191e2e").lerp(Color("3a4051"),glow))
	for x in range(20,621,30):
		stage.draw_line(Vector2(x,51),Vector2(x,266),Color("acb9db0c"))
	for y in range(55,266,14):
		stage.draw_line(Vector2(19,y),Vector2(621,y),Color("b5c9ef0b"))
		stage.draw_line(Vector2(12,y),Vector2(21,y),Color("b9b29865"))
		stage.draw_line(Vector2(618,y),Vector2(627,y),Color("b9b29865"))

func _overlay() -> void:
	if testing:
		if drill>=0:
			ui.draw_rect(Rect2(176,8,288,22),PANEL)
			_label(187,23,"%d  /  %s" % [drill+1,DRILLS[drill]],AMBER)
		ui.draw_rect(Rect2(75,337,490,21),PANEL)
		_label(85,351,"P  Return      R  Reset      G  Geometry      V  Effects      I  Invulnerable  %s" % ("ON" if safe else "OFF"),SEA)
		return
	var m = foe.motion
	var t: Dictionary = m.data.tags[clip]
	ui.draw_rect(Rect2(0,0,640,50),PANEL)
	ui.draw_rect(Rect2(0,286,640,74),PANEL)
	ui.draw_line(Vector2(27,266),Vector2(613,266),Color("938370"))
	_label(16,19,"C A T H E D R A L    /    ENEMY STUDIO",AMBER,11)
	_label(16,40,"%02d   %s" % [names.find(id)+1,Foe.TITLES[id]],TEXT,14)
	_label(362,19,"%s    /    %02d  of  %02d     ·    %d ms" % [clip.to_upper(),m.local+1,t.count,t.times[m.local+1]-t.times[m.local]],AMBER,12)
	_label(362,39,"%d×    %s    %s" % [zoom,"PAUSED" if paused else ("¼ SPEED" if slow else "1× SPEED"),"ACTIVE" if m.active else " "],SEA)
	if geometry:
		_label(14,65,"BLUE   body       MINT   hurt       GOLD   tip / origin       RED   active",SEA,10)
	if compare: _label(69,280,"WANDERER  /  56",TEXT,10)
	for i in t.count:
		var w: float = 608.0/t.count
		var live: bool = m.data.marks[t.start+i][8]
		ui.draw_rect(Rect2(16+i*w,291,w-2,4),AMBER if m.local==i else (Color("c6523f") if live else Color("3b455b")))
	_label(16,312,"← →  Enemy       ↑ ↓  Clip       Space  Pause       T  Speed       N / Shift N  Step       F  Face       Z  Zoom")
	_label(16,331,"G  Geometry       V  Effects       B  Background       C  Wanderer       I  Invulnerable   %s" % ("ON" if safe else "OFF"))
	_label(16,349,"1–6   Combat drills       P   Spar       R   Reset       Esc   Exit",AMBER)
