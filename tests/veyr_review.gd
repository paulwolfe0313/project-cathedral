extends "res://tests/intake_slots.gd"
# Staged UI checks. The continuous route in second_route has no direct placements.
const DIR := "res://reviews/held_sea/4d4/"
const Marks = preload("res://scripts/count/records.gd")

func take(id: String) -> void:
	await wait_ticks(9)
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	check(frame.get_size()==Vector2i(640,360) and frame.save_png(DIR+id+".png")==OK,"native "+id)

func leave() -> void:
	await tap("cancel")
	await wait_ticks(7)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args and DisplayServer.get_name()!="headless")
	await boot("")
	check(g.orchestra.target=="score.court" and g.orchestra.last_bed=="wind","dry watch bed and one local motif")
	var focus: int = g.cursor
	var remap := InputEventKey.new()
	remap.physical_keycode = KEY_F10
	var original := InputMap.action_get_events("accept")
	InputMap.action_erase_events("accept")
	InputMap.action_add_event("accept",remap)
	check(Marks.title(g,"accept")=="F10","in-memory key change")
	await tap("south")
	await wait_ticks(6)
	remap.pressed = true
	Input.parse_input_event(remap)
	Input.flush_buffered_events()
	await wait_ticks(8)
	check(g.mode=="settings" and g.cursor==0,"remapped confirmation opens Settings")
	await take("remapped")
	var long_key := InputEventKey.new()
	long_key.physical_keycode = KEY_KP_MULTIPLY
	InputMap.action_erase_events("accept")
	InputMap.action_add_event("accept",long_key)
	g.hud.hint = ""
	await take("long_key")
	var strip: HBoxContainer = g.hud.strip
	check(strip.get_combined_minimum_size().x <= strip.size.x and strip.get_child(-1).get_rect().end.x <= strip.size.x,"long key fits live action strip")
	remap.pressed = false
	Input.parse_input_event(remap)
	Input.flush_buffered_events()
	InputMap.action_erase_events("accept")
	for e in original: InputMap.action_add_event("accept",e)
	await leave()
	check(g.mode=="title" and g.cursor==focus+1,"return retains choice")
	await tap("north")
	await wait_ticks(4)
	await tap("accept")
	await wait_ticks(50)
	check(g.current=="intake" and g.orchestra.last_bed=="cell","entry releases the title bed")
	var stale := ["The Held Sea","Washhouse","Witness Font","Bell Cistern","wash stair","the water","the cistern","wash drain","wet stone"]
	for word in stale:
		var text := JSON.stringify(g.intake.words.LINES)+JSON.stringify(g.second.speech.LINES)
		for key in g.intake.PLACES: text += " "+str(g.intake.prompt(key))
		check(text.findn(word)==-1,"retired text "+word)
	await take("bare")
	g.clean_view = true
	g.hud.prefs.values[4] = 1
	g.hud.prefs.values[3] = 0
	g.sound.muted.Master = true
	g.sound.mix_levels(1,1,1)
	g.hud.visible = false
	await take("clean_cell")
	g.bound = "witness"
	g.flags.merge({"intake.keys":true,"intake.shutter":true,"intake.bound":true,"intake.vial":true,"intake.cudgel":true,"intake.bridge":true})
	g.items.append("cudgel")
	g.gear.weapon = "cudgel"
	g.Gear.apply_build(g)
	p.flask_capacity = 2
	p.flasks = 2
	g.enter("intake","witness")
	await take("quiet_bound")
	g.hud.visible = true
	g.clean_view = false
	await take("two")
	p.flasks = 0
	await take("empty")
	p.flask_capacity = 3
	p.flasks = 3
	await take("three")
	check(g.save_path.is_empty() and g.hud.prefs.path.is_empty(),"transient view and settings")
	for page in [0,1,2,3]:
		g.book(page)
		await wait_ticks(19)
		await take(["loadout","character_page","rose_page","seal_map"][page])
		await leave()
		check(g.mode=="play","journal closed "+str(page))
	g.clean_view = true
	g.hud.visible = false
	for skip_tick in [21,275,620,891]:
		g.flags.erase("count.introduced")
		g.enter("yard","ropewalk")
		await wait_ticks(skip_tick)
		check(g.mode=="cinema","still held "+str(skip_tick))
		await take("silent_"+str(skip_tick))
		await tap("hush")
		await wait_ticks(4)
		check(g.mode=="play" and not p.story_locked and p.health==p.max_hp,"released safely "+str(skip_tick))
		if skip_tick==275:
			await wait_ticks(35)
			await take("silent_throw")
		g.enter("intake","witness")
		await wait_ticks(5)
	g.hud.visible = true
	g.enter("intake","nave")
	await wait_ticks(60)
	await take("court_view")
	g.enter("nave","intake")
	await wait_ticks(35)
	await take("nave_clerestory")
	g.enter("archive","intake")
	await take("double_wax")
	g.enter("office","intake")
	await take("press_board")
	g.sound.stop_all()
	check(g.sound.muted.Master,"quiet trial kept muted throughout")
	g.queue_free()
	for _x in 24:
		await process_frame
		OS.delay_msec(9)
	await finish()
