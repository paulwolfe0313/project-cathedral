extends "res://tests/demo_harness.gd"

func _initialize() -> void:
	run.call_deferred()

func interact(x: float,y: float,steps:=52) -> void:
	p.place(Vector2(x,y-.2))
	await wait_ticks(4)
	await tap("use")
	await wait_ticks(steps)

func run() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	var entry = load("res://scenes/tests/ninth_intake.tscn").instantiate()
	root.add_child(entry)
	await wait_ticks(5)
	check(entry.save_path.is_empty() and entry.hud.prefs.path.is_empty() and entry.physical,"F6 entry isolates preferences and slot")
	entry.queue_free()
	await wait_ticks(5)
	await start()
	var i = g.intake
	check(g.current=="intake" and g.bound=="lot47" and g.physical,"production opening")
	check(p.variant==3 and absf(p.roll_duration-22.0/60)<.00001 and absf(p.buffer_seconds-.14)<.00001,"V4 clock and buffer")
	set_button("move_right",true)
	await wait_ticks(48)
	check(p.position.x<966 and not i.has("keys"),"bolt holds without interaction")
	set_button("move_right",false)
	await tap("roll")
	await wait_ticks(50)
	check(p.position.x<966,"cannot bypass bolt")
	await interact(933,302,82)
	check(g.second.has("drawer") and not i.has("keys"),"drawer pulled, door still bolted")
	await interact(933,302,55)
	check(g.second.has("keyring") and not i.has("keys"),"key ring held inside")
	await interact(933,302,52)
	check(i.has("keys") and not i.barriers.has("bolt"),"use removes door obstruction")
	await interact(711,302,2)
	check(i.words.speech=="tally","inspect relief")
	await tap("accept")
	check(i.words.sequence==2,"advance")
	await tap("hush")
	check(i.words.speech=="","skip")
	await tap("recall")
	check(i.words.speech=="tally","repeat")
	await interact(275,920)
	check(i.has("drawn") and g.high,"local wash water independent of city tide")
	for reduced in [false,true]:
		g.skills = ["P4"] if reduced else []
		g.Gear.apply_build(g)
		p.rest()
		p.place(Vector2(398,919.8))
		p.facing = 1
		await wait_ticks(4)
		p.invulnerable = 0
		var start_x: float = p.position.x
		Input.action_press("roll")
		var protection := 0
		var elapsed := 0
		var cost := 0.0
		for n in 32:
			await physics_frame
			if not n: Input.action_release("roll")
			if p.rolling>0:
				if elapsed==0: cost = p.max_sp-p.stamina
				elapsed+=1
			if p.invulnerable>0: protection+=1
		print("TRACE production roll ",elapsed," protected ",protection," stamina ",cost," distance ",p.position.x-start_x)
		check(elapsed==22 and protection==(14 if reduced else 17),"exposed and protected intervals")
		check(absf(p.position.x-start_x-102.5833)<.01 and p.velocity.x==0,"travel and no coast")
		check(cost==(17 if reduced else 24),"cost")
	g.skills = []
	g.Gear.apply_build(g)
	p.health = 27
	g.items.append("tonic")
	g.equip("tonic")
	check(p.flasks==0 and g.items.has("tonic"),"no flask via Sunwax")
	await interact(830,920,73)
	check(p.flasks==0 and p.health==100 and g.bound=="witness","first binding without vial")
	await interact(830,920,6)
	await tap("cancel")
	check(g.mode=="play" and g.hud.modal=="","cancel repeated binding")
	p.invulnerable = 0
	p.hit(200,1)
	await wait_ticks(180)
	check(g.current=="intake" and g.intake.has("drawn") and p.flasks==0 and p.health==100,"death keeps drain position and no free doses")
	i = g.intake
	await interact(478,920)
	check(i.has("vial") and p.flasks==2,"backtrack for vial")
	await interact(372,920)
	check(i.has("cudgel") and g.items.count("cudgel")==1 and i.near(p.position)!="cudgel","backtrack for weapon")
	await interact(831,920)
	check(g.hud.modal=="witness" and p.flasks==2,"second mark waits for explicit decision")
	await tap("cancel")
	for t in 1500:
		if i.watch.lower: break
		await physics_frame
	i.watch.receive(9999,999.0)
	await wait_ticks(24)
	check(i.has("dead") and not i.has("pass"),"pass available")
	await interact(1790,920)
	check(i.has("ledger"),"counting desk points west")
	await interact(99,920)
	check(i.has("wages") and g.brass==45 and i.near(p.position)!="wages","earned level cost at hidden drain")
	i.defeated()
	check(g.brass==45,"repeat death gives no reward")
	await interact(i.pass_pos.x,920)
	await interact(1528,302)
	await interact(1327,302,70)
	check(i.busy() and not i.has("bridge"),"movement does not mark completion")
	var slot = g.Chronicle.snapshot(g)
	check(g.Chronicle._valid(slot) and not slot.flags.has("intake.bridge"),"mid-chain snapshot before seated")
	await wait_ticks(112)
	check(i.has("bridge") and g.bound=="witness","completed deck")
	g.enter("nave","intake")
	check(g.room.marks.intake.x==550 and p.position.distance_to(g.room.marks.font)>45,"service door clear of patrol and font")
	g.use("font")
	g.use("font")
	check(p.flask_capacity==3 and g.flags.has("intake.upgrade") and p.flasks==3,"one expansion")
	g.mode = "play"
	g.enter("intake","nave")
	await interact(830,920,10)
	await tap("move_right")
	await tap("accept")
	await wait_ticks(49)
	check(g.bound=="witness" and p.flasks==3 and g.intake.watch==null,"rebind keeps earned upgrade and defeated watchman")
	slot = g.Chronicle.snapshot(g).duplicate(true)
	check(g.Chronicle._valid(slot),"valid upgraded wood build")
	slot.capacity = 2
	check(not g.Chronicle._valid(slot),"reject inconsistent vial")
	slot.capacity = 3
	slot.flags.erase("intake.pass")
	check(not g.Chronicle._valid(slot),"reject orphan bridge")
	for studio in ["character","enemy","environment","audio"]:
		var scene = load("res://scenes/tests/"+studio+"_studio.tscn").instantiate()
		root.add_child(scene)
		await wait_ticks(8)
		check(scene.is_node_ready() and (not "game" in scene or (scene.game.save_path=="" and scene.game.hud.prefs.path=="")),"production study "+studio)
		scene.queue_free()
		await wait_ticks(5)
	await finish()
