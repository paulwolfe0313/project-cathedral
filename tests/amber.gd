extends "res://tests/demo_harness.gd"

func _initialize() -> void:
	run.call_deferred()

func reset() -> void:
	p.place(Vector2(652,499.9))
	p.rest()
	p.health = 22
	await wait_ticks(4)
	p.invulnerable = 0

func run() -> void:
	await start()
	await reset()
	p.health = 100
	await tap("drink")
	check(p.flasks==3 and p.healing==0,"full health refuses")
	p.health = 10
	p.flasks = 0
	await tap("drink")
	check(p.health==10 and p.healing==0,"empty vial refuses")
	await reset()
	await tap("drink")
	await tap("attack")
	await wait_ticks(19)
	check(p.swing_time==0 and p.healing>0 and p.flasks==3 and p.health==22,"vulnerable windup excludes attacks")
	p.hit(10,1)
	check(p.healing==0 and p.flasks==3 and p.health==12,"interrupt before sip")
	await reset()
	Input.action_press("drink")
	await wait_ticks(42)
	check(p.flasks==3 and p.art.clip=="drink" and p.art.pose<14,"no early consumption")
	await wait_ticks(2)
	check(p.health==68 and p.flasks==2 and p.art.pose==14 and p.amber>0,"charge and health on empty-liquid frame")
	await wait_ticks(110)
	Input.action_release("drink")
	check(p.flasks==2 and p.health==68,"held input cannot repeat")
	await reset()
	await tap("drink")
	await wait_ticks(48)
	p.hit(12,1)
	check(p.health==56 and p.flasks==2 and p.healing==0,"post-sip interruption retains recovery")
	await reset()
	await tap("drink")
	g.enter("market","nave")
	await wait_ticks(45)
	check(p.flasks==3 and not p.healing,"room switch cancels")
	g.enter("nave","font")
	await reset()
	await tap("drink")
	p.hit(100,1)
	check(g.mode=="dead" and p.healing==0 and p.flasks==3,"death cancels")
	await wait_ticks(116)
	check(p.health==p.max_hp and p.flasks==3,"respawn restores")
	var ok := true
	for i in 8:
		p.art.kit.dress(i)
		p.art.sample("drink",.55)
		var rig = p.art.rig
		ok = ok and rig.vial and rig.data.frames.size()==26 and p.art.total_ms==1300
		ok = ok and rig.joint(p.art.pose,"head").distance_to(rig.joint(p.art.pose,"off_grip"))<12
	check(ok,"all tier and mixed outfits track sip sockets")
	await reset()
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F
	key.pressed = true
	Input.parse_input_event(key)
	await wait_ticks(4)
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	await wait_ticks(49)
	check(p.flasks==2 and p.health==68 and p.art.clip=="drink","keyboard F reaches the sip")
	await reset()
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_LEFT
	trigger.axis_value = 1
	Input.parse_input_event(trigger)
	await wait_ticks(112)
	trigger = trigger.duplicate()
	trigger.axis_value = 0
	Input.parse_input_event(trigger)
	check(p.flasks==2 and p.health==68,"simulated LT axis held through release consumes once")
	finish()
