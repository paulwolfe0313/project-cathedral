extends "res://tests/rusk_drills.gd"

var books := []

func run_inputs(style: String,sd: int) -> void:
	var x: int = {"press":245,"retreat":422,"weave":250,"wait":42,"sip":188}[style]
	var r: int = {"press":425,"retreat":508,"weave":412,"wait":298,"sip":396}[style]
	await reset_at(x,r,sd)
	if style=="sip": p.health = 67
	f._go("idle",51 if style=="sip" else 16)
	var aim := Vector2.INF
	var tracks := true
	var seen := -1
	var prior := ""
	var late := false
	var long_wait := 0
	var highest := 0
	var safe := true
	var elapsed := 0
	var sample := []
	var warning_at := {}
	for j in 820:
		if p.health<=0 or f.hp<=0: break
		var where := 0
		var what := ""
		match style:
			"press":
				where = 1
				if j%76==9: what = "attack"
			"retreat":
				where = -1 if j%123<52 else 0
			"weave":
				where = 1 if j%133<74 else -1
				if j%165==53: what = "roll"
			"sip":
				if j%250==1: what = "drink"
				if j%250==36:
					where = -1
					what = "roll"
		pilot.buttons(j,where,what)
		await physics_frame
		elapsed = f.tick
		if f.state=="idle": long_wait += 1
		else: long_wait = 0
		highest = maxi(long_wait,highest)
		if f.locked and f.state in ["tell","strike","lift"]:
			if aim==Vector2.INF: aim = f.aim
			elif aim!=f.aim: tracks = false
		else: aim = Vector2.INF
		if f.history.size()!=seen:
			seen = f.history.size()
			if seen>0:
				var who: String = f.history.back()
				if who==prior: late = true
				prior = who
				if f.tick<warning_at.get(who,0): late = true
				warning_at[who] = f.tick+f.Selector.MOVES[who].cool
				safe = safe and (f.plate<0 or f.scales.landed) and not f.flying
				sample.append({"at":f.tick,"move":who,"reject":f.choices.rejected.duplicate(),"scores":f.choices.weights.duplicate()})
		if f.flying and f.state not in ["strike","recover"]: safe = false
		if not p.crossing and f.airborne<=1 and absf(p.position.x-f.position.x)<28.99: safe = false
	pilot.release()
	books.append({"style":style,"seed":sd,"ticks":elapsed,"first":sample,"hits":incidents("contact"),"health":p.health})
	print("POLICY ",style," seed ",sd," t",elapsed," HP ",p.health," top idle ",highest," picks ",f.history)
	check(tracks and not late and safe,style+" seed "+str(sd)+" cooldown, locked target and threat exclusivity")
	check(sample.size()>=2 and highest<260,style+" seed "+str(sd)+" no stalled lane")

func counter(miss: bool) -> void:
	await reset_at(270,313)
	f._choose("check")
	var delay := -1
	var rolled := false
	var swung := false
	var whiff := false
	var heavy := false
	for j in 115:
		if ev("rest")>0 and f.tick>ev("rest")+22: break
		var press: bool = f.state=="tell" and f.elapsed==21
		var reply: bool = f.state=="recover" and p.rolling<=0
		var dx: float = f.position.x-p.position.x
		var dir := -1 if press else (1 if reply and not miss else 0)
		var use: bool = reply and not swung and (dx<56 or miss)
		var what := "roll" if press else (("power" if miss else "attack") if use else "")
		pilot.buttons(j,dir,what,reply and dx>64 and not miss)
		if use: swung = true
		await physics_frame
		rolled = rolled or p.rolling>0
		whiff = whiff or p.missed
		heavy = heavy or p.heavy
		if p.missed: picture("whiff")
		if f.hp<f.maximum:
			picture("counter")
			delay = ev("hurt")-ev("recover")
			break
	pilot.release()
	print("REPLY missed=",miss," gap=",f.position.x-p.position.x," attack=",p.form," dmg=",f.maximum-f.hp," wait=",delay," heavy=",heavy," whiff=",whiff)
	if miss: check(whiff and heavy and f.hp==f.maximum,"missed heavy outside reach")
	else: check(rolled and p.health==100 and delay>=0 and delay<39,"fast counter in missed shield-check opening")

func weapon(id: String) -> void:
	await reset_at(311,345)
	g.gear.weapon = id
	g.Gear.apply_build(g)
	p.sync_equipment()
	f.move = "drive"
	f._go("recover",76)
	pilot.buttons(0,1,"attack")
	await physics_frame
	pilot.release()
	await wait_ticks(36)
	print("WEAPON ",id," ",p.form," damage=",f.maximum-f.hp)
	check(f.hp<f.maximum and p.health==100,id+" against Rusk's live hurt regions")

func safety() -> void:
	await reset_at(131,352)
	var b = f.scales
	var pt := Vector2(146,299)
	pilot.buttons(0,1,"roll")
	await physics_frame
	pilot.release()
	await wait_ticks(32)
	check(f.plate<0 and b.ready_at(0) and not b.ready_at(1),"ordinary crossing cannot trigger the scale")
	check(not b.latch(Vector2(146,282)) and not b.latch(Vector2(183,299)) and not b.latch(Vector2(494,299)),"reject a high, glancing or unarmed plant")
	f.phase = 2
	b.armed[1] = true
	check(b.latch(pt) and not b.latch(Vector2(494,299)),"one active weight")
	f._go("idle",430)
	await wait_ticks(229)
	check(f.plate<0 and not b.ready_at(0) and b.ready_at(1) and not b.latch(pt),"spent bed must rewind")
	await wait_ticks(141)
	check(b.ready_at(0),"restored when spent timer expires")
	await reset_at(146,360)
	f._choose("throw")
	g.room.stones.append(Rect2(239,162,18,138))
	await wait_ticks(75)
	check(ev("cover")>0 and ev("contact")<0 and p.health==100,"weight uses terrain-first projectile collision")
	await reset_at(138,291)
	f._choose("drive")
	await wait_ticks(21)
	f.receive(9,12)
	check(f.state=="stun" and ev("break")>0 and not f.flying,"posture break interrupts before launch")
	await reset_at(138,291)
	f._choose("throw")
	await wait_ticks(23)
	check(f.flying,"active cast before death cleanup")
	f.receive(f.hp,1)
	check(f.hp==0 and not f.flying and f.plate<0 and f.helper==null,"no post-death attack")

func go() -> void:
	if not "--trial" in args or not "--intake" in args or not "--count=retry" in args:
		push_error("Use -- --trial --intake --count=retry")
		quit(2)
		return
	stills = DisplayServer.get_name()!="headless"
	await arena()
	await counter(true)
	await counter(false)
	for id in ["cudgel","blade","knife","shears","tine","great"]: await weapon(id)
	if not "--brief" in args:
		for style in ["press","retreat","weave","wait","sip"]:
			for sd in [3,4,47]: await run_inputs(style,sd)
		var storage := FileAccess.open(OUT+"policies.json",FileAccess.WRITE)
		storage.store_string(JSON.stringify(books,"\t"))
		storage.close()
	await safety()
	await finish()