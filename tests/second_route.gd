extends "res://tests/intake_route.gd"
# Motion and action helpers are inherited from the original continuous replay.
# Only the explicitly named --count fixtures place a character at a later milestone.

var trail := PackedStringArray()
var actions := PackedStringArray()

func sample() -> void:
	var r = g.second.rusk
	trail.append(str([g.current,g.mode,p.position,p.velocity,p.health,p.stamina,p.flasks,p.form,p.rolling,g.brass,
		r.hp if r else -1,r.position if r else Vector2.ZERO,r.state if r else ""]))
	var mask := 0
	for id in ["move_left","move_right","north","south","jump","roll","attack","drink","use","accept","power","hush","stride"]:
		mask = (mask<<1)+int(Input.is_action_pressed(id))
	actions.append(str(mask))

func run() -> void:
	var a := OS.get_cmdline_user_args()
	assert("--trial" in a and "--intake" in a)
	film = "--film" in a
	if film:
		assert(DisplayServer.get_name()!="headless")
		RenderingServer.frame_post_draw.connect(expose)
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	g.sound.started.connect(func(_a,_b): audiocount+=1)
	await wait_ticks(9)
	started = Engine.get_physics_frames()
	if "--trace" in a: physics_frame.connect(sample)
	slate("title_count")
	await tap("accept")
	await wait_ticks(7)
	check(g.physical and g.save_path=="" and g.hud.prefs.path=="","isolated production logic")
	match g.second.entry:
		"wash": await low()
		"return": await proof()
		"victory": await claim()
		"office","ropewalk": await upper()
		"yard","retry": await reveal()
		"drawer": await first()
		"drained": await shelf()
		_:
			await first()
			if failed==0:
				await leave_cell("--alone" not in a)
				await crossing()
			if failed==0 and "--low-first" in a:
				await move_to(683)
				await stairs(false)
				await low()
				await ascend()
				check(g.second.has("shortcut") and not g.second.has("introduced"),"returned from below before meeting Rusk")
			if failed==0:
				await move_to(1446)
				await use("office",26)
				await upper()
	if "--trace" in a:
		physics_frame.disconnect(sample)
		print("VERIFY ",trail.size()," inputs ","|".join(actions).sha256_text()," gameplay ","|".join(trail).sha256_text())
	print("ROUTE ",g.second.entry," elapsed ",Engine.get_physics_frames()-started," audio ",audiocount," facts ",g.flags)
	await finish()

func first() -> void:
	slate("west_count")
	await wait_ticks(104)
	slate("lantern")
	if "--quick" not in OS.get_cmdline_user_args():
		await wait_ticks(393)
		slate("slack")
		await wait_ticks(35)
	await use("drawer",39)
	slate("drawer_pull")
	await wait_ticks(49)
	check(g.second.has("drawer") and not g.second.has("keyring") and g.intake.barriers.has("bolt"),"drawer stays open and bolt stays shut")
	slate("within_reach")
	await move_to(883)
	await move_to(935)
	await use("keys",24)
	slate("taking_keys")
	await wait_ticks(36)
	check(g.second.has("keyring") and g.intake.barriers.has("bolt"),"holding keys behind the locked door")
	await use("unlock",26)
	slate("key_turn")
	await wait_ticks(25)
	check(g.intake.has("keys") and g.intake.barriers.has("socket") and not g.intake.barriers.has("bolt"),"door stays open behind prisoner")
	await use("slip",21)
	slate("transfer")
	await wait_ticks(49)
	await tap("accept")
	await wait_ticks(17)
	check(g.second.has("slip") and not g.second.has("proof"),"slip independent of proof")
	await tap("hush")
	await tap("pack")
	await wait_ticks(28)
	slate("robe_pack")
	await tap("cancel")
	await wait_ticks(9)

func crossing() -> void:
	await move_to(373)
	slate("wash_count")
	await use("cudgel")
	await move_to(479)
	await use("vial")
	await tap("pack")
	await wait_ticks(25)
	slate("armed_pack")
	await wait_ticks(8)
	await tap("cancel")
	await wait_ticks(12)
	await move_to(830)
	await use("witness",34)
	slate("mark_count")
	await wait_ticks(67)
	# Match the early-rescue patrol cycle when the runner skips both conversations.
	if "--low-first" in OS.get_cmdline_user_args(): await wait_ticks(566)
	await move_to(1125)
	await attempt()
	check(g.bound=="witness" and g.intake.has("dead"),"bound and past first watch")
	if failed: return
	await move_to(g.intake.pass_pos.x)
	await use("pass")
	await move_to(1792)
	await use("desk",12)
	await tap("hush")
	await move_to(2125)
	await stairs(true)
	await move_to(1526)
	await use("gate")
	await move_to(1326)
	await use("winch",181)
	await move_to(1019)
	await wait_ticks(126)
	slate("answering")
	await move_to(895)
	await use("patch",38)
	slate("patch")
	await tap("hush")
	check(g.second.has("knocks") and g.second.has("seen_hatch"),"returned to the source of the knocks")

func climb(x: float,end: float) -> void:
	await move_to(x)
	var act := "north" if end<p.position.y else "south"
	set_button(act,true)
	for t in 360:
		await physics_frame
		if absf(p.position.y-end)<1 and p.ladder.is_empty(): break
	set_button(act,false)
	await wait_ticks(14)
	check(absf(p.position.y-end)<1,"climbed to "+str(end)+" at "+str(p.position))

func upper() -> void:
	if g.current=="office":
		await move_to(320)
		await use("rubbing",30)
		slate("rubbing")
		await tap("accept")
		await wait_ticks(48)
		await move_to(824)
		await use("ropewalk",27)
	check(g.current=="ropewalk","high approach by wire office")
	if failed: return
	slate("drum")
	await climb(344,344)
	await move_to(537)
	slate("catwalk")
	await climb(763,218)
	await move_to(1120)
	await use("intake",85)
	slate("shortcut_open")
	check(g.second.has("stair") and g.current=="ropewalk","stair released on the yard side")
	await move_to(1298)
	slate("threshold")
	await wait_ticks(41)
	await use("yard",19)
	check(g.current=="yard" and g.second.intro,"first reveal started")
	if failed==0: await reveal()

func reveal() -> void:
	var officer = g.second.rusk
	if not officer:
		check(false,"officer loaded")
		return
	slate("approach")
	var was := ""
	var start: Vector2 = p.position
	var old_hp: int = p.health
	var held := true
	for t in 2000:
		if not g.second.intro: break
		if t<153:
			set_button("move_right",true)
			set_button("attack",true)
		else: release()
		if p.position.distance_to(start)>1 or p.swing_time>0 or p.health!=old_hp: held = false
		var id: String = g.second.shot
		if g.second.line>=0: id = "voice"+str(g.second.line)
		if id!=was and id!="":
			was = id
			slate("scene_"+id)
		if t==264: slate("test_weight")
		await physics_frame
	release()
	check(held and not g.second.intro and g.mode=="play" and g.second.has("introduced"),"lock through handoff")
	slate("control")
	var stood := "--stand" in OS.get_cmdline_user_args()
	var roll := false
	for t in 160:
		if p.health<=0: break
		set_button("move_right",t>62 and t<83 and not stood)
		set_button("roll",not stood and t==68)
		await physics_frame
		if p.rolling>0: roll = true
		if t==42: slate("aim")
		if t==76: slate("standing" if stood else "first_response")
		if t==105: slate("first_recovery")
	release()
	print("OPENER health ",p.health," events ",officer.events)
	check(p.health<old_hp if stood else p.health==old_hp and roll,"opener result stand="+str(stood))
	if "--lose" not in OS.get_cmdline_user_args(): return
	for t in 4600:
		if g.mode=="dead": break
		if t%180==0: print("PRESS ",officer.state," ",officer.move," ",officer.position," ",p.position," ",p.health)
		set_button("move_right",p.position.x<officer.position.x)
		set_button("move_left",p.position.x>officer.position.x)
		await physics_frame
	release()
	check(g.mode=="dead","real death")
	if g.mode!="dead": return
	slate("boss_death")
	await wait_ticks(131)
	check(g.bound=="witness" and g.current=="intake" and g.second.has("introduced"),"retry at washhouse")
	if failed: return
	slate("respawn")
	var clock := Engine.get_physics_frames()
	await move_to(751)
	await use("ropewalk",25)
	await move_to(1298)
	await use("yard",39)
	var delta := Engine.get_physics_frames()-clock
	check(delta<900 and not g.second.intro and g.second.rusk.opener,"brief retry "+str(delta)+" ticks")
	slate("retry")
	var bot = preload("res://tests/rusk_driver.gd").new()
	var previous := ""
	var last: int = g.second.rusk.hp
	for t in 7200:
		var r = g.second.rusk
		if r.hp<=0 or p.health<=0: break
		bot.step(g)
		if previous!=r.state:
			previous = r.state
			if r.state=="pin": slate("retry_pin")
			if r.state=="phase": slate("new_plate")
		await physics_frame
	bot.release()
	check(p.health>0 and g.second.has("dead") and g.gear.weapon=="cudgel" and g.level()==1,"continuous first victory with baseline wood")
	if failed: return
	await wait_ticks(145)
	slate("victory_count")
	print("BOSS RUN ",last," to ",g.second.rusk.hp," hero ",p.health," pins ",g.second.rusk.pin_count)
	await claim()
	if failed: return
	await ascend()
	await move_to(895)
	check(g.room.near(p.position)=="archive","tally returns to first patched wall")

func ascend() -> void:
	await move_to(143)
	set_button("north",true)
	for j in 330:
		await physics_frame
		if p.position.y<303: break
	release()
	await wait_ticks(15)
	check(p.position.y<303,"west flight back to cells")

func low() -> void:
	await move_to(1150)
	await use("cistern",41)
	slate("bell")
	await move_to(565)
	await wait_ticks(58)
	slate("worker")
	await move_to(900)
	await use("sluice",138)
	slate("sluice")
	await climb(990,492)
	await move_to(1184)
	await use("lift",39)
	slate("pit")
	await move_to(496)
	await use("call_low",78)
	slate("cage")
	await wait_ticks(106)
	check(p.position.y<302 and g.current=="lift","working service lift")
	await move_to(191)
	await use("strips",30)
	slate("names")
	await move_to(65)
	await use("yard",34)
	check(g.current=="lift" and not g.second.has("dead") and not g.second.has("introduced") and not g.second.has("tally"),"low path stops at the freight seal")
	slate("seal")
	if failed: return
	await move_to(496)
	await use("call_top",190)
	await move_to(746)
	await use("cistern",29)
	await climb(990,344)
	await move_to(66)
	await use("intake",37)
	await move_to(209)
	await shelf()

func shelf() -> void:
	var money: int = g.brass
	slate("dry_shelf")
	await use("shelf",36)
	check(g.brass==money+16 and not g.second.has("shortcut"),"shelf distinct from shortcut")
	await use("shelf",35)
	await use("shelf",32)
	check(g.current=="cistern" and g.second.has("shortcut"),"bar released on washhouse side")
	slate("lower_latch")
	await use("shortcut",36)
	check(g.current=="intake" and g.brass==money+16,"reverse crawl no second purse")
	await move_to(830)

func proof() -> void:
	await use("archive",39)
	await use("archive",31)
	await move_to(293)
	await use("manifest",33)
	slate("thumbprints")
	for j in 4:
		await wait_ticks(66)
		await tap("accept")
		slate("paper"+str(j))
	await move_to(459)
	await use("pipe",24)
	await use("pipe",99)
	slate("three_replies")
	check(g.second.has("reply") and g.second.has("proof") and not g.second.has("freight"),"seal still unused and pipe answered")
	await move_to(660)
	await use("office",134)
	await tap("atlas")
	await wait_ticks(28)
	slate("count_map")
	await tap("recall")
	await wait_ticks(25)
	check(g.mode=="book" and g.hud.book.recording,"journal shows only reached evidence")
	slate("evidence")
	await wait_ticks(103)
	await tap("cancel")
	await wait_ticks(9)
	await use("office",32)
	await move_to(66)
	await use("intake",40)
	await move_to(833)
	await use("confide",46)
	await tap("accept")
	await wait_ticks(55)
	check(g.intake.words.speech=="confide" and g.intake.words.sequence==2,"Mara remembers the cage")
	slate("mara_knows")
	await wait_ticks(85)
	await use("mara",68)
	check(g.intake.has("mara") and g.second.has("told"),"Mara freed after the print")
	await move_to(1446)
	await use("office",28)
	await move_to(501)
	await use("archive",30)
	check(g.current=="archive" and g.second.has("bolt"),"inward return through office")
	await move_to(65)
	await use("intake",34)
	await move_to(1542)
	await use("locker")
	await move_to(1590)
	await use("nave")
	slate("district_count")
	await use("intake",45)
	check(g.current=="intake" and g.second.has("proof"),"evidence survived district trip")

func claim() -> void:
	await move_to(g.second.tally_x)
	slate("loose_tally")
	await use("tally")
	await move_to(586)
	await use("lift")
	await use("lift")
	slate("landing")
	check(g.current=="lift" and g.second.has("freight") and not g.second.has("hatch"),"freight first")
	await use("yard")
	await move_to(78)
	await use("ropewalk")
	await move_to(1120)
	await use("intake")
	check(g.current=="intake" and g.second.has("tally") and not g.second.intro,"tally held on washhouse shortcut")
