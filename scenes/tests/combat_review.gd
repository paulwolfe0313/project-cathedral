extends Node

const Trial := preload("res://scripts/player/trial_mode.gd")
const Pilgrimage := preload("res://scenes/demo/pilgrimage.tscn")
const Studio := preload("enemy_studio.tscn")
const Fitting := preload("character_studio.tscn")
const Audio := preload("res://scripts/audio/sound_stage.gd")
const ARMS := ["blade","knife","great","shears","tine",""]
const GOLD := Color("ffd592")
const MINT := Color("9de2d6")
const PAPER := Color("dddfe3")
const INK := Color("0a101aef")
enum { DRILL, DISTRICT, FITTING, WATCH }
var child
var game
var version := 3
var activity := DRILL
var weapon := 0
var opponent := 2
var effects := true
var guides := false
var waiting := false
var quiet := false
var help := true
var restarting := false
var released := false
var report := ""
var report_left := 0.0
@onready var ink := $Review/Ink

func _ready() -> void:
	ink.draw.connect(_overlay)
	for i in Trial.FLAGS.size():
		if Trial.FLAGS[i] in OS.get_cmdline_user_args(): version = i
	restart()

func restart() -> void:
	restarting = false
	report_left = 0
	ink.queue_redraw()
	if child:
		for player in child.find_children("*","AudioStreamPlayer",true,false):
			player.stop()
		for player in child.find_children("*","AudioStreamPlayer2D",true,false):
			player.stop()
		remove_child(child)
		child.queue_free()
	var scene: PackedScene = [Studio,Pilgrimage,Fitting,Studio][activity]
	child = scene.instantiate()
	child.set_meta(&"trial_variant",version)
	if activity==DISTRICT: child.save_path = ""
	add_child(child)
	game = child if activity==DISTRICT else child.game
	assert(game.save_path.is_empty() and game.hud.prefs.path.is_empty())
	waiting = activity==DRILL
	released = false
	if activity==DISTRICT:
		game.begin(false)
	elif activity==DRILL:
		# Own retries here. The studio's automatic reset uses its own room,
		# spacing and spawn protection, which would invalidate the comparison.
		child.set_process(false)
		child.set_process_input(false)
		child.guide.visible = false
		child.safe = false
		var kind: String = child.names[opponent]
		var arena: String = {"pell":"kiln","antler":"weir"}.get(kind,"market")
		game.gear.weapon = ARMS[weapon]
		game.Gear.apply_build(game)
		child.encounter(kind,arena,365,540)
		game.hero.invulnerable = 0
		game.notice_time = 0
		game.fade = 0
		game.mode = "inspect"
		game.hud.visible = false
		game.hero.injured.connect(_explain)
		game._track(0,true)
		game.clean_view = not effects
		game.fx.enabled = effects
		game.hero.art.debug = guides
		game.fx.geometry = guides
		game.sound.muted["Master"] = quiet
		game.sound.mix_levels(game.sound.levels.x,game.sound.levels.y,game.sound.levels.z)
	get_window().title = "Project Cathedral   /   %s   /   No saves   /   U returns to drill" % Trial.LABELS[version]

func _explain(source: String,amount: int) -> void:
	var p = game.hero
	var why := "No protection"
	if p.healing>0: why = "Drinking · after sip" if p.consumed else "Drinking · before sip"
	elif p.rolling>0: why = "Roll protection ended"
	elif p.swing_time>0: why = p.form.capitalize()+" · "+p.attack_phase()
	elif p.recovering>0: why = "Recovering from a miss" if p.missed else "Recovering"
	elif p.charge>0: why = "Charging"
	elif p.exhausted: why = "Exhausted"
	elif p.last_roll>0: why = "After roll"
	var move: String = child.foe.move if source==child.id else source
	report = "%s     −%d HP     /     %s" % [move.capitalize(),amount,why]
	report_left = 1.45

func _input(e: InputEvent) -> void:
	if restarting or not (e is InputEventKey and e.pressed and not e.echo): return
	if e.keycode==KEY_U:
		activity = DRILL
	elif activity!=DRILL:
		return
	else:
		match e.keycode:
			KEY_1,KEY_2,KEY_3,KEY_4: version = e.keycode-KEY_1
			KEY_BACKSPACE: pass
			KEY_PAGEUP,KEY_PAGEDOWN:
				opponent = posmod(opponent+(1 if e.keycode==KEY_PAGEDOWN else -1),child.names.size())
			KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
				weapon = posmod(weapon+(1 if e.keycode==KEY_BRACKETRIGHT else -1),ARMS.size())
			KEY_J: activity = DISTRICT
			KEY_O: activity = FITTING
			KEY_Y: activity = WATCH
			KEY_H:
				help = not help
				return
			KEY_M:
				quiet = not quiet
				game.sound.muted["Master"] = quiet
				game.sound.mix_levels(game.sound.levels.x,game.sound.levels.y,game.sound.levels.z)
				return
			KEY_F7:
				guides = not guides
				if waiting:
					game.hero.art.debug = guides
					game.fx.geometry = guides
				return
			KEY_K:
				effects = not effects
				game.clean_view = not effects
				game.fx.enabled = effects
				return
			KEY_ESCAPE:
				Audio.close_session(get_tree())
				return
			_: return
	restarting = true
	get_viewport().set_input_as_handled()
	restart.call_deferred()

func _physics_process(_delta: float) -> void:
	if activity!=DRILL or restarting: return
	if not is_instance_valid(child.foe) or game.current!=child.room_id or (game.mode=="dead" and game.transition<=_delta):
		restarting = true
		restart.call_deferred()
		return
	report_left = maxf(0,report_left-_delta)
	if waiting:
		if not game.hero.is_on_floor(): game.hero.apply_floor_snap()
		var input := false
		for key in ["move_left","move_right","roll","jump","attack","power","drink"]:
			input = input or Input.is_action_pressed(key)
		if not input: released = true
		if released and input:
			game.mode = "play"
			game.hud.visible = true
			waiting = false
	ink.queue_redraw()

func _label(x:int,y:int,line:String,color:Color=PAPER,size:=11) -> void:
	ink.draw_string(ThemeDB.fallback_font,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _panel(rect: Rect2) -> void:
	ink.draw_rect(rect,INK)
	ink.draw_rect(rect,Color("765742"),false,1)
	for x in [rect.position.x,rect.end.x]:
		for y in [rect.position.y,rect.end.y]:
			ink.draw_rect(Rect2(x-1,y-1,3,3),GOLD)

func _overlay() -> void:
	if activity!=DRILL or restarting: return
	var p = game.hero
	var f = child.foe
	if not is_instance_valid(f): return
	var name_text: String = "Bare hands" if ARMS[weapon]=="" else game.Gear.ITEMS[ARMS[weapon]][1]
	_panel(Rect2(188,5,264,37))
	_label(197,20,Trial.LABELS[version],GOLD)
	_label(300,20,name_text,MINT)
	_label(197,35,"Gap %d px    %s    %s" % [absi(roundi(p.position.x-f.position.x)), "Muted" if quiet else "Sound", "Clean" if not effects else "FX"],PAPER,10)
	if waiting:
		_panel(Rect2(92,68,456,90 if help else 31))
		_label(108,88,"%s    /    Move or attack to begin" % child.Foe.TITLES[child.id],GOLD,13)
		if help:
			_label(108,109,"1  Original      2  New poses      3  Long roll      4  Short roll",MINT)
			_label(108,128,"[ ]  Weapon     PgUp / PgDn  Foe      K  Effects      M  Sound      F7  Guides")
			_label(108,147,"J  District      O  Character Studio      Y  Enemy Studio      U  Return")
	if help:
		_panel(Rect2(100,338,440,19))
		_label(111,352,"1–4  Compare       Backspace  Retry       [ ]  Weapon       H  Hide       Esc  Exit",MINT)
		if report_left>0:
			_panel(Rect2(180,68,280,22))
			_label(192,83,report,Color("ffb697"))
	if guides and not waiting:
		ink.draw_rect(Rect2(184,44,272,19),INK)
		var phase: String = p.attack_phase()
		if p.rolling>0: phase = "%d ms left" % roundi(1000*p.rolling)
		_label(193,57,"%s    %s    %s    %s" % [p.art.clip,phase,"SAFE" if p.invulnerable>0 else "OPEN",p.queued],GOLD)
