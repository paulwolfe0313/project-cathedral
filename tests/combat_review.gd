extends "res://tests/demo_harness.gd"

var review

func _initialize() -> void:
	run.call_deferred()

func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await wait_ticks(5)
	e.pressed = false
	Input.parse_input_event(e)
	await wait_ticks(2)

func capture(label: String) -> void:
	if DisplayServer.get_name()=="headless": return
	for i in 4: await RenderingServer.frame_post_draw
	var path := "res://reviews/held_sea/4d1/"+label+".png"
	if "--archive-4d4" in OS.get_cmdline_user_args(): path = "res://reviews/held_sea/4d4/regression/"+label+".png"
	check(root.get_texture().get_image().save_png(path)==OK,"captured "+label)

func run() -> void:
	review = load("res://scenes/tests/combat_review.tscn").instantiate()
	root.add_child(review)
	await wait_ticks(5)
	for i in [0,1,2,3]:
		await key(KEY_1+i)
		g = review.game
		p = g.hero
		check(review.waiting and p.variant==i and p.health==100 and not p.inspect_safe and p.invulnerable==0 and g.save_path=="" and g.hud.prefs.path=="","fresh unprotected reset "+str(i))
		await tap("move_right")
		await wait_ticks(4)
		check(g.playing() and p.position.x>365,"drill unpauses on movement")
	await key(KEY_BACKSPACE)
	await capture("drill")
	await key(KEY_K)
	await key(KEY_M)
	await key(KEY_F7)
	await key(KEY_BRACKETRIGHT)
	g = review.game
	check(g.gear.weapon=="knife" and g.hero.art.kit.selected[5]==4 and g.clean_view and g.hero.art.debug and g.sound.muted.Master,"retry keeps inspection settings and changes kit")
	await tap("roll")
	check(g.hero.rolling>0,"roll works as first input")
	await capture("roll_guide")
	await key(KEY_F7)
	await key(KEY_K)
	check(not g.hero.art.debug and not g.fx.geometry and not review.guides and g.fx.enabled and not g.clean_view,"live inspection toggles follow the session")
	await key(KEY_K)
	await key(KEY_F7)
	g.hero.invulnerable = 0
	g.hero.hit(200,-1,"strike")
	check(g.mode=="dead" and review.report.contains("HP"),"fatal hit reports the cause")
	await wait_ticks(119)
	g = review.game
	check(review.waiting and g.mode=="inspect" and g.current=="market" and g.gear.weapon=="knife" and g.hero.invulnerable==0 and g.hero.health==100 and review.child.foe.position.x-g.hero.position.x==175 and g.clean_view and g.hero.art.debug,"death retry restores the same unprotected drill")
	await key(KEY_PAGEDOWN)
	check(review.child.id=="penitent","next opponent")
	await key(KEY_J)
	g = review.game
	check(g.mode=="play" and g.hero.variant==3 and g.save_path=="" and g.hud.prefs.path=="" and g.current=="nave","candidate district")
	await capture("district")
	g.items.append("tine")
	g.equip("tine")
	await wait_ticks(3)
	g.book(0)
	await wait_ticks(20)
	check(g.hero.art.kit.selected[5]==5 and g.hud.book.preview.kit.selected[5]==5 and g.hud.book.preview.rig.revised,"Tine in game and journal")
	await capture("inventory")
	await key(KEY_U)
	await key(KEY_O)
	check(review.child.actor.variant==3 and review.child.kit.revised,"fitting room")
	await key(KEY_U)
	await key(KEY_Y)
	check(review.child.player.variant==3 and review.game.save_path=="","opponent studio")
	await key(KEY_U)
	check(review.waiting and review.game.mode=="inspect","fresh drill after studies")
	finish()
