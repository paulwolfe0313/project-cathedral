extends "res://tests/demo_harness.gd"

func _initialize() -> void:
	run.call_deferred()

func pad(button: JoyButton) -> void:
	for v in [true,false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = v
		Input.parse_input_event(e)
		await wait_ticks(3)

func accept_prompt() -> void:
	await tap("move_right")
	await tap("accept")

func run() -> void:
	await start()
	var h = g.hud
	var book = h.book
	var chart = book.chart
	check(g.save_path=="" and h.prefs.path.is_empty(),"trial disables both persistent paths")
	check(g.Chronicle.review_run() and g.resume_data.is_empty(),"scripted trial bypasses slot loading")
	var legacy: Dictionary = g.Chronicle.snapshot(g)
	legacy.erase("survey")
	legacy.erase("pins")
	check(g.Chronicle._valid(legacy),"version one data without survey and pins")
	check(InputMap.action_has_event("critical",button_event(JOY_BUTTON_RIGHT_STICK)) and InputMap.action_has_event("center_view",button_event(JOY_BUTTON_RIGHT_STICK)),"R3 maps to contextual focus and critical")
	g.items = g.Gear.ITEMS.keys()
	g.brass = 300
	g.book(0)
	check(book.list.size()==13 and book.selected()=="blade" and "cudgel" in book.list,"all item grid including cudgel")
	await pad(JOY_BUTTON_Y)
	check(book.category==1 and book.list.size()==6 and "cudgel" in book.list and h.modal=="" and g.use_pad,"Y filters without equipping")
	await pad(JOY_BUTTON_X)
	check(book.order==1 and book.selected()=="great" and book.list[1]=="blade","X sorts Greatsword of the Gate before Keeper’s Blade")
	await pad(JOY_BUTTON_A)
	check(h.modal=="equip" and g.gear.weapon=="blade","equip requests confirmation")
	await pad(JOY_BUTTON_A)
	check(h.modal=="" and g.gear.weapon=="blade","repeated confirm defaults to cancel")
	var before: Dictionary = g.gear.duplicate()
	var forecast: Dictionary = book.preview_item("great")
	check(forecast.power_base==35 and forecast.stagger_power>p.stagger_power and forecast.speed_factor<p.speed_factor and g.gear==before,"side effect free comparison")
	g.cursor = book.list.find("great")
	await tap("accept")
	await accept_prompt()
	check(g.gear.weapon=="great" and p.power_base==forecast.power_base and p.speed_factor==forecast.speed_factor,"equipment change matches forecast")
	for i in 4: await tap("filter_items")
	check(book.category==5 and book.list.is_empty(),"empty materials tab is safe")
	await tap("accept")
	check(h.modal=="" and g.gear.weapon=="great","empty tab does not activate stale item")
	# The all-items UI mock includes a weapon that a v1 district save never held.
	check(not g.Chronicle._valid(g.Chronicle.snapshot(g)),"v1 rejects injected intake weapon")
	g.items.erase("cudgel")
	await tap("cancel")
	check(p.swing_time==0 and p.rolling==0 and not p.healing and p.flasks==3,"no action leaks on inventory close")
	g.book(1)
	await tap("accept")
	check(g.level()==1 and h.modal=="","no leveling in field")
	g.use("font")
	var next: Dictionary = book.preview_level(0)
	await tap("accept")
	await tap("cancel")
	check(g.level()==1 and g.brass==300,"level cancellation")
	await tap("accept")
	await accept_prompt()
	check(p.max_hp==next.max_hp and g.brass==255,"level cost and forecast")
	await tap("pages")
	await tap("accept")
	await tap("cancel")
	check(g.skills.is_empty() and g.points()==1,"skill cancel preserves points")
	await tap("accept")
	await accept_prompt()
	check(g.skills==["B1"] and p.defense==2 and chart.flash>0,"skill lighting and build")
	await tap("reset_tree")
	await tap("cancel")
	check(g.skills.size()==1,"cancel refund")
	await tap("reset_tree")
	await accept_prompt()
	check(g.skills.is_empty() and p.defense==0 and g.points()==1,"refund confirmed at font")
	await tap("pages")
	check(chart.gate("loft","cell")==-1 and not g.seen.has("cell"),"secret hidden")
	check(chart.gate("nave","court")==18,"east gate locked")
	g.flags.gate = true
	check(chart.gate("nave","court")==23,"east gate unlocked")
	check(chart.gate("court","loft")==18,"brake locked")
	g.flags.lift = true
	check(chart.gate("court","loft")==22,"lift active")
	await tap("center_view")
	check(chart.room_at(chart.local_mark())=="nave" and chart.local_mark().distance_to(chart.hero_mark())<.1,"map centers on player")
	await tap("accept")
	check(g.pins.has("nave") and g.Chronicle._valid(g.Chronicle.snapshot(g)),"persistable map marker")
	await tap("accept")
	check(g.pins.is_empty(),"marker removal")
	var old: Vector2 = g.pan
	await tap("move_right")
	await tap("power")
	check(g.pan!=old and g.zoom>1,"pan and zoom map")
	await pad(JOY_BUTTON_B)
	check(g.mode=="play" and p.swing_time<=0 and p.rolling<=0,"map close is safe")
	await tap("quit_game")
	g.cursor = 5
	await tap("accept")
	check(g.mode=="settings","pause settings route")
	var file := "res://.godot/vesper-options-%d-%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	h.prefs.path = file
	for i in 9:
		h.prefs.adjust(i,1)
	var expected: Array = h.prefs.values.duplicate()
	h.prefs.values[0] = 1
	h.prefs.values[8] = 0
	h.prefs.load_options()
	check(h.prefs.values==expected and g.clean_view and not g.settings[1] and not g.settings[0],"persist and reload preferences in disposable file")
	h.prefs.path = ""
	if FileAccess.file_exists(file): DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	await tap("cancel")
	await tap("cancel")
	check(g.mode=="play","resume gameplay")
	g.enter("market","nave")
	await wait_ticks(6)
	check(g.seen.has("market") and g.survey.get("market",0)!=0 and g.survey.market<63,"partial exploration")
	var map = g.Chronicle.snapshot(g).duplicate(true)
	map.pins["market"] = [4,"bad"]
	check(not g.Chronicle._valid(map),"malformed marker rejected")
	finish()

func button_event(index: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = index
	return e
