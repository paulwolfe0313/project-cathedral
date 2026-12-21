extends "res://tests/demo_harness.gd"
# New Game runs from Pilgrimage. Buttons and axes are injected through Input.
# Focus and disconnection explicitly call the live notification handlers.
const OUT := "res://reviews/held_sea/4d5/flow/"
const Labels := preload("res://scripts/last/letter.gd")
var d
var first
var quick := false
var prefix := ""

func _initialize() -> void:
	run.call_deferred()

func render(id: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(OUT+prefix+id+".png")==OK,"capture "+id)

func send(e: InputEvent) -> void:
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func pad(value: JoyButton,down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.device = 0
	e.button_index = value
	e.pressed = down
	send(e)

func axis(which: JoyAxis,value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = 0
	e.axis = which
	e.axis_value = value
	send(e)

func mouse(code: MouseButton,down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = code
	e.pressed = down
	e.position = Vector2(260,204)
	send(e)

func keyboard(code: Key,down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	send(e)

func button(value: JoyButton,hold:=2) -> void:
	pad(value,true)
	await wait_ticks(hold)
	pad(value,false)
	await wait_ticks(2)

func typing(code: Key) -> void:
	keyboard(code,true)
	await wait_ticks(2)
	keyboard(code,false)
	await wait_ticks(2)

func arrive(tick: int) -> void:
	for j in 2300:
		if not d.intro or d.elapsed>=tick: break
		await physics_frame

func launch(index: int) -> void:
	if g and is_instance_valid(g):
		g.sound.stop_all()
		g.queue_free()
		await process_frame
		await process_frame
	g = DEMO.instantiate()
	# Set the transient route before insertion too. There is no personal fallback.
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	await wait_ticks(12)
	check(g.mode=="title" and g.physical and g.save_path=="" and g.hud.prefs.path=="","title and settings isolation "+str(index))
	g.sound.muted.Master = true
	await typing(KEY_ENTER)
	d = g.intake.last
	first = d.guard
	check(g.mode=="collection" and d.intro and p.story_locked and first!=null,"New Game from title")
	check(g.intake.watch==null and g.foes.size()==1 and g.foes[0]==first,"one actor")
	check(not g.intake.has("keys") and g.intake.barriers.has("wicket") and g.intake.barriers.has("service"),"locked cells")

func witness(count: int) -> void:
	for j in 6:
		var key := "collect"+str(j)
		check(g.second.has("heard."+key+".1")== (j<count),"heard "+str(j)+" for "+str(count))
		var role: String = g.intake.words.LINES[key][0]
		check(role==("Masked Man" if j in [0,2,3] else "Guard"),"public label "+str(j))

func ready(count: int) -> void:
	await wait_ticks(3)
	check(g.playing() and not d.paused and not d.intro and not p.story_locked and not p.inspect_safe,"input released")
	check(d.guard==first and g.foes.size()==1 and first.hp==first.maximum and not g.intake.has("subdued"),"one healthy guard")
	check(g.intake.door==1 and d.service==0 and not g.intake.barriers.has("wicket") and g.intake.barriers.has("service"),"wicket open and grille closed")
	check(p.health==100 and p.stamina==p.max_sp and p.invulnerable<=0 and p.flask_capacity==0 and p.barefoot(),"safe handoff")
	check(p.is_on_floor() and p.art.kit.selected[5]==0 and g.items.is_empty() and not g.intake.has("keys") and not g.second.has("drawer"),"unarmed and unowned")
	check(g.camera.zoom==Vector2.ONE and g.freeze==0 and g.sound.duck==0 and d.local_voices.is_empty(),"camera, mixer and clock released")
	check(g.save_path.is_empty() and g.hud.prefs.path.is_empty(),"zero persistence")
	witness(count)
	print("READY ",count," actor ",first.position," player ",p.position," camera ",g.track)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if "--trial" not in args or "--intake" not in args:
		quit(1)
		return
	for arg in args:
		if arg.begins_with("--last-slot") or arg=="--intake-slot":
			quit(1)
			return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	quick = "--flow-stills" in args
	if "--double" in args: prefix = "double_"
	print("DISPLAY ",DisplayServer.get_name()," ", DisplayServer.window_get_size())
	await launch(0)
	if not quick:
		var first_sample: int = d.elapsed
		var cycle := Engine.get_physics_frames()
		for marker in [41,188,310,439,803,902]:
			await arrive(marker)
			check(d.spoken==d.order and d.spoken>=0 and d.guard==first,"line live "+str(d.order))
		await arrive(1002)
		keyboard(KEY_D,true)
		var origin: Vector2 = p.position
		await arrive(1023)
		var ticks := Engine.get_physics_frames()-cycle+first_sample
		print("FULL duration ",ticks," ticks")
		check(abs(ticks-1023)<=1,"real-time full sequence")
		await ready(6)
		check(absf(p.position.x-origin.x)<.2 and p.await_neutral,"held D parked at natural handoff")
		keyboard(KEY_D,false)
		await wait_ticks(2)
		check(not p.await_neutral and p.facing==-1,"release D keeps guard facing")
		await wait_ticks(105)
		check(p.health==100 and first.state=="wait" and first.position.x<p.position.x,"reading window is safe")
		await launch(1)
		await arrive(12)
		mouse(MOUSE_BUTTON_LEFT,true)
		axis(JOY_AXIS_TRIGGER_RIGHT,1)
		axis(JOY_AXIS_LEFT_X,-1)
		axis(JOY_AXIS_LEFT_Y,-1)
		await wait_ticks(5)
		check(p.story_locked and p.swing_time<=0 and p.charge<=0,"held inputs in intro")
		var initial: Vector2 = p.position
		await typing(KEY_X)
		await ready(0)
		print("HELD from ",initial," to ",p.position," velocity ",p.velocity)
		check(p.swing_time<=0 and p.attack_buffer<=0 and p.charge==0 and p.rolling<=0,"no held attack or trigger through skip")
		check(absf(p.position.x-initial.x)<.2 and p.await_neutral,"stick parked after skip")
		axis(JOY_AXIS_TRIGGER_RIGHT,0)
		mouse(MOUSE_BUTTON_LEFT,false)
		await typing(KEY_G)
		check(g.intake.words.speech=="","nothing recalled before first line")
		mouse(MOUSE_BUTTON_LEFT,true)
		await wait_ticks(3)
		mouse(MOUSE_BUTTON_LEFT,false)
		check(p.swing_time>0 and p.form=="cross" and not p.heavy,"first fresh left mouse")
		check(p.await_neutral and absf(p.position.x-initial.x)<.2,"fresh attack admitted before recenter")
		axis(JOY_AXIS_LEFT_X,0)
		await wait_ticks(3)
		check(p.await_neutral,"vertical deflection still parked")
		axis(JOY_AXIS_LEFT_Y,0)
		await wait_ticks(22)
		check(not p.await_neutral,"stick rearmed")
		check(g.intake.has("attempt_light") and not g.intake.has("hit_light") and first.hp==first.maximum,"a miss is an attempt")
		axis(JOY_AXIS_LEFT_X,-1)
		await wait_ticks(6)
		check(p.position.x<initial.x-2,"new deflection moves")
		axis(JOY_AXIS_LEFT_X,0)
		await launch(2)
		await arrive(685)
		check(first.pose=="walk" and first.face==1 and first.position.x>730,"return alone")
		await button(JOY_BUTTON_DPAD_LEFT)
		await ready(4)
		keyboard(KEY_R,true)
		await wait_ticks(15)
		check(p.charge>.18 and p.swing_time==0,"hold alternate heavy")
		keyboard(KEY_R,false)
		await wait_ticks(3)
		check(p.swing_time>0 and p.heavy,"R releases one heavy")
		await launch(3)
		await arrive(768)
		check(g.intake.barriers.has("wicket") and first.pose=="unlock","wicket blocked during bolt")
		await typing(KEY_X)
		await ready(4)
		axis(JOY_AXIS_TRIGGER_RIGHT,1)
		await wait_ticks(13)
		check(p.charge>.16,"pad trigger charge")
		axis(JOY_AXIS_TRIGGER_RIGHT,0)
		await wait_ticks(3)
		check(p.swing_time>0 and p.heavy,"trigger release")
		await launch(4)
		var start := Engine.get_physics_frames()
		await arrive(50)
		await button(JOY_BUTTON_A,21)
		check(d.order==1 and p.story_locked,"held A skips one line only")
		for i in 140:
			if not d.intro: break
			await button(JOY_BUTTON_A)
		if d.intro: await arrive(1023)
		print("ADVANCE ",Engine.get_physics_frames()-start)
		check(Engine.get_physics_frames()-start<570,"rapid advance")
		await ready(6)
		check(p.swing_time==0 and p.velocity.y>=0 and p.rolling<=0,"no queued A on release")
		await button(JOY_BUTTON_RIGHT_SHOULDER)
		check(p.swing_time>0 and not p.heavy,"pad RB light")
		await wait_ticks(31)
		await button(JOY_BUTTON_X)
		check(p.swing_time>0 and not p.heavy,"pad X light")
		await wait_ticks(31)
		await button(JOY_BUTTON_B)
		check(p.rolling>0,"pad B dodge")
		await launch(5)
	await arrive(51)
	await typing(KEY_L)
	await typing(KEY_P)
	check(g.second.large and g.second.slow,"large type and reading speed")
	var mark: int = d.elapsed
	await wait_ticks(60)
	check(absi(d.elapsed-mark-36)<2,"per-line slower clock")
	await render("large")
	await typing(KEY_ESCAPE)
	var frozen: int = d.elapsed
	var where: Vector2 = first.position
	await wait_ticks(22)
	check(d.paused and d.elapsed==frozen and first.position==where,"Escape holds clock and actors")
	await render("pause")
	await button(JOY_BUTTON_START)
	check(not d.paused,"pad Menu resumes")
	current_scene = g
	d.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	mark = d.elapsed
	await wait_ticks(11)
	check(d.paused and d.elapsed==mark,"focus suspension")
	d.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(d.paused,"no automatic restart on focus")
	current_scene = null
	await typing(KEY_ENTER)
	d.pad_changed(0,false)
	check(d.paused,"device loss held")
	await button(JOY_BUTTON_START)
	check(not d.paused and g.use_pad,"pad resumes")
	await button(JOY_BUTTON_A)
	await arrive(192)
	await button(JOY_BUTTON_A)
	await arrive(352)
	check(d.order==2 and first.pose=="listen","order at listening pose")
	await render("order")
	await button(JOY_BUTTON_DPAD_LEFT)
	await ready(3)
	check(g.use_pad and Labels.binding(g,"attack").contains("RB") and Labels.binding(g,"attack").contains("X") and Labels.binding(g,"power")=="RT","pad dual mapping")
	check(Labels.binding(g,"roll")=="B" and Labels.binding(g,"use")=="Y","pad dodge and interaction")
	await render("pad")
	var stance: Vector2 = p.position
	var direction: int = p.facing
	pad(JOY_BUTTON_DPAD_RIGHT,true)
	for tick in 7:
		await physics_frame
		print("DPAD ",tick," stance ",p.position," direction ",p.facing," x ",Input.get_axis("move_left","move_right")," recall ",Input.is_action_just_pressed("recall")," consumed ",p.caption_press," pad ",g.use_pad)
	pad(JOY_BUTTON_DPAD_RIGHT,false)
	await wait_ticks(2)
	print("RECALL ",g.intake.words.last," speech ",g.intake.words.speech)
	check(g.intake.words.speech=="collect2","only the order recalled")
	check(p.facing==direction and absf(p.position.x-stance.x)<.2,"pad recall leaves stance intact")
	await render("recall")
	await button(JOY_BUTTON_DPAD_LEFT,7)
	check(g.intake.words.speech=="" and p.facing==direction and absf(p.position.x-stance.x)<.2,"pad dismissal leaves stance intact")
	await typing(KEY_X)
	check(not g.use_pad and Labels.binding(g,"attack")=="Left mouse" and Labels.binding(g,"power").contains("Right mouse") and Labels.binding(g,"power").contains("R"),"mouse and R after device change")
	await render("keyboard")
	mouse(MOUSE_BUTTON_RIGHT,true)
	await wait_ticks(12)
	check(p.charge>.14 and not p.heavy,"mouse heavy charge")
	mouse(MOUSE_BUTTON_RIGHT,false)
	await wait_ticks(3)
	check(p.swing_time>0 and p.heavy and g.intake.has("attempt_heavy"),"fresh heavy")
	await render("release")
	if not quick:
		await launch(6)
		await arrive(192)
		await typing(KEY_X)
		await wait_ticks(5)
		var west: Vector2 = p.position
		await button(JOY_BUTTON_DPAD_LEFT,6)
		check(p.position.x<west.x-2,"ordinary left pad movement without a caption")
		await wait_ticks(10)
		var x: float = p.position.x
		keyboard(KEY_D,true)
		await typing(KEY_G)
		keyboard(KEY_D,false)
		await wait_ticks(3)
		check(p.position.x>x+2 and g.intake.words.speech=="collect1","keyboard walk and recall stay independent")
	g.sound.stop_all()
	await wait_ticks(12)
	await finish()
