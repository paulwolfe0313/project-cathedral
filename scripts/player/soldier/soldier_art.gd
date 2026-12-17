extends Node2D

const Kit = preload("regalia.gd")
const Rig = preload("soldier_rig.gd")
var kit := Kit.new()
var rig := Rig.new()
var pose := 0
var elapsed := 0.0
var playing := true
var debug := false
var show_joints := false
var angle := INF
var live_edge := false
var isolate := -1
var ink_shadow := true

var clip := "idle"
var loop := true
var first_pose := 0
var last_pose := 0

func select_clip(id: String,repeat:=true) -> bool:
	for tag in rig.data.tags:
		if tag[0]==id:
			clip = id
			loop = repeat
			first_pose = int(tag[1])
			last_pose = int(tag[2])
			pose = first_pose
			elapsed = 0
			playing = true
			return true
	return false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	select_clip("idle")

func _process(delta: float) -> void:
	if playing:
		elapsed += delta*1000
		while elapsed>=rig.data.frames[pose].ms:
			elapsed -= rig.data.frames[pose].ms
			if pose<last_pose:
				pose += 1
			elif loop:
				pose = first_pose
			else:
				playing = false
				break
	queue_redraw()

func _draw() -> void:
	if ink_shadow and isolate<0:
		draw_line(Vector2(-15,-0.5),Vector2(14,-0.5),Color("070512a4"),1)
	for part in rig.data.frames[pose].parts:
		if not kit.visible_part(part) or (isolate>=0 and part.slot!=kit.SLOTS[isolate]):
			continue
		var source := Rig.rect(part.box)
		var dest := Rect2(Rig.vec(part.at),source.size)
		if part.slot=="weapon" and is_finite(angle):
			var point := rig.joint(pose,"main_grip")
			draw_set_transform(point,angle-(Rig.vec(part.tip)-point).angle())
			dest.position -= point
		draw_texture_rect_region(rig.texture,dest,source)
		if part.slot=="weapon" and is_finite(angle):
			draw_set_transform(Vector2.ZERO)
	if debug:
		_geometry()
	if show_joints:
		for key in rig.data.frames[pose].joints:
			if key!="origin":
				var point := rig.joint(pose,key)
				draw_circle(point,1.28,Color("301720"))
				draw_circle(point,0.92,Color("ffe04e"))
	if debug or show_joints:
		draw_line(Vector2(-3,0),Vector2(3,0),Color("42a6ff"),1)
		draw_line(Vector2(0,-3),Vector2(0,3),Color("42a6ff"),1)

func _geometry() -> void:
	for box in rig.regions(pose):
		draw_rect(box,Color("ff303d40"))
		draw_rect(box,Color("ff3541"),false,0.72)
	for bone in rig.legs(pose):
		var normal: Vector2 = (bone[1]-bone[0]).normalized().orthogonal()*bone[2]
		draw_line(bone[0],bone[1],Color("ff303d63"),2*bone[2])
		for side in [-1,1]:
			draw_line(bone[0]+normal*side,bone[1]+normal*side,Color("ff3541"),0.7)
		draw_arc(bone[1],bone[2],0,TAU,18,Color("ff3541"),0.6)
	draw_rect(rig.physical(),Color("43ff85"),false,0.86)
	var edge := rig.blade(pose,kit.selected[5],angle)
	if not edge.is_empty():
		draw_line(edge[0],edge[1],Color("ff7b1649"),3)
		draw_line(edge[0],edge[1],Color("ff891b") if live_edge else Color("ffb44f"),1.15)
		for v in edge:
			draw_circle(v,1.5,Color("ff7a12"))
