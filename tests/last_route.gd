extends "res://tests/second_route.gd"
# Fresh input against Pilgrimage. Only the separate drills use staged positions.
const OUT5 := "res://reviews/held_sea/4d5/"
var stream := ""
var flags: PackedStringArray
var dir
var foe
var stamp := -1
var recorder := false
var won := -1
var run_start := 0
var sample_fps := 0
var moments := {}
var attack_times: Array = []
var viewing := false

func sample() -> void:
	super.sample()
	if g.intake and g.intake.last:
		var actor = g.intake.last.guard
		trail[-1] += str([actor.state,actor.age,actor.hp,actor.position,actor.resolution,g.intake.barriers.keys(),p.hurt,p.invulnerable])
	actions[-1] += str([Input.is_action_pressed("pack"),Input.is_action_pressed("cancel")])

func expose() -> void:
	frame += 1
	if shots.is_empty(): return
	var picture := root.get_texture().get_image()
	for name in shots:
		picture.save_png(OUT5+stream+name+".png")
	shots.clear()

func new_campaign() -> void:
	g = DEMO.instantiate()
	root.add_child(g)
	p = g.hero
	await wait_ticks(24)
	check(g.physical and g.save_path.is_empty() and g.hud.prefs.path.is_empty() and g.mode=="title","isolated live title")
	started = Engine.get_physics_frames()
	slate("title")
	await wait_ticks(40)
	await tap("accept")
	await wait_ticks(2)
	dir = g.intake.last
	check(g.mode=="collection" and dir!=null,"new opening")
	foe = dir.guard
	check(g.intake.watch==null and g.foes.size()==1,"only one approaching guard")
	check(g.intake.barriers.has("service") and g.intake.barriers.has("wicket"),"both barriers initially")
	await wait_ticks(3)

func follow_intro(skip_at: int) -> void:
	var frames := {54:"question",201:"answer",371:"order",462:"experiment",629:"pivot",714:"returning",754:"key",772:"bolt",786:"hinge",844:"command",957:"ultimatum"}
	for t in 2050:
		if g.mode!="collection": break
		if frames.has(dir.elapsed): slate(frames[dir.elapsed])
		if skip_at>=0 and dir.elapsed>=skip_at:
			await tap("hush")
			break
		await physics_frame
	await wait_ticks(5)
	slate("ready")
	check(g.mode=="play" and not p.story_locked and not p.inspect_safe and p.invulnerable<=0,"released standing")
	check(p.is_on_floor() and p.health==100 and p.stamina==p.max_sp and p.flask_capacity==0,"healthy prisoner")
	check(not g.intake.has("keys") and not g.second.has("drawer") and g.items.is_empty() and g.gear.weapon.is_empty(),"hands empty")
	check(g.intake.has("wicket") and not g.intake.barriers.has("wicket") and g.intake.barriers.has("service"),"open wicket only")
	check(foe==dir.guard and foe.hp==40 and g.foes.size()==1,"same actor")
	if skip_at<0: check(dir.order==5 and dir.elapsed in [1023,1024],"six lines in 17 seconds")
	print("OPEN ",dir.elapsed," ",g.track," ",foe.position," ",p.position)

func fight(heavy_run: bool) -> void:
	var last: int = foe.hp
	var last_p: int = p.health
	var contacts := 0
	var heavy_hit := false
	var hold := -1
	for t in 1280:
		if p.health<=0 or foe.hp<=0: break
		var gap: float = foe.position.x-p.position.x
		var can: bool = g.playing() and p.hurt<=0 and p.rolling<=0 and p.swing_time<=0 and p.recovering<=0 and not p.exhausted
		var close: bool = absf(gap)>27 or gap*p.facing<0
		set_button("move_left",gap<0 and close)
		set_button("move_right",gap>=0 and close)
		var power: bool = can and heavy_run and not heavy_hit and absf(gap)<46 and p.charge==0
		if power and hold<t-1: hold = t+22
		set_button("power",t<hold)
		set_button("attack",can and absf(gap)<34 and t%4==0 and p.charge<=0 and (not heavy_run or heavy_hit))
		if p.charge>.27 and not moments.has("load"):
			moments["load"] = true
			slate("load")
		await physics_frame
		if p.health!=last_p: print("TAKEN ",t," ",p.health," ",foe.age)
		last_p = p.health
		if foe.hp==last: continue
		contacts += 1
		print("CONTACT ",t," ",p.form," ",last-foe.hp," at ",snappedf(gap,.1)," HP ",p.health," ",foe.hp)
		last = foe.hp
		if p.heavy: heavy_hit = true
		if contacts==1: slate("punch")
		if foe.hp<=0: slate("knockout")
	release()
	check(foe.hp==0 and p.health>0 and g.intake.has("subdued"),"real knockout")
	check(not heavy_run or heavy_hit,"chosen blow resolved")
	check(not g.intake.has("dead") and not g.intake.has("pass") and g.brass==0 and not g.intake.has("keys"),"no automatic grant")
	if not heavy_run: check(contacts in [4,5,6],"four to six basic punches")
	await wait_ticks(74)
	slate("down")
	print("END FIGHT ",p.position," ",foe.position," ",foe.state," ",p.health," contacts ",contacts)

func retrieve() -> void:
	await move_to(foe.position.x+15 if foe.position.x<950 else foe.position.x-18)
	await use("search",12)
	slate("pickup")
	await tap("use")
	await wait_ticks(34)
	slate("hook")
	await wait_ticks(55)
	slate("keys")
	check(g.items.count("cudgel")==1 and g.gear.weapon=="cudgel" and g.intake.has("keys"),"one equipped baton and ring")
	check(not g.intake.has("vial") and not g.second.has("keyring") and not g.second.has("drawer"),"no false clue")
	await tap("pack")
	await wait_ticks(26)
	slate("pack")
	check(g.mode=="book","baton in inventory")
	await wait_ticks(50)
	await tap("cancel")
	await wait_ticks(10)
	if "--evidence" in flags:
		await move_to(951)
		await use("fragment",87)
		slate("evidence")
		await wait_ticks(38)
		await tap("accept")
		await wait_ticks(14)
		slate("discrepancy")
		check(g.intake.words.sequence==2 and g.intake.words.speech=="fragment","second line of the transfer")
		await wait_ticks(65)
		check(g.second.has("slip") and not g.second.has("keyring"),"the duplicate transfer")
		await tap("hush")
	await move_to(749)
	await use("service",14)
	slate("service_key")
	check(g.intake.barriers.has("service"),"closed until the wards clear")
	await wait_ticks(22)
	slate("service_hinge")
	await wait_ticks(30)
	check(not g.intake.barriers.has("service") and g.intake.has("service") and g.intake.watch!=null,"real open route and independent officer")
	slate("service")
	if not "--alone" in flags:
		await move_to(829)
		await use("mara",57)
		slate("mara")
		await wait_ticks(66)
	await move_to(682)
	await stairs(false)
	await move_to(392)
	check(g.intake.near(p.position)!="cudgel","no second weapon")
	await move_to(478)
	await use("vial")
	await move_to(576)
	await tap("attack")
	for step in 9:
		await physics_frame
		print("POST ",step," ",p.position," ",p.facing," ",p.form," ",p.edge()," ",g.intake.post)
	slate("baton")
	check(g.intake.post>0 and p.art.kit.selected[5]==6,"real baton contact on practice post")
	await wait_ticks(42)
	await move_to(830)
	await use("witness",36)
	slate("seal")
	await wait_ticks(65)
	check(p.flasks==2 and g.bound=="witness","Seal and Vial")
	for key in flags:
		if key.begins_with("--patrol="): await wait_ticks(key.get_slice("=",1).to_int())
	await move_to(1125)
	await attempt()
	if failed: return
	await move_to(g.intake.pass_pos.x)
	await use("pass")
	await move_to(2125)
	await stairs(true)
	await move_to(1526)
	await use("gate")
	await move_to(1326)
	await use("winch",216)
	slate("bridge")
	await move_to(1446)
	await use("office",40)
	check(g.current=="office","Office reached")
	slate("office")
	await move_to(320)
	await use("rubbing",40)
	await tap("hush")
	await move_to(824)
	await use("ropewalk",40)
	check(g.current=="ropewalk" and g.second.has("rubbing"),"upper route")
	slate("ropewalk")
	await climb(344,344)
	await move_to(537)
	await climb(763,218)
	await move_to(1120)
	await use("intake",70)
	check(g.second.has("stair"),"working two-way stair released")
	slate("shortcut")
	await use("intake",54)
	check(g.current=="intake" and g.intake.has("bridge"),"return to Linen Hall")
	await move_to(143)
	Input.action_press("north")
	for j in 335:
		await physics_frame
		if absf(p.position.y-302)<1.0 and g.intake.step_time==0: break
	Input.action_release("north")
	await wait_ticks(13)
	check(absf(p.position.y-302)<1.0,"walk back up the western stairs")
	await move_to(920)
	await wait_ticks(105)
	check(g.intake.last.guard.hp==0 and g.intake.has("keys") and g.gear.weapon=="cudgel" and not g.intake.barriers.has("wicket") and not g.intake.barriers.has("service"),"open wicket, looted body, same baton")
	slate("home")
	if failed==0 and "--keep-return" in flags:
		check(g.Chronicle.write(OUT5+"end_of_walk.json",g),"saved disposable return fixture")
	await wait_ticks(70)

func run() -> void:
	flags = OS.get_cmdline_user_args()
	assert("--trial" in flags and "--intake" in flags)
	film = "--film" in flags
	for key in flags:
		if key.begins_with("--prefix="): stream = key.get_slice("=",1)
	if film:
		assert(DisplayServer.get_name()!="headless")
		RenderingServer.frame_post_draw.connect(expose)
	await new_campaign()
	if "--trace" in flags: physics_frame.connect(sample)
	await follow_intro(16 if "--quick" in flags else -1)
	if "--loss" in flags:
		for t in 1200:
			if g.mode=="dead": break
			await physics_frame
		slate("lost")
		check(p.health<=0,"genuine loss")
		await wait_ticks(74)
		foe = g.intake.last.guard
		check(p.health==100 and g.mode=="play" and not g.intake.last.intro and foe.hp==40,"immediate safe retry")
		slate("retry")
	if not failed: await fight("--heavy" in flags)
	if not failed and "--short" not in flags:
		await retrieve()
	await wait_ticks(50)
	if "--trace" in flags:
		physics_frame.disconnect(sample)
		print("VERIFY ",trail.size()," inputs ","|".join(actions).sha256_text()," gameplay ","|".join(trail).sha256_text())
	await finish()
