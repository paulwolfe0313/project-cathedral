extends "res://tests/rusk.gd"

# Isolated encounter drills. Resets, direct staging and forced choices live
# here only. See rusk.gd for the two input-only victory runs.
var stills := false

func ev(name: String) -> int:
	for v in f.events:
		if v.event==name: return v.at
	return -1

func incidents(name: String) -> int:
	var n := 0
	for v in f.events:
		if v.event==name: n += 1
	return n

func picture(id: String) -> void:
	if not stills: return
	RenderingServer.frame_post_draw.connect(func():
		var im := root.get_texture().get_image()
		if im.get_width()!=640: im.resize(640,360,Image.INTERPOLATE_NEAREST)
		im.save_png(OUT+id+".png")
		im.resize(1280,720,Image.INTERPOLATE_NEAREST)
		im.save_png(OUT+id+"@2.png")
	,CONNECT_ONE_SHOT)

func reset_at(xp:=146.,xb:=360.,sd:=47) -> void:
	pilot.release()
	Input.action_release("critical")
	g.second.seed_value = sd
	g.skills.clear()
	g.gear.weapon = "cudgel"
	g.Gear.apply_build(g)
	g.enter("yard","ropewalk")
	p = g.hero
	f = g.second.rusk
	p.rest()
	g.second.finish_intro()
	p.place(Vector2(xp,299.85))
	p.invulnerable = 0
	p.facing = 1 if xb>xp else -1
	f.position.x = xb
	f.face = -p.facing
	f.opener = false
	f._go("idle",90)
	f.events.clear()
	await wait_ticks(3)

func until(t: int) -> void:
	for j in 600:
		if f.tick>=t or not g.playing() and g.mode!="play": return
		await physics_frame

func opening(id: String,when:=0) -> void:
	await reset_at(78,464)
	f.opener = true
	f._go("ready",f.FREE)
	var zero: int = f.tick
	if id=="empty":
		p.stamina = 0
		p.exhausted = true
		p.recovery = .50
	if id=="stone":
		g.skills.assign(["P2","P3","P4"])
		g.Gear.apply_build(g)
	var first_dodge := -1
	var clear_x := 0.
	var clear_y := true
	for t in 241:
		if p.can_dodge() and first_dodge<0: first_dodge = t
		if t==0: clear_x = p.position.x
		var rush := id in ["sprint","sprint_escape"]
		pilot.buttons(t,1 if t==when or rush else 0,"roll" if t==when and when>0 else "",rush)
		await physics_frame
		clear_y = clear_y and p.is_on_floor() or p.health<p.max_hp
		if f.tick==ev("lock")+1 and ev("lock")>=0 and id=="wait": picture("lock")
		if f.flying and f.tick==f.first_tick+11 and id=="wait": picture("throw")
		if ev("rest")>=0: break
	pilot.release()
	var safe: bool = id in ["roll","stone","sprint_escape"]
	var chosen := ev("choose")-zero
	var locked := ev("lock")-zero
	var hit := ev("contact")-zero
	var release_tick := ev("release")-zero
	var rest := ev("rest")-zero
	print("ENTRY ",id," dodge first=",first_dodge," choice=",chosen," lock=",locked," release=",release_tick," contact=",hit," free=",rest," hp=",p.health," moved=",snappedf(p.position.x-clear_x,.1)," high=",not clear_y)
	check(incidents("choose")==1 and f.history==["throw"] and chosen>=18 and chosen>=first_dodge and locked>chosen and release_tick>locked,id+" opener, readiness, lock and commitment")
	check((hit<0 and p.health==100) if safe else (hit>release_tick and p.health==83),id+" expected live projectile outcome")
	if id=="wait": check(hit>=60 and hit-chosen<=66,"stationary first danger and readable warning")
	if id in ["roll","stone"]: check(absf(p.position.x-clear_x-102.58)<2,id+" open lane and full distance")

func slide(id: String,dx: float,at: int,xb:=320.,cost:=24.) -> void:
	await reset_at(xb-dx,xb)
	f._choose("hoist")
	var rolled := false
	var swung := false
	var low := 0
	var clip := false
	var min_gap := 200.
	var startx: float = p.position.x
	var bank: float = p.stamina
	var crossed := false
	var deny := ""
	var paid := 0.
	var was := 0.
	for t in 185:
		if f.state=="recover": break
		var press: bool = not rolled and ((at<0 and f.state=="lift" and f.elapsed==16+at) or (at>=0 and f.state=="strike" and f.elapsed==at))
		if press: rolled = true
		var dir := 1 if dx>0 else -1
		pilot.buttons(t,dir if press else 0,"roll" if press else "")
		await physics_frame
		if p.body_stop!="": deny = p.body_stop
		if p.rolling>0 and p.roll_tick==1:
			paid = bank-p.stamina
			was = p.invulnerable
		if p.slide: swung = true
		if p.low_slide: low += 1
		if p.crossed: crossed = true
		if absf(p.position.x-f.position.x)<28.99:
			if not p.low_slide: clip = true
			for box in p.regions(): min_gap = minf(min_gap,box.position.y-f.position.y)
			if p.roll_tick==8: picture(id+"_low")
		if f.state=="strike" and f.elapsed==15: picture(id)
	pilot.release()
	var going: bool = id in ["early","late","wall"]
	print("SLIDE ",id," cost=",paid," protection=",was," move=",snappedf(p.position.x-startx,.01)," low=",low," clearance=",snappedf(min_gap,.1)," stop=",deny," hit=",ev("contact")," hp=",p.health)
	if going:
		check(not swung and not crossed and (f.position.x-p.position.x)*dx>0,id+" stays on original side")
		if id=="late": check(p.health<100,"high swing connects before late attempt")
	else:
		check(swung and crossed and low==16 and not clip and min_gap>=10,id+" full path low and clear")
		check(absf(absf(p.position.x-startx)-102.58)<1 and p.health==100 and absf(paid-cost)<.01 and absf(was-.27)<.01,id+" spend once, full distance and ordinary protection")

func plate_run(id: String,x: float,turn: int) -> void:
	var sideways := id=="stone"
	var signx := float(turn)
	await reset_at(x,x+signx*218)
	if turn<0:
		f.phase = 2
		f.scales.armed[1] = true
	f._choose("drive")
	var here: float = p.position.x
	var gap := 0.
	var pinned_t := -1
	var contact := -1
	var drink := -1
	var healed := -1
	var finished := -1
	var blocked := false
	var old := 0.
	var locked := true
	if id=="heal": p.health = 25
	for t in 350:
		var clock: int = f.tick
		var drink_t: bool = f.pinned and f.elapsed==17 and id=="heal"
		var roll: bool = f.state=="tell" and f.elapsed==42 and id!="danger"
		var dir := -turn if roll else 0
		var what := "roll" if roll else ("drink" if drink_t else "")
		if f.state in ["recover","pin"] and id in ["stone","left","right"]:
			if absf(f.position.x-p.position.x)>42 and (sideways or f.pinned): dir = turn
			elif contact<0 and (sideways or f.pinned) and f.timer>.3:
				dir = turn
				what = "power" if t%2==0 else ""
		if f.state=="tell" and f.elapsed==21: old = f.aim.x
		if f.state=="strike":
			locked = locked and absf(old-f.aim.x)<.1
			if f.elapsed==16: picture(id+"_drive")
		pilot.buttons(clock,dir,what,absf(f.position.x-p.position.x)>80 and dir==turn and not roll)
		await physics_frame
		if id=="danger":
			g.fx.geometry = f.state=="tell" and f.elapsed>=25 and f.elapsed<38
			if f.elapsed==31 and f.state=="tell": picture("diagnostic")
		if p.healing>0 and drink<0: drink = f.tick
		if p.healing>0 and f.elapsed==48: picture("full_drink")
		if p.flasks==1 and healed<0: healed = f.tick
		if p.healing<=0 and healed>=0 and finished<0: finished = f.tick
		if f.state=="recover" and f.elapsed==0: gap = absf(p.position.x-here)
		if f.plate>=0:
			if f.scales.age==28: picture(id+"_warn")
			if f.scales.age==49: picture(id+"_fall")
			if f.scales.age==63: picture(id+"_pin")
			if f.scales.age==65: blocked = not f.scales.latch(f.world_at(f.motion.tip))
		if f.hp<f.maximum and contact<0: contact = f.tick
		if f.pinned and pinned_t<0: pinned_t = f.tick
		if f.state=="idle": break
	pilot.release()
	print("BED ",id," latch=",ev("latch")," impact=",ev("impact")," pin=",pinned_t," release=",ev("unpin")," hurt=",contact," drink=",drink," sip=",healed," end=",finished," hp=",p.health," distance=",gap)
	check(locked,id+" locked position survives retreat")
	if id!="danger": check(absf(gap-102.58)<1,id+" clear outer lane")
	if sideways:
		check(pinned_t<0 and ev("latch")<0 and contact>ev("recover") and contact-ev("recover")<76,"neutral stone permits committed heavy")
	else:
		check(ev("latch")>0 and pinned_t-ev("latch")==54 and ev("unpin")-pinned_t==121 and blocked,id+" exactly one live drop, full pin")
		check(incidents("weight_hurt")==int(id=="danger"),id+" live column damage count")
		if id in ["left","right"]: check(contact>=pinned_t and contact<ev("unpin"),id+" exposed side in cudgel reach")
		if id=="heal": check(healed-drink==42 and finished-drink==78 and finished<ev("unpin") and p.health==71,"complete protected drink with recognition delay")

func bait(id: String,sd:=47) -> void:
	await reset_at(215,425,sd)
	p.health = 36
	var old: int = p.drink_cancels
	if id=="blind": g.room.stones.append(Rect2(321,199,17,101))
	if id=="behind": f.face = 1
	if id=="busy": f._choose("drive")
	if id=="cool": f.reaction_until = f.tick+600
	if id=="hidden": p.get_node("Art").visible = false
	var t0 := -1
	var shown := -1
	var snap := 0.
	var fixed := true
	var cancel := -1
	for t in 88:
		var respond: bool = id in ["lure","unanswered"] and ev("bait")>0 and t==35
		pilot.buttons(f.tick,-1 if respond else 0,"drink" if t==0 else ("roll" if respond else ""))
		await physics_frame
		if t0<0 and p.healing>0: t0 = f.tick
		if p.vial_visible() and shown<0:
			shown = f.tick
			if id=="lure": picture("vial")
		if f.locked:
			if snap>0: fixed = fixed and snap==f.aim.x
			else: snap = f.aim.x
		if p.drink_cancels!=old and cancel<0: cancel = f.tick
		if id=="lure" and t==30: picture("notice")
		if id=="lure" and t==51: picture("bait")
	pilot.release()
	p.get_node("Art").visible = true
	print("BAIT ",id," seed=",sd," bottle=",shown-t0," notice=",ev("noticed")-t0," threat=",ev("bait")-t0," cancel=",cancel-t0," shot=",ev("release")-t0," hp=",p.health," vials=",p.flasks)
	if id=="lure":
		check(shown-t0==15 and ev("noticed")==shown and ev("bait")-shown==8,"visible lift and delayed scoring")
		check(fixed and ev("lock")<cancel and cancel-t0==35 and p.flasks==2 and p.health==36 and f.reaction_until==ev("bait")+600,"real bait and ten second response cooldown")
	elif id=="busy": check(ev("bait")<0 and f.history==["drive"],"no attack swap")
	elif id=="unanswered":
		check(ev("bait")<0 and shown>=0 and p.health>36,"visible drink can go unanswered")
	else: check(ev("bait")<0 and p.health>36,id+" no drink reaction")

func relief(interrupt: bool) -> void:
	await reset_at(210,249 if interrupt else 358)
	f.call_enabled = true
	f.phase = 2
	f._choose("whistle")
	var raised := false
	var no_other := true
	var floor_live := false
	var seen := false
	for t in 550:
		if interrupt: pilot.buttons(t,1,"power" if t==11 else "")
		elif f.helper and f.helper.hp>0: pilot.step(g)
		else: pilot.release()
		await physics_frame
		if t==43: picture("whistle")
		if f.gate>.95 and f.helper and not seen:
			seen = true
			raised = f.helper.position.x>p.position.x and f.helper.position.x>=588 and f.airborne>=120
			picture("gate")
		if f.helper and f.helper.hp>0:
			no_other = no_other and f.state=="yield" and not f.flying
			if f.helper.position.x<533 and not floor_live:
				floor_live = true
				picture("relief")
		if f.state in ["stun","descend"]: break
	pilot.release()
	print("SUMMON interrupt=",interrupt," state=",f.state," age=",f.tick," raised=",raised," seen=",seen," yielding=",no_other," live=",floor_live)
	if interrupt:
		check(ev("cut_call")>0 and ev("reinforced")<0 and f.gate==0 and f.called,"weapon interrupts the call")
	else:
		check(seen and raised and no_other and floor_live and f.state=="descend" and incidents("reinforced")==1,"one watchman at gate, no concurrent attack, returned after defeat")
	f._cleanup()
	check(f.helper==null and g.foes.size()==1 and f.gate==0 and f.plate<0,"clean reinforcement teardown")

func go() -> void:
	if not "--trial" in args or not "--intake" in args or not "--count=retry" in args:
		push_error("Use -- --trial --intake --count=retry")
		quit(2)
		return
	stills = DisplayServer.get_name()!="headless"
	await arena()
	if "--sample" in args:
		await opening("wait")
		await opening("roll",68)
		await slide("right",42,5)
		await slide("corner",29,0,65.)
		await plate_run("danger",494,-1)
		await bait("lure",3)
		await relief(false)
		await finish()
		return
	if "--edges" not in args:
		await opening("wait")
		await opening("roll",68)
		await opening("stone",68)
		await opening("late",86)
		await opening("sprint")
		await opening("sprint_escape",61)
		await opening("empty")
		await slide("right",42,5)
		await slide("left",-42,5)
		await slide("corner",29,0,65.)
		await slide("outer",70,2)
		await slide("last",89,32)
		await slide("early",42,-3)
		await slide("late",42,40)
		await slide("wall",33,5,577.)
		await plate_run("left",146,1)
		await plate_run("right",494,-1)
		await plate_run("stone",320,1)
		await plate_run("heal",146,1)
		await plate_run("danger",494,-1)
	if "--quick" not in args:
		var r := RandomNumberGenerator.new()
		var decline := -1
		var answer := -1
		for sd in range(1,100):
			r.seed = sd
			if r.randf()<.81: answer = sd
			else: decline = sd
			if decline>0 and answer>0: break
		await bait("lure",answer)
		await bait("unanswered",decline)
		for id in ["blind","cool","behind","busy","hidden"]: await bait(id,answer)
		await relief(true)
		await relief(false)
	await finish()