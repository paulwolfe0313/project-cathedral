extends "res://tests/demo_harness.gd"
# Production actions, injected buttons. No controller or personal slot required.
func _initialize() -> void:
	run.call_deferred()

func button(index: JoyButton,hold:=3) -> void:
	for down in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await wait_ticks(hold if down else 3)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	g.second._input(event)
	await wait_ticks(3)

func capture(id: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png("res://reviews/held_sea/4d4/"+id+".png")==OK,"exposed "+id)

func run() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	await start()
	var w = g.intake.words
	var c = g.second
	g.sound.muted.Master = true
	g.settings[2] = false
	await tap("recall")
	check(w.speech=="" and not c.has("heard.first.1"),"no unreached line via recall")
	await wait_ticks(3650)
	check(g.intake.slack==1 and g.room.near(p.position)=="drawer" and g.intake.barriers.has("bolt"),"minute later still wedged")
	await button(JOY_BUTTON_Y)
	await wait_ticks(19)
	await button(JOY_BUTTON_START)
	var saved: float = g.intake.phase
	await wait_ticks(26)
	check(g.mode=="pause" and g.intake.phase==saved,"paused during pull")
	await button(JOY_BUTTON_B)
	await wait_ticks(76)
	check(c.has("drawer") and not c.has("keyring") and g.intake.barriers.has("bolt"),"pad Y pull only")
	await button(JOY_BUTTON_DPAD_LEFT)
	await button(JOY_BUTTON_DPAD_RIGHT)
	check(g.use_pad and w.speech=="first","distant recall on pad")
	await key(KEY_L)
	await key(KEY_P)
	g.hud.prefs.values[5] = 1
	await capture("quiet_pad")
	await button(JOY_BUTTON_Y)
	await wait_ticks(65)
	await button(JOY_BUTTON_Y)
	await wait_ticks(71)
	check(g.intake.has("keys") and c.has("keyring"),"two deliberate uses")
	w.read("tally")
	await button(JOY_BUTTON_A,32)
	check(w.sequence==2 and p.is_on_floor() and p.swing_time<=0,"held A advances once without jumping")
	check(c.has("heard.tally.2") and not c.has("heard.tally.3") and w.left>6,"heard only two, slower pacing")
	await capture("long_pad")
	await button(JOY_BUTTON_DPAD_LEFT)
	check(w.speech=="" and not c.has("heard.tally.3"),"skip never unlocks rest")
	await tap("atlas")
	await button(JOY_BUTTON_DPAD_RIGHT)
	check(g.hud.book.recording and g.mode=="book","field notes via pad")
	await capture("notes_pad")
	await button(JOY_BUTTON_B)
	g.enter("yard","ropewalk")
	await wait_ticks(160)
	c._pad_change(0,false)
	var stamp: float = c.elapsed
	await wait_ticks(14)
	check(c.paused and stamp==c.elapsed,"pad removal pauses the reveal")
	await button(JOY_BUTTON_START)
	await button(JOY_BUTTON_DPAD_LEFT,30)
	check(g.playing() and p.is_on_floor() and not p.story_locked and c.rusk.opener,"skip releases control without phantom jump")
	g.queue_free()
	await process_frame
	g = preload("res://scenes/tests/weigh_yard.tscn").instantiate()
	root.add_child(g)
	g.begin(false)
	await wait_ticks(25)
	check(g.save_path=="" and g.current=="yard" and g.second.rusk.opener,"F6 campaign in yard")
	await key(KEY_F3)
	await key(KEY_F4)
	await key(KEY_F2)
	await wait_ticks(22)
	check(g.second.rusk.call_enabled and not g.hero.drink_cancel_enabled,"both comparison switches survive retry")
	await key(KEY_F5)
	check(g.second.intro and not g.second.replay,"full reveal in lab")
	current_scene = g
	g.second.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(g.second.paused and g.hero.story_locked,"ordinary trial loses focus safely")
	await finish()
