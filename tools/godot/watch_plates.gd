extends "res://tools/godot/motion_plates.gd"

const Motion := preload("res://scripts/demo/foe_motion.gd")
const Foe := preload("res://scripts/demo/opponent.gd")
const PATH := "res://.godot/watch-review/"

func native(actor: String,tag: String,pose_id: int,at: Vector2,magnify: int):
	var m := Motion.new(actor)
	m.seek(tag,0)
	m.step(pose_id)
	var ink := Sprite2D.new()
	ink.texture = m.data.texture
	ink.centered = false
	ink.region_enabled = true
	ink.region_rect = m.cell
	ink.scale = Vector2.ONE*magnify
	ink.position = at-m.anchor*magnify
	view.add_child(ink)
	return m

func save_sheet(id: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var shot := view.get_texture().get_image()
	var err := shot.save_png(PATH+id+".png")
	print(id,"  ",shot.get_size(),"  ",error_string(err))
	if err!=OK: quit(1)
	view.queue_free()

func lineup() -> void:
	start("THE CATHEDRAL WATCH","SCALE  2×      /      WANDERER   56 PX      /      PHASE  3C",1,1,2220,404)
	box(Rect2(18,66,2216,394),Color("303443"))
	for i in 6:
		var y := 396-i*56
		box(Rect2(30,y,2190,1),Color("404657") if i else Color("af8860"))
		label(str(i*28),33,y-21,13,SILVER)
	var ref := Art.new()
	ref.playing = false
	ref.kit.dress(0)
	ref.scale = Vector2(2,2)
	ref.position = Vector2(124,396)
	view.add_child(ref)
	ref.sample("idle",.2)
	label("Wanderer",77,414,16,AMBER)
	var placements := [286,455,623,804,1000,1201,1367,1532,1722,2012]
	for i in placements.size():
		var id: String = Foe.TITLES.keys()[i]
		var x: int = placements[i]
		var m = native(id,"idle",2,Vector2(x,396),2)
		var title: String = Foe.TITLES[id].split(",")[0]
		label(title,x-int(ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x/2),414,16,SILVER)
		label("%03d   /   %02d" % [m.data.unique,m.data.tags.size()],x-31,437,13,TEAL)
	await save_sheet("lineup")

func plates(id: String) -> void:
	var m := Motion.new(id)
	var boss := id in ["pell","antler"]
	var rows := [["idle","look","march","run","alert"]]
	for move in m.data.moves:
		rows.append([move,move,move,move,move])
	rows.append(["hurt","stagger","death","death","corpse"])
	if boss: rows.append(["emerge","emerge","transform","transform","crown"])
	if id=="penitent": rows.append(["dormant","emerge","emerge","emerge","emerge"])
	var tile := 428 if id=="antler" else (392 if boss else (319 if id in ["guardian","halberdier"] else 299))
	var mag := 2 if boss or id in ["guardian","halberdier"] else 3
	var base := 330 if boss else (282 if id=="halberdier" else 257)
	start(Foe.TITLES[id].to_upper(),"%03d UNIQUE   /   %02d TAGS   /   %d×     ·    GOLD   ACTIVE" % [m.data.unique,m.data.tags.size(),mag],5,rows.size(),tile,base+46)
	for j in rows.size():
		for i in 5:
			var tag: String = rows[j][i]
			var ix: int = [2,3,5,8,4][i]
			if tag in m.data.moves: ix = [0,5,7,9,13][i]
			if j==1+m.data.moves.size(): ix = [2,5,6,11,0][i]
			if j>1+m.data.moves.size(): ix = [1,4,7,14,6][i]
			var pos := cell(i,j,base)
			var center := pos+Vector2(floorf(tile*.403),base)
			if tag=="crown": center.y += 5
			var art = native(id,tag,ix,center,mag)
			var times: PackedInt32Array = art.data.tags[tag].times
			if art.active: box(Rect2(pos.x,pos.y,4,h-5),AMBER)
			label(tag.to_upper()+"   /   %02d" % (ix+1),int(pos.x)+14,int(pos.y)+base+9,15,AMBER if art.active else SILVER)
			label("%d ms" % (times[ix+1]-times[ix]),int(pos.x)+tile-77,int(pos.y)+base+9,14,TEAL)
	await save_sheet("poses_"+id)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PATH))
	await lineup()
	start("THE AMBER VIAL","26 DRAWINGS   /   1.30 s    ·    SIP ON FRAME 15",7,4,270,228)
	for j in 4:
		for i in 7:
			var f := j*7+i
			if f<26:
				pose(i,j,"drink",(f+.1)/26,0,1,3,187,123,"SIP" if f==14 else "VIAL")
			else:
				pose(i,j,"drink",.55,f-25,1,3,187,123,"SIP")
	await save_sheet("poses_drink")
	for actor in Foe.TITLES:
		await plates(actor)
	quit()
