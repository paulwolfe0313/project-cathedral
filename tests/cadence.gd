extends "res://tests/demo_harness.gd"

# Run with --fixed-fps 30, 60 and 120. Physics ticks stay at 60 Hz.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	await start()
	var samples := PackedStringArray()
	var min_y := 500.0
	var fast := 0.0
	var distance := 0.0
	for tick in 170:
		match tick:
			0: Input.action_press("move_right")
			17: Input.action_press("stride")
			32: Input.action_press("jump")
			55: Input.action_release("jump")
			70: Input.action_release("stride")
			76:
				Input.action_release("move_right")
				Input.action_press("move_left")
			103: Input.action_release("move_left")
			114: Input.action_press("roll")
			117: Input.action_release("roll")
			143: Input.action_press("attack")
			146: Input.action_release("attack")
		await physics_frame
		min_y = minf(min_y,p.position.y)
		fast = maxf(fast,p.velocity.x)
		distance = maxf(distance,p.position.x)
		samples.append("%.3f/%.3f/%.3f/%.3f" % [p.position.x,p.position.y,p.stamina,p.swing_time])
	check(Engine.physics_ticks_per_second==60 and fast==230,"unchanged 60 Hz physics, sprint cap")
	check(min_y<422 and p.is_on_floor() and p.velocity.x==0,"jump height and landing")
	check(distance>p.position.x+110 and p.combo==1,"reverse, dodge then slash")
	print("TRACE ",",".join(samples).sha256_text())
	p.place(Vector2(661,499))
	await wait_ticks(5)
	p.stamina = 1
	Input.action_press("stride")
	Input.action_press("move_left")
	await wait_ticks(9)
	check(p.exhausted and absf(p.velocity.x)<=p.WALK,"sprint exhaustion cuts speed")
	Input.action_release("move_left")
	Input.action_release("stride")
	await wait_ticks(105)
	check(not p.exhausted and p.stamina>24,"sprint available after recovery")
	finish()
