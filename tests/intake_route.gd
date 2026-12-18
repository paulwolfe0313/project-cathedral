extends "res://tests/demo_harness.gd"

# Simulated controls on the actual title scene. No warps or combat safety.
const OUT := "res://reviews/held_sea/4d4/"
var film := false
var late := false
var skip := false
var alternate := false
var section := ""
var started := 0
var frame := 0
var shots := []
var peak := 0.0
var tag := ""
var inputs := PackedStringArray()
var state := PackedStringArray()
var audiocount := 0

func _initialize() -> void:
	run.call_deferred()

func slate(label: String) -> void:
	section = label
	print("NINTH ",tag,label," draw ",frame," tick ",Engine.get_physics_frames()-started," at ",p.position," hp ",p.health)
	if film: shots.append(tag+label)

func expose() -> void:
	frame += 1
	if shots.is_empty(): return
	var image := root.get_texture().get_image()
	for label in shots: image.save_png(OUT+label+".png")
	shots.clear()

func move_to(x: float,limit:=780) -> void:
	for k in limit:
		if absf(p.position.x-x)<4 or p.health<=0: break
		var dx: float = x-p.position.x
		set_button("stride",absf(dx)>54)
		set_button("move_left",dx<0)
		set_button("move_right",dx>0)
		await physics_frame
	release()
	await wait_ticks(11)
	if absf(p.position.x-x)>12: print("TRACE move to ",x," actual ",p.position," ",g.mode," ",p.body_stop)

func release() -> void:
	for action in ["move_left","move_right","stride","roll","attack","power","north","south"]:
		Input.action_release(action)

func use(id: String,time:=52) -> void:
	var key: String = g.room.near(p.position)
	check(id==key,"reach "+id+" by foot, prompt "+key)
	await tap("use")
	await wait_ticks(time)

func stairs(east: bool) -> void:
	var dir := "north" if east else "south"
	Input.action_press(dir)
	for j in 335:
		if j==110: slate("east_stair" if east else "west_stair")
		await physics_frame
		if absf(p.position.y-(302 if east else 920))<1.0 and g.intake.step_time==0: break
	Input.action_release(dir)
	await wait_ticks(9)
	check(absf(p.position.y-(302 if east else 920))<1.0,"twelve steps "+dir+" "+str(p.position))

func attempt() -> void:
	var foe = g.intake.watch
	var current := ""
	var last_hp: int = foe.hp
	var paid := -1
	var until := -1
	var rolled := false
	var blows := {}
	slate("duel")
	for t in 1920:
		if foe.hp<=0 or p.health<=0: break
		var gap: float = foe.position.x-p.position.x
		var side := int(signf(gap))
		var ready: bool = g.playing() and p.hurt<=0 and p.swing_time<=0 and p.rolling<=0
		var dodge: bool = ready and foe.state=="tell" and foe.timer<=.067
		var respond: bool = foe.state=="recover" and ready and paid!=foe.cycle and absf(gap)<43
		if respond:
			paid = foe.cycle
			if foe.move=="overhead": until = t+25
		var close: bool = foe.state=="recover" and ready and absf(gap)>38
		var approach: bool = foe.lower and foe.state not in ["tell","strike","recover","stun"] and absf(gap)>55
		var walk: bool = close or p.facing!=side or respond or approach
		set_button("move_left",walk and side<0)
		set_button("move_right",walk and side>0)
		set_button("stride",close and absf(gap)>42)
		set_button("roll",dodge)
		set_button("attack",respond and foe.move=="check")
		set_button("power",t<until)
		inputs.append(str([walk,side,dodge,respond,t<until]))
		await physics_frame
		state.append(str([p.position,foe.position,p.health,foe.hp,p.form,foe.state,p.body_stop]))
		if not rolled and p.crossing!=null:
			rolled = true
			slate("roll_through")
		if current!=foe.state or last_hp!=foe.hp:
			print("DUEL ",t," ",foe.state," ",foe.move," ",p.form," ",foe.hp," ",p.health," gap ",snappedf(gap,.1))
			current = foe.state
			if current=="tell" and not blows.has(foe.move): slate(foe.move)
			if last_hp>foe.hp:
				if not blows.has(foe.move): blows[foe.move] = p.form
				last_hp = foe.hp
				slate("punish_"+foe.move)
	release()
	check(rolled and p.health==100 and foe.hp==0 and g.flags.has("intake.dead"),"unhurt continuous duel with through-roll")
	check(blows.get("check")=="counter" and blows.get("overhead")=="heavy","both deliberate responses")
	print("TRACE duel ",blows," HP ",p.health," ",foe.hp," inputs ","|".join(inputs).sha256_text()," state ","|".join(state).sha256_text())
	await wait_ticks(72)

func leave_cell(rescue: bool) -> void:
	if rescue:
		await move_to(837)
		await use("mara",34)
		await wait_ticks(22)
		slate("mara_freed")
		await wait_ticks(59)
	else: slate("mara_stays")
	await move_to(683)
	await stairs(false)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args)
	film = "--film" in args
	late = "--late" in args
	skip = "--skip" in args
	alternate = late or skip or "--alone" in args
	tag = "late_" if late else "skip_" if skip else "alone_" if alternate else ""
	if film:
		assert(DisplayServer.get_name()!="headless")
		RenderingServer.frame_post_draw.connect(expose)
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	g.sound.started.connect(func(_a,_b): audiocount+=1)
	await wait_ticks(12)
	if "--quiet" in args:
		g.sound.muted.Master = true
		g.sound.mix_levels(1,1,1)
	started = Engine.get_physics_frames()
	slate("title")
	await tap("accept")
	await wait_ticks(8)
	check(g.current=="intake" and g.save_path=="" and g.hud.prefs.path=="" and not p.inspect_safe and g.physical and p.variant==3,"isolated Version 4 title")
	slate("west")
	if "--quiet" in args: g.clean_view = true
	var guard = g.intake.watch
	if "--blocked" in args:
		await blocked()
		await finish()
		return
	if not alternate:
		await wait_ticks(101)
		slate("patrol")
		await wait_ticks(184)
		slate("locks")
		await wait_ticks(1120)
		print("TRACE count ",guard.calls," ",guard.tally," ",guard.lower," ",guard.position)
		check(g.intake.watch==guard and guard.calls==4 and guard.tally and guard.lower,"20 seconds count, double locks, tally, patrol")
		if g.intake.wing:
			g.intake.wing.actor_free = true
			p.art.visible = false
			g.hud.visible = false
			guard.visible = false
			await wait_ticks(3)
			slate("structure")
			await wait_ticks(3)
			g.intake.wing.actor_free = false
			p.art.visible = true
			g.hud.visible = true
			guard.visible = true
	await use("drawer",39)
	slate("drawer")
	await wait_ticks(43)
	await use("keys",21)
	slate("keys")
	await wait_ticks(34)
	await use("unlock",23)
	slate("bolt")
	await wait_ticks(31)
	check(g.intake.has("keys") and g.intake.door==1,"unlock leaves wedding ring behind")
	await leave_cell(not alternate)
	await move_to(373)
	slate("washhouse")
	await use("cudgel")
	await move_to(479)
	await use("vial")
	check(p.flasks==2 and g.gear.weapon=="cudgel" and p.art.kit.selected[5]==6,"wood in hands and vial")
	if not alternate:
		await move_to(586)
		await tap("attack")
		await wait_ticks(13)
		slate("post")
		await wait_ticks(29)
		await tap("power")
		await wait_ticks(58)
		await move_to(633)
		await tap("roll")
		await wait_ticks(10)
		slate("cloth")
		await wait_ticks(27)
	await move_to(830)
	slate("font")
	if not skip:
		await use("witness",32)
		slate("binding")
		await wait_ticks(55)
		check(g.bound=="witness" and p.flasks==2,"safe handprint")
		slate("bound")
		await wait_ticks(42)
	check(guard==g.intake.watch and g.foes.size()==1,"continuous patrol identity")
	await move_to(992)
	await wait_ticks(35)
	slate("shutter")
	check(g.intake.has("shutter")!=alternate,"Mara outcome")
	await move_to(1125)
	if not alternate or skip:
		slate("mistake")
		for t in 1650:
			if p.health==0: break
			set_button("move_right",p.position.x<1360)
			await physics_frame
		release()
		check(g.mode=="dead","watchman caused actual death")
		await wait_ticks(31)
		slate("death")
		await wait_ticks(101)
		slate("return")
		check(p.health==100 and g.gear.weapon=="cudgel" and p.flasks==2 and absf(p.position.y-(302 if skip else 920))<1,"safe return full")
		if skip:
			await leave_cell(false)
		await move_to(1126)
	await attempt()
	if failed>0 or p.health<=0 or not g.intake.has("dead"):
		await finish()
		return
	slate("fallen")
	await move_to(g.intake.pass_pos.x)
	await use("pass")
	await move_to(2125)
	await stairs(true)
	await move_to(1526)
	await use("gate")
	await move_to(1367)
	slate("east")
	await wait_ticks(56)
	await move_to(1326)
	await use("winch",82)
	slate("chain")
	check(not g.intake.has("bridge") and g.intake.barriers.has("edge"),"no early footing")
	await wait_ticks(104)
	slate("bridge")
	await wait_ticks(126)
	await move_to(837)
	check(p.position.y<303 and p.position.x<860 and g.intake.has("bridge"),"return on foot")
	if late:
		await use("mara")
		check(g.intake.has("mara"),"late release")
	slate("shortcut")
	await move_to(1543)
	await use("locker")
	check(g.gear.weapon=="cudgel" and g.items.has("blade") and not p.barefoot(),"keeper gear retained")
	await move_to(1591)
	await use("nave")
	check(g.current=="nave","normal district access")
	slate("nave")
	await tap("atlas")
	await wait_ticks(40)
	slate("map")
	await wait_ticks(20)
	await tap("cancel")
	await wait_ticks(8)
	await use("intake")
	check(g.current=="intake" and g.intake.watch==null and g.intake.has("pass"),"return after opening")
	slate("passage")
	await wait_ticks(65)
	print("TRACE audio events ",audiocount)
	await finish()

func blocked() -> void:
	# Separate setup at the locked east stair. Leave geometry and timing active.
	var f = g.intake.watch
	while not f.lower: await physics_frame
	g.intake.remember("keys")
	p.place(Vector2(1843,919.8))
	f.position = Vector2(1904,919.8)
	p.facing = 1
	p.invulnerable = 0
	g._track(0,true)
	g.fx.geometry = true
	p.art.debug = true
	await wait_ticks(11)
	await tap("roll")
	await wait_ticks(11)
	slate("blocked")
	check(p.body_stop!="" and not p.crossed and p.position.x<f.position.x,"closed gate prevents crossing")
	await wait_ticks(70)
