extends "res://tests/demo_harness.gd"
const Studio = preload("res://scenes/tests/character_studio.tscn")
const Rig = preload("res://scripts/player/soldier/soldier_rig.gd")
const Kit = preload("res://scripts/player/soldier/regalia.gd")
var studio

func _initialize() -> void:
	run.call_deferred()

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait_ticks(2)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait_ticks(2)

# Read the original encoded pixel values, before any alpha-border processing.
func raw_png(path: String) -> Image:
	var source := Image.new()
	if source.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:
		check(false,"PNG decode "+path)
	return source

func artwork(index: int) -> void:
	var rig := Rig.new(index)
	var n: int = Rig.HEIGHTS[index]
	var path := Rig.PATH % n
	var atlas := raw_png(path+"_parts.png")
	var nearest := not rig.texture.get_image().has_mipmaps()
	for suffix in ["","_parts","_vigil","_warden"]:
		var cfg := ConfigFile.new()
		nearest = nearest and cfg.load(path+suffix+".png.import")==OK
		nearest = nearest and not cfg.get_value("params","mipmaps/generate",true) and cfg.get_value("params","compress/mode",-1)==0
	check(nearest and studio.subjects[0].texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"%d px lossless nearest, no mipmaps" % n)
	var valid: bool = rig.data.frames.size()==6
	var ordered := true
	var tagged := true
	var joints := true
	var sheet_meta = JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	var kit := Kit.new()
	for pose in 6:
		var frame: Dictionary = rig.data.frames[pose]
		joints = joints and frame.joints.size()==19 and rig.joint(pose,"origin")==Vector2.ZERO
		joints = joints and rig.joint(pose,"front_foot").y==-1 and rig.joint(pose,"rear_foot").y==-1
		var previous := -1
		tagged = tagged and frame.ms==sheet_meta.frames[pose].duration and frame.ms>0
		for part in frame.parts:
			ordered = ordered and int(part.order)>=previous
			previous = int(part.order)
			var region := Rect2i(Rig.rect(part.box))
			valid = valid and Rect2i(Vector2i.ZERO,atlas.get_size()).encloses(region)
	check(valid and ordered and tagged,"%d px atlas bounds, pose order and saved timing" % n)
	check(joints,"%d px 19 sockets with stable feet" % n)
	for tier in 3:
		kit.dress(tier)
		var file: String = path+["","_vigil","_warden"][tier]+".png"
		var sheet := raw_png(file)
		var exact := sheet.get_size()==Vector2i(1152,160)
		var distinct := {}
		for pose in 6:
			var sample := sheet.get_region(Rect2i(pose*192,0,192,160))
			var frame := Image.create_empty(192,160,false,Image.FORMAT_RGBA8)
			for part in rig.data.frames[pose].parts:
				if kit.visible_part(part):
					frame.blend_rect(atlas,Rect2i(Rig.rect(part.box)),Vector2i(Rig.vec(part.at))+Vector2i(96,104))
			var content := frame.get_used_rect()
			if tier==0 and pose==0:
				check(content.size.y==n,"%d px measured crown to sole" % n)
			exact = exact and content.end.y==104 and frame.get_pixel(0,0).a==0
			exact = exact and frame.get_data()==sample.get_data()
			distinct[hash(sample.get_data())]=true
		check(exact and distinct.size()>=3,"%d px %s six composite frames, idle, alpha and origin" % [n,Kit.TIERS[tier]])
	var compatible := true
	for variant in 243:
		var number := variant
		for slot in 5:
			kit.selected[slot] = number%3
			number = floori(number/3.0)
		var present := {}
		for part in rig.data.frames[0].parts:
			if kit.visible_part(part):
				present[part.slot] = true
				if kit.selected[0]>0 and part.key in ["head_0_head","head_0_hair"]:
					compatible = false
		for slot in ["head","chest","legs","arms","boots"]:
			if not present.has(slot):
				compatible = false
	check(compatible,"%d px 243 armor loadouts and face masks" % n)

func fit() -> void:
	var changed := true
	var kit = studio.kit
	for slot in 10:
		var copy: Array = kit.selected.duplicate()
		kit.toggle(slot)
		for j in 10:
			changed = changed and ((j==slot)==(copy[j]!=kit.selected[j]))
		kit.toggle(slot)
		changed = changed and copy==kit.selected
	check(changed,"ten slots change and restore independently")
	await press(KEY_3)
	check(studio.mode==1 and kit.selected[0]==2 and kit.selected[5]==3,"Warden via keyboard")
	await press(KEY_SPACE)
	check(kit.selected[0]==0 and kit.selected[1]==2,"remove helm without changing chest")
	await press(KEY_X)
	await press(KEY_S)
	check(studio.subjects[0].isolate==1,"isolate separate chest")
	await press(KEY_X)
	await press(KEY_F)
	await press(KEY_G)
	check(studio.subjects[0].scale.x==-4 and studio.debug and studio.pins,"left facing and geometry")
	await press(KEY_F)
	await press(KEY_G)
	await press(KEY_M)
	check(kit.selected==Kit.LOOKS[3],"mixed equipment shortcut")
	await press(KEY_TAB)
	check(studio.old.visible and studio.subjects[2].rig.index==2,"original art with three native heights")
	await press(KEY_B)
	await press(KEY_B)
	check(g.current=="nave" and studio.background==2,"live Nave backdrop")
	await press(KEY_B)
	check(g.current=="market" and g.visible,"live Market backdrop")
	await press(KEY_B)
	await press(KEY_1)
	kit.selected[7]=1
	kit.selected[8]=2
	kit.selected[9]=2
	await press(KEY_P)
	check(studio.testing and p.max_hp==105 and p.max_sp==105 and p.flask_value==52,"independent ring and amulet modifiers")
	kit.selected[7]=2
	kit.selected[9]=1
	p.apply_jewelry()
	p.apply_jewelry()
	check(p.max_hp==100 and p.max_sp==110 and p.stamina_rate==35 and p.flask_value==46,"stack, remove and change modifiers without drift")
	await press(KEY_1)
	check(p.max_hp==100 and p.max_sp==100 and p.stamina_rate==33,"base stats restored")

func geometry(index: int) -> void:
	var height: int = Rig.HEIGHTS[index]
	var body = p.get_node("Body")
	p.scale_body(index)
	g.enter("nave","font")
	await wait_ticks(5)
	var initial: Vector2 = body.shape.size
	var boxes: Array = p.regions()
	var same: bool = initial==Rig.BODY[index] and body.position.y==-initial.y/2
	for loadout in 8:
		studio.kit.dress(loadout)
		same = same and initial==body.shape.size and p.regions()==boxes
	check(same and boxes.size()==3,"%d px fixed physics, three hurt regions across all tiers and mixes" % height)
	var vulnerable := true
	for box in boxes:
		vulnerable = vulnerable and p.receives(Rect2(box.get_center(),Vector2.ONE)) and p.struck_by_bolt(box.get_center())
	check(vulnerable and not p.receives(Rect2(p.position+Vector2(-14,-height+1),Vector2.ONE)),"%d px vulnerable anatomy, decorative edge excluded" % height)
	var mid_gap := Rect2(p.position+Vector2(-1,-9),Vector2(2,2))
	var knee: Vector2 = p.position+p.art.rig.joint(p.art.pose,"rear_knee")*Vector2(p.facing,1)
	check(not p.receives(mid_gap) and p.receives(Rect2(knee,Vector2.ONE)),"%d px knee contact, clear air between shins" % height)
	var clear := true
	for id in g.District.ROOMS:
		for anchor in g.District.ROOMS[id].marks:
			if not g.District.ROOMS.has(anchor) or "intake" in [id,anchor]:
				continue
			g.enter(id,anchor)
			await wait_ticks(4)
			clear = clear and p.is_on_floor() and p.position.distance_to(g.room.marks[anchor])<1.0
	check(clear,"%d px every doorway in eight rooms is grounded and clear" % height)
	g.enter("nave","font")
	p.place(Vector2(453,499))
	await wait_ticks(5)
	Input.action_press("north")
	await wait_ticks(110)
	Input.action_release("north")
	check(absf(p.position.y-302)<1,"%d px ladder dismount" % height)
	Input.action_press("south")
	await tap("jump")
	Input.action_release("south")
	await wait_ticks(50)
	check(absf(p.position.y-500)<1 and p.is_on_floor(),"%d px drop and land" % height)
	var solid := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	collider.shape = RectangleShape2D.new()
	collider.shape.size = Vector2(100,8)
	solid.position = p.position-Vector2(0,initial.y+23)
	solid.add_child(collider)
	g.room.add_child(solid)
	await wait_ticks(4)
	Input.action_press("jump")
	await wait_ticks(7)
	Input.action_release("jump")
	check(p.position.y>479 and p.velocity.y>=0,"%d px ceiling blocks upward travel" % height)
	g.enter("nave","market")
	Input.action_press("move_left")
	await wait_ticks(28)
	Input.action_release("move_left")
	check(absf(p.position.x-(25+initial.x/2))<1,"%d px left wall contact" % height)
	var mirrors := true
	for w in [1,2,3]:
		studio.kit.selected[5]=w
		p.facing = 1
		var edge: PackedVector2Array = p.edge()
		var mid := (edge[0]+edge[1])/2
		mirrors = mirrors and p.blade_touches(Rect2(mid,Vector2.ONE),p.blade())
		mirrors = mirrors and not p.blade_touches(Rect2(edge[1]+Vector2(12,0),Vector2.ONE),p.blade())
		p.facing = -1
		mirrors = mirrors and absf(p.edge()[1].x+edge[1].x-2*p.position.x)<0.01
	check(mirrors,"%d px mirrored blades and no contact beyond tips" % height)

func run() -> void:
	studio = Studio.instantiate()
	root.add_child(studio)
	g = studio.game
	p = studio.actor
	await wait_ticks(5)
	check(g.save_path=="" and g.resume_data.is_empty() and g.mode=="inspect","saves disabled before entry")
	for i in 3:
		artwork(i)
	await fit()
	check(p.art.select_clip("idle") and not p.art.select_clip("missing") and p.art.last_pose==5,"tag-driven playback and unknown clip rejection")
	for i in 3:
		await geometry(i)
	p.scale_body(1)
	studio.kit.dress(0)
	g.enter("market","nave")
	var foe = g.foes[0]
	p.place(Vector2(foe.position.x-32,479))
	p.facing = 1
	await wait_ticks(4)
	await tap("attack")
	check(foe.hp==foe.maximum and not p.active_contact(),"no windup damage")
	await wait_ticks(16)
	check(foe.hp==foe.maximum-20 and not p.active_contact(),"one active strike on a Sentinel, unchanged damage")
	await wait_ticks(93) # Includes the new posture-break opportunity.
	check(p.health<100,"enemy hits studio regions")
	await press(KEY_P)
	check(not studio.testing and g.save_path=="" and g.resume_data.is_empty(),"return to inspection without a save")
	finish()
