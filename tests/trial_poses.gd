extends SceneTree

# Inspect the published pose cels. This suite owns no actor, settings or save.
# It compares packed layers against actual Aseprite exports at native scale.
const Rig := preload("res://scripts/player/soldier/soldier_rig.gd")
const Kit := preload("res://scripts/player/soldier/regalia.gd")
const PATH := "res://assets/characters/soldier/"
const OUT := "res://reviews/held_sea/4d1/poses/"
const ORIGIN := Vector2i(96,104)
const CANVAS := Vector2i(192,160)
const BODY_PARTS := ["arms","legs","boots","chest","head"]
const EXTRA := [["grip",216,219],["brake",220,222],["interact",223,225]]
var failures := 0
var checks := 0
var poses := 0
var roll_table: FileAccess
var review := false
var looks := Image.create_empty(8*192,3*160,false,Image.FORMAT_RGBA8)
var steel := Image.create_empty(6*192,5*160,false,Image.FORMAT_RGBA8)

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",label)

func decode(path: String) -> Image:
	var image := Image.new()
	var err := image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	assert(err==OK)
	return image

func evidence(image: Image,name: String) -> void:
	image.resize(image.get_width()*2,image.get_height()*2,Image.INTERPOLATE_NEAREST)
	assert(image.save_png(OUT+name+".png")==OK)

func compose(frame: Dictionary,atlas: Image,kit) -> Image:
	var cel := Image.create_empty(CANVAS.x,CANVAS.y,false,Image.FORMAT_RGBA8)
	for part in frame.parts:
		if kit.visible_part(part):
			cel.blend_rect(atlas,Rect2i(Rig.rect(part.box)),Vector2i(Rig.vec(part.at))+ORIGIN)
	return cel

func gap(frame: Dictionary,kit) -> int:
	var bottom := -100
	for part in frame.parts:
		if not (part.slot in BODY_PARTS and kit.visible_part(part)): continue
		if "ribbon" in part.key or "cowl" in part.key or "hair" in part.key: continue
		bottom = maxi(bottom,int(part.at[1]+part.box[3]))
	return -bottom

func roll_check(rig,old: Dictionary,tag: Array) -> void:
	var max_gap := 0
	var clearance := 100
	var ms := 0
	var kit := Kit.new()
	var original: Array[int] = []
	for idx in range(tag[1],tag[2]+1):
		var cel: Dictionary = rig.data.frames[idx]
		kit.dress(0)
		original.append(gap(old.frames[idx],kit))
		var this_gap := 0
		for look in Kit.LOOKS.size():
			kit.dress(look)
			this_gap = maxi(this_gap,absi(gap(cel,kit)))
		var low := -100
		for part in cel.parts:
			if part.slot=="weapon": low=maxi(low,int(part.at[1]+part.box[3]))
		if review:
			roll_table.store_line("%d,%d,%d,%d,%d"%[idx-tag[1]+1,ms,original.back(),this_gap,-low])
		ms+=int(cel.ms)
		max_gap=maxi(max_gap,this_gap)
		clearance=mini(clearance,-low)
	print("ORIGINAL roll anatomy gaps ",original)
	print("TRIAL max anatomy gap ",max_gap,"  min weapon clearance ",clearance)
	check(original[6]==13 and original[7]==17,"reproduce original gap excluding cloth and weapons")
	check(ms==320 and original.size()==14,"retain roll timeline")
	check(max_gap==0,"all eight fitting looks have a ground contact on every roll cel")
	check(clearance>=1,"all five weapons clear the floor throughout the roll")

func review_reel(name: String) -> void:
	var old: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PATH+name+"_rig.json"))
	var path := PATH+"trial/"+name
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	var rig=Rig.new(1,true)
	rig.revised=true
	rig.select(1,name=="amber_vial",name=="blade_forms")
	var kit=Kit.new()
	kit.revised=true
	var atlas=decode(path+"_parts.png")
	var frames: Array=rig.data.frames
	var tags: Array=old.tags.duplicate()
	if name=="motion_56": tags.append_array(EXTRA)
	var matched: bool=tags.size()==rig.data.tags.size() and tags.size()==raw.meta.frameTags.size()
	if matched:
		for i in tags.size():
			var meta: Dictionary=raw.meta.frameTags[i]
			var expected: Array=tags[i]
			var actual: Array=rig.data.tags[i]
			matched=matched and actual==[meta.name,meta.from,meta.to]
			matched=matched and actual[0]==expected[0] and actual[1]==expected[1] and actual[2]==expected[2]
	check(matched and raw.frames.size()==frames.size(),name+" all existing indices and new tags")
	var markers := true
	var timings := true
	var kit_ok := true
	var match_tier := [true,true,true]
	var sheets := [decode(path+".png"),decode(path+"_vigil.png"),decode(path+"_warden.png")]
	for tag in tags:
		if tag[0]=="roll": roll_check(rig,old,tag)
		if tag[0]=="grip":
			for idx in range(tag[1],tag[2]+1):
				var grip := (rig.joint(idx,"main_grip")+rig.joint(idx,"off_grip"))*.5
				markers=markers and grip==Vector2(0,-58)
	for idx in frames.size():
		var frame: Dictionary = frames[idx]
		markers=markers and frame.joints.size()==19 and rig.joint(idx,"origin")==Vector2.ZERO
		timings=timings and int(frame.ms)==int(raw.frames[idx].duration)
		if idx<old.frames.size(): timings=timings and frame.ms==old.frames[idx].ms
		var tips := {}
		for part in frame.parts:
			if part.slot!="weapon": continue
			var tip := Rig.vec(part.tip)
			var pixel := Vector2i(Rig.vec(part.box)+tip-Rig.vec(part.at))
			var actual: Vector2 = rig.blade(idx,int(part.id))[1]
			markers=markers and atlas.get_pixelv(pixel).a==1.0 and actual==tip and not tips.has(part.id)
			tips[part.id]=true
		markers=markers and tips.size()==5 and rig.blade(idx,0).is_empty()
		for look in Kit.LOOKS.size():
			kit.dress(look)
			var cel := compose(frame,atlas,kit)
			if look<3:
				var xy := Vector2i(idx%16*192,floori(idx/16.0)*160)
				var src: Image=sheets[look].get_region(Rect2i(xy,CANVAS))
				if cel.get_data()!=src.get_data():
					if match_tier[look]: print(name," mismatch in tier ",look," cel ",idx)
					match_tier[look]=false
			# Recompose the selected helmet, body and feet with both facings.
			var head := ORIGIN+Vector2i(rig.joint(idx,"head"))
			kit_ok=kit_ok and cel.get_pixelv(head).a>0
			cel.flip_x()
			kit_ok=kit_ok and cel.get_pixel(cel.get_width()-1-head.x,head.y).a>0
			if review and name=="motion_56" and idx in [0,71,199]:
				if look%2==0: cel.flip_x()
				looks.blend_rect(cel,Rect2i(Vector2i.ZERO,CANVAS),Vector2i(look*192,[0,71,199].find(idx)*160))
		if review and name=="motion_56" and idx in [0,69,71,72,74]:
			kit.dress(0)
			for id in 6:
				kit.selected[5]=id
				var cel:=compose(frame,atlas,kit)
				steel.blend_rect(cel,Rect2i(Vector2i.ZERO,CANVAS),Vector2i(id*192,[0,69,71,72,74].find(idx)*160))
	poses+=frames.size()
	check(markers,name+" grip, origin, all joints, five painted weapon tips and empty unarmed edge")
	check(timings,name+" unchanged authored durations")
	check(kit_ok,name+" 8 looks, mirrored and unmirrored head coverage")
	for tier in 3: check(match_tier[tier],name+" packed "+Kit.TIERS[tier]+" matches full sheet")

func run() -> void:
	review="--pose-sheets" in OS.get_cmdline_user_args()
	if review:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
		roll_table=FileAccess.open(OUT+"roll_floor.csv",FileAccess.WRITE)
		roll_table.store_line("cel,start_ms,original_gap,trial_worst_gap,minimum_weapon_clearance")
		looks.fill(Color("202733"))
		steel.fill(Color("202733"))
	for name in ["motion_56","blade_forms","amber_vial"]: review_reel(name)
	if review:
		roll_table.close()
		evidence(looks,"looks")
		evidence(steel,"weapons")
	print(poses," cels, ",checks," checks, ",failures," failed")
	quit(1 if failures else 0)
