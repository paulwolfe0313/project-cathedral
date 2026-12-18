extends "res://tests/lot_47.gd"
# Use inherited raw RGBA assembly and the actual production selectors. Each
# static image is an inspection sheet, never labeled as an in-game capture.
const PICKS := [0,262,47,198,276,297,305,309]
const TILE := Vector2i(188,114)
const NEW_TAGS := [["pull",258,269],["slide",270,291],["plummet",292,301],["brace",302,310]]
const NEW_LAYERS := ["chest_3_back_skirt","chest_3_apron","chest_3_cord","arms_3_cuff","arms_3_fingers","body_0_spray"]
var count := Image.create_empty(10*TILE.x,8*TILE.y,false,Image.FORMAT_RGBA8)
var cloth := Image.create_empty(10*112,9*86,false,Image.FORMAT_RGBA8)
var picks := [[0,2,5,6,12,25,27,34,48,55],[258,260,261,262,263,264,265,266,267,269],
	[193,194,196,197,198,199,200,202,204,206],[270,271,272,274,278,283,287,288,289,291],
	[292,293,294,295,296,297,298,299,300,301],[302,303,304,305,306,307,308,309,310,0],
	[0,4,6,9,11,13,14,16,19,25],[157,160,163,167,177,184,220,221,222,226],
	[66,70,76,113,117,208,209,211,214,215]]

func panel(canvas: Image,cel: Image,x: int,y: int,size: Vector2i) -> void:
	var where := Vector2i(x,y)*size
	var offset := Vector2i(size.x/2,size.y-10)
	canvas.fill_rect(Rect2i(where,size),Color("232937") if (x+y)%2 else Color("1a202b"))
	canvas.fill_rect(Rect2i(where+Vector2i(6,offset.y),Vector2i(size.x-12,1)),Color("4e5967"))
	canvas.blend_rect(cel,Rect2i(ORIGIN-offset,size),where)

func sheet(id: String,i: int,atlas: Image,f: Dictionary,kit) -> void:
	var x := PICKS.find(i) if id=="motion_56" else -1
	if id=="amber_vial" and i==13: x = 8
	if id=="blade_forms" and i==103: x = 9
	if x>=0:
		for look in 4:
			if look==0: kit.prisoner(true)
			else: kit.dress(look-1)
			var cel := assemble(f,atlas,kit)
			panel(count,cel,x,look*2,TILE)
			cel.flip_x()
			panel(count,cel,x,look*2+1,TILE)
	for row in picks.size():
		if id!=("amber_vial" if row==6 else "motion_56"): continue
		x = picks[row].find(i)
		if x<0: continue
		kit.prisoner(row>=2)
		panel(cloth,assemble(f,atlas,kit),x,row,Vector2i(112,86))

func audit(id: String) -> void:
	var stem := PATH+"count/"+id
	var prev := PATH+"intake/"+id
	var original: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(prev+"_rig.json"))
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(stem+".json"))
	var rig = p.art.rig
	rig.select(1,id=="amber_vial",id=="blade_forms")
	check(rig.texture.resource_path==stem+"_parts.png" and rig.production and rig.physical()==Rect2(-8,-54,16,54),id+" uses Count atlas in campaign")
	var old := image(prev+"_parts.png")
	var atlas := image(stem+"_parts.png")
	var master := image(stem+".png")
	var frames: Array = rig.data.frames
	check(frames.size()==original.frames.size()+(53 if id=="motion_56" else 0) and frames.size()==json.frames.size(),id+" preserved and additional cels")
	check(rig.data.tags.slice(0,original.tags.size())==original.tags,id+" all prior tags retained")
	if id=="motion_56":
		var added: Array = rig.data.tags.slice(original.tags.size())
		var tags_ok := added.size()==NEW_TAGS.size()
		for i in added.size():
			var tag: Array = added[i]
			tags_ok = tags_ok and [tag[0],int(tag[1]),int(tag[2])]==NEW_TAGS[i]
		check(tags_ok,"four authored clips")
	var layers := {}
	for f in frames:
		for part in f.parts: layers[part.key] = true
	for key in NEW_LAYERS:
		if id=="motion_56" or key in NEW_LAYERS.slice(0,4):
			check(layers.has(key),id+" includes "+key)
	var matching := true
	var retained := true
	var timing := true
	var sockets := true
	var tips := true
	var grounded := true
	var clears := true
	var contacts := true
	var tests := 0
	var kit = p.art.kit
	for i in frames.size():
		var f: Dictionary = frames[i]
		var xy := Vector2i(i%16*192,floori(i/16.0)*160)
		timing = timing and f.ms==json.frames[i].duration
		var weapons := {}
		for part in f.parts:
			if part.slot!="weapon": continue
			var v := Rig.vec(part.tip)
			var point := Vector2i(Rig.vec(part.box)+v-Rig.vec(part.at))
			tips = tips and atlas.get_pixelv(point).a==1 and v==rig.blade(i,part.id)[1] and not weapons.has(part.id)
			weapons[part.id] = true
		var stowed := id=="motion_56" and i>=226 and i<=269
		tips = tips and weapons.size()==(0 if stowed else 6)
		sockets = sockets and f.joints.size()==19 and rig.joint(i,"origin")==Vector2.ZERO
		var low := id=="motion_56" and i>=272 and i<=287
		if low:
			for part in f.parts: clears = clears and part.at[1]>= -23
			for rect in rig.regions(i): clears = clears and rect.position.y>= -23
		if i<original.frames.size():
			var legacy: Dictionary = original.frames[i]
			timing = timing and legacy.ms==f.ms and legacy.joints==f.joints
			for look in Kit.LOOKS.size():
				kit.dress(look)
				var same := assemble(f,atlas,kit).get_data()==assemble(legacy,old,kit).get_data()
				if not same and retained: print("KIT mismatch ",id," ",i," ",look)
				retained = retained and same
				tests += 1
		kit.prisoner(true)
		var cel := assemble(f,atlas,kit)
		var exact := cel.get_data()==master.get_region(Rect2i(xy,GRID)).get_data()
		if not exact and matching: print("MASTER mismatch ",id," ",i)
		matching = matching and exact
		if id=="motion_56" and ((i>=193 and i<=206) or i>=258 and i<=291 or i>=302):
			kit.prisoner()
			var bottom := assemble(f,atlas,kit).get_used_rect().end.y
			if bottom!=104: print("SOLE mismatch ",i," ",bottom)
			grounded = grounded and bottom==104
		if review: sheet(id,i,atlas,f,kit)
	if id=="motion_56":
		contacts = rig.joint(261,"main_grip")==Vector2(27,-19) and rig.joint(267,"main_grip")==Vector2(12,-19)
		check(contacts,"15 px drawer lip travel with planted feet")
		check(grounded,"robe floor contacts on drawer, roll, slide and brace")
		check(clears,"all low slide layers and hit regions below 23 px")
	check(timing,id+" 19 socket positions and timing across previous animation")
	check(sockets and tips,id+" all markers and painted weapon tips")
	check(matching,id+" each robe cel matches reopened flattened export")
	check(retained,"%s %d unchanged mixed and complete outfit cels" % [id,tests])

func run() -> void:
	if "--trial" not in OS.get_cmdline_user_args() or "--intake" not in OS.get_cmdline_user_args():
		quit(1)
		return
	review = "--pose-sheets" in OS.get_cmdline_user_args()
	await start()
	check(g.save_path=="" and g.physical and p.art.kit.production and p.barefoot(),"new game uses production prisoner")
	for name in ["motion_56","blade_forms","amber_vial"]: audit(name)
	if review:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
		for key in ["count","cloth"]:
			var img: Image = count if key=="count" else cloth
			check(img.save_png(OUT+key+".png")==OK,"native "+key)
			img.resize(img.get_width()*2,img.get_height()*2,Image.INTERPOLATE_NEAREST)
			check(img.save_png(OUT+key+"_2x.png")==OK,"enlarged "+key)
	await finish()
