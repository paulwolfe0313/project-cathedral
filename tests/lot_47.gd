extends "res://tests/demo_harness.gd"

# Production-only rigs and interactions. Run with -- --trial --intake.
const Rig := preload("res://scripts/player/soldier/soldier_rig.gd")
const Kit := preload("res://scripts/player/soldier/regalia.gd")
const Studio := preload("res://scenes/tests/character_studio.tscn")
const PATH := "res://assets/characters/soldier/"
const OUT := "res://reviews/held_sea/4d4/hero/"
const GRID := Vector2i(192,160)
const ORIGIN := Vector2i(96,104)
const GRIPS := {"keys":Vector2(30,-12),"unlock":Vector2(26,-27),"take":Vector2(21,-8),"palm":Vector2(25,-24)}
var review := false
var plate := Image.create_empty(8*112,8*80,false,Image.FORMAT_RGBA8)
var looks := Image.create_empty(8*168,9*96,false,Image.FORMAT_RGBA8)

func _initialize() -> void:
	run.call_deferred()

func image(path: String) -> Image:
	var im := Image.new()
	var code := im.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	check(code==OK and not im.is_empty(),path.get_file()+" loads")
	return im

func assemble(frame: Dictionary,atlas: Image,kit) -> Image:
	var cel := Image.create_empty(GRID.x,GRID.y,false,Image.FORMAT_RGBA8)
	for part in frame.parts:
		if kit.visible_part(part):
			cel.blend_rect(atlas,Rect2i(Rig.rect(part.box)),ORIGIN+Vector2i(Rig.vec(part.at)))
	return cel

func record(cel: Image,x: int,y: int) -> void:
	var dest := Vector2i(x*112,y*80)
	plate.fill_rect(Rect2i(dest,Vector2i(112,80)),Color("252c3b") if (x+y)%2 else Color("191f2c"))
	plate.fill_rect(Rect2i(dest+Vector2i(4,71),Vector2i(104,1)),Color("596473"))
	plate.blend_rect(cel,Rect2i(44,33,112,80),dest)

func compare(cel: Image,expected: Image,id: String,i: int,look: int) -> bool:
	var same := cel.get_data()==expected.get_data()
	var column := [0,33,47,199,71,115].find(i) if id=="motion_56" else -1
	if id=="blade_forms" and i==103: column = 6
	if id=="amber_vial" and i==14: column = 7
	for side in 2:
		if side==1:
			cel.flip_x()
			expected.flip_x()
			same = same and cel.get_data()==expected.get_data()
		if review and column>=0 and side==(look+column)%2:
			var dest := Vector2i(column*168,look*96)
			var left := 5 if side else 19
			looks.fill_rect(Rect2i(dest,Vector2i(168,96)),Color("252c3b") if side else Color("191f2c"))
			looks.fill_rect(Rect2i(dest+Vector2i(4,86),Vector2i(160,1)),Color("596473"))
			looks.blend_rect(cel,Rect2i(left,18,168,96),dest)
	cel.flip_x()
	return same

func reel(id: String) -> void:
	var stem := PATH+"intake/"+id
	var prev := PATH+"trial/"+id
	var original: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(prev+"_rig.json"))
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(stem+".json"))
	var rig := Rig.new(1,true,true)
	rig.revised = true
	rig.production = true
	# Keep checking the preserved intake master separately from the live Count rigs.
	rig.data = JSON.parse_string(FileAccess.get_file_as_string(stem+"_rig.json"))
	var old := image(prev+"_parts.png")
	var new := image(stem+"_parts.png")
	var master := image(stem+".png")
	var frames: Array = rig.data.frames
	var total: int = original.frames.size()+(32 if id=="motion_56" else 0)
	check(total==frames.size() and total==json.frames.size(),id+" master and rig cel counts")
	var tags: bool = rig.data.tags.slice(0,original.tags.size())==original.tags
	for tag in rig.data.tags:
		if tag[0] not in GRIPS: continue
		var ms := 0
		for i in range(tag[1],tag[2]+1): ms += int(frames[i].ms)
		check(tag[2]-tag[1]==7 and ms==roundi(p.INTAKE_DURATION[tag[0]]*1000),tag[0]+" duration and eight cels")
		check(rig.joint(tag[1]+4,"main_grip")==GRIPS[tag[0]],tag[0]+" authored contact")
	check(tags,id+" retained all existing tag positions")
	var timing := true
	var markers := true
	var dressed := true
	var matched := true
	var grounded := true
	var kit := Kit.new()
	kit.revised = true
	kit.production = true
	var counts := 0
	for i in frames.size():
		var frame: Dictionary = frames[i]
		var special: bool = i>=original.frames.size()
		var xy := Vector2i(i%16*192,floori(i/16.0)*160)
		timing = timing and frame.ms==json.frames[i].duration
		markers = markers and frame.joints.size()==19 and rig.joint(i,"origin")==Vector2.ZERO
		var weapons := {}
		for part in frame.parts:
			if part.slot!="weapon": continue
			var v := Rig.vec(part.tip)
			var local := Vector2i(Rig.vec(part.box)+v-Rig.vec(part.at))
			var end := rig.blade(i,part.id)
			markers = markers and new.get_pixelv(local).a==1 and v==end[1] and not weapons.has(part.id)
			weapons[part.id] = true
			if int(part.id)==Kit.CUDGEL:
				markers = markers and end[0].distance_to(end[1])<8.01 and rig.joint(i,"main_grip").distance_to(end[0])>2
		markers = markers and weapons.size()==(0 if special else 6) and rig.blade(i,0).is_empty()
		if not special:
			timing = timing and original.frames[i].ms==frame.ms and frame.joints==original.frames[i].joints
			for look in Kit.LOOKS.size():
				kit.dress(look)
				var same := compare(assemble(frame,new,kit),assemble(original.frames[i],old,kit),id,i,look)
				if not same and dressed: print("OUTFIT mismatch ",id," ",i," ",look)
				dressed = dressed and same
				counts += 1
		kit.prisoner(true)
		var cel := assemble(frame,new,kit)
		var exact := compare(cel,master.get_region(Rect2i(xy,GRID)),id,i,8)
		if not exact and matched: print("MASTER mismatch ",id," ",i)
		matched = matched and exact
		if id=="motion_56" and i>=193 and i<=206:
			kit.prisoner()
			var row := assemble(frame,new,kit).get_used_rect().end.y
			if row!=104: print("ROLL ",i," row ",row)
			grounded = grounded and row==104
		if review and id=="motion_56":
			if i>=226: record(cel,(i-226)%8,floori((i-226)/8.0))
			for row in 3:
				var picks: Array = [[0,27,47,155,167,194,199,203],[66,68,69,70,71,72,73,76],[109,111,112,113,114,115,117,120]][row]
				if i in picks: record(cel,picks.find(i),4+row)
		if review and id=="blade_forms" and i>=96 and i<112 and i%2==0:
			record(cel,floori((i-96)/2.0),7)
	check(timing,id+" original timings and 19 joint positions preserved")
	check(markers,id+" all socket anchors, six painted tips, wood head length and unarmed frames")
	check(dressed,"%s unchanged across %d former outfit-cels, both facings" % [id,counts])
	check(matched,id+" recomposed Lot 47 with wood matches full Aseprite export")
	if id=="motion_56": check(grounded,"unarmed roll grounded on all 14 poses")

func shoot(id: String) -> void:
	if "--capture-lot" not in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var capture := root.get_texture().get_image()
	var success := capture.save_png(OUT+id+".png")==OK
	print("Capture ",id," ",capture.get_size()," ",success)
	capture.resize(capture.get_width()*2,capture.get_height()*2,Image.INTERPOLATE_NEAREST)
	success = success and capture.save_png(OUT+id+"_2x.png")==OK
	if not success: check(false,"write "+id)

func proof_floor(at: Vector2) -> void:
	p.place(at-Vector2(0,.1))
	p.invulnerable = 0
	g._track(0,true)
	await wait_ticks(3)

func keypress(code: Key) -> void:
	var input := InputEventKey.new()
	input.pressed = true
	input.keycode = code
	g._input(input)

func transactions() -> void:
	await proof_floor(Vector2(939,302))
	g.use("drawer")
	await wait_ticks(39)
	check(p.art.clip=="pull" and p.edge().is_empty(),"pull the drawer before reaching through")
	await shoot("pull_contact")
	await wait_ticks(40)
	check(g.second.has("drawer"),"drawer extended")
	g.use("keys")
	await wait_ticks(26)
	check(p.art.clip=="keys" and p.art.pose==230 and p.edge().is_empty(),"search low beyond bars")
	await shoot("keys_contact")
	await wait_ticks(27)
	check(g.second.has("keyring") and not g.flags.has("intake.keys"),"ring taken, lock still closed")
	g.use("unlock")
	await wait_ticks(19)
	check(p.art.clip=="unlock" and p.art.pose==238,"turn key after retrieving it")
	await shoot("bolt_contact")
	await wait_ticks(30)
	check(g.flags.has("intake.keys"),"latch releases after animation")
	await proof_floor(Vector2(837,302))
	g.use("mara")
	await wait_ticks(20)
	check(p.facing==-1 and p.art.clip=="unlock","opposite lock faces Mara's cell")
	await shoot("mara_contact")
	await wait_ticks(25)
	check(g.flags.has("intake.mara"),"release complete")
	await proof_floor(Vector2(374,920))
	g.use("cudgel")
	await wait_ticks(16)
	check(p.art.clip=="take" and p.edge().is_empty(),"cudgel in reach before wield")
	await shoot("collection")
	await wait_ticks(21)
	check(g.gear.weapon=="cudgel" and p.edge().size()==2,"cudgel equipped after reach")
	g.book(0)
	g.hud.book.animate(0)
	await shoot("wood_journal")
	await tap("cancel")
	await wait_ticks(24)
	await proof_floor(Vector2(479,920))
	g.use("vial")
	await wait_ticks(38)
	check(p.flasks==2,"two charges on acquisition")
	p.health = 22
	Input.action_press("drink")
	await wait_ticks(42)
	check(p.flasks==2 and p.art.pose==13 and p.health==22,"prisoner before sip")
	await shoot("vial_before")
	await wait_ticks(2)
	check(p.flasks==1 and p.art.pose==14 and p.health==68,"prisoner after sip")
	await shoot("vial_after")
	Input.action_release("drink")
	p.invulnerable = 0
	p.hit(10,-1)
	await wait_ticks(1)
	check(p.art.clip=="hurt" and p.health==58 and p.flasks==1,"reaction preserves consumed charge")
	await wait_ticks(25)
	if "--capture-lot" in OS.get_cmdline_user_args(): await wait_ticks(100)
	await proof_floor(Vector2(830,920))
	g.use("witness")
	await wait_ticks(32)
	check(p.art.clip=="palm" and p.edge().is_empty(),"open palm at Witness Font with cudgel stowed")
	await shoot("mark")
	await wait_ticks(37)
	await proof_floor(Vector2(580,920))
	g.clean_view = false
	keypress(KEY_F7)
	keypress(KEY_K)
	p.facing = 1
	await tap("attack")
	await wait_ticks(6)
	check(p.art.debug and g.clean_view and p.form=="cross" and g.fx.wake.is_empty(),"normal-speed wood, live geometry, effects disabled")
	await shoot("cudgel_guides")
	await wait_ticks(30)
	await proof_floor(Vector2(477,920))
	p.rest()
	p.facing = 1
	await tap("roll")
	await wait_ticks(7)
	await shoot("roll")
	await wait_ticks(15)
	await tap("attack")
	await wait_ticks(6)
	check(p.form=="counter" and p.active_contact() and p.edge().size()==2,"normal-speed roll counter after barefoot evade")
	await shoot("counter_guides")
	await wait_ticks(36)
	await proof_floor(Vector2(580,920))
	p.rest()
	await tap("power")
	await wait_ticks(15)
	check(p.form=="heavy" and p.active_contact() and p.swing_total>.52,"committed heavy overhead")
	await shoot("heavy_guides")
	await wait_ticks(30)
	keypress(KEY_F7)
	keypress(KEY_K)
	p._cancel()
	await tap("attack")
	await wait_ticks(6)
	check(g.fx.wake.is_empty() and p.art.clip=="cross" and p.active_contact(),"wood still emits no steel trail with effects enabled")
	await shoot("cudgel_clean")
	var rest: float = p.swing_time
	g.equip("cudgel")
	p.sync_equipment()
	check(rest>0 and p.swing_time==0 and p.edge().is_empty() and p.recovering>=rest,"weapon swap stops contact and preserves commitment")
	g.equip("cudgel")
	p.sync_equipment()
	await wait_ticks(25)

func cover() -> void:
	var watch = g.intake.watch
	var old: Vector2 = watch.position
	var was_lower: bool = watch.lower
	watch.lower = true
	for x in [1560,1920]:
		p.place(Vector2(x,919.9))
		p.facing = 1
		watch.position = p.position+Vector2(42,0)
		p.form = "cross"
		p.swing_total = .25
		p.swing_time = p.swing_total*.53
		p.attack_line = 0
		p.sample_strike()
		var hit: bool = watch.touched_by(p,p.blade())
		check(hit==(x==1560),"head meets watch in open lane" if x==1560 else "east barrier stops the same strike")
		p._cancel()
	watch.lower = was_lower
	watch.position = old

func live() -> void:
	check(g.save_path=="" and p.variant==3 and p.art.rig.production and p.barefoot(),"isolated revised production actor")
	check(p.art.kit.selected==Kit.LOT and p.reach==32 and p.edge().is_empty(),"no sword, no steel collider and fist reach")
	var book = g.hud.book
	g.book(0)
	book.animate(0)
	check(book.selected()=="" and book.list.is_empty() and book.preview.kit.selected==Kit.LOT,"empty journal and matching barefoot preview")
	await shoot("empty_journal")
	await tap("cancel")
	await wait_ticks(24)
	for action in GRIPS:
		var start_at: Vector2 = p.position
		p.play_intake(action)
		Input.action_press("move_right")
		await wait_ticks(roundi(p.INTAKE_DURATION[action]*30))
		Input.action_release("move_right")
		check(p.position==start_at and p.art.clip==action and absf(p.intake_phase()-.5)<.04,action+" planted during held input")
		await wait_ticks(roundi(p.INTAKE_DURATION[action]*30)+2)
		check(p.intake_left==0 and p.intake_action=="",action+" releases control")
	await transactions()
	cover()
	check(g.Chronicle._valid(g.Chronicle.snapshot(g)),"valid intake snapshot with cudgel")
	check(p.art.kit.selected[5]==6 and p.reach==46 and p.power_base==17 and p.stagger_power>1,"wood stats and slot")
	book.animate(0)
	check(book.preview.kit.selected==p.art.kit.selected,"wood in journal")
	var rings := Kit.new()
	rings.revised = true
	rings.production = true
	rings.prisoner(true)
	var slots := true
	for i in Kit.SLOTS.size():
		var prior: Array = rings.selected.duplicate()
		rings.cycle(i,1)
		rings.cycle(i,-1)
		slots = slots and rings.selected==prior and rings.choice(i)!=""
	check(slots,"ten independently cycled prisoner slots")
	var on: bool = g.clean_view
	g.clean_view = true
	for direction in [-1,1]:
		p.facing = direction
		p.art.scale.x = direction
		var forms := 0
		var end_ok := true
		var hands := true
		for form in p.Forms.DATA:
			p.form = form
			p.attack_line = -1 if form=="rise" else (1 if form=="plunge" else 0)
			p.airborne = form in ["plunge","air_cut"]
			p.heavy = form in ["heavy","judgement","sundering","plunge"]
			p.swing_total = p.Forms.DATA[form][0]
			var contacts := 0
			for tick in range(30,64):
				p.swing_time = p.swing_total*(1.0-tick*.01)
				p.sample_strike()
				if not p.active_contact(): continue
				var edge: PackedVector2Array = p.edge()
				var center := (edge[0]+edge[1])*.5
				var grip: Vector2 = p.position+p.art.rig.joint(p.art.pose,"main_grip")*Vector2(direction,1)
				var area: Rect2 = p.blade()
				var tip := Rect2(center-Vector2.ONE,Vector2(2,2))
				if p.blade_touches(tip,area): contacts += 1
				if center.distance_to(grip)>8:
					end_ok = end_ok and not p.blade_touches(Rect2(grip,Vector2.ONE),area)
				p.art.kit.selected[5] = 0
				hands = hands and p.edge().is_empty()
				if center.distance_to(grip)>9: hands = hands and not p.blade_touches(tip,area)
				p.art.kit.selected[5] = Kit.CUDGEL
			if contacts>0: forms += 1
			else: print("No contact for ",form)
		check(forms==15,"15 live forms meet a target under wood facing %d" % direction)
		check(end_ok and hands,"no phantom handle or invisible sword facing %d" % direction)
		p._cancel()
	g.clean_view = on
	g.flags["intake.clothes"] = true
	p.sync_equipment()
	book.animate(0)
	check(not p.barefoot() and p.art.kit.selected[4]==0 and p.art.kit.selected[5]==Kit.CUDGEL and book.preview.kit.selected==p.art.kit.selected,"locker change updates both actor and journal, retains current weapon")

func run() -> void:
	if not ("--trial" in OS.get_cmdline_user_args() and "--intake" in OS.get_cmdline_user_args()):
		push_error("Run lot_47.gd with -- --trial --intake")
		quit(1)
		return
	review = "--pose-sheets" in OS.get_cmdline_user_args()
	if review or "--capture-lot" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	await start()
	await live()
	for name in ["motion_56","blade_forms","amber_vial"]: reel(name)
	if review:
		check(plate.save_png(OUT+"native.png")==OK and looks.save_png(OUT+"looks.png")==OK,"native plates")
		plate.resize(plate.get_width()*3,plate.get_height()*3,Image.INTERPOLATE_NEAREST)
		check(plate.save_png(OUT+"enlarged.png")==OK,"enlarged plate")
	g.queue_free()
	await wait_ticks(2)
	var studio = Studio.instantiate()
	root.add_child(studio)
	await wait_ticks(2)
	for key in [KEY_4,KEY_5]:
		var event := InputEventKey.new()
		event.pressed = true
		event.keycode = key
		studio._input(event)
		var expected := Kit.CUDGEL if key==KEY_5 else 0
		check(studio.subjects[0].kit.selected[5]==expected and studio.kit.selected[4]==3,"Studio fitting shortcut "+OS.get_keycode_string(key))
		studio.play()
		await wait_ticks(2)
		check(studio.game.save_path=="" and studio.actor.reach==(46 if expected else 32) and studio.game.current=="nave","Studio disposable district "+OS.get_keycode_string(key))
		studio.play()
	await finish()
