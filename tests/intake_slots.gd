extends "res://tests/demo_harness.gd"
const Ledger = preload("res://scripts/demo/chronicle.gd")
const LAB := "res://reviews/held_sea/4d5/legacy/"
var path: String
var step := 0

func _initialize() -> void:
	run.call_deferred()

func fixture(name: String, data) -> void:
	var f := FileAccess.open(name,FileAccess.WRITE)
	f.store_string(data if data is String else JSON.stringify(data))
	f.close()

func boot(file: String) -> void:
	if is_instance_valid(g):
		g.queue_free()
		await wait_ticks(4)
	g = DEMO.instantiate()
	g.save_path = file
	root.add_child(g)
	p = g.hero
	await wait_ticks(5)
	check(g.mode=="title" and g.save_path==file and g.hud.prefs.path=="" and g.physical and p.variant==3,"production title, isolated slot and settings")

func action(at: Vector2,key: String) -> void:
	p.place(at-Vector2(0,.24))
	await wait_ticks(5)
	check(g.room.near(p.position)==key,"live prompt "+key)
	await tap("use")
	await wait_ticks(185 if key=="winch" else 94)
	check(not g.save_failed,"transaction "+key)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args)
	var batch := ""
	for arg in args:
		if arg.begins_with("--step="): step = arg.get_slice("=",1).to_int()
		if arg.begins_with("--batch="): batch = arg.get_slice("=",1)
	if batch=="": batch = str(Time.get_ticks_usec())
	assert(batch.is_valid_int() and batch.length()<22)
	var dir := LAB+batch+"/"
	DirAccess.make_dir_recursive_absolute(dir)
	path = dir+"lot.json"
	if step==0 and FileAccess.file_exists(path):
		check(false,"choose a fresh numeric batch")
		await finish()
		return
	await boot(path)
	if step>0:
		check(not g.resume_data.is_empty(),"separate process finds prior slot on title")
		await tap("south")
		await tap("accept")
		check(g.mode=="confirm" and g.cursor==0,"cancel highlighted first")
		await tap("accept")
		check(g.mode=="title","default answer preserves character")
	await tap("accept")
	await wait_ticks(5)
	print("SAVE ",step," ",g.bound," ",g.current," ",p.position," ",g.flags)
	match step:
		0:
			check(g.current=="intake" and p.is_on_floor() and g.bound=="lot47" and p.barefoot() and p.flasks==0 and p.flask_capacity==0 and g.items.is_empty() and g.gear.weapon=="" and p.art.kit.selected[5]==0,"title starts barefoot and empty")
			await tap("pack")
			await wait_ticks(10)
			check(g.mode=="book" and g.hud.book.selected()=="","empty inventory")
			await tap("cancel")
			await action(Vector2(931,302),"drawer")
			await action(Vector2(931,302),"keys")
			await action(Vector2(931,302),"unlock")
			await action(Vector2(837,302),"mara")
			await action(Vector2(374,920),"cudgel")
			await action(Vector2(479,920),"vial")
			check(g.bound=="lot47" and g.gear.weapon=="cudgel" and p.flasks==2,"pickups leave fallback at cell")
		1:
			check(g.bound=="lot47" and p.position.y<303 and g.intake.has("keys") and g.intake.has("shutter") and p.flasks==2,"unbound resume restores doors with safe cell fallback")
			await action(Vector2(830,920),"witness")
			check(g.bound=="witness" and p.flasks==2 and g.intake.message_timer>0,"palm confirms binding")
			await tap("use")
			check(g.hud.modal=="witness" and g.hud.answer==0,"subsequent rest confirmation defaults to cancel")
			await tap("accept")
			check(g.mode=="play" and not g.from_font,"no rest or purchase")
			await tap("use")
			await tap("move_right")
			await tap("accept")
			await wait_ticks(44)
			check(g.mode=="book" and g.from_font and g.level()==1,"rest enters attributes without purchase")
		2:
			check(g.bound=="witness" and p.position.distance_to(Vector2(830,920))<1 and p.flasks==2,"washhouse Continue")
			for tick in 1400:
				if g.intake.watch.lower: break
				await physics_frame
			check(g.intake.watch.lower,"offscreen watchman finishes duty and enters lane")
			g.intake.watch.receive(10000,10000.0)
			await wait_ticks(5)
			check(g.intake.has("dead") and not g.intake.has("pass") and not g.save_failed,"watchman dead before pass")
		3:
			check(g.intake.watch==null and not g.intake.has("pass") and g.brass==38,"defeat survives without duplicate reward")
			await action(g.intake.pass_pos,"pass")
			await action(Vector2(1526,302),"gate")
			await action(Vector2(1340,302),"winch")
			check(g.intake.has("bridge") and g.bound=="witness","bridge does not rebind")
		4:
			check(g.intake.has("bridge") and g.intake.watch==null and g.intake.barriers.is_empty(),"seated bridge restored")
			await action(Vector2(1540,302),"locker")
			check(g.items.count("blade")==1 and g.gear.weapon=="cudgel" and not p.barefoot(),"travel clothes and blade, wood stays equipped")
			await action(Vector2(1590,302),"nave")
			check(g.current=="nave" and p.flasks==2 and g.bound=="witness","district connection")
			await action(Vector2(652,500),"font")
			check(g.bound=="nave" and p.flasks==3 and g.flags.has("intake.upgrade"),"district upgrade")
		5:
			check(g.bound=="nave" and g.current=="nave" and p.flasks==3 and g.gear.weapon=="cudgel","upgraded Continue")
			await action(Vector2(550,500),"intake")
			check(g.current=="intake" and g.bound=="nave" and p.flasks==3,"bidirectional connection")
			await fixtures(dir)
	await finish()

func fixtures(dir: String) -> void:
	var old := {"version":1,"flags":{"gate":true},"bound":"nave","seen":{"nave":true,"court":true},"gear":{"weapon":"knife","armor":"plate","relic":"lens"},"items":["blade","knife","plate","lens"],"brass":412,"skills":["P1"],"attributes":[2,0,0,0,0,0],"high":false,"survey":{"market":37},"pins":{"court":[.2,.35]}}
	for font in ["nave","court"]:
		old.bound = font
		var name: String = dir+font+".json"
		fixture(name,old)
		var original := FileAccess.get_file_as_bytes(name)
		await boot(name)
		await tap("accept")
		check(g.current==font and p.flasks==3 and g.gear.relic=="lens" and g.flags.gate and g.attributes[0]==2 and g.brass==412 and g.skills==["P1"] and g.survey.market==37 and g.pins.court[0]==.2 and not g.high,"legacy Continue "+font)
		check(FileAccess.get_file_as_bytes(name)==original,"no migration on read")
		if font=="court":
			await boot(name)
			await tap("south")
			await tap("accept")
			await tap("move_right")
			await tap("accept")
			check(g.current=="intake" and FileAccess.get_file_as_bytes(name+".v1")==original and Ledger.primary_ok(name+".bak"),"explicit replacement preserved original")
	var torn := dir+"torn.json"
	fixture(torn,"{")
	fixture(torn+".bak",old)
	await boot(torn)
	check(g.recovered and g.resume_data.bound=="court","backup detected")
	await tap("accept")
	g.save_now()
	check(not g.save_failed and Ledger.primary_ok(torn) and Ledger.primary_ok(torn+".bak"),"repaired primary leaves backup")
	for damaged in [false,true]:
		var only := dir+("damaged.json" if damaged else "missing.json")
		if damaged: fixture(only,"{")
		fixture(only+".bak",old)
		var original := FileAccess.get_file_as_bytes(only+".bak")
		await boot(only)
		await tap("south")
		await tap("accept")
		await tap("move_right")
		await tap("accept")
		g.save_now()
		check(not g.save_failed and g.current=="intake" and Ledger.load_slot(only).version==2 and FileAccess.get_file_as_bytes(only+".v1")==original,"sole recovered v1 remains archived after autosave "+only.get_file())
	var future := dir+"future.json"
	fixture(future,{"version":89})
	fixture(future+".bak",old)
	await boot(future)
	await tap("accept")
	check(g.mode=="title" and g.protected_slot and not Ledger.write(future,g) and Ledger.future(future),"future revision ahead of valid backup protected")
	await boot(dir+"missing/denied.json")
	await tap("accept")
	await wait_ticks(5)
	check(g.save_failed and g.resume_data.is_empty(),"unwritable destination stays session only")
	await action_failure()

func action_failure() -> void:
	g.intake.remember("keys")
	p.place(Vector2(830,919.8))
	await wait_ticks(4)
	await tap("use")
	await wait_ticks(74)
	check(g.save_failed and g.bound=="witness" and not FileAccess.file_exists(g.save_path),"rejected write keeps checkpoint in memory and suppresses save notice")
