extends SceneTree
# Disposable encounter fixture. Simulate input through the normal physics loop.
const Booth := preload("res://scenes/tests/enemy_studio.tscn")
const Vesper := preload("res://ui/vesper.gd")
var s
var g
var p
var caption
var line := ""
var events := {}
var reel := ""

func _initialize() -> void:
	run.call_deferred()

func draw_title() -> void:
	caption.box(0,335,640,25,Color("090b16eb"))
	caption.text_at("THE HELD SEA",13,352,10,caption.GOLD,-1)
	caption.text_at(line,626,352,11,caption.IV,1,505)

func wait(n: int) -> void:
	for i in n:
		caption.queue_redraw()
		await RenderingServer.frame_post_draw

func key(action: String,n: int) -> void:
	Input.action_press(action)
	await wait(n)
	Input.action_release(action)

func travel(id: String,x: int) -> void:
	g.enter(id,g.District.ROOMS[id].marks.keys()[0])
	for f in g.foes:
		f.set_physics_process(false)
		f.queue_free()
	g.foes.clear()
	p.place(Vector2(x,g.room.ground-.25))
	p.rest()
	p.inspect_safe = true
	g._track(0,true)
	g.intro = 0
	g.notice_time = 0

func passage() -> void:
	travel("market",243)
	g.room.world.set_profile("Storm",true)
	g.room.world.next_storm = 1.5
	line = "Wax Market    /    Open rain on wet stone"
	await wait(51)
	await key("move_right",46)
	line = "Under the apothecary canopy    /    Rain moves to the roof"
	await key("move_right",12)
	await wait(64)
	print("Covered ",g.room.world.shelter," at ",p.position.x)
	line = "Out from shelter    /    Market stalls and runoff"
	await key("move_right",62)
	await wait(22)
	travel("market",531)
	p.place(Vector2(496,353.8))
	line = "Wooden market scaffold    /    Damp cobbles below"
	await wait(9)
	Input.action_press("step")
	await key("move_left",36)
	Input.action_release("step")
	await wait(27)
	travel("court",890)
	line = "Countercourt    /    Grass, soil and the fountain"
	await wait(6)
	await key("move_right",59)
	await wait(10)
	travel("sump",980)
	line = "Sump Stairs    /    High tide, boots and falling water"
	await wait(12)
	await key("move_right",24)
	await key("jump",2)
	await wait(35)
	g.high = false
	line = "Tide bell    /    Water recedes"
	g.sound.one("bell")
	await key("move_left",42)
	await wait(26)

func duel() -> void:
	s.encounter("sentinel","market",365,414)
	s.foe.move = "cut"
	s.foe.change_state("recover",1.2)
	line = "Steel    /    Blade acceleration, contact and armor"
	await wait(10)
	await key("attack",2)
	await wait(11)
	await key("attack",2)
	await wait(30)
	p.inspect_safe = false
	p.invulnerable = 0
	line = "Wound    /    Controlled damage in the no-save fixture"
	p.hit(32,-1)
	await wait(32)
	s.foe.change_state("recover",3.5)
	line = "Amber Vial    /    Recovery on frame 14"
	await key("drink",2)
	await wait(57)
	line = "Death    /    Mortal blow and return to the font"
	p.invulnerable = 0
	p.hit(999,-1)
	await wait(109)

func roster() -> void:
	for kind in ["sentinel","archer","guardian","penitent","halberdier","sister","hound","wraith"]:
		s.encounter(kind,"market",370,545 if kind in ["archer","sister","wraith"] else 444)
		line = g.Opponent.TITLES[kind]+"    /    Warning and attack"
		await wait(9)
		s.foe._plan()
		await wait(51)
		# Let the warning voice finish before demonstrating the injury.
		for i in 45:
			if not s.foe.intangible() and not g.sound.cooldowns.has("Enemy vocals"): break
			await wait(1)
		line = g.Opponent.TITLES[kind]+"    /    Hurt and fall"
		s.foe.receive(5,.1)
		await wait(20)
		s.foe.receive(999,5)
		await wait(46)
		for suffix in ["_warn","_pain","_death"]: assert(events.has(kind+suffix),kind+suffix)

func boss_fight(kind: String) -> void:
	var pell := kind=="pell"
	s.encounter(kind,"kiln" if pell else "weir",380,618)
	var boss = s.foe
	var title := "The Executioner's Liturgy" if pell else "A Crown Beneath the Water"
	boss._engage()
	line = title+"    /    Introduction"
	await wait(180)
	line = title+"    /    Phase I"
	await wait(94)
	boss.receive(ceili(boss.maximum*.57),.2)
	line = title+"    /    Crossing half health"
	await wait(68)
	print(kind," phase ",boss.phase," music ",g.orchestra.target)
	line = title+"    /    Phase II"
	await wait(141)
	boss.receive(99999,.3)
	line = "The Broken Seal    /    Victory"
	await wait(130)

func run() -> void:
	s = Booth.instantiate()
	root.add_child(s)
	s.set_process(false)
	s.set_process_input(false)
	s.guide.visible = false
	g = s.game
	p = g.hero
	g.visible = true
	p.art.visible = true
	g.hud.visible = true
	var layer := CanvasLayer.new()
	layer.layer = 75
	root.add_child(layer)
	caption = Vesper.new()
	layer.add_child(caption)
	caption.draw.connect(draw_title)
	g.sound.started.connect(func(event,_voice): events[event] = events.get(event,0)+1)
	reel = OS.get_cmdline_user_args()[-1]
	assert(g.save_path=="" and g.hud.prefs.path=="")
	match reel:
		"passage": await passage()
		"combat": await duel()
		"roster": await roster()
		"pell","antler": await boss_fight(reel)
	print("Captured ",reel," ",events)
	preload("res://scripts/audio/sound_stage.gd").close_session(self)
