extends Node
const Demo := preload("res://scenes/demo/pilgrimage.tscn")
const Vesper := preload("res://ui/vesper.gd")
const ROOMS := ["nave","market","loft","cell","sump","court","kiln","weir"]
const SPOTS := [652,579,652,390,1050,755,445,640]
const OPTIONS := ["rain_scale","wind_scale","fog_scale","water_speed","light","density"]
const NAMES := ["Rain","Wind","Fog","Water","Light","Particles"]
class Visit extends "res://scripts/demo/session.gd":
	func _menus() -> void: pass
	func use(_key: String) -> void: pass

@onready var ui := $Guide/Overlay
var game
var world
var selected := 0
var index := 1
var silent := false
var show_panel := true
var compare := false
var solo := false
var joinery

func _ready() -> void:
	ui.set_script(Vesper)
	ui._ready()
	ui.draw.connect(display)
	game = Demo.instantiate()
	game.set_script(Visit)
	game.save_path = ""
	add_child(game)
	game.begin(game.physical)
	game.hud.visible = false
	visit(index)
	get_window().title = "Project Cathedral  |  Environment Studio"

func visit(i: int) -> void:
	index = posmod(i,ROOMS.size())
	var id: String = ROOMS[index]
	game.enter(id,game.District.ROOMS[id].marks.keys()[0])
	game.hero.inspect_safe = true
	game.hero.place(Vector2(SPOTS[index],game.room.ground-.2))
	game._track(0,true)
	for foe in game.foes:
		foe.set_physics_process(false)
		foe.visible = false
	game.foes.clear()
	game.boss = null
	game.intro = 0
	world = game.room.world
	world.guided = true
	compare = false

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed: return
	var code: int = event.keycode
	if event.echo and code not in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT]: return
	if code==KEY_J or (joinery and code==KEY_ESCAPE):
		if joinery:
			game.process_mode = joinery.restore
			joinery = null
		else:
			joinery = load("res://scenes/tests/veyr_joinery.gd").new()
			joinery.restore = game.process_mode
			game.process_mode = Node.PROCESS_MODE_DISABLED
		get_viewport().set_input_as_handled()
		return
	if joinery:
		joinery.key(code)
		get_viewport().set_input_as_handled()
		return
	if code>=KEY_1 and code<=KEY_8:
		visit(code-KEY_1)
		return
	match code:
		KEY_ESCAPE: preload("res://scripts/audio/sound_stage.gd").close_session(get_tree())
		KEY_TAB: show_panel = not show_panel
		KEY_PAGEUP: visit(index-1)
		KEY_PAGEDOWN: visit(index+1)
		KEY_Z:
			var options: Array = world.PROFILES.keys()
			world.set_profile(options[(options.find(world.weather)+1)%options.size()])
			world.next_storm = 1.8
		KEY_C: selected = (selected+1)%OPTIONS.size()
		KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
			var k: String = OPTIONS[selected]
			world.set(k,clampf(world.get(k)+(.1 if code==KEY_BRACKETRIGHT else -.1),0,2))
		KEY_B:
			compare = not compare
			world.enabled = not compare
			world.queue_redraw()
		KEY_P: world.parallax = not world.parallax
		KEY_L: world.calm = not world.calm
		KEY_H: game.high = not game.high
		KEY_G: world.direction *= -1
		KEY_O:
			solo = not solo
			game.sound.solo = "Ambience" if solo else ""
			game.sound.mix_levels(.7,.55,.8)
		KEY_M:
			silent = not silent
			game.sound.muted.Music = silent
			game.sound.mix_levels(.7,.55,.8)

func _process(dt: float) -> void:
	if joinery: joinery.tick(dt)
	if game.room.world!=world: world = game.room.world
	ui.queue_redraw()

func display() -> void:
	if joinery:
		joinery.draw(ui)
		return
	if not show_panel or not is_instance_valid(world): return
	ui.panel(8,7,218,94)
	ui.text_at("ENVIRONMENT   /   %02d"%[index+1],21,27,10,ui.GOLD,-1)
	ui.text_at(game.room.spec.name,20,48,16,ui.IV,-1,180,true)
	ui.text_at(world.weather+"   ·   "+("Covered" if world.shelter>.5 else "Open"),20,65,11,ui.TEAL,-1)
	ui.text_at("C   "+NAMES[selected]+"   [  %.1f  ]"%world.get(OPTIONS[selected]),20,84,11,ui.IV,-1)
	ui.box(0,317,640,43,Color("080a14ed"))
	ui.text_at("1–8  Rooms     A/D  Walk     Space  Jump     Z  Weather     G  Wind     H  Tide     L  Reduce lightning",320,334,11,ui.IV)
	ui.text_at("B  Effects "+("off" if compare else "on")+"    P  Parallax    O  Solo     M  Music     Tab  Hide    J  Joinery    Esc  Exit",320,350,11,ui.GOLD)
