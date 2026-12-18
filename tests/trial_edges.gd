extends "res://tests/demo_harness.gd"
# Trial-only tests. No file I/O or personal slot access.
const DEFLECT := preload("res://scripts/demo/cover.gd")
const ARMAMENT := ["blade","shears","great","knife","tine",""]
var sample_count := 0

func _initialize() -> void:
	run.call_deferred()

func stage(x:=650.0,face:=1) -> void:
	for key in ["attack","power","move_left","move_right","stride","roll","drink","jump","step"]:
		Input.action_release(key)
	p.place(Vector2(x,g.room.ground-.2))
	p.rest()
	p.facing = face
	g.freeze = 0
	await wait_ticks(3)
	p.invulnerable = 0

func start_roll() -> void:
	await tap("roll")
	check(p.rolling>0 and is_equal_approx(p.stamina,76.0),"first tick spends exactly 24")

func turns() -> void:
	for face in [-1,1]:
		for gait in ["still","step","stride"]:
			await stage(650,face)
			var travel := "move_left" if face<0 else "move_right"
			var reverse := "move_right" if face<0 else "move_left"
			if gait!="still":
				Input.action_press(gait)
				Input.action_press(travel)
				await wait_ticks(15)
				Input.action_release(gait)
				Input.action_release(travel)
			Input.action_press("roll")
			await physics_frame
			# just_pressed arrives on the next physics dispatch after injection.
			var first: float = p.position.x
			await physics_frame
			Input.action_release("roll")
			Input.action_press(reverse)
			var held := true
			for tick in 21:
				await physics_frame
				held = held and p.rolling>0 and p.facing==face
			var last: float = p.position.x
			await physics_frame
			check(held and absf((last-first)*face-102.5833)<.1 and p.facing==-face and p.velocity.x*face<0,
				"%s roll %d locks for 22 ticks then reverses"%[gait,face])
			Input.action_release(reverse)
	await stage(1288)
	await start_roll()
	await wait_ticks(26)
	check(p.position.x<1320 and p.rolling==0 and p.velocity.x==0,"wall blocks roll without residual velocity")
	g.enter("market","nave")
	for f in g.foes: f.set_physics_process(false)
	await stage(725)
	await start_roll()
	await wait_ticks(20)
	check(not p.is_on_floor() and p.position.y>g.room.ground and p.invulnerable==0,"gap preserves gravity and ends protection")
	g.enter("nave","font")
	for f in g.foes: f.set_physics_process(false)
	for skip in [false,true]:
		g.skills = ["P4"] if skip else []
		g.Gear.apply_build(g)
		await stage()
		await tap("roll")
		var vulnerable := 0
		for tick in range(1,25):
			var hp: int = p.health
			p.hit(3,1)
			if p.health<hp:
				vulnerable = tick
				break
			await physics_frame
		check(vulnerable==(15 if skip else 18) and p.rolling==0 and p.art.clip=="hurt","first vulnerable hit cancels roll %s tick %d"%[skip,vulnerable])
	g.skills = []
	g.Gear.apply_build(g)

func inputs() -> void:
	for offset in [12,13,14,17,21,22]:
		await stage()
		await start_roll()
		await wait_ticks(offset-2)
		Input.action_press("attack")
		await wait_ticks(2)
		Input.action_release("attack")
		var began := -1
		for elapsed in range(offset,29):
			if p.swing_time>0:
				began = elapsed
				break
			await physics_frame
		print("BUFFER offset ",offset," first ",began)
		check(began==(22 if offset>=14 else -1),"140ms counter acceptance %d"%offset)
	await stage()
	await start_roll()
	await wait_ticks(18)
	await tap("roll")
	await wait_ticks(2)
	check(p.rolling>0 and p.stamina==52 and p.invulnerable>0,"second paid dodge starts on first available tick")
	await stage()
	await tap("attack")
	await wait_ticks(10)
	g.freeze = .09
	await tap("power")
	await tap("attack")
	check(p.queued=="heavy","hit-stop preserves only first eligible intent")
	g.freeze = 0
	p.hit(10,1)
	check(p.queued=="" and p.swing_time==0 and p.hurt>0,"hurt clears pending intent")
	await stage()
	p.stamina = 13
	p.recovery = .12
	await tap("attack")
	await wait_ticks(16)
	await tap("attack")
	check(p.exhausted and p.stamina==0 and p.swing_time==0,"exhaustion refuses second cut")
	await wait_ticks(85)
	check(not p.exhausted and p.stamina>=24,"rearmed after stamina recovery")
	await stage()
	await tap("power")
	await wait_ticks(21)
	await tap("roll")
	check(p.swing_time>0 and p.rolling==0,"no mid-heavy roll cancel")
	await wait_ticks(11)
	check(p.recovering>0 and p.art.clip=="heavy" and not p.active_contact(),"heavy miss holds visible non-damaging recovery")
	await stage()
	await tap("attack")
	await wait_ticks(8)
	await tap("power")
	p.hit(999,1)
	check(g.mode=="dead" and p.queued=="" and p.attack_buffer==0,"death clears follow-up")
	await wait_ticks(113)
	for f in g.foes: f.set_physics_process(false)

func sip_boundary() -> void:
	for n in [41,42,43,78]:
		await stage()
		p.health = 30
		Input.action_press("drink")
		await wait_ticks(2)
		await wait_ticks(n)
		var frame: int = p.art.pose+1
		print("VIAL ",n," elapsed; cel ",frame," remaining ",p.healing," hp ",p.health," flasks ",p.flasks)
		check(p.flasks==(3 if n==41 else 2) and p.health==(30 if n==41 else 76) and (n!=42 or frame==15),"exact vial boundary %d"%n)
		p.hit(5,1)
		await wait_ticks(55)
		Input.action_release("drink")
		check(p.flasks==(3 if n==41 else 2) and p.health==(25 if n==41 else 71),"no lost or repeated sip %d"%n)

func check_edges() -> void:
	await stage()
	p.set_physics_process(false)
	var bad := 0
	var misses := 0
	var max_error := 0.0
	var atlas := {}
	for id in ARMAMENT:
		g.gear.weapon = id
		g.Gear.apply_build(g)
		p.sync_equipment()
		var index: int = p.art.kit.selected[5]
		for key in p.Forms.DATA:
			p.form = key
			p.heavy = key in ["heavy","judgement","pierce","plunge","sundering","rake"]
			p.airborne = key in ["plunge","air_cut"]
			p.attack_line = -1 if key=="rise" else (1 if key=="plunge" else 0)
			p.swing_total = float(p.Forms.DATA[key][0])/p.speed_factor+p.Forms.windup_delta(index,key)
			var active := 0
			for i in ceili(p.swing_total*60):
				p.swing_time = p.swing_total-i/60.0
				p.sample_strike()
				var f = p.art.rig.data.frames[p.art.pose]
				var part := {}
				for surface in f.parts:
					if surface.slot=="weapon" and int(surface.id)==index: part=surface
				if p.active_contact(): active += 1
				for face in [-1,1]:
					p.facing = face
					sample_count += 1
					var edge: PackedVector2Array = p.edge()
					if p.art.live_edge!=p.active_contact(): bad+=1
					if id=="":
						if edge.size()>0 or not part.is_empty() or p.blade_touches(Rect2(p.position+Vector2(face*30,-6),Vector2(1,1)),p.blade()): bad+=1
						continue
					if part.is_empty() or edge.size()!=2:
						bad+=1
						continue
					var tip: Vector2 = p.art.rig.vec(part.tip)
					var grip: Vector2 = p.art.rig.joint(p.art.pose,"main_grip")
					var point: Vector2 = p.position+Vector2(face*(grip.x+(tip.x-grip.x)*p.art.stretch),tip.y)
					max_error = maxf(max_error,edge[1].distance_to(point))
					if not p.active_contact(): continue
					# Test published opaque texels near tip, before grip projection.
					var tex = p.art.rig.texture
					if not atlas.has(tex): atlas[tex] = tex.get_image()
					var region: Rect2i = Rect2i(p.art.rig.rect(part.box))
					var uv := Vector2i(tip-p.art.rig.vec(part.at))+region.position
					var found := false
					for x in range(-2,3):
						for y in range(-2,3):
							var at := uv+Vector2i(x,y)
							if region.has_point(at) and atlas[tex].get_pixelv(at).a>.5: found = true
					if not found:
						if misses<6: print("TIP ",id," ",key," ",i," ",tip," ",part)
						misses+=1
			if active==0: bad+=1
	print("SAMPLED ",sample_count," phase/weapon/facing ticks. Invalid ",bad," missing tips ",misses," maximum raster rounding ",max_error)
	check(bad==0 and max_error<=.501,"edge facing, timing, projected tip and no unarmed steel")
	check(misses==0,"active marker lies on painted weapon within 2 px")
	p.set_physics_process(true)
	g.gear.weapon = "blade"
	g.Gear.apply_build(g)

func crowded() -> void:
	await stage()
	for j in 2:
		var foe = g.foes[j]
		foe.position = Vector2(690+j*8,g.room.ground)
		foe.move = "cut"
		foe.change_state("recover",1.0)
	await tap("attack")
	await wait_ticks(29)
	check(p.struck.size()==2 and g.foes[0].hp==34 and g.foes[1].hp==34,"one damage event per distinct target")
	await stage()
	var wall := DEFLECT.new()
	wall.mount(Vector2(676,475),Vector2(2,66),"metal")
	g.room.add_child(wall)
	await wait_ticks(3)
	await tap("attack")
	await wait_ticks(24)
	check(p.struck.is_empty(),"live thin cover stops active blade")
	wall.queue_free()

func late_cancel() -> void:
	await stage()
	for j in 2:
		var foe = g.foes[j]
		foe.position = Vector2(690+j*8,g.room.ground)
		foe.hp = foe.maximum
		foe.change_state("recover",1.0)
	await tap("attack")
	for i in 18:
		if p.struck.size()>0: break
		await physics_frame
	check(p.struck.size()==2 and g.freeze>0,"real impact starts hit-stop")
	print("CANCEL remaining ",p.swing_time," to dodge ",p.pending_lock(true))
	while p.swing_time>.12: await physics_frame
	await tap("roll")
	var cost: float = p.stamina
	var before := 0.0
	for i in 20:
		if p.rolling>0: break
		before = p.swing_time/p.swing_total
		await physics_frame
	print("CANCEL fraction ",before," rolling ",p.rolling," cost ",cost-p.stamina)
	check(p.rolling>0 and before>0 and before<.12 and cost-p.stamina==24,"buffered connected opener rolls only in last 12 percent")
	await stage()
	p.stamina = 10
	p.recovery = 1
	await tap("roll")
	check(p.rolling==0 and p.invulnerable==0 and p.stamina==10,"unaffordable dodge gives no immunity")

func compare_geometry() -> void:
	var old = DEMO.instantiate()
	var ink = DEMO.instantiate()
	var actors := [old,ink]
	for i in 2:
		var a = actors[i]
		a.set_meta(&"trial_variant",i)
		a.save_path = ""
		root.add_child(a)
		a.begin(false)
		a.hero.set_physics_process(false)
	var tally := 0
	var mismatch := 0
	for item in ARMAMENT:
		for a in actors:
			a.gear.weapon = item
			a.skills = ["EP"]
			a.Gear.apply_build(a)
			a.hero.sync_equipment()
		for attack in p.Forms.DATA:
			var duration: float = float(p.Forms.DATA[attack][0])/old.hero.speed_factor
			for frame in ceili(60*duration):
				for a in actors:
					var body = a.hero
					body.form = attack
					body.swing_total = duration
					body.swing_time = duration-frame/60.0
					body.sample_strike()
				tally += 1
				if old.hero.edge()!=ink.hero.edge() or old.hero.regions()!=ink.hero.regions() or old.hero.active_contact()!=ink.hero.active_contact():
					mismatch += 1
	for i in 20:
		for a in actors: a.hero.art.sample("roll",float(i)/19.2)
		tally += 1
		if old.hero.regions()!=ink.hero.regions(): mismatch+=1
	check(mismatch==0,"A and B identical geometry over %d roll and armed or bare ticks with reach perk, %d mismatches"%[tally,mismatch])
	for a in actors: a.queue_free()

func run() -> void:
	g = DEMO.instantiate()
	g.set_meta(&"trial_variant",3)
	g.save_path = ""
	root.add_child(g)
	g.begin(false)
	p = g.hero
	for f in g.foes: f.set_physics_process(false)
	await wait_ticks(5)
	check(p.variant==3 and p.tuned and p.art.rig.revised and g.hud.prefs.path=="","isolated tuned actor")
	await turns()
	await inputs()
	await sip_boundary()
	await check_edges()
	await crowded()
	await late_cancel()
	await compare_geometry()
	finish()
