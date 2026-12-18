extends "res://tests/demo_harness.gd"
# Staged entrance boundaries. Use the production player and real boss in every case.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args and "--count=wash" in args)
	await start()
	var d = g.second
	var frames := [1,105,243,354,426,549,679,753,854,906,970]
	for n in frames.size():
		g.flags.erase("count.introduced")
		g.enter("yard","ropewalk")
		g.hud.prefs.values[4] = n%2
		d.large = n%2==1
		g.clean_view = d.large
		g.sound.muted.Master = true
		p.health = 77
		p.flasks = 1
		p.stamina = 0
		p.exhausted = true
		var floor_at: Vector2 = p.position
		var actor = d.rusk
		set_button("attack",true)
		set_button("move_right",true)
		await wait_ticks(frames[n])
		check(d.intro and p.health==77 and p.flasks==1 and p.position.distance_to(floor_at)<1 and p.swing_time<=0,"motion and health locked at "+str(frames[n]))
		await tap("quit_game")
		var paused: float = d.elapsed
		await wait_ticks(14)
		check(d.paused and paused==d.elapsed and not actor.flying,"pause preserves beat")
		await tap("quit_game")
		set_button("attack",false)
		set_button("hush",true)
		for tick in 160:
			await physics_frame
			if not d.intro: break
		set_button("hush",false)
		check(g.mode=="play" and d.has("introduced") and not p.story_locked and p.can_dodge() and not actor.flying and g.camera.zoom==Vector2.ONE,"single safe handoff, stamina available")
		await wait_ticks(4)
		check(p.position.x>78 and p.health==77 and p.flasks==1 and p.swing_time<=0,"held movement and no leftover swing")
		set_button("move_right",false)
		await tap("hush")
		await wait_ticks(83)
		var opens := 0
		for e in actor.events:
			if e.event=="release" and e.move=="throw": opens += 1
		check(opens==1 and not d.intro,"one opener through repeated skip")
		g.hero.rest()
		g.enter("intake","witness")
		await wait_ticks(4)
	g.enter("yard","ropewalk")
	await wait_ticks(22)
	check(g.mode=="play" and not d.intro and d.replay,"no repeated speech")
	g.enter("intake","witness")
	await wait_ticks(11)
	check(not d.intro and not d.rusk and not p.story_locked and not d.downbeat,"cleanup on exit")
	for stone in [false,true]:
		g.skills = ["P4"] if stone else []
		g.Gear.apply_build(g)
		p.rest()
		g.enter("yard","ropewalk")
		var r = d.rusk
		for k in 170:
			set_button("roll",r.tick==68 and not d.intro)
			set_button("move_right",r.tick>=68 and r.tick<78)
			await physics_frame
		set_button("roll",false)
		set_button("move_right",false)
		check(p.health==p.max_hp and p.position.x>161 and not r.flying,"clean first dodge, Stone "+str(stone))
		g.enter("intake","witness")
		await wait_ticks(4)
	for late in [false,true]:
		p.rest()
		g.enter("yard","ropewalk")
		var r = d.rusk
		for k in 150:
			set_button("roll",late and r.tick==84)
			await physics_frame
		set_button("roll",false)
		var hit := -1
		for e in r.events:
			if e.event=="projectile_hit": hit = e.at
		check(p.health<p.max_hp and p.health>0 and hit>=60,"stationary or late input hit "+str(hit))
		g.enter("intake","witness")
		await wait_ticks(6)
	var previous := InputMap.action_get_events("use")
	InputMap.action_erase_events("use")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_J
	InputMap.action_add_event("use",key)
	g.use_pad = false
	check(d.Records.title(g,"use")=="J","remapped use glyph")
	InputMap.action_erase_events("use")
	for e in previous: InputMap.action_add_event("use",e)
	g.use_pad = true
	check(d.Records.title(g,"use")=="Y" and d.Records.title(g,"accept")=="A","controller glyphs")
	check(not g.save_failed and g.save_path=="","no persistent slot used")
	await finish()
