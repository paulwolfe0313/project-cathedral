extends "res://tests/demo_harness.gd"

const Trace := preload("res://scripts/demo/trajectory.gd")
const Booth := preload("res://scenes/tests/enemy_studio.tscn")
const Cover := preload("res://scripts/demo/cover.gd")
var s

func _initialize() -> void:
	run.call_deferred()

func free_space() -> void:
	p.place(Vector2(690,499.9))
	p.rest()
	p.facing = 1
	await wait_ticks(4)
	p.invulnerable = 0

func forms() -> void:
	for row in [["lll","thrust"],["llh","judgement"],["lh","rake"],["hl","reprise"],["hh","sundering"]]:
		await free_space()
		for letter in row[0]:
			await tap("attack" if letter=="l" else "power")
			await wait_ticks(3)
			while p.swing_time>.085: await physics_frame
		check(p.form==row[1] and p.art.clip==row[1] and p.stamina<77,row[0]+" branches to "+row[1])
	for heavy in [false,true]:
		await free_space()
		Input.action_press("stride")
		Input.action_press("move_right")
		await wait_ticks(14)
		var from: float = p.position.x
		await tap("power" if heavy else "attack")
		Input.action_release("move_right")
		Input.action_release("stride")
		await wait_ticks(14)
		check(p.form==("pierce" if heavy else "running_cut") and p.position.x>from+7,"traveling form "+p.form)
		await free_space()
		await tap("jump")
		await wait_ticks(8)
		await tap("power" if heavy else "attack")
		check(p.form==("plunge" if heavy else "air_cut"),"air action "+p.form)
		if heavy:
			await wait_ticks(25)
			check(p.recovering>0 and p.is_on_floor(),"plunge commits through landing")
	await free_space()
	await tap("roll")
	await wait_ticks(14)
	await tap("attack")
	await wait_ticks(6)
	check(p.form=="counter","buffered roll counter")
	await free_space()
	await tap("power")
	await wait_ticks(13)
	Input.action_press("move_left")
	await tap("roll")
	await tap("drink")
	Input.action_release("move_left")
	check(p.facing==1 and p.healing<=0 and p.rolling<=0 and p.invulnerable==0,"attack cannot cancel, heal, turn or grant immunity")
	p.hit(13,-1)
	await tap("attack")
	await wait_ticks(19)
	check(p.form=="" and p.swing_time==0 and p.queued=="","hurt clears and rejects intent")
	await free_space()
	p.stamina = 12
	p.recovery = .8
	await tap("attack")
	check(p.swing_time<=0 and p.stamina==12,"unaffordable attack refused")
	await free_space()
	for i in 15:
		await tap("attack")
		await wait_ticks(1)
	await wait_ticks(64)
	check(p.stamina>=0 and p.swing_time==0 and p.queued=="" and p.combo==3,"spam stops after a single buffered follow-up")
	await free_space()
	await tap("attack")
	await wait_ticks(9)
	await tap("attack")
	await tap("pack")
	await wait_ticks(4)
	check(g.mode=="book" and p.queued=="" and p.charge==0,"menu clears pending follow-up")
	await tap("cancel")
	await wait_ticks(25)
	check(p.combo==1 and p.swing_time==0,"return without leaked input")
	p.hit(999,1)
	await tap("attack")
	check(g.mode=="dead" and p.queued=="" and p.swing_time==0,"death refuses attack")

func cover() -> void:
	g.enter("market","nave")
	p.place(Vector2(506,479.9))
	p.inspect_safe = true
	var a := Vector2(500,316)
	var b := Vector2(500,440)
	check(not Trace.clear(g.room,a,b) and not Trace.clear(g.room,b,a),"one-way deck stops fire in both directions")
	check(Trace.clear(g.room,Vector2(565,319),Vector2(565,458)),"open edge stays open")
	check(not Trace.contact(g.room,a,PackedVector2Array([a,b]),Rect2(495,405,12,15),3),"melee cannot reach through floor")
	check(not Trace.clear(g.room,Vector2(764,454),Vector2(764,510)),"solid floor")
	var wall := Cover.new()
	wall.mount(Vector2(536,446),Vector2(1,63),"metal")
	g.room.add_child(wall)
	await wait_ticks(3)
	var hit := Trace.first(g,Vector2(580,453),Vector2(450,453))
	check(hit.get("surface")=="metal" and absf(hit.at.x-536.5)<.1,"nearest thin wall wins at high speed")
	hit = Trace.first(g,Vector2(450,453),Vector2(580,453))
	check(hit.has("actor"),"nearer actor wins before farther wall")
	for kind in ["fire","bolt","throw","needle","star","arrow"]:
		g.fx.launch(Vector2(580,453),Vector2(-14500,0),19,kind)
	await wait_ticks(3)
	check(wall.impacts==6,"physical and magic rounds cannot tunnel")
	var shield := Cover.new()
	shield.mount(Vector2(555,450),Vector2(2,47),"wood",1)
	g.room.add_child(shield)
	await wait_ticks(2)
	g.fx.launch(Vector2(582,450),Vector2(-12800,0),19,"bolt",true)
	await wait_ticks(4)
	check(not is_instance_valid(shield) and Trace.clear(g.room,Vector2(544,450),Vector2(575,450)),"friendly projectile breaks cover, next lane clears")
	g.enter("nave","font")
	var west := Vector2(1220,471)
	var east := Vector2(1292,471)
	check(not Trace.clear(g.room,west,east),"closed door stops a shot")
	g.flags.gate = true
	check(Trace.clear(g.room,west,east),"unlocked door passes a shot")
	g.enter("court","loft")
	g.flags.lift = true
	check(Trace.terrain(g.room,Vector2(714,455),Vector2(714,483)).get("surface")=="metal","lift deck blocks downward shots")

func drills() -> void:
	g.queue_free()
	await wait_ticks(3)
	s = Booth.instantiate()
	root.add_child(s)
	g = s.game
	p = g.hero
	s.practice(0)
	var guard = s.foe
	var braced := false
	var punished := false
	for i in 89:
		if i%5==0: Input.action_press("attack")
		if i%5==2: Input.action_release("attack")
		if guard.braced() and guard.hp<guard.maximum: braced = true
		if p.health<100: punished = true
		await physics_frame
	Input.action_release("attack")
	print("GUARD ",guard.hp," ",guard.state," ",p.health)
	check(braced and punished,"A weak repeated strikes fail to interrupt the mace")
	s.practice(1)
	guard = s.foe
	await wait_ticks(3)
	await tap("attack")
	await wait_ticks(41)
	await tap("roll")
	await wait_ticks(20)
	p.facing = -1
	var hp: int = guard.hp
	await tap("attack")
	await wait_ticks(15)
	print("EVADE ",guard.state," ",hp," -> ",guard.hp," HP ",p.health," dx ",guard.position.x-p.position.x)
	check(p.health==100 and guard.hp<hp and guard.state=="recover","B one cut, dodge and punish the missed slam")
	s.practice(2)
	await wait_ticks(4)
	await tap("power")
	await wait_ticks(37)
	var soldier = s.foe

	check(soldier.opening>0 and p.critical_target()==soldier,"C heavy breaks posture in range")
	await tap("critical")
	await wait_ticks(29)
	check(p.form=="mercy" and soldier.hp==0,"C deliberate critical lands on the marked target")
	s.practice(3)
	await wait_ticks(113)
	check(p.health==100 and s.shutter.impacts>0 and not g.fx.stuck.is_empty() and s.foe.cycle==0,"D cover blocks practice volley and archer holds fire")
	s.practice(4)
	await wait_ticks(113)
	check(p.health==100 and s.screen_raised and s.shutter.impacts>0,"E cover moves into a live arrow path")
	s.practice(5)
	for i in 64:
		await tap("attack")
		await wait_ticks(1)
	check(p.stamina>=0 and p.queued in ["","light"],"F rapid presses never overspend or stack")
	s.encounter("sentinel","market",370,402)
	s.foe.face = 1
	await wait_ticks(2)
	s.foe.memory = 0
	s.foe.state = "idle"
	s.foe.face = 1
	p.facing = 1
	check(p.critical_target()==s.foe,"unaware humanoid backstab")
	var block := Cover.new()
	block.mount(Vector2(386,449),Vector2(3,62),"stone")
	g.room.add_child(block)
	await wait_ticks(2)
	s.foe.face = 1
	s.foe.state = "idle"
	s.foe.memory = 0
	check(p.critical_target()==null,"wall prevents backstab")

func run() -> void:
	await start()
	check(g.save_path=="" and g.Chronicle.review_run(),"automated session is isolated")
	await forms()
	await cover()
	await drills()
	finish()
