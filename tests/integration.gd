extends SceneTree

# Run with --headless --fixed-fps 60 --script res://tests/integration.gd
var failures := 0
var checks := 0
var knight: CharacterBody2D

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)

func _frames(count: int) -> void:
	for i in count:
		await physics_frame

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)

func _place(at: Vector2) -> void:
	knight.position = at
	knight.velocity = Vector2.ZERO
	await _frames(5)

func _run() -> void:
	# Pin the original course so the demo can have a different startup scene.
	var path: String = "res://scenes/levels/nave.tscn"
	if change_scene_to_file(path) != OK:
		quit(1)
		return
	await scene_changed
	knight = current_scene.get_node("Knight")
	await _frames(8)
	_check(knight.is_on_floor() and absf(knight.position.y-286) < 1,"spawn on stone")
	var pad := {"move_left":JOY_BUTTON_DPAD_LEFT,"move_right":JOY_BUTTON_DPAD_RIGHT,
		"jump":JOY_BUTTON_A,"roll":JOY_BUTTON_B,"sprint":JOY_BUTTON_LEFT_SHOULDER,
		"attack":JOY_BUTTON_X,"quit_game":JOY_BUTTON_START}
	for action in pad:
		var event := InputEventJoypadButton.new()
		event.button_index = pad[action]
		event.pressed = true
		_check(InputMap.event_is_action(event,action),"Xbox " + action)
	for motion in [[JOY_AXIS_LEFT_X,-1.0,"move_left"],[JOY_AXIS_LEFT_X,1.0,"move_right"],[JOY_AXIS_TRIGGER_RIGHT,1.0,"sprint"]]:
		var axis := InputEventJoypadMotion.new()
		axis.axis = motion[0]
		axis.axis_value = motion[1]
		_check(InputMap.event_is_action(axis,motion[2]),"axis " + motion[2])
	var escape := InputEventKey.new()
	escape.physical_keycode = KEY_ESCAPE
	_check(InputMap.event_is_action(escape,"quit_game"),"Escape binding")
	_key(KEY_A,true)
	await _frames(15)
	_check(knight.velocity.x < -130 and knight.facing == -1,"A walks left")
	_key(KEY_A,false)
	_key(KEY_D,true)
	_key(KEY_SHIFT,true)
	await _frames(25)
	_check(knight.velocity.x > 200 and knight.stamina < 100,"Shift+D sprints and drains stamina")
	_key(KEY_D,false)
	_key(KEY_SHIFT,false)
	await _frames(60)
	_check(knight.stamina == 100,"stamina returns")
	await _place(Vector2(370,285))
	_key(KEY_SPACE,true)
	_key(KEY_D,true)
	await _frames(20)
	_key(KEY_SPACE,false)
	_check(knight.position.y < 220 and not knight.is_on_floor(),"Space jumps")
	_check(current_scene.get_node("Camera").position.y == 180,"camera steady during jump")
	await _frames(23)
	_key(KEY_D,false)
	_check(knight.is_on_floor() and absf(knight.position.y-230) < 1,"one-way platform landing")
	_key(KEY_CTRL,true)
	await _frames(4)
	_key(KEY_CTRL,false)
	knight.take_damage(1)
	_check(knight.rolling > 0 and knight.stamina == 76 and knight.health == 100,"Ctrl rolls and evades damage")
	await _frames(60)
	_check(knight.position.x > 556 and knight.is_on_floor(),"roll travels then lands")
	_check(current_scene.get_node("Camera").position.x > 500,"follow camera")
	await _place(Vector2(649,285))
	await _frames(56)
	_check(knight.health == 75,"ward pulse damages knight")
	await _place(Vector2(649,285))
	await _frames(18)
	var ward: Node2D
	for child in current_scene.get_children():
		if child is Node2D and child.position == Vector2(686,286):
			ward = child
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	await _frames(10)
	click.pressed = false
	Input.parse_input_event(click)
	_check(knight.stamina == 84 and is_instance_valid(ward) and ward.hp == 1,"left click hits once")
	await _frames(14)
	await _tap("attack")
	await _frames(23)
	_check(not is_instance_valid(ward),"second hit breaks ward")
	await _place(Vector2(912,285))
	_key(KEY_D,true)
	_key(KEY_SHIFT,true)
	await _tap("jump")
	await _frames(48)
	_key(KEY_D,false)
	_key(KEY_SHIFT,false)
	_check(knight.position.x > 1032 and knight.is_on_floor(),"sprint jump clears first pit")
	await _place(Vector2(1290,285))
	_check(knight.health == 100,"shrine heals")
	await _place(Vector2(1765,285))
	await _frames(36)
	_check(absf(knight.position.x-1290)<1 and knight.is_on_floor(),"pit returns to checkpoint")
	knight.health = 25
	knight.invulnerable = 0
	knight.position = Vector2(1575,285)
	knight.take_damage(1)
	_check(knight.health == 100 and knight.position.x == 1290,"death resets at checkpoint")
	await _place(Vector2(1685,285))
	_key(KEY_D,true)
	_key(KEY_SHIFT,true)
	await _tap("jump")
	await _frames(48)
	_key(KEY_D,false)
	_key(KEY_SHIFT,false)
	_check(knight.position.x > 1810 and knight.is_on_floor(),"sprint jump clears second pit")
	await _place(Vector2(845,128))
	_check(current_scene.get_node("Camera").position.y < 140,"camera follows high landing")
	knight.health = 50
	await _place(Vector2(2415,285))
	_check(knight.health == 100,"last shrine heals")
	await _place(Vector2(2506,285))
	_key(KEY_D,true)
	await _frames(20)
	_key(KEY_D,false)
	_check(knight.is_on_wall() and knight.position.x <= 2514,"level end collision")
	print(checks, " checks, ", failures, " failed")
	quit(1 if failures else 0)
