extends "res://tests/demo_harness.gd"

func _initialize() -> void:
	run.call_deferred()

func _bindings() -> void:
	var keys := {"move_left":KEY_A,"move_right":KEY_D,"north":KEY_W,"south":KEY_S,"jump":KEY_SPACE,
		"step":KEY_ALT,"stride":KEY_SHIFT,"roll":KEY_CTRL,"power":KEY_R,"drink":KEY_F,"use":KEY_E,
		"quit_game":KEY_ESCAPE,"pack":KEY_I,"rose":KEY_T,"atlas":KEY_M,"stats":KEY_C,"pages":KEY_TAB,
		"next_tab":KEY_Q,"prev_tab":KEY_Z,"accept":KEY_ENTER,"reset_tree":KEY_X}
	var buttons := {"move_left":JOY_BUTTON_DPAD_LEFT,"move_right":JOY_BUTTON_DPAD_RIGHT,
		"north":JOY_BUTTON_DPAD_UP,"south":JOY_BUTTON_DPAD_DOWN,"jump":JOY_BUTTON_A,"accept":JOY_BUTTON_A,
		"step":JOY_BUTTON_LEFT_STICK,"stride":JOY_BUTTON_LEFT_SHOULDER,"roll":JOY_BUTTON_B,
		"attack":JOY_BUTTON_X,"use":JOY_BUTTON_Y,"quit_game":JOY_BUTTON_START,
		"pack":JOY_BUTTON_BACK,"next_tab":JOY_BUTTON_RIGHT_SHOULDER,"prev_tab":JOY_BUTTON_LEFT_SHOULDER,
		"cancel":JOY_BUTTON_B,"reset_tree":JOY_BUTTON_X}
	var keyboard := true
	var pad := true
	for action in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keys[action]
		event.pressed = true
		if not InputMap.event_is_action(event,action):
			print("Unbound ",action)
			keyboard = false
	for action in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = buttons[action]
		event.pressed = true
		pad = pad and InputMap.event_is_action(event,action)
	check(keyboard,"21 physical keyboard bindings")
	check(pad,"Xbox buttons including D-pad, shoulders and thumb click")
	for row in [["power",MOUSE_BUTTON_RIGHT],["attack",MOUSE_BUTTON_LEFT]]:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = row[1]
		mouse.pressed = true
		check(InputMap.event_is_action(mouse,row[0]),"mouse "+row[0])
	for row in [["move_left",0,-1],["move_right",0,1],["north",1,-1],["south",1,1],["power",5,1],["drink",4,1]]:
		var motion := InputEventJoypadMotion.new()
		motion.axis = row[1]
		motion.axis_value = row[2]
		check(InputMap.event_is_action(motion,row[0]),"analog "+row[0])

func run() -> void:
	await start()
	_bindings()
	p.place(Vector2(577,301))
	await wait_ticks(6)
	Input.action_press("move_right")
	for i in 22:
		if not p.is_on_floor():
			break
		await physics_frame
	Input.action_release("move_right")
	await wait_ticks(2)
	var off: bool = not p.is_on_floor() and p.grace>0
	Input.action_press("jump")
	await wait_ticks(3)
	check(off and p.velocity.y < -300,"jump in grace period after walking off a ledge")
	Input.action_release("jump")
	p.place(Vector2(714,481))
	p.velocity.y = 265
	await wait_ticks(1)
	Input.action_press("jump")
	await wait_ticks(7)
	check(p.velocity.y < -285,"buffer jump before landing")
	Input.action_release("jump")
	await wait_ticks(58)
	Input.action_press("north")
	await tap("attack")
	check(p.attack_line<0 and p.blade().position.y < p.position.y-70,"overhead aim")
	Input.action_release("north")
	await wait_ticks(31)
	Input.action_press("jump")
	await wait_ticks(13)
	Input.action_press("south")
	await tap("attack")
	check(p.attack_line>0 and p.airborne and p.blade().end.y>p.position.y+39,"aerial plunge")
	Input.action_release("jump")
	Input.action_release("south")
	await wait_ticks(73)
	await tap("roll")
	var stored: float = p.stamina
	await wait_ticks(95)
	check(stored<=76 and p.stamina>stored,"stamina recovery after evasion")
	g.book(2)
	var pool := ["B1"]
	var visited := {}
	while not pool.is_empty():
		var at = pool.pop_back()
		if visited.has(at):
			continue
		visited[at] = true
		for d in [Vector2.UP,Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT]:
			g.selected = at
			g._move_glass(d)
			if not visited.has(g.selected):
				pool.append(g.selected)
	check(visited.size()==15,"every Rose node reachable by cardinal inputs")
	Input.action_press("stride")
	Input.action_press("move_left")
	await wait_ticks(8)
	Input.action_release("stride")
	Input.action_release("move_left")
	check(g.pan.x>0,"pan Rose with modifier")
	var previous: float = g.zoom
	await tap("drink")
	check(g.zoom<previous,"zoom back out")
	await tap("cancel")
	g.enter("loft","nave")
	await wait_ticks(5)
	var torch_count := 0
	var nearest := true
	for node in g.room.get_children():
		if node.has_node("Burn"):
			torch_count += 1
			var burn = node.get_node("Burn")
			nearest = nearest and burn.is_playing() and burn.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST and burn.sprite_frames.get_frame_count("burn")==8
	check(nearest and torch_count>=4,"native gameplay torches use eight-frame burn and nearest filtering")
	finish()
