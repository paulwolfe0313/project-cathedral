extends "res://tests/demo_harness.gd"
# Direct drill spawns in production rooms. All contacts, damage, knockback,
# camera movement, sound playback, ordering and respawns are live.
const DESCENT := preload("res://scripts/player/descent.gd")
const OUT := "res://reviews/held_sea/4d4/hero/"
var injuries := 0
var swallows := 0
var sip_tick := 0
var thud_tick := -1
var story := false

func _initialize() -> void:
	run.call_deferred()

func injury(source: String,_hp: int) -> void:
	if source=="fall": injuries += 1

func audio(event: String,_node: Node) -> void:
	if event=="land": thud_tick = Engine.get_physics_frames()
	if event=="drink":
		swallows += 1
		sip_tick = Engine.get_physics_frames()

func cues(key: String,earliest: int,played:=false) -> int:
	var total := 0
	for row in g.second.cue_log:
		if row[0]==key and row[1]>=earliest and (not played or row[3]): total += 1
	return total

func place(x: float,y: float) -> void:
	p.place(Vector2(x,y-.1))
	p.rest()
	p.facing = -1
	p.invulnerable = 0
	g._track(0,true)
	await wait_ticks(4)

func snap(id: String) -> void:
	if not story or DisplayServer.get_name()=="headless": return
	chapter(id)
	capture(id)

func capture(id: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	check(frame.save_png(OUT+id+".png")==OK,id+" native")
	frame.resize(frame.get_width()*2,frame.get_height()*2,Image.INTERPOLATE_NEAREST)
	check(frame.save_png(OUT+id+"_2x.png")==OK,id+" doubled")

func chapter(id: String) -> void:
	if story: print("CHAPTER ",id," frame=",Engine.get_frames_drawn()," tick=",Engine.get_physics_frames()," actor=",p.position)

# Check a landing from just before a departure. A cinematic take includes
# optional stills, avoiding any instrumentation that advances the controller.
func landing(id: String,loss: int,minimum:=false) -> void:
	var before := injuries
	var baseline: int = p.fall.impacts
	var start := Engine.get_physics_frames()
	chapter(id)
	var screamed := false
	var air := false
	var braced := false
	var peak: float = p.position.y
	for i in 210:
		await physics_frame
		peak = minf(peak,p.position.y)
		if i==20 and id=="jump": await snap("jump_high")
		if i==17 and id=="shelf": await snap("shelf_drop")
		if p.fall.cry_tick>=0 and not screamed:
			screamed = true
			await snap(id+"_cry")
		if p.art.clip=="plummet" and p.fall.distance>255 and not air:
			air = true
			await snap(id+"_air")
		if p.fall.impacts!=baseline: break
	if p.fall.impacts==baseline:
		check(false,"%s missing contact at %s, mode %s" % [id,p.position,g.mode])
		return
	var event: Dictionary = p.fall.last
	var cost: int = DESCENT.cost(event.loss,event.speed,p.max_hp)
	var lethal: bool = cost>=event.hp
	var voice: int = event.voice
	var contact: int = event.tick
	var hp: int = p.health
	var wanted := int(cost>0)
	var cue: String = event.impact
	var count := cues(cue,start,true)
	var position_ok: bool = event.loss>=loss if minimum else event.loss==loss
	check(position_ok and p.is_on_floor() and p.fall.impacts==baseline+1,id+" measured descent %d" % event.loss)
	check(injuries-before==wanted and hp==maxi(0,event.hp-cost) and event.charge==cost,id+" one charge on hard contact only")
	if cost:
		check(cue==("fall_crunch" if lethal else "fall_hard") and count==1 and cues(cue,contact)==1,id+" impact plays once on contact")
		if lethal and not g.sound.library.available("fall_crunch"):
			check(thud_tick==contact,id+" lower layer shares the exact crunch tick")
		check(g.mode==("dead" if lethal else "play") and p.art.clip==("death" if lethal else "brace"),id+" impact pose")
		await snap(id+"_contact")
	elif event.loss<=168:
		check(not screamed and cues("fall_cry",start)==0 and not event.gasp and p.fall_brace<=0,id+" no fright or lock on safe descent")
	if event.loss>=224:
		check(voice>=0 and voice<contact and cues("fall_cry",voice,true)==1 and g.second.cry==null,id+" airborne cry once, cut on contact")
	if id=="jump":
		print("JUMP units ",event.start-peak," gravity ",p.GRAVITY," launch ",p.JUMP," impact ",event.speed)
		check(event.start-peak>81 and event.start-peak<84,"ordinary jump height")
	var held := 0
	while p.fall_brace>0 and held<42:
		held += 1
		if held>=10 and not braced:
			braced = true
			await snap(id+"_brace")
		await physics_frame
	if cost>0 and not lethal:
		check(braced and p.fall_brace==0 and event.ready-contact==held and p.can_dodge(),id+" planted then controllable")
		await snap(id+"_rise")
	await wait_ticks(8)
	check(injuries-before==wanted and p.health==hp and p.fall.impacts==baseline+1,id+" stationary contact never reapplies damage")
	print("LOG ",id," release_y=",snappedf(event.start,.01)," floor_y=",snappedf(event.contact,.01)," px=",event.loss,
		" surface=",event.surface," rel=",snappedf(event.speed,.1)," support=",snappedf(event.support_speed,.1),
		" hp=",event.hp,"->",hp," events=",injuries-before," cry=",voice," contact=",contact," cue=",cue,
		" played=",count," recovery=",held," bound=",event.bound)
	if lethal:
		await wait_ticks(112)
		check(g.mode=="play" and p.health==p.max_hp and g.current=="intake" and p.position.distance_to(g.room.marks[event.bound])<1 and not p.fall.active and g.second.cry==null,id+" clean respawn at "+str(event.bound))
		await snap(id+"_return")

func thresholds() -> void:
	var monotone := true
	var prior := 0
	for px in 621:
		var charge := DESCENT.cost(px,640,100)
		monotone = monotone and charge>=prior and ((px<560)==(charge<100)) and ((px<=168)==(charge==0))
		prior = charge
	check(monotone,"full monotonic curve and exact outer thresholds")
	check(DESCENT.cost(560,284.9,200)==0 and DESCENT.cost(560,285,200)==200,"minimum relative closing speed")
	for i in DESCENT.HEIGHTS.size():
		var h: int = DESCENT.HEIGHTS[i]
		check(DESCENT.cost(h,640,200)==[0,20,76,150,200][i],"percent of maximum at %d" % h)
		for height in [h-1,h,h+1]:
			if g.current!="ropewalk": g.enter("ropewalk","office")
			p.place(Vector2(100,819.9-height))
			p.rest()
			p.invulnerable = 4
			await landing("threshold_%d" % height,height)
	if g.current!="ropewalk": g.enter("ropewalk","office")
	p.place(Vector2(100,595.9))
	p.health = 1
	await landing("one_hp",224)

func west(id: String,origin: int,mode: String) -> void:
	if g.current!="ropewalk": g.enter("ropewalk","office")
	await place(201 if mode=="hit" else 217,origin)
	if story: await wait_ticks(36)
	match mode:
		"run":
			Input.action_press("stride")
			Input.action_press("move_left")
			await wait_ticks(21)
			Input.action_release("stride")
			Input.action_release("move_left")
		"roll": await tap("roll")
		"hit": p.hit(10,-1)
		"jump":
			Input.action_press("jump")
			Input.action_press("move_left")
			await wait_ticks(30)
			Input.action_release("jump")
			Input.action_release("move_left")
		_:
			Input.action_press("move_left")
			await wait_ticks(32)
			Input.action_release("move_left")
	await landing(id,820-origin)

func reel() -> void:
	await place(249 if story else 293,218)
	await snap("near_ledge")
	await wait_ticks(135 if story else 3)
	Input.action_press("jump")
	await landing("jump",0)
	Input.action_release("jump")
	if story: await wait_ticks(36)
	Input.action_press("south")
	Input.action_press("jump")
	await wait_ticks(2)
	Input.action_release("jump")
	Input.action_release("south")
	await landing("shelf",126)
	if story:
		await wait_ticks(36)
		await uninterrupted()
		return
	await west("survive",344,"walk")
	await west("fatal",218,"walk")

func walk_to(x: float) -> void:
	var sign_x := signf(x-p.position.x)
	var action := "move_right" if sign_x>0 else "move_left"
	Input.action_press(action)
	for tick in 180:
		await physics_frame
		if (x-p.position.x)*sign_x<3: break
	Input.action_release(action)
	await wait_ticks(7)
	check(absf(x-p.position.x)<5,"walk to "+str(x))

func uninterrupted() -> void:
	# After the single trial placement these are remapped actions only.
	# Return to full HP by drinking the actual two available charges.
	await walk_to(211)
	await wait_ticks(36)
	await snap("shelf_edge")
	await walk_to(135)
	await landing("survive",476)
	await wait_ticks(42)
	chapter("bait")
	await tap("drink")
	await wait_ticks(30)
	await snap("bait_lift")
	Input.action_press("move_right")
	await tap("roll")
	Input.action_release("move_right")
	await wait_ticks(8)
	await snap("bait_roll")
	await wait_ticks(40)
	check(p.drink_cancels==1 and p.health==19 and p.flasks==2 and swallows==0,"clean drink cancel during take")
	for i in 2:
		chapter("sip_"+str(i))
		await tap("drink")
		await wait_ticks(40)
		await snap("drink_"+str(i))
		await wait_ticks(5)
		await snap("drink_"+str(i)+"_after")
		await wait_ticks(54)
	check(p.health==p.max_hp and p.flasks==0 and swallows==2,"two sips to full")
	chapter("return_by_ladder")
	await walk_to(337)
	Input.action_press("north")
	for tick in 338:
		await physics_frame
		if p.position.y<219 and p.ladder.is_empty(): break
	Input.action_release("north")
	await wait_ticks(20)
	check(roundi(p.position.y)==218,"ladder back to unguarded lip")
	await walk_to(211)
	await wait_ticks(54)
	await snap("fatal_edge")
	await walk_to(135)
	await landing("fatal",602)
	await wait_ticks(78)

func rescues() -> void:
	g.enter("ropewalk","office")
	await west("run",344,"run")
	await west("roll",344,"roll")
	await west("struck",344,"hit")
	await west("jump_lip",344,"jump")
	p.place(Vector2(100,343.9))
	p.rest()
	await wait_ticks(37)
	var release: float = p.fall.start_y
	var current: float = p.fall.distance
	var voice: int = p.fall.cry_tick
	check(current>140 and voice>=0,"long drop in progress")
	g.book(0)
	await wait_ticks(8)
	check(p.fall.distance==current and p.fall.start_y==release and not p.fall.voiced and g.second.cry==null,"book pauses fall and stops cry")
	await tap("cancel")
	await landing("resume",476)
	p.place(Vector2(100,343.9))
	p.rest()
	await wait_ticks(35)
	p.place(Vector2(300,217.9))
	await wait_ticks(7)
	check(not p.fall.active and g.second.cry==null and p.health==p.max_hp,"true placement clears history")
	p.place(Vector2(100,343.9))
	p.rest()
	await wait_ticks(28)
	# No continuous campaign seam currently exists. Move a live falling body
	# by one artificial room offset and translate the release reference too.
	p.position.y += 35
	p.fall.translate(35)
	await landing("translated_seam",441)
	p.place(Vector2(100,343.9))
	p.rest()
	p.invulnerable = 0
	await wait_ticks(48)
	p.hit(8,1)
	await landing("mid_descent_hit",476)
	await place(337,344)
	Input.action_press("south")
	await wait_ticks(39)
	check(not p.ladder.is_empty() and not p.fall.active,"ladder attached")
	await wait_ticks(208)
	Input.action_release("south")
	check(roundi(p.position.y)==820 and p.health==p.max_hp,"entire ladder descent")
	await place(300,218)
	for h in [126,122,126,122,106]:
		Input.action_press("south")
		Input.action_press("jump")
		await wait_ticks(2)
		Input.action_release("jump")
		Input.action_release("south")
		await landing("step_%d" % h,h)
	g.enter("nave","loft")
	p.place(Vector2(453,277.9))
	p.rest()
	p.dropping = .25
	await wait_ticks(30)
	Input.action_press("north")
	await wait_ticks(4)
	check(not p.ladder.is_empty() and not p.fall.active and g.second.cry==null,"Nave actual falling ladder catch")
	await wait_ticks(79)
	Input.action_release("north")
	check(roundi(p.position.y)==302 and p.health==p.max_hp,"restored support on reaching Nave landing")
	await place(367,302)
	await tap("jump")
	await landing("one_way_return",0)
	g.enter("lift","yard")
	await place(497,300)
	check(g.second.place.call_lift(),"lift descends")
	await wait_ticks(176)
	check(absf(p.position.y-599)<1.5 and p.health==p.max_hp and not p.fall.active,"riding down 299 px safely")
	check(g.second.place.call_lift(),"lift ascends")
	await wait_ticks(30)
	p.place(Vector2(497,269.9))
	await landing("rising_deck",126,true)
	check(p.fall.last.support_speed < -20 and p.fall.last.surface=="metal","moving floor changes closing speed")
	g.enter("cistern","intake")
	p.place(Vector2(1110,267.9))
	p.rest()
	await landing("cistern_tread",148)
	await place(1184,492)
	p.place(Vector2(1184,267.9))
	await landing("shallow",224)
	check(p.fall.last.surface=="metal" and p.fall.last.charge>0,"foundry grate has metal contact with no cushioning")
	g.enter("intake","lot47")
	await place(950,302)
	Input.action_press("move_right")
	await wait_ticks(170)
	Input.action_release("move_right")
	check(p.position.x>1300 and roundi(p.position.y)==302 and p.health==p.max_hp,"seated bridge is continuous")
	await place(682,302)
	Input.action_press("south")
	await wait_ticks(271)
	Input.action_release("south")
	check(roundi(p.position.y)==920 and p.health==p.max_hp and p.is_on_floor(),"full west stair safe")
	await place(1587,302)
	Input.action_press("south")
	await wait_ticks(271)
	Input.action_release("south")
	check(roundi(p.position.y)==920 and p.health==p.max_hp and p.is_on_floor(),"full east stair safe")
	g.enter("market","nave")
	p.place(Vector2(810,210))
	var count := injuries
	await wait_ticks(62)
	check(g.mode=="dead" and injuries==count and p.fall.active,"pit uses unsupported death only")
	await wait_ticks(132)
	check(g.mode=="play" and g.second.cry==null and not p.fall.active and injuries==count,"no pit crunch or voice on return")

func constraints() -> void:
	g.enter("ropewalk","office")
	await place(210,344)
	await wait_ticks(6)
	check(p.drop_view()>30 and roundi(p.position.y)==344,"gentle edge look leaves actor planted")
	p.place(Vector2(52,343.9))
	p.rest()
	Input.action_press("move_left")
	await wait_ticks(27)
	Input.action_release("move_left")
	check(p.is_on_wall() and p.fall.active,"wall contact keeps support origin")
	await landing("wall",476)
	p.place(Vector2(100,343.9))
	p.rest()
	await wait_ticks(26)
	g.equip("cudgel")
	await wait_ticks(32)
	check(p.fall.active and p.art.kit.selected[5]==0 and p.position.y>700,"changed held weapon during descent")
	Input.action_press("roll")
	await landing("swap_late_roll",476)
	Input.action_release("roll")
	check(p.stamina==p.max_sp and p.queued=="" and p.health==19,"no roll, stale queue or fall evasion at contact")
	g.equip("cudgel")
	var prefs = g.hud.prefs
	var prior: Array = prefs.values.duplicate()
	for index in [0,3,6]: prefs.values[index] = 0
	prefs.values[4] = 1
	prefs.apply()
	p.place(Vector2(100,343.9))
	p.rest()
	await landing("accessible",476)
	check(p.health==19 and g.clean_view and not g.settings[0] and g.sound.levels.x==0,"same consequence when muted and effects disabled")
	prefs.values = prior
	prefs.apply()
	await place(100,820)
	p.place(Vector2(100,343.9))
	await wait_ticks(34)
	check(p.fall.voiced,"real cry before room reset")
	g.enter("office","ropewalk")
	await wait_ticks(5)
	check(g.second.cry==null and not p.fall.active and p.health==p.max_hp,"true room transition silences and clears fall")
	g.enter("ropewalk","office")
	await place(400,218)
	# Follow the actual traveling deck. Start clear of its end overlap.
	var deck = g.second.place
	var start := injuries
	p.place(Vector2(deck.deck_point.x,217.9))
	await wait_ticks(219)
	check(absf(p.position.x-deck.deck_point.x)<5 and p.position.x>560 and p.health==p.max_hp and injuries==start,"rides Ropewalk's suspended deck")

func lift_drink(ticks: int,ready:=true) -> void:
	await place(298,218)
	p.health = 22
	p.flasks = 1
	if not ready:
		p.stamina = 1
		p.exhausted = true
		p.recovery = 2
	Input.action_press("drink")
	await wait_ticks(ticks)
	Input.action_release("drink")

func drinks() -> void:
	g.enter("ropewalk","office")
	for timing in [41,42,43]:
		var drinks_before := swallows
		var cancels: int = p.drink_cancels
		await lift_drink(timing)
		Input.action_press("roll")
		# Input.action_press issued in physics_frame latches next tick.
		await wait_ticks(2)
		var cancel: bool = timing<42 and p.drink_cancel_enabled
		var pending: bool = timing<42
		var paid: float = p.max_sp-p.stamina
		print("SIP tick=",timing," swallows=",swallows-drinks_before," HP=",p.health," stock=",p.flasks," stamina=",paid," cancel=",p.drink_cancels-cancels)
		check((p.rolling>0)==cancel and (p.healing==0)==cancel and p.drink_cancels==cancels+int(cancel),"dodge boundary tick %d" % timing)
		check(p.flasks==int(pending) and p.health==(22 if pending else 68) and absf(paid-(p.roll_cost if cancel else 0))<.01,"one payment at tick %d" % timing)
		if not pending: check(sip_tick==Engine.get_physics_frames()-1-(timing-42),"swallow started on transaction")
		await wait_ticks(56)
		Input.action_release("roll")
		check(swallows-drinks_before==int(not cancel) and p.rolling==0 and p.healing==0 and p.queued=="" and p.flasks==int(cancel),"no repeat, stale effect or buffered roll")
		drinks_before = swallows
		await lift_drink(timing+2)
		p.hit(10,1)
		check(p.healing==0 and p.hurt>0 and p.flasks==int(timing<42) and p.health==(12 if timing<42 else 58) and swallows-drinks_before==int(timing>=42),"hit after tick %d" % timing)
		await wait_ticks(22)
	await lift_drink(10)
	check(not p.vial_visible(),"stowed vial")
	await wait_ticks(10)
	check(p.vial_visible(),"lifted vial")
	p.art.hide()
	check(not p.vial_visible(),"invisible art gives no signal")
	p.art.show()
	await tap("roll")
	await wait_ticks(66)
	check(not p.vial_visible() and p.flasks==int(p.drink_cancel_enabled),"vial hidden after completion or cancellation")
	await lift_drink(30,false)
	await tap("roll")
	check(p.healing>0 and p.rolling==0,"rejected exhausted dodge retains drink")
	await wait_ticks(56)
	check(p.flasks==0 and p.health==68,"exhausted actor finishes")
	await place(295,218)
	p.health = 22
	Input.action_press("roll")
	await wait_ticks(26)
	await tap("drink")
	await wait_ticks(63)
	Input.action_release("roll")
	check(p.health==68 and p.rolling==0,"held roll does not cancel")
	await place(295,218)
	p.health = 22
	await tap("attack")
	await tap("drink")
	check(p.healing==0 and p.swing_time>0,"committed attack denies drink")
	await wait_ticks(35)
	g.enter("nave","font")
	await place(654,500)
	p.health = 22
	await tap("drink")
	await wait_ticks(31)
	await tap("roll")
	check((p.rolling>0)==p.drink_cancel_enabled and p.flasks==2,"same legal cancel in old district")

func district_geometry() -> void:
	# Isolate world contacts from combat and keep the actual floor, water,
	# ladders, room hazards, HP, movement, audio and effects. Never saved.
	var previous: Dictionary = g.fallen.duplicate()
	for room in g.Encounters.POPULATION:
		for name in g.Encounters.POPULATION[room]:
			g.fallen[room+"."+name] = true
	for row in [["nave","loft"],["loft","nave"],["market","nave"],["sump","nave"],["court","nave"],["cell","loft"],["weir","sump"],["kiln","court"]]:
		g.enter(row[0],row[1])
		for ladder in g.room.ladders:
			var before := injuries
			await place(ladder[0],ladder[1])
			Input.action_press("south")
			await wait_ticks(ceili((ladder[2]-ladder[1])*60/121.0)+5)
			Input.action_release("south")
			check(roundi(p.position.y)==ladder[2] and not p.fall.active and p.is_on_floor() and injuries==before,"safe %s ladder %s" % [g.current,ladder])
		match g.current:
			"nave":
				await place(939,434)
				Input.action_press("move_left")
				await wait_ticks(16)
				Input.action_release("move_left")
				await landing("bench",66)
				await place(526,302)
				Input.action_press("south")
				await tap("jump")
				Input.action_release("south")
				await landing("nave_direct",198)
			"loft":
				p.place(Vector2(128,287.9))
				p.rest()
				p.dropping = .19
				await landing("loft_shortcut",452)
			"market":
				p.place(Vector2(122,289.9))
				p.rest()
				p.dropping = .19
				await landing("market_shortcut",190)
			"sump":
				p.place(Vector2(1090,291.9))
				p.rest()
				p.dropping = .19
				await landing("sump_shortcut",368)
				check(p.fall.last.surface in ["wet","water"],"Sump water stays a physical floor")
			"court":
				await place(711,480)
				Input.action_press("grip")
				await wait_ticks(12)
				check(g.room.world.rope.held and not p.fall.active,"actual Countercourt rope catch")
				Input.action_release("grip")
				await wait_ticks(28)
				check(p.is_on_floor() and not p.fall.active and p.health==p.max_hp,"rope release from rest")
			"cell":
				p.place(Vector2(314,180.9))
				p.rest()
				p.dropping = .19
				await landing("cell_to_floor",127)
			"kiln","weir":
				await place(251,g.room.ground)
				await tap("jump")
				await landing(g.current+"_level",0)
	g.fallen = previous

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if "--trial" not in args or "--intake" not in args or "--count=fall" not in args:
		push_error("Run with -- --trial --intake --count=fall")
		quit(1)
		return
	story = "--falls-film" in args
	if story: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	await start()
	p.injured.connect(injury)
	g.sound.started.connect(audio)
	check(g.save_path=="" and g.current=="ropewalk" and g.physical and p.art.kit.selected[5]==6,"production prisoner with wood and no persistence")
	check(p.drink_cancel_enabled==("--classic-sip" not in args),"comparison switch is isolated")
	if "--classic-sip" not in args:
		await reel()
		if not story:
			await thresholds()
			await rescues()
			await constraints()
			await district_geometry()
	if not story: await drinks()
	await finish()
