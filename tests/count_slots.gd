extends "res://tests/intake_slots.gd"
# A dedicated root and fresh batch across real launches. Persistence only.
func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args)
	var batch := ""
	for arg in args:
		if arg.begins_with("--step="): step = arg.get_slice("=",1).to_int()
		if arg.begins_with("--batch="): batch = arg.get_slice("=",1)
	assert(batch.is_valid_int() and batch.length()<22)
	var dir := LAB+"second"+batch+"/"
	DirAccess.make_dir_recursive_absolute(dir)
	path = dir+"count.json"
	if (step==0)==Ledger.occupied(path):
		check(false,"choose a fresh batch, launch in order")
		await finish()
		return
	await boot(path)
	await tap("accept")
	await wait_ticks(6)
	check(g.mode=="play" and g.save_path==path and p.health==100,"title and safe grounded Continue")
	var d = g.second
	match step:
		0:
			await action(Vector2(935,302),"drawer")
			check(d.has("drawer") and not d.has("keyring"),"drawer independent")
		1:
			check(d.has("drawer") and g.intake.barriers.has("bolt"),"drawer stays open")
			await action(Vector2(936,302),"keys")
		2:
			check(d.has("keyring") and g.intake.barriers.has("bolt"),"key held behind bolt")
			await action(Vector2(937,302),"unlock")
			await action(Vector2(936,302),"slip")
			await action(Vector2(379,920),"cudgel")
			await action(Vector2(492,920),"vial")
			await action(Vector2(830,920),"witness")
			for t in 1500:
				if g.intake.watch.lower: break
				await physics_frame
			g.intake.watch.receive(10000,10000.)
			await wait_ticks(5)
			await action(g.intake.pass_pos,"pass")
			await action(Vector2(1526,302),"gate")
			await action(Vector2(1325,302),"winch")
			g.enter("ropewalk","yard")
			await action(Vector2(1120,218),"intake")
			g.enter("yard","ropewalk")
			await wait_ticks(400)
			check(d.intro and not d.has("introduced"),"quit partway through reveal")
		3:
			check(g.current=="intake" and g.bound=="witness" and d.has("stair") and not d.has("introduced"),"interrupted intro restarts safely")
			g.enter("yard","ropewalk")
			await wait_ticks(31)
			await tap("hush")
			await wait_ticks(6)
			check(d.has("introduced") and not d.intro and not d.has("noticed"),"skip commits with no unheard line")
			var driver = preload("res://tests/rusk_driver.gd").new()
			for t in 8200:
				if d.rusk.hp<=0 or p.health<=0: break
				driver.step(g)
				await physics_frame
			driver.release()
			check(d.has("dead") and not d.has("tally") and p.health>0 and not g.save_failed,"quit immediately upon real Rusk defeat")
		4:
			check(g.current=="intake" and d.has("dead") and not d.has("tally"),"unclaimed tally after relaunch")
			g.enter("yard","ropewalk")
			await action(Vector2(d.tally_x,300),"tally")
			await action(Vector2(586,300),"lift")
			check(d.has("freight") and not d.has("hatch"),"seal first")
			g.enter("intake","archive")
			await action(Vector2(896,302),"archive")
			g.enter("archive","intake")
			await action(Vector2(293,300),"manifest")
			await action(Vector2(660,300),"office")
			check(d.has("bolt") and d.has("proof") and d.has("tally"),"door and archive durable")
			g.enter("cistern","intake")
			await action(Vector2(900,344),"sluice")
			g.enter("intake","shelf")
			await action(Vector2(209,920),"shelf")
			await action(Vector2(209,920),"shelf")
			check(d.has("stash") and d.has("shortcut") and g.brass==54,"separate 16-brass transaction")
			fixture(path+".tmp","{")
		5:
			check(g.bound=="witness" and g.current=="intake" and d.has("proof") and d.has("bolt") and d.has("freight") and d.has("dead") and d.has("shortcut") and g.brass==54,"torn temporary file cannot override stable facts")
			g.enter("yard","lift")
			await wait_ticks(39)
			check(g.mode=="play" and not d.intro and d.rusk.hp==0 and g.room.near(Vector2(318,300))=="","back of door has no second boss or prize")
			await backfiles(dir)
	await finish()

func backfiles(dir: String) -> void:
	var legacy := {"version":1,"flags":{"gate":true},"bound":"nave","seen":{"nave":true},"gear":{"weapon":"knife","armor":"plate","relic":"lens"},"items":["blade","knife","plate","lens"],"brass":412,"skills":["P1"],"attributes":[2,0,0,0,0,0],"high":false}
	var old := dir+"old.json"
	fixture(old,legacy)
	var prior := FileAccess.get_file_as_bytes(old)
	await boot(old)
	await tap("accept")
	check(g.current=="nave" and not g.flags.has("intake.lot"),"v1 stays in the Nave")
	await action(Vector2(550,500),"intake")
	check(g.current=="intake" and g.intake.has("bridge") and not g.intake.has("mara") and not g.intake.has("dead") and not g.second.has("dead") and not g.second.has("tally"),"legacy landing entry grants no kill, rescue or tally")
	check(g.brass==412 and not g.high and g.skills==["P1"] and g.gear.weapon=="knife" and p.flasks==3 and g.bound=="nave" and g.items==legacy.items,"legacy character and checkpoint intact")
	check(FileAccess.get_file_as_bytes(old+".v1")==prior,"pre-prison original archived")
	await boot(old)
	await tap("accept")
	check(g.current=="nave" and g.second.has("legacy") and g.seen.has("intake"),"upgraded Continue still returns to district")
	var migrated = Ledger.snapshot(g)
	migrated.flags = {"intake.lot":true,"intake.keys":true}
	migrated.items = []
	migrated.bound = "lot47"
	migrated.gear = {"weapon":"","armor":"","relic":""}
	migrated.capacity = 0
	for opened in [true,false]:
		if not opened: migrated.flags.erase("intake.keys")
		var v2 := dir+("open.json" if opened else "locked.json")
		fixture(v2,migrated)
		await boot(v2)
		await tap("accept")
		check(g.second.has("drawer")==opened and g.second.has("keyring")==opened and g.intake.barriers.has("bolt")!=opened,"4D.2 prisoner gets correct drawer state")
	migrated.flags["count.tally"] = true
	check(not Ledger._valid(migrated),"reject orphan tally")
