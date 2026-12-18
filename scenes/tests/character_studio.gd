extends Node

const Demo := preload("res://scenes/demo/pilgrimage.tscn")
const Actor := preload("res://scripts/player/soldier/fitting_actor.gd")
const Art := preload("res://scripts/player/soldier/soldier_art.gd")
const Kit := preload("res://scripts/player/soldier/regalia.gd")
const OldArt := preload("res://assets/sprites/keeper_art.gd")
const HEIGHTS := [48,56,64]
const ROOMS := ["Charcoal","Slate","Hollow Nave","Wax Market"]
const ZOOM := [1,2,4,8]

# Suppress the demo's save/title/inventory flow in the fitting room. The
# movement, encounters, traversal and physics still run in the actual rooms.
class TrialSession extends "res://scripts/demo/session.gd":
	func begin(resume: bool) -> void:
		# Use the district fixture and its full flask allowance for all ten slots.
		# A standalone studio must never borrow a campaign or write progress.
		if physical:
			resume_data = {}
			super.begin(true)
		else:
			super.begin(resume)

	func book(_number: int,resting:=false) -> void:
		if not resting:
			say("P   /   Return to fitting")

	func _menus() -> void:
		if mode=="victory":
			super._menus()
		elif mode=="play":
			for action in ["pack","pages","stats","atlas","rose","quit_game"]:
				if Input.is_action_just_pressed(action):
					get_parent().play()
					break

# Feed the existing, unmodified Phase 2 art its grounded idle contract.
class SeatedReference extends Node2D:
	const ROLL_TIME := 0.32
	var velocity := Vector2.ZERO
	var hurt := 0.0
	var rolling := 0.0
	var swing_time := 0.0
	var healing := 0.0
	var charge := 0.0
	var ladder := []
	var reach := 60
	var game
	var gear := {"weapon":"blade","armor":""}
	func is_on_floor() -> bool:
		return true
	func playing() -> bool:
		return true

@onready var overlay := $Study
@onready var panel := $Study/Panel
@onready var stage := $Study/Stage
var game
var actor
var kit := Kit.new()
var subjects: Array = []
var old
var mode := 0
var scale_index := 1
var zoom := 2
var background := 0
var facing := 1
var cursor := 0
var mixed := -1
var debug := false
var pins := false
var frozen := false
var phase := 0.0
var slow := false
var clip := "walk"
var names: Array[String] = []
var isolated := false
var pan := Vector2.ZERO
var testing := false
var help := false


func _ready() -> void:
	game = Demo.instantiate()
	game.set_script(TrialSession)
	game.save_path = ""
	actor = game.get_node("Knight")
	actor.set_script(Actor)
	add_child(game)
	game.begin(false)
	actor.art.kit = kit
	kit.revised = actor.variant>0
	kit.production = actor.art.rig.production
	actor.scale_body(scale_index)
	for tag in actor.art.rig.data.tags:
		names.append(tag[0])
	names.append_array(Art.Forms.EXTRA)
	for i in 5:
		var subject := Art.new()
		stage.add_child(subject)
		subjects.append(subject)
	old = SeatedReference.new()
	old.game = old
	var ink := OldArt.new()
	ink.position.y = -19
	old.add_child(ink)
	stage.add_child(old)
	_show_room()
	refresh()
	if "--vial" in OS.get_cmdline_user_args():
		focus()
		choose("drink")
	get_window().title = "Project Cathedral  |  Character Studio"

func _show_room() -> void:
	game.mode = "inspect"
	if background>=2:
		var next := "market" if background==3 else "nave"
		if game.current!=next:
			game.enter(next,"nave" if next=="market" else "font")
		game.mode = "inspect"
		actor.position = Vector2(1143 if next=="market" else 699,game.room.ground)
		game._track(0,true)
		for foe in game.foes:
			foe.visible = false
		game.fx.visible = false
	game.visible = background>=2
	game.hud.visible = false
	actor.art.visible = false

func play() -> void:
	testing = not testing
	overlay.get_node("Backdrop").visible = not testing
	stage.visible = not testing
	help = false
	if not testing:
		_show_room()
		refresh()
		return
	game.visible = true
	game.hud.visible = true
	actor.art.visible = true
	actor.bonus = Vector4i.ZERO
	game.begin(false)
	scale_index = 1
	actor.scale_body(scale_index)
	actor.apply_jewelry()
	actor.rest()
	actor.art.debug = debug
	actor.art.show_joints = pins
	if background==3:
		game.enter("market","nave")
	game.say("Studio    /    No saves    /    P returns")

func _process(dt: float) -> void:
	var offset := ((get_viewport().get_visible_rect().size-Vector2(640,360))*0.5).floor()
	overlay.offset = offset
	if not testing and not frozen and not help:
		var reference = subjects[1] if mode==2 else subjects[0]
		phase = fposmod(phase+dt*(250.0 if slow else 1000.0)/reference.total_ms,1.0)
		for node in subjects:
			if node.visible:
				node.seek(phase)
	if not testing and mode==1:
		var axis := Vector2(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)),
			int(Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_UP)))
		if axis.length_squared()>0:
			pan = (pan-axis*dt*220).clamp(Vector2(-287,-197),Vector2(287,197))
			_position_subject()
	panel.queue_redraw()

func _place(index: int,x: float,y: float,k: int,size_index: int,look: int) -> void:
	var node = subjects[index]
	node.visible = true
	node.rig.select(size_index)
	node.select_clip(clip if size_index==1 and mode!=2 else "idle")
	node.scale = Vector2(k*facing,k)
	node.position = Vector2(x,y).round()
	node.kit = kit if look<0 else Kit.new()
	if look>=0:
		node.kit.dress(look)
	elif size_index!=1 and kit.production:
		# The historical 48/64 silhouettes have no Lot 47 or later weapon cels.
		# Keep the ten live selections intact when inspecting old proportions.
		node.kit = Kit.new()
		node.kit.selected = kit.selected.duplicate()
		for i in 5:
			if node.kit.selected[i]==3: node.kit.selected[i] = 0
		if node.kit.selected[5]>3: node.kit.selected[5] = 0
	node.ink_shadow = true
	node.isolate = -1
	node.debug = debug
	node.show_joints = pins
	node.playing = false
	node.seek(phase)

func lineup_scale() -> int:
	return 3 if clip in ["idle","step","walk","run"] else 2

func _position_subject() -> void:
	var k: int = ZOOM[zoom]
	var y: float = 180+HEIGHTS[scale_index]*k*0.5
	if k==4:
		y = [278,288,310][scale_index]
	if k==1 and background>=2:
		y = 280
	var x := 217.0-facing*minf(16*k,61)
	if clip=="plunge" and k==2:
		y = 188
	if clip in Art.ATTACKS and k==4:
		x = 218-facing*124
	subjects[0].position = (Vector2(x,y)+pan).round()
	overlay.get_node("Backdrop").queue_redraw()

func refresh() -> void:
	if testing:
		actor.art.debug = debug
		actor.art.show_joints = pins
		actor.apply_jewelry()
		return
	for node in subjects:
		node.visible = false
	old.visible = false
	if mode==0:
		for i in 3:
			var x: int = [64,254,462][i] if facing>0 else [143,350,574][i]
			var y := (269 if scale_index==2 else 254) if background<2 else 280
			if lineup_scale()==2:
				x = [123,279,442][i] if facing>0 else [517,361,198][i]
				if clip not in ["charge","heavy","roll"]:
					x = [81,260,452][i] if facing>0 else [559,380,188][i]
				if clip=="plunge":
					y = 180
			_place(i,x,y,lineup_scale(),scale_index,i)
	elif mode==1:
		_place(0,0,0,ZOOM[zoom],scale_index,-1)
		_position_subject()
		if isolated:
			subjects[0].isolate = cursor
			subjects[0].ink_shadow = false
	elif mode==2:
		old.visible = true
		old.position = Vector2(76,280)
		old.scale.x = facing
		for i in 3:
			_place(i,223+i*151,280,1,i,-1)
	elif mode==3:
		for i in 5:
			var x := 48+i*126
			_place(i,x+(22 if facing<0 else 0),280 if background>=2 else 229,1,scale_index,i+3)
	overlay.get_node("Backdrop").queue_redraw()
	panel.queue_redraw()

func focus() -> void:
	mode = 1
	pan = Vector2.ZERO

func choose(id: String) -> void:
	clip = id
	scale_index = 1
	phase = 0
	frozen = false
	if mode==2:
		focus()
	if mode==1 and (clip in Art.ATTACKS or clip in ["charge","roll"]) and zoom>1:
		zoom = 1
	refresh()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: int = event.keycode
	if key==KEY_F8 and not testing and kit.production:
		var rehearsal = load("res://scenes/tests/veyr_motion.tscn").instantiate()
		rehearsal.host = self
		set_process(false)
		set_process_input(false)
		add_child(rehearsal)
		return
	if key==KEY_P:
		play()
		return
	if key==KEY_G:
		debug = not debug
		pins = debug
	elif key==KEY_J:
		pins = not pins
	elif key in [KEY_1,KEY_2,KEY_3]:
		kit.dress(key-KEY_1)
		mixed = -1
		isolated = false
		if not testing:
			focus()
	elif kit.production and key in [KEY_4,KEY_5]:
		kit.prisoner(key==KEY_5)
		mixed = -1
		isolated = false
		if not testing:
			focus()
			choose("idle")
			return
	elif testing:
		return
	elif key==KEY_F1 or (help and key==KEY_ESCAPE):
		help = not help
	elif help:
		return
	elif key==KEY_TAB:
		mode = (mode+1)%4
		if mode==2:
			clip = "idle"
			phase = 0
		isolated = false
		pan = Vector2.ZERO
	elif key==KEY_B:
		background = (background+1)%4
		_show_room()
	elif key==KEY_F:
		facing *= -1
	elif key in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:
		scale_index = posmod(scale_index+(-1 if key==KEY_BRACKETLEFT else 1),3)
		clip = "idle"
		phase = 0
	elif key==KEY_Z:
		if mode==1:
			zoom = (zoom+1)%4
		focus()
	elif key in [KEY_W,KEY_S]:
		cursor = posmod(cursor+(1 if key==KEY_S else -1),10)
		if mode!=1:
			focus()
	elif key in [KEY_A,KEY_D,KEY_SPACE]:
		if key==KEY_SPACE:
			kit.toggle(cursor)
		else:
			kit.cycle(cursor,1 if key==KEY_D else -1)
		if mode!=1:
			focus()
	elif key==KEY_X:
		isolated = not isolated
		focus()
	elif key==KEY_M:
		mixed = (mixed+1)%5
		kit.dress(mixed+3)
		isolated = false
		focus()
	elif key==KEY_L:
		frozen = not frozen
	elif key==KEY_T:
		slow = not slow
	elif key in [KEY_COMMA,KEY_PERIOD]:
		choose(names[posmod(names.find(clip)+(-1 if key==KEY_COMMA else 1),names.size())])
		return
	elif key==KEY_N:
		var ref = subjects[0]
		var count: int = ref.last_pose-ref.first_pose+1
		var step := -1 if event.shift_pressed else 1
		phase = ref.phase_at(ref.first_pose+posmod(ref.pose-ref.first_pose+step,count))
		frozen = true
	elif key==KEY_V:
		focus()
		choose("cross")
		zoom = 2
		phase = 0.47
		frozen = true
		debug = true
	elif key==KEY_HOME:
		pan = Vector2.ZERO
	else:
		return
	refresh()
