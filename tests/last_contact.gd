extends "res://tests/demo_harness.gd"

# Actual session and controller in a staged Nave. No travel or personal files.
const OUT := "res://reviews/held_sea/4d5/impact/"
const Trace := preload("res://scripts/demo/trajectory.gd")
var pictures := false
var scale := ""
var data := []

func _initialize() -> void:
	run.call_deferred()

func snap(key: String) -> void:
	if not pictures: return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.save_png(OUT+scale+key+".png")==OK,"native capture "+key)

func reset(weapon: String, side := 1) -> void:
	for foe in g.foes:
		if is_instance_valid(foe):
			foe.set_physics_process(false)
			foe.queue_free()
	g.foes.clear()
	for action in ["attack","power","move_right","move_left","roll","jump"]:
		Input.action_release(action)
	g.freeze = 0
	g.shake = 0
	g.fx.commit_gap = 0
	g.fx.shots.clear()
	g.fx.options.reaction = true
	g.fx.geometry = false
	g.gear.weapon = weapon
	g.Gear.apply_build(g)
	p.sync_equipment()
	p.place(Vector2(407,g.room.ground-.12))
	p.facing = side
	p.rest()
	p.invulnerable = 0
	p.inspect_safe = false
	await wait_ticks(14)
	g._track(0,true)

func spawn(kind: String,gap: float,side := 1):
	var f = g.new_opponent()
	f.setup(g,"probe"+str(g.foes.size()),[kind,p.position.x+gap*side,51,g.room.dim.x-51])
	g.room.add_child(f)
	g.foes.append(f)
	f.face = -side
	f.change_state("guard",0)
	f.set_physics_process(false)
	return f

func sweep() -> void:
	var pt := Vector2(389,g.room.ground-20)
	var a := PackedVector2Array([pt,pt+Vector2(6,0)])
	var b := PackedVector2Array([pt+Vector2(28,0),pt+Vector2(34,0)])
	var target := Rect2(pt+Vector2(15,-1),Vector2(2,2))
	check(Trace.swept_contact(g.room,pt,a,b,[target],2.).is_finite(),"motion through a two-pixel target")
	check(not Trace.swept_contact(g.room,pt,[],b,[target],2.).is_finite(),"a fresh action cannot inherit that motion")
	var across := pt+Vector2(0,41)
	check(not Trace.swept_contact(g.room,pt,[],[across,across],[Rect2(across,Vector2.ONE)],3.).is_finite(),"stone behind the player's hand stops contact")

func spacing() -> void:
	for weapon in ["","cudgel"]:
		for side in [-1,1]:
			var range_px := 32 if weapon=="" else 46
			for gap in [22,30,range_px+7,range_px+13]:
				await reset(weapon,side)
				var f = spawn("archer",gap,side)
				var initial: int = f.hp
				var title := ("fist" if weapon=="" else "wood")+"_"+str(side)+"_"+str(gap)
				var contacts := 0
				var start := 0
				var end := 0
				var touch := 0
				var prior: int = f.hp
				var flashes := 0
				var peak := 0.0
				var sample := Vector2.ZERO
				var checked_tip := false
				var accepted := false
				for i in 38:
					set_button("attack",i==0)
					await physics_frame
					if p.active_contact():
						if start==0: start=i
						end = i
						if p.live_edge.size()==2 and absf(p.live_edge[1].x-p.position.x)>peak:
							peak=absf(p.live_edge[1].x-p.position.x)
							sample=p.live_edge[1]-p.position
					if f.art.material: flashes+=1
					if f.hp<prior:
						touch = i
						prior = f.hp
						contacts+=1
						accepted = g.fx.confirmation.get("target")==f.get_instance_id()
						if side==1 and gap==30:
							await snap(title)
							checked_tip = true
					if side==1 and gap==range_px+13 and i==6: await snap(title)
				check((gap!=22 and gap!=30) or contacts==1,title+" near or middle")
				if gap==range_px+13: check(contacts==0,title+" short miss")
				if side==1 and gap==30: check(checked_tip,title+" sampled on contact")
				if gap==range_px+7: check(contacts==1,title+" outer trigger")
				check(contacts<=1 and (contacts==0 or accepted),title+" one confirmation")
				if contacts>0:
					check(flashes==5 and not f.art.material,title+" 5 flash samples then restoration")
					check(initial-f.hp==(8 if weapon=="" else 17),title+" damage")
				var row := [title,start,end,touch,peak,sample,initial-f.hp,p.stamina,flashes]
				data.append(row)
				print("EDGE ",row)

func twins() -> void:
	await reset("")
	var a = spawn("sentinel",32)
	var b = spawn("sentinel",34)
	var c = spawn("sentinel",93)
	await tap("attack")
	for i in 16:
		if p.struck.size()>=2: break
		await physics_frame
	check(p.struck.size()==2 and a.hp==46 and b.hp==46 and c.hp==54,"two independent contacts")
	check(a.art.material and a.art.material!=b.art.material and not c.art.material,"isolated flash instances")
	check(g.freeze<=.034 and g.shake==0,"one jab stop and no shake")
	await snap("twins")
	await wait_ticks(10)
	check(a.hp==46 and b.hp==46 and not a.art.material and not b.art.material,"single payment and flash expires")
	await reset("")
	a = spawn("archer",35)
	g.fx.options.reaction = false
	g.fx.options.blood = false
	await tap("attack")
	await wait_ticks(9)
	check(a.hp<41 and not a.art.material and g.shake==0,"disabled flash, blood and shake")
	await snap("no_flash")

func interruptions() -> void:
	await reset("")
	Input.action_press("power")
	await wait_ticks(20)
	check(p.charge>0,"live loaded heavy")
	var before: float = p.stamina
	p.hit(11,-1,"cudgel",p.position-Vector2(0,34))
	check(not p.charge and not p.queued and p.velocity.y==0 and p.hurt_side==-1,"cancel held heavy without launching")
	g.freeze=0
	await wait_ticks(6)
	await snap("compression")
	await wait_ticks(19)
	check(p.stamina==before and p.swing_time==0 and p.invulnerable>0 and p.hurt==0,"held trigger inert while protection outlives hurt")
	Input.action_release("power")
	await wait_ticks(2)
	await tap("attack")
	await wait_ticks(6)
	await tap("attack")
	var spent: float = p.stamina
	p.invulnerable=0
	p.hit(8,1,"cudgel",p.position-Vector2(0,14))
	check(p.hurt_low and p.queued.is_empty() and p.combo==0 and p.live_edge.is_empty(),"low rear cut clears contact and pending return")
	await wait_ticks(25)
	check(p.swing_time==0 and p.stamina==spent,"no refund, continuation or automatic release")
	for d in ["roll","attack"]:
		await reset("")
		p.hit(12,-1,"cudgel",p.position-Vector2(0,48))
		var ready := 0
		for i in range(1,32):
			set_button(d,i%2==1)
			await physics_frame
			if p.rolling+p.swing_time>0:
				ready=i
				break
		print("READY ",d," ",ready," immune ",p.invulnerable," age ",p.hurt_age)
		check(ready>11 and ready<=19 and p.hurt_high and p.invulnerable>0,d+" fresh after injury")

func outcomes() -> void:
	for role in ["interrupt","resist","break","block","down","dodge"]:
		await reset("")
		var f = spawn("guardian" if role in ["resist","block"] else "sentinel",33)
		f.move = "crush" if f.kind=="guardian" else "cut"
		f.change_state("tell",.89)
		f.timer = .16
		f._pose()
		if role=="resist": f.face=1
		if role=="dodge":
			p.invulnerable=.22
			f.change_state("strike",.23)
			f.set_physics_process(true)
			await wait_ticks(13)
			check(f.evaded and p.health==100 and p.hurt_age==1.,"protected target consumes the active strike")
			await snap("dodge")
			continue
		if role=="down": f.hp=7
		if role=="break": f.poise=.22
		var token: int = f.swing_epoch
		var pressure: float = f.poise
		var cost: int = f.hp
		f.receive(8,.48)
		print("REACTION ",role," hp ",cost,"->",f.hp," pressure ",pressure,"->",f.poise," ",f.state," ",f.reaction)
		match role:
			"break": check(f.guard_break and f.opening>0 and f.state=="stun" and f.reaction=="break","true break")
			"down": check(f.state=="dead" and f.swing_epoch>token and f.hp==0,"lethal priority")
			"interrupt": check(f.timer<.21 and f.state=="stun" and f.opening<=0 and f.swing_epoch>token and f.poise>0,"exposed interruption")
			"resist": check(f.state=="tell" and f.shrug>0 and g.fx.confirmation.material=="brace","planted rear response")
			"block": check(cost-f.hp==5 and g.fx.confirmation.material=="shield","frontal reduction")
		f.art.queue_redraw()
		await snap(role)
		f.set_physics_process(true)
		await wait_ticks(8)
		if role=="down": check(not f.art.material,"no persistent corpse tint")
		if role=="interrupt": check(p.health==100 and f.state=="stun","interruption cancels deferred hit")
		if role=="resist":
			await wait_ticks(14)
			check(f.state=="strike","protected release intact")

func ties() -> void:
	# Stage the same paid punch against a genuinely intersecting active
	# weapon. Only the order of scene children and side of contact change.
	for side in [-1,1]:
		for reversed in [false,true]:
			await reset("",side)
			var f = spawn("sentinel",30,side)
			g.move_child(g.room,0 if reversed else g.get_child_count()-1)
			f.move="cut"
			f.change_state("strike",.23)
			p._strike(0.)
			p.swing_time=p.swing_total*.50
			p.sample_strike()
			var eligible := false
			for cel in range(1,12):
				f.timer=.23-cel/60.
				f._pose()
				for region in p.regions():
					if f.has_contact(region):
						eligible=true
						break
				if eligible: break
			check(eligible and f.touched_by(p,p.blade()),"overlapping active samples")
			# Align the two samples at the end of the next controller tick.
			f.timer+=1./60.
			p.swing_time+=1./60.
			f.set_physics_process(true)
			await wait_ticks(6)
			print("TIE ",side," reversed ",reversed," HP ",p.health," vs ",f.hp," action ",p.action_id," state ",f.state)
			check(f.hp==46 and f.state=="stun" and p.health==100 and f.opening==0,"paid active punch interrupts without trading")
			await wait_ticks(8)
			check(p.health==100 and f.hp==46,"no ghost damage following interrupted check")

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args)
	g=DEMO.instantiate()
	g.save_path=""
	root.add_child(g)
	g.resume_data={"items":["cudgel"],"gear":{"weapon":"","armor":"","relic":""},"flags":{"intake.lot":true},"bound":"nave"}
	g.begin(true)
	p=g.hero
	g.settings[0]=false
	g.settings[1]=false
	g.sound.muted.Master=true
	pictures=DisplayServer.get_name()!="headless"
	scale="double_" if DisplayServer.window_get_size().x>800 else ""
	check(g.current=="nave" and p.variant==3 and g.physical and g.save_path.is_empty() and g.hud.prefs.path.is_empty(),"isolated campaign")
	sweep()
	await spacing()
	await twins()
	await ties()
	await interruptions()
	await outcomes()
	g.sound.stop_all()
	await wait_ticks(25)
	await finish()
