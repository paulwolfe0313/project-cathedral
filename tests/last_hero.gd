extends SceneTree

# Rendered test fixture only. New Game and campaign coverage live separately.
const Soldier := preload("res://scripts/player/soldier/soldier_art.gd")
const Rig := preload("res://scripts/player/soldier/soldier_rig.gd")
const Last := preload("res://scripts/player/soldier/last_baton.gd")
const Forms := preload("res://scripts/player/forms.gd")
const OUT := "res://reviews/held_sea/4d5/hero/"
var good := 0
var failed := 0
var art
var atlas: Image
var host: Node2D
var holder: SubViewport

func check(ok: bool,why: String) -> void:
	if ok: good += 1
	else:
		failed += 1
		print("FAIL ",why)

func _initialize() -> void:
	go.call_deferred()

func go() -> void:
	var args := OS.get_cmdline_user_args()
	if "--trial" not in args or "--intake" not in args:
		quit(1)
		return
	holder = SubViewport.new()
	holder.size = Vector2i(168,108)
	holder.transparent_bg = true
	holder.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(holder)
	host = Node2D.new()
	holder.add_child(host)
	art = Soldier.new()
	art.playing = false
	art.position = Vector2(84,91)
	host.add_child(art)
	art.kit.prisoner()
	art.sample("idle",0)
	check(art.rig.production and art.pose==0,"production loaded")
	var sheet = JSON.parse_string(FileAccess.get_file_as_string(Last.SOURCE+"linen.json"))
	atlas = Image.new()
	check(atlas.load_png_from_buffer(FileAccess.get_file_as_bytes(Last.SOURCE+"linen_parts.png"))==OK,"read packed pixels")
	if DisplayServer.get_name()!="headless": atlas = Last.atlas.get_image()
	check(atlas.get_width()==1536 and not atlas.has_mipmaps(),"padded atlas")
	check(art.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"nearest")
	check(Last.data.frames.size()==538 and Last.data.tags.size()==48,"cel count and tags")
	var clips := {}
	var wood := 0
	var fists := 0
	for t in Last.data.tags:
		var name: String = t[0]
		var clip: String = name.trim_prefix("bare_").trim_prefix("vial_").trim_prefix("rear_")
		if clip=="drink" and name=="drink": continue
		var entries := range(t[1],t[2]+1)
		var tracking := true
		var has_tip := true
		var props := true
		var marker_ok := true
		art.kit.prisoner(not name.begins_with("bare_"))
		art.rear_hurt = name=="bare_rear_hurt"
		art.select_clip(clip)
		for i in entries.size():
			var n: int = entries[i]
			var f: Dictionary = Last.data.frames[n]
			var phase: float = (i+.1)/8.0 if name.begins_with("bare_") and clip=="hurt" else art.phase_at(art.first_pose+i)
			art.sample(clip,phase)
			if clip!="hurt" or name!="hurt": tracking = tracking and is_same(art.rig.stitch,f)
			tracking = tracking and f.ms==sheet.frames[n].duration and not sheet.frames[n].trimmed
			marker_ok = marker_ok and f.joints.size()==19 and Rig.vec(f.joints.origin)==Vector2.ZERO
			if name.begins_with("bare_") and clip!="hurt":
				fists+=1
				var h: Vector2 = art.rig.joint(art.pose,"main_grip")
				var hand: Dictionary = f.cuts.arms_3_front_hand
				var q := Vector2i(h+Rig.vec(hand.box)-Rig.vec(hand.at))
				marker_ok = marker_ok and atlas.get_pixelv(q).a>.5 and h==Rig.vec(f.joints.main_grip)
				props = props and not f.cuts.has("baton")
			if f.cuts.has("baton"):
				var part: Dictionary = f.cuts.baton
				var tip := Rig.vec(part.tip)
				var q := Vector2i(tip+Rig.vec(part.box)-Rig.vec(part.at))
				var center := Vector2i(Rig.vec(f.joints.main_grip)+Rig.vec(part.box)-Rig.vec(part.at))
				marker_ok = marker_ok and atlas.get_pixelv(q).a>.5 and atlas.get_pixelv(center).a>.5
				if clip in Forms.DATA:
					wood+=1
					var edge: PackedVector2Array = art.rig.blade(art.pose,6)
					has_tip = has_tip and edge.size()==2 and edge[1]==tip and edge[0].distance_to(edge[1])<=8.01
			elif clip in Forms.DATA and not name.begins_with("bare_"):
				has_tip = false
		check(marker_ok,"registered grip "+name)
		check(props,"no phantom baton "+name)
		check(has_tip,"registered tip "+name)
		check(tracking,"live sample "+name)
		if clip in Forms.DATA: clips[clip] = true
	print("MARKERS attack cels ",wood," fist exposures ",fists," forms ",clips.size())
	check(clips.size()==15 and fists==57,"all forms")
	art.rear_hurt = false
	if DisplayServer.get_name()!="headless":
		if "--compare-hero" in args: await compare_hero()
		else: await proof()
	holder.queue_free()
	await process_frame
	await process_frame
	print(good," checks, ",failed," failed")
	quit(int(failed>0))

func compare_hero() -> void:
	# Both cells use the same original 56 px Count rig, same ground and
	# equipment. Disable only the new layer selection for the older view.
	var cases := [
		["idle",false],["run",false],["roll",false],
		["cross",false],["return",false],["charge",false],["heavy",false],
		["hurt",false],["take",true],["cross",true],["heavy",true]]
	var size := holder.size
	var phases := [.04,.20,.34,.46,.59,.81]
	var pair := Image.create_empty(6*size.x,2*cases.size()*size.y,false,Image.FORMAT_RGBA8)
	var record := []
	for row in cases.size():
		var name: String = cases[row][0]
		var wood: bool = cases[row][1]
		art.kit.prisoner(wood)
		art.rear_hurt = false
		art.scale.x = 1
		art.rig.production = true
		art.select_clip(name)
		check(art.rig.texture.resource_path.ends_with("/count/motion_56_parts.png"),"backing atlas "+name)
		for edition in 2:
			art.rig.production = edition==1
			for i in phases.size():
				art.sample(name,phases[i])
				var where := Vector2i(i,row*2+edition)*size
				pair.fill_rect(Rect2i(where,size),Color("242735") if row%2 else Color("191e2b"))
				pair.fill_rect(Rect2i(where+Vector2i(5,91),Vector2i(158,1)),Color("596175"))
				await RenderingServer.frame_post_draw
				var img := holder.get_texture().get_image()
				pair.blend_rect(img,Rect2i(Vector2i.ZERO,size),where)
				var a: Vector2 = art.rig.joint(art.pose,"main_grip")
				record.append({"row":row*2+edition,"column":i,"clip":name,"phase":phases[i],
					"kit":"wood" if wood else "fists","edition":"4D.5" if edition==1 else "Count",
					"pose":art.pose,"hand":[a.x,a.y],"bounds":str(img.get_used_rect())})
				check(art.rig.stitch.is_empty()==(edition==0),"pose source "+name+" "+str(edition)+" "+str(i))
	var log := FileAccess.open(OUT+"comparison.json",FileAccess.WRITE)
	log.store_string(JSON.stringify(record,"\t"))
	log.close()
	check(pair.save_png(OUT+"paired.png")==OK,"paired GL rig studies")
	pair.resize(pair.get_width()*2,pair.get_height()*2,Image.INTERPOLATE_NEAREST)
	check(pair.save_png(OUT+"paired_2x.png")==OK,"enlarged paired GL rig studies")

func proof() -> void:
	var samples: Array = ["cross","return","thrust","charge","heavy","hurt","hurt"]
	samples.append_array(Forms.DATA.keys())
	samples.append("take")
	samples.append("unlock")
	var size := holder.size
	var save := Image.create_empty(6*size.x,2*samples.size()*size.y,false,Image.FORMAT_RGBA8)
	for row in samples.size():
		var tag: String = samples[row]
		art.kit.prisoner(row>=7)
		art.rear_hurt = row==6
		for flip in 2:
			art.scale.x = 1 if not flip else -1
			for i in 6:
				art.sample(tag,[.04,.22,.34,.46,.59,.81][i])
				var where := Vector2i(i,row*2+flip)*size
				save.fill_rect(Rect2i(where,size),Color("262937") if (row+i)%2 else Color("161c26"))
				save.fill_rect(Rect2i(where+Vector2i(5,91),Vector2i(158,1)),Color("4b504f"))
				await RenderingServer.frame_post_draw
				var img := holder.get_texture().get_image()
				check(img.get_used_rect().size.y>23,"visible "+tag)
				save.blend_rect(img,Rect2i(Vector2i.ZERO,size),where)
	check(save.save_png(OUT+"contacts.png")==OK,"native contact sheet")
	var short := save.get_region(Rect2i(0,0,1008,2*7*108))
	check(short.save_png(OUT+"fists.png")==OK,"bare hands")
	var wood := save.get_region(Rect2i(0,2*7*108,1008,2*17*108))
	check(wood.save_png(OUT+"wood.png")==OK,"wood")
