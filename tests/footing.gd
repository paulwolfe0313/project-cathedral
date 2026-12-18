extends "res://tests/demo_harness.gd"

const Lane = preload("res://scripts/demo/footing.gd")
const IDS := ["watchman","sentinel","archer","penitent","halberdier","sister","wraith","hound","guardian","pell","antler"]
var watch
const OUT := "res://reviews/held_sea/4d4/watch/"
var pending := ""
var film := false
var captures := false
var rendered := 0

func capture() -> void:
	rendered += 1
	if pending!="":
		assert(root.get_texture().get_image().save_png(OUT+pending+".png")==OK)
		pending = ""
var signature := PackedInt32Array()

func _initialize() -> void:
	run.call_deferred()

func release() -> void:
	for key in ["roll","move_right","move_left","power","attack","stride","jump","north","south"]:
		set_button(key,false)

func prepare() -> void:
	await start()
	check(g.current=="intake" and p.variant==3 and g.physical and p.roll_duration==22.0/60 and g.save_path.is_empty() and g.hud.prefs.path.is_empty(),"367 ms production and isolated storage")
	watch = g.intake.watch
	g.award("cudgel")
	g.equip("cudgel")
	await wait_ticks(2)
	check(p.art.kit.selected[5]==6 and p.reach==46,"equipped wood in real rig")

func setup_fight(x := 1440.0) -> void:
	g.flags["intake.keys"] = true
	watch.lower = true
	watch.collision_layer = 8
	watch.z_index = 3
	watch.patrol = Vector2(1150,1870)
	watch.home_y = 920
	watch.face = -1
	watch.position = Vector2(x,919.85)
	watch.hp = watch.maximum
	watch.poise = watch.maximum_poise
	watch.break_lock = 0
	watch.cooldown = 0
	watch.cycle = 0
	watch.danger = false
	watch.alarm = false
	watch.velocity = Vector2.ZERO
	watch.change_state("patrol",0)
	watch.set_physics_process(true)
	g.fx.enabled = false
	g.freeze = 0
	g.notice_time = 0
	p.place(Vector2(x-136,919.85))
	p.rest()
	p.invulnerable = 0
	p.facing = 1
	p.inspect_safe = false
	g._track(0,true)

func full_fight(spacing: bool) -> void:
	var last := ""
	var strikes := 0
	var dodges := 0
	var cycling := 0
	var rolled := 0
	var returned := {}
	var prior: int = watch.hp
	var before: int = p.health
	var release_t := 0
	var phase := ""
	var clean := true
	for i in 1400:
		if watch.hp<=0 or p.health<=0: break
		var distance: float = watch.position.x-p.position.x
		var side := int(signf(distance))
		var active: bool = g.playing() and p.hurt<=0 and p.swing_time<=0 and p.rolling<=0
		var dodge: bool = not spacing and active and watch.state=="tell" and watch.timer<=.067 and rolled!=watch.cycle
		var back: bool = spacing and watch.state in ["tell","strike"] and absf(distance)<79
		var opportunity: bool = watch.state=="recover" and active and cycling!=watch.cycle
		var closing: bool = watch.state=="recover" and active and (absf(distance)>38 or p.facing!=side)
		var hit: bool = opportunity and absf(distance)<43
		var quick: bool = hit and watch.move=="check"
		var hard: bool = hit and not quick
		if dodge:
			dodges+=1
			rolled = watch.cycle
		if hit:
			cycling = watch.cycle
			if hard: release_t = i+25
		var moving: bool = (closing or p.facing!=side or hit) and not back
		set_button("move_right",(moving and side==1) or (back and side==-1))
		set_button("move_left",(moving and side==-1) or (back and side==1))
		set_button("roll",dodge)
		set_button("attack",quick)
		set_button("power",i<release_t)
		phase = watch.state
		await physics_frame
		if p.crossing==null and Lane.bounds(p.position,Lane.PLAYER).grow(-.02).intersects(watch.body_area()): clean = false
		signature.append(roundi(p.position.x*64))
		signature.append(roundi(watch.position.x*64))
		signature.append(watch.hp)
		signature.append_array(PackedInt32Array([watch.cycle,p.health,p.roll_tick,int(p.crossed),hash(p.form),hash(watch.state),roundi(p.stamina*100),roundi(p.invulnerable*60)]))
		if captures and not spacing and watch.cycle<=2:
			if watch.state=="tell" and watch.motion.local==5: pending = watch.move+"_tell"
			if p.crossing!=null and absf(distance)<5: pending = watch.move+"_slip"
			if watch.hp<prior: pending = watch.move+"_answer"
			if watch.motion.clip=="wrench" and watch.motion.local==3: pending = "wrench"
		if last!=watch.state or watch.hp!=prior or p.health!=before or dodge or hit or p.crossing!=null:
			print("DUEL ",i," ",watch.state," ",watch.move," gap ",snappedf(distance,.1)," ",p.form," ",p.body_stop," roll ",p.roll_tick," hp ",p.health," foe ",watch.hp," submit ",dodge," ",hit)
		last = watch.state
		if watch.hp<prior:
			strikes+=1
			if phase=="recover" and not returned.has(watch.move): returned[watch.move]=p.form
		prior=watch.hp
		before=p.health
	release()
	print("RESULT ",spacing," ",returned," hp ",p.health," foe ",watch.hp," clean ",clean," attacks ",strikes," rolls ",dodges)
	check(clean and watch.hp==0 and p.health==100 and not p.inspect_safe and g.flags.has("intake.dead"),"complete unhurt duel, spacing only "+str(spacing))
	check(returned.has("check") and returned.get("overhead","")=="heavy" and (spacing or returned.check=="counter"),"light and overhead heavy during real recovery")
	await wait_ticks(62)
	check(watch.motion.clip=="corpse" and not Lane.solid(watch) and not g.flags.has("intake.pass"),"corpse and unclaimed pass")

func duty_walk() -> void:
	var identity: int = watch.get_instance_id()
	var initial: Vector2 = watch.position
	var last: Vector2 = initial
	var stride := 0.0
	var descended := false
	for tick in 1500:
		await physics_frame
		stride = maxf(stride,watch.position.distance_to(last))
		last = watch.position
		if watch.lower and not descended:
			descended = true
			print("DUTY enters ",tick," ",watch.position)
	check(descended and watch.calls==4 and watch.tally and stride<=5 and watch.get_instance_id()==identity and watch.position.x<1860,"quiet count, two pairs of checks, tally, continuous step descent and patrol")
	check(not watch.danger and p.health==100 and p.position.distance_to(initial)>300,"no remote aggro or attack")
	g.begin(false)
	watch = g.intake.watch
	await wait_ticks(8)
	watch.noise(Vector2(975,302))
	await wait_ticks(9)
	check(watch.hurried and watch.motion.clip=="shield","chain interruption shields light")
	p.place(Vector2(1870,919.9))
	p.invulnerable = 0
	for i in 780:
		if watch.lower: break
		await physics_frame
	check(watch.lower and watch.position.x<=1846 and watch.calls==0 and p.health==100,"rushed sally port finds a clear entry on the lower lane")
	g.begin(false)
	watch = g.intake.watch
	g.award("cudgel")
	g.equip("cudgel")
	await wait_ticks(5)
	setup_fight()
	p.place(Vector2(1090,919.8))
	p.invulnerable = 0
	watch.position.x = 1165
	watch.route_x = 1150
	await wait_ticks(54)
	check(not watch.danger and watch.cycle==0,"west pier breaks sight")
	watch.noise(p.position)
	await wait_ticks(1)
	check(watch.state=="suspicion","chain behind masonry draws a search")
	await wait_ticks(250)
	check(watch.state in ["return","patrol","turn","tally"] and watch.cycle==0 and p.health==100,"patrol resumes after losing sight")
	for move_id in ["check","overhead"]:
		for d in [19,54]:
			setup_fight()
			p.place(Vector2(watch.position.x-d,919.8))
			p.invulnerable = 0
			watch.cycle = int(move_id=="overhead")
			watch.danger = true
			var n := 0
			var valid := true
			for tick in 115:
				var before: int = p.health
				await physics_frame
				if p.health<before:
					n += 1
					valid = watch.motion.active and watch.state=="strike" and watch.move==move_id
				if watch.state=="recover": break
			print("TICKS ",move_id," ",d," losses ",n," hp ",p.health)
			check(valid and n==1 and p.health==(85 if move_id=="check" else 73),move_id+" live contact once at "+str(d))
	g.freeze = 0

func remove_foes() -> void:
	for f in g.foes:
		f.set_physics_process(false)
		f.queue_free()
	g.foes.clear()
	g.boss = null
	g.fx.shots.clear()
	g.fx.traps.clear()
	g.fx.commit_gap = 0
	g.freeze = 0
	p.place(Vector2(407,g.room.ground-.12))
	p.facing = 1
	p.rest()
	p.invulnerable = 0
	p.last_roll = 0
	release()

func spawn_f(id: String,x: float,live:=false):
	var f
	if id=="watchman":
		f = watch
		f.lower = true
		f.home_y = 920
		f.patrol = Vector2(1150,1870)
		f.position = Vector2(x,919.91)
	else:
		f = g.new_opponent()
		f.setup(g,"probe"+str(g.foes.size()),[id,x,51,g.room.dim.x-51])
		g.room.add_child(f)
		g.foes.append(f)
	f.change_state("guard",0)
	f.set_physics_process(live)
	return f

func drive(action: String,ticks: int) -> void:
	set_button(action,true)
	await wait_ticks(ticks)
	set_button(action,false)

func test_roll(side: int) -> void:
	p.facing = side
	await wait_ticks(2)
	await drive("roll",2)
	await wait_ticks(22)

func immobile(id: String,side: int) -> void:
	if id!="watchman":
		remove_foes()
	else:
		setup_fight()
		watch.set_physics_process(false)
		p.position.x = 1440
	var initial: Vector2 = p.position
	var f = spawn_f(id,p.position.x+side*57)
	var c: float = (f.size_px.x+Lane.PLAYER.x)*.5
	set_button("stride",true)
	await drive("move_right" if side==1 else "move_left",40)
	release()
	var flush := true
	for i in 6:
		await physics_frame
		flush = flush and absf((f.position.x-p.position.x)*side-c)<.02
	check(flush and p.health==100 and absf(p.velocity.x)<.01,id+" nose to nose with no damage or jitter side "+str(side))
	p.place(initial)
	p.invulnerable = 0
	p.rest()
	await test_roll(side)
	var distance: float = (p.position.x-initial.x)*side
	var ok: bool = absf(distance-p.ROLL_DISTANCE)<.01 if not f.massive() else absf(distance-57+c)<.02
	print("TICKS ",id," ",side," ",distance," ",p.body_stop," ",p.crossed)
	check(ok and p.crossed!=f.massive() and p.crossing==null and p.health==100,id+" roll clearance side "+str(side))

func blocked(d: int,what: String,start:=407) -> void:
	remove_foes()
	p.position.x = start
	var f = spawn_f("sentinel",start+d)
	if what=="crowd": spawn_f("hound",start+98)
	await test_roll(1)
	print("TICKS ",what," ",p.position.x," ",p.body_stop," ",p.stamina)
	check(not p.crossed and p.crossing==null and p.position.x<=f.position.x-17.48 and p.stamina>75.9 and p.stamina<81 and p.health==100,"blocked by "+what+" and paid once")

func danger_cases() -> void:
	for reason in ["hurt","paused","death","target","late","moving","interrupt"]:
		remove_foes()
		var f = spawn_f("sentinel",461)
		await wait_ticks(3)
		await drive("roll",2)
		var entered := false
		for tick in 26:
			if reason=="moving": f.position.x += Lane.limit_enemy(f,.5)
			await physics_frame
			if not entered and p.crossing!=null:
				entered = true
				match reason:
					"hurt":
						p.invulnerable = 0
						p.hit(12,1)
					"paused":
						g.mode = "pause"
						p.clear_intent()
						g.mode = "play"
					"death":
						p.health = 0
						p._cancel()
					"interrupt": p._cancel()
					"target": f.hp = 0
			if reason=="late" and p.roll_tick==18 and p.health==100: p.hit(12,1)
		var aside: bool = absf(f.position.x-p.position.x)>17.45 or f.hp==0
		var result: bool = p.crossed and p.position.x>f.position.x if reason in ["target","moving","late"] else p.position.x<f.position.x
		check(entered and aside and result and p.crossing==null and (reason!="late" or p.health==88),"crossing release "+reason)
	for side in [-1,1]:
		remove_foes()
		var f = spawn_f("sentinel",407+side*75,true)
		f.face = -side
		f.change_state("chase",0)
		g.fx.commit_gap = 10
		await drive("move_right" if side==1 else "move_left",70)
		check(p.health==100 and absf((f.position.x-p.position.x)*side-17.5)<.02,"closing bodies side "+str(side))
		p.hit(10,side)
		await wait_ticks(12)
		check((f.position.x-p.position.x)*side>=17.48,"knockback respects the body")
	remove_foes()
	var hound = spawn_f("hound",468)
	await wait_ticks(3)
	var clearance := true
	set_button("move_right",true)
	set_button("jump",true)
	for i in 45:
		await physics_frame
		clearance = clearance and not Lane.bounds(p.position,Lane.PLAYER).grow(-.02).intersects(hound.body_area())
	release()
	check(clearance and p.position.x>hound.position.x+29,"jump a Hound with actual clearance")
	remove_foes()
	var heavy = spawn_f("guardian",438)
	await wait_ticks(3)
	await drive("attack",2)
	await wait_ticks(31)
	check(p.position.x<=heavy.position.x-25+.02 and heavy.hp<heavy.maximum,"attack travel stops while the cudgel connects")
	remove_foes()
	var pinned = spawn_f("sentinel",52,true)
	p.position.x = 33.1
	g.fx.commit_gap = 10
	await wait_ticks(50)
	check(p.position.x>=32.9 and pinned.position.x-p.position.x>=17.48 and p.health==100,"pin against market wall and no contact damage")
	pinned.hp = 0
	await drive("move_right",28)
	check(p.position.x>pinned.position.x,"walk through defeat")

func district() -> void:
	g.award("blade")
	g.equip("blade")
	for id in ["guardian","sentinel","hound"]:
		remove_foes()
		var d: int = {"guardian":62,"sentinel":43,"hound":38}[id]
		var f = spawn_f(id,407+d,true)
		var dodge := false
		var attack := false
		var returned := false
		var roll := -1
		var contact := -1
		var rec := -1
		for tick in 230:
			var x: float = f.position.x-p.position.x
			if f.state=="recover" and rec<0: rec = tick
			var start_roll: bool = not dodge and f.state=="tell" and f.timer<(.16 if id=="sentinel" else .074)
			if start_roll:
				roll = tick
				dodge = true
			var moving: bool = p.rolling<=0 and dodge and tick>roll+2 and not attack
			var answer: bool = moving and absf(x)<49 and f.state=="recover"
			if answer: attack = true
			set_button("roll",start_roll)
			set_button("move_left",moving and x<0)
			set_button("move_right",moving and x>0)
			set_button("attack",answer)
			var window: bool = f.state=="recover"
			await physics_frame
			if f.hp<f.maximum:
				returned = window
				contact=tick
				break
		release()
		print("ANSWER ",id," ",roll," ",rec," ",contact," player ",p.health," foe ",f.hp," switched ",p.crossed)
		check(returned and p.health==100 and p.crossed==(id!="guardian"),id+" evade and deliberate recovery answer")
	g.enter("kiln","court")
	p.flask_capacity = 2
	p.rest()
	p.invulnerable = 0
	var pell = g.foes[0]
	await duel(pell,3200)
	print("BOSS Pell ",p.health," ",pell.hp," ",pell.phase," ",pell.cycle)
	check(pell.hp==0 and pell.phase==2 and p.health>0 and g.flags.has("boss.kiln.pell"),"Pell both phases and campaign reward")
	if g.mode!="play": g.begin(false)
	g.victory_delay = 0
	g.enter("weir","sump")
	g.attributes = [3,1,3,1,0,0]
	g.skills = ["B1","B2","B3","E1","E2","E3","E4"]
	for key in ["shears","plate","band"]:
		g.award(key)
		g.equip(key)
	p.flask_capacity = 3
	p.rest()
	p.invulnerable = 0
	var stag = g.foes[0]
	await duel(stag,3600)
	print("BOSS Antler ",p.health," ",stag.hp," ",stag.phase," ",stag.cycle)
	check(stag.hp==0 and stag.phase==2 and p.health>0 and g.flags.has("boss.weir.antler"),"Antler both phases and campaign reward")

func overlay() -> void:
	g.begin(false)
	watch = g.intake.watch
	await wait_ticks(4)
	setup_fight()
	g.fx.geometry = true
	p.art.debug = true
	var active := false
	for tick in 180:
		if watch.state=="tell" and watch.timer<.067 and not active:
			active = true
			set_button("roll",true)
		await physics_frame
		if p.crossing!=null and absf(p.position.x-watch.position.x)<7: pending = "guides_crossing"
		if p.crossed: break
	release()
	setup_fight(1866)
	watch.set_physics_process(false)
	p.place(Vector2(1834,919.9))
	p.invulnerable = 0
	g._track(0,true)
	await wait_ticks(4)
	await drive("roll",2)
	await wait_ticks(9)
	pending = "guides_gate"
	await wait_ticks(3)
	check(not p.crossed and p.body_stop=="wall" and p.position.x<watch.position.x,"F7 and the closed stair gate")
	await wait_ticks(12)
	g.enter("market","nave")
	remove_foes()
	g.fx.geometry = true
	p.art.debug = true
	g._track(0,true)
	spawn_f("guardian",458)
	await wait_ticks(4)
	await drive("roll",2)
	await wait_ticks(8)
	pending = "guides_guardian"
	await wait_ticks(4)
	check(not p.crossed and p.body_stop=="planted","F7 planted body")

func plate() -> void:
	var data: Dictionary = watch.motion.data
	var page := Image.new()
	assert(page.load_png_from_buffer(FileAccess.get_file_as_bytes(watch.REELS+"watchman.page.png"))==OK)
	var guides := true
	var active := 0
	var counted := 0
	var ink := true
	var soles := true
	for key in data.tags:
		var tag: Dictionary = data.tags[key]
		for i in tag.count:
			var index: int = tag.start+i
			guides = guides and index==counted
			counted += 1
			var row: Array = data.marks[index]
			var hot: bool = key in data.moves and i>=7 and i<=10
			guides = guides and row.size()==17 and hot==row[8]
			if hot: active += 1
			var cell: Rect2 = data.cells[index]
			soles = soles and (key in ["death","corpse"] or maxf(row[14],row[16])==-1)
			for id in [0,2,4,6,9,11,13,15]:
				# Grip and soles may be occluded in a fallen pose.
				var mark: Vector2 = data.anchors[index]+Vector2(row[id],row[id+1])
				var at := Vector2i(cell.position+mark)
				if key in ["corpse","death"] and id!=6: continue
				var found := false
				for y in range(at.y-2,at.y+3):
					for x in range(at.x-2,at.x+3):
						if cell.has_point(Vector2(x,y)) and page.get_pixel(x,y).a>.5: found=true
				if not found: print("INK ",key," ",i," guide ",id)
				ink = ink and found
	check(data.tags.size()==16 and data.cells.size()==188 and data.unique==177,"watchman atlas integrity")
	check(guides and active==8 and counted==188,"eight anatomical markers and eight live cels")
	check(ink and soles,"watchman sockets sample ink and a foot stays planted")

func gate_drill() -> void:
	for timing in [.064,.322]:
		setup_fight(1868)
		p.place(Vector2(1829,919.91))
		p.invulnerable = 0
		watch.danger = true
		var tapped := false
		var seen := false
		var vulnerable := 0
		var before := 100
		for tick in 100:
			var go: bool = not tapped and watch.state=="tell" and watch.timer<=timing
			tapped = tapped or go
			set_button("roll",go)
			await physics_frame
			seen = seen or p.body_stop=="wall"
			if before>p.health: vulnerable = p.roll_tick
			before = p.health
			if watch.state=="recover": break
		release()
		print("GATE ",timing," hp ",p.health," interrupted tick ",vulnerable," seen ",seen)
		check(seen and not p.crossed and p.position.x<watch.position.x,"closed gate refuses the same exit")
		check(p.health==100 if timing<.1 else (p.health==85 and vulnerable>=18 and vulnerable<=22),"committed contact after protection on early roll "+str(timing))

func state_cases() -> void:
	remove_foes()
	var wall = spawn_f("guardian",464)
	wall.change_state("stun",.96)
	await test_roll(1)
	check(p.crossed and p.position.x>wall.position.x+24.98,"posture break opens Guardian flank")
	remove_foes()
	var ghost = spawn_f("wraith",449)
	ghost.move = "veil"
	ghost.change_state("strike",.6)
	await drive("move_right",37)
	check(p.position.x>ghost.position.x and ghost.hurt_regions().is_empty(),"signaled veil has no lane or hurt region")
	remove_foes()
	var f = spawn_f("sentinel",461)
	await wait_ticks(3)
	await drive("roll",2)
	for i in 12:
		if p.crossing!=null: break
		await physics_frame
	var reached: bool = p.crossing==f
	spawn_f("sentinel",509)
	await wait_ticks(24)
	check(reached and not p.crossed and p.position.x<=f.position.x-17.48 and p.stamina==76,"newly occupied landing aborts crossing without another payment")
	remove_foes()
	f = spawn_f("sentinel",461)
	await wait_ticks(3)
	await drive("roll",2)
	for i in 12:
		if p.crossing!=null: break
		await physics_frame
	reached = p.crossing==f
	g.enter("nave","font")
	await wait_ticks(3)
	check(reached and p.crossing==null and not p.crossed and p.roll_tick==0,"room replacement releases crossing before the old actor is freed")
	g.enter("market","nave")

func run() -> void:
	assert("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args())
	await prepare()
	film = "--footing-film" in OS.get_cmdline_user_args()
	captures = "--footing-capture" in OS.get_cmdline_user_args()
	if film:
		assert(DisplayServer.get_name()!="headless")
		if captures: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
		RenderingServer.frame_post_draw.connect(capture)
	else:
		plate()
		await duty_walk()
		await gate_drill()
	for spacing in [false,true]:
		if spacing:
			g.begin(false)
			watch = g.intake.watch
			g.award("cudgel")
			g.equip("cudgel")
			await wait_ticks(5)
		setup_fight()
		await full_fight(spacing)
	if film:
		print("INPUT TRACE ",hash(signature)," draws ",rendered)
		if captures: await overlay()
		finish()
		return
	g.begin(false)
	watch = g.intake.watch
	g.award("cudgel")
	g.equip("cudgel")
	await wait_ticks(5)
	for side in [-1,1]: await immobile("watchman",side)
	g.enter("market","nave")
	for id in IDS.slice(1):
		for side in [-1,1]: await immobile(id,side)
	await blocked(90,"short")
	await blocked(54,"crowd")
	await blocked(54,"wall",1691)
	await blocked(54,"gap",694)
	await danger_cases()
	await state_cases()
	await district()
	print("INPUT TRACE ",hash(signature))
	finish()
