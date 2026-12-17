extends "res://tests/demo_harness.gd"

const Kit := preload("res://scripts/player/soldier/regalia.gd")
const Rig := preload("res://scripts/player/soldier/soldier_rig.gd")

func _initialize() -> void:
	run.call_deferred()

func decode(path: String) -> Image:
	var image := Image.new()
	var err := image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	assert(err==OK)
	return image

func atlas() -> void:
	var rig = p.art.rig
	var sheet = JSON.parse_string(FileAccess.get_file_as_string(Rig.MOTION+".json"))
	var source := decode(Rig.MOTION+"_parts.png")
	var kit := Kit.new()
	var tags: bool = rig.data.tags.size()==sheet.meta.frameTags.size()
	for i in rig.data.tags.size():
		var row: Array = rig.data.tags[i]
		var exported: Dictionary = sheet.meta.frameTags[i]
		tags = tags and row==[exported.name,exported.from,exported.to]
	var valid: bool = sheet.frames.size()==rig.data.frames.size()
	for i in rig.data.frames.size():
		var cel: Dictionary = rig.data.frames[i]
		valid = valid and cel.ms==sheet.frames[i].duration and cel.joints.size()==19
		valid = valid and rig.joint(i,"origin")==Vector2.ZERO
		var weapons := {}
		for part in cel.parts:
			if part.slot!="weapon":
				continue
			var at: Vector2 = Rig.vec(part.box)+Rig.vec(part.tip)-Rig.vec(part.at)
			valid = valid and source.get_pixelv(Vector2i(at)).a==1.0
			valid = valid and not weapons.has(part.id)
			weapons[part.id] = true
		valid = valid and weapons.size()==4
	check(valid and tags,"animation tags, timing, all 19 sockets, four distinct painted blade tips per pose")
	for tier in 3:
		kit.dress(tier)
		var file: String = Rig.MOTION+["","_vigil","_warden"][tier]+".png"
		var reference := decode(file)
		var exact := true
		for i in rig.data.frames.size():
			var cel := Image.create_empty(192,160,false,Image.FORMAT_RGBA8)
			for part in rig.data.frames[i].parts:
				if kit.visible_part(part):
					cel.blend_rect(source,Rect2i(Rig.rect(part.box)),Vector2i(Rig.vec(part.at))+Vector2i(96,104))
			var region := reference.get_region(Rect2i(i%16*192,int(i/16.0)*160,192,160))
			if cel.get_data()!=region.get_data():
				print("Mismatch ",tier," ",i)
				exact = false
				break
		check(exact,"all cels match reference pixels for "+Kit.TIERS[tier])

func ground() -> void:
	for key in ["step","","stride"]:
		var gait := "walk" if key=="" else ("run" if key=="stride" else "step")
		p.place(Vector2(650,499.9))
		await wait_ticks(4)
		if key!="":
			Input.action_press(key)
		Input.action_press("move_right")
		await wait_ticks(14)
		var contact := {}
		var worst := 0.0
		var frames := {}
		for tick in 59:
			await wait_ticks(1)
			var a = p.art
			if a.clip!=gait:
				continue
			frames[a.pose] = true
			var half := int(p.stride_phase*2)
			var t := fposmod(p.stride_phase*2,1.0)
			if t<(.49 if key=="stride" else .79):
				var pt: Vector2 = p.position+a.rig.joint(a.pose,"front_foot" if half==0 else "rear_foot")
				if not contact.has(half):
					contact[half] = pt.x
				worst = maxf(worst,absf(pt.x-contact[half]))
			else:
				contact.erase(half)
		print(gait," max contact offset ",worst)
		check(frames.size()>=10 and worst<1.1,gait+" alternating travel-driven support")
		Input.action_release("move_right")
		if key!="":
			Input.action_release(key)
		Input.action_press("move_left")
		await wait_ticks(24)
		check(p.art.scale.x<0 and p.art.clip=="walk","turn and travel left from "+gait)
		Input.action_release("move_left")
		await wait_ticks(12)
		check(p.art.clip=="idle","stop after "+gait)
	g.enter("nave","market")
	Input.action_press("move_left")
	await wait_ticks(45)
	check(p.is_on_wall() and p.art.clip=="idle","blocked inputs leave the gait")
	Input.action_release("move_left")

func traversal() -> void:
	p.place(Vector2(650,499.75))
	await wait_ticks(5)
	Input.action_press("jump")
	var seen := {}
	for i in 61:
		await wait_ticks(1)
		seen[p.art.clip] = true
	Input.action_release("jump")
	check(seen.has_all(["jump","apex","fall","land","idle"]),"ascent, apex, drop, plant, settle")
	await tap("roll")
	check(p.art.clip=="roll" and is_equal_approx(p.art.phase,1.0-p.rolling/p.ROLL_TIME),"tuck on roll clock")
	await wait_ticks(30)
	p.place(Vector2(453,499))
	await wait_ticks(4)
	Input.action_press("north")
	await wait_ticks(21)
	Input.action_release("north")
	await wait_ticks(1)
	var pose: int = p.art.pose
	await wait_ticks(8)
	check(p.art.clip=="ladder" and p.art.pose==pose,"ladder stops on a rung")
	Input.action_press("south")
	await wait_ticks(5)
	Input.action_release("south")
	check(p.art.clip=="ladder" and p.art.pose!=pose,"reverse climb")

func actions() -> void:
	p.place(Vector2(720,499))
	p.rest()
	await wait_ticks(6)
	for action in ["cross","return","thrust","heavy","rise"]:
		while p.recovering>0: await physics_frame
		if action=="rise":
			Input.action_press("north")
		if action=="heavy":
			p.stamina = p.max_sp
			Input.action_press("power")
			await wait_ticks(11)
			check(p.art.clip=="charge","charge held")
			Input.action_release("power")
		else:
			Input.action_press("attack")
		await wait_ticks(2)
		Input.action_release("attack")
		Input.action_release("north")
		var valid := true
		var active := false
		var length_max := 0.0
		var length_min := INF
		var horizontal := 0.0
		while p.swing_time>0:
			var edge: PackedVector2Array = p.edge()
			valid = valid and p.art.clip==action and p.active_contact()==p.art.live_edge
			valid = valid and is_equal_approx(p.art.phase,1-p.swing_time/p.swing_total)
			var length := edge[1].distance_to(edge[0])
			length_min = minf(length_min,length)
			length_max = maxf(length_max,length)
			if p.active_contact():
				active = true
				horizontal = maxf(horizontal,absf(edge[1].x-p.position.x))
			await wait_ticks(1)
		print(action," max horizontal ",horizontal)
		var full_reach: bool = action=="rise" or is_equal_approx(horizontal,74.0 if action=="heavy" else 60.0)
		check(valid and full_reach and active and length_max>length_min+6,action+" actor phase, active blade and projected length")
	while p.recovering>0: await physics_frame
	p.invulnerable = 0
	p.stamina = p.max_sp
	await tap("attack")
	p.hit(10,1)
	check(p.art.clip=="hurt" and not p.active_contact() and not p.art.live_edge,"damage cancels clip and contact immediately")
	await wait_ticks(60)
	await tap("drink")
	check(p.art.clip=="drink","flask")
	p.invulnerable = 0
	p.hit(999,-1)
	await wait_ticks(53)
	check(p.art.clip=="death" and p.art.pose==p.art.last_pose,"death holds until respawn")

func encounter() -> void:
	g.enter("market","nave")
	g.clean_view = true
	var foe = g.foes[0]
	var ink = foe.get_child(1)
	p.place(Vector2(foe.position.x+39,479.9))
	p.facing = -1
	p.rest()
	await wait_ticks(5)
	ink.sentinel_pose()
	check(foe.kind=="sentinel" and foe.state=="tell" and ink.clip=="tell","Market warning wired to the current melee state")
	var contacts := 0
	var timed := true
	var before: int = foe.hp
	await tap("attack")
	for tick in 29:
		await wait_ticks(1)
		if foe.hp!=before:
			contacts += 1
			timed = timed and p.art.live_edge and p.active_contact() and p.blade_touches(foe.hurtbox(),p.blade())
			ink.sentinel_pose()
			timed = timed and ink.clip=="hurt" and g.shake==0
			before = foe.hp
	check(contacts==1 and timed and foe.hp==foe.maximum-20,"one visible left-facing contact, interrupted warning and unchanged damage")
	foe.receive(foe.hp,1)
	ink.sentinel_pose()
	check(ink.clip=="defeat" and ink.phase==0,"death replaces stagger on the real Sentinel")
	g.enter("nave","font")
	g.gear.weapon = "knife"
	g.gear.armor = "plate"
	g.Gear.apply_build(g)
	await wait_ticks(4)
	check(p.art.kit.selected[5]==4 and p.art.kit.selected[0]==2 and p.reach==47,"inventory swaps blade and armor on the live actor")
	g.gear.weapon = "blade"
	g.gear.armor = ""
	g.Gear.apply_build(g)
	Input.action_press("move_left")
	Input.action_press("power")
	await wait_ticks(14)
	var leg: int = p.art.rig.leg_pose
	await wait_ticks(7)
	check(p.art.clip=="charge" and leg>=0 and p.art.rig.leg_pose!=leg,"feet keep moving during a slow charged advance")
	Input.action_release("power")
	Input.action_release("move_left")
	await wait_ticks(44)

func studio_controls() -> void:
	g.queue_free()
	await wait_ticks(2)
	var studio = load("res://scenes/tests/character_studio.tscn").instantiate()
	root.add_child(studio)
	studio.choose("return")
	var subject = studio.subjects[0]
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_T
	studio._input(key)
	key.keycode = KEY_L
	studio._input(key)
	key.keycode = KEY_N
	studio._input(key)
	var pose: int = subject.pose
	key.keycode = KEY_F
	studio._input(key)
	key.keycode = KEY_M
	studio._input(key)
	await wait_ticks(7)
	check(studio.slow and studio.frozen and subject.pose==pose and pose==subject.first_pose+1 and subject.scale.x<0,"pause and step survive a facing and equipment change")
	key.keycode = KEY_N
	key.shift_pressed = true
	studio._input(key)
	check(subject.clip=="return" and subject.pose==subject.first_pose,"reverse frame step")

func run() -> void:
	await start()
	check(g.scene_file_path==ProjectSettings.get_setting("application/run/main_scene") and p.art.rig.motion and not p.art.playing,"startup actor has one physics clock")
	atlas()
	await encounter()
	await ground()
	await traversal()
	await actions()
	await studio_controls()
	finish()
