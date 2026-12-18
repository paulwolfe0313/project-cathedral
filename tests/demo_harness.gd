extends SceneTree

const DEMO := preload("res://scenes/demo/pilgrimage.tscn")
var g
var p
var checks := 0
var failed := 0

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failed += 1
	print("PASS " if ok else "FAIL ", detail)

func wait_ticks(n: int) -> void:
	for i in n:
		await physics_frame

func tap(action: String) -> void:
	Input.action_press(action)
	await wait_ticks(2)
	Input.action_release(action)

func start() -> void:
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	g.begin(false)
	p = g.hero
	await wait_ticks(6)

func finish() -> void:
	print(checks," checks, ",failed," failed")
	# The dummy audio thread advances on wall time even under --fixed-fps.
	# Release the fixture, then let the mixer retire the last playback references.
	for child in root.get_children(): child.queue_free()
	for i in 8:
		await process_frame
		if DisplayServer.get_name()=="headless": OS.delay_msec(12)
	quit(1 if failed else 0)

func duel(target, ticks: int) -> void:
	for i in ticks:
		if g.mode!="play" or target.hp<=0:
			break
		var dx: float = target.position.x-p.position.x
		var can_strike: bool = g.playing() and p.hurt<=0 and p.rolling<=0
		var walking: bool = absf(dx)>49 or dx*p.facing<0
		set_button("move_right",walking and dx>=0)
		set_button("move_left",walking and dx<0)
		set_button("roll",can_strike and target.state=="tell" and target.timer<0.14 and target.move!="wax")
		set_button("drink",can_strike and p.health<=55 and p.swing_time<=0 and i%2==0)
		set_button("attack",can_strike and absf(dx)<61 and i%7==0)
		await physics_frame
	for key in ["move_left","move_right","drink","attack","roll"]:
		Input.action_release(key)

func set_button(action: String, pressed: bool) -> void:
	if pressed and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not pressed:
		Input.action_release(action)
