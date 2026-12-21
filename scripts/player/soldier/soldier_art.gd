extends Node2D

const Kit = preload("regalia.gd")
const TrialMode = preload("../trial_mode.gd")
const Rig = preload("soldier_rig.gd")
var kit := Kit.new()
# Wait for the owning scene to choose its edition before caching an atlas.
var rig := Rig.new(1,true,true)
var pose := 0
var elapsed := 0.0
var playing := true
var debug := false
var show_joints := false
# The actor or the studio samples a shared phase. Standalone art may autoplay.
var phase := 0.0
var total_ms := 0.0
var stretch := 1.0
const Forms := preload("../forms.gd")
const ATTACKS := Forms.EXTRA+["cross","return","thrust","heavy","rise","plunge","air_cut"]
var live_edge := false
var tuned := false
var isolate := -1
var ink_shadow := true
var glow_enabled := true
var presentation
const Last = preload("last_baton.gd")
var rear_hurt := false
var wound_lift := 0

var clip := "idle"
var loop := true
var first_pose := 0
var last_pose := 0

func select_clip(id: String,repeat:=true) -> bool:
	if rig.data.is_empty(): rig.select(rig.index)
	if rig.index==1 and ((id=="drink")!=rig.vial or (id in Forms.EXTRA)!=rig.forms):
		rig.select(1,id=="drink",id in Forms.EXTRA)
	for tag in rig.data.tags:
		if tag[0]==id:
			clip = id
			loop = repeat
			first_pose = int(tag[1])
			last_pose = int(tag[2])
			total_ms = 0.0
			for i in range(first_pose,last_pose+1):
				total_ms += rig.data.frames[i].ms
			seek(0.0)
			return true
	return false

func _ready() -> void:
	tuned = TrialMode.tuned(self)
	rig.production = TrialMode.production(self)
	kit.production = rig.production
	if TrialMode.revised(self):
		kit.revised = true
		rig.revised = true
		rig.select(rig.index)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	select_clip("idle")

func seek(progress: float) -> void:
	rig.reset_legs()
	phase = clampf(progress,0,1)
	elapsed = total_ms*phase
	pose = first_pose
	while pose<last_pose and elapsed>=rig.data.frames[pose].ms-0.0001:
		elapsed -= rig.data.frames[pose].ms
		pose += 1
	_thread()
	live_edge = clip in ATTACKS and Forms.contact(clip if tuned else "",phase)
	queue_redraw()

func _thread() -> void:
	rig.stitch = Last.sample(self)
	rig.stitch_at = pose

func sample(id: String,progress: float) -> void:
	if clip!=id and not select_clip(id):
		return
	seek(progress)

func phase_at(index: int) -> float:
	var ms := 0.0
	for i in range(first_pose,index):
		ms += rig.data.frames[i].ms
	return ms/total_ms

func _process(delta: float) -> void:
	if playing:
		var next := phase+delta*1000.0/total_ms
		if not loop and next>=1:
			playing = false
		seek(fposmod(next,1.0) if loop else next)

func _part(part: Dictionary) -> void:
	if not glow_enabled and part.key=="body_0_spray": return
	if not kit.visible_part(part) or (isolate>=0 and part.slot!=kit.SLOTS[isolate]):
		return
	var page: Texture2D = rig.texture
	if not rig.stitch.is_empty():
		var cuts: Dictionary = rig.stitch.cuts
		# Charging on the move samples a planted step under the upper action.
		if rig.leg_pose>=0 and part.slot in ["legs","boots"]:
			var step: int = Last.tracks.step[0]+rig.leg_pose-rig.step_first
			cuts = Last.data.frames[step].cuts
		var key: String = "baton" if part.slot=="weapon" and int(part.id)==6 else part.key
		if key=="arms_3_cuff" and cuts.has("arms_0_front_arm"): return
		if key in cuts:
			part = cuts[key]
			page = Last.atlas
	var source := Rig.rect(part.box)
	var dest := Rect2(Rig.vec(part.at),source.size)
	if clip=="hurt" and part.slot=="head":
		dest.position.y += wound_lift
	if presentation:
		dest.position += presentation.offset(part.slot,part.key)
		if presentation.lead_head(self,part,dest): return
	if part.slot in ["legs","boots"] and rig.support!="" and part.key.contains("_"+rig.support+"_"):
		dest.position.x += rig.correction
	if part.slot=="weapon" and stretch!=1.0:
		var point := rig.joint(pose,"main_grip")
		draw_set_transform(point,0,Vector2(stretch,1))
		dest.position -= point
	draw_texture_rect_region(page,dest,source)
	if part.slot=="weapon" and stretch!=1.0:
		draw_set_transform(Vector2.ZERO)

func _amber_light() -> void:
	var hand := rig.joint(pose,"off_grip")
	var heart := rig.joint(pose,"sternum")
	var warmth := smoothstep(.14,.4,phase)*(1.0-smoothstep(.61,.88,phase))
	for i in range(4,0,-1):
		draw_circle(hand,i*2.65,Color(1,.58,.09,.095*warmth))
	var t := clampf((phase-14.0/26.0)*2.65,0,1)
	if t<=0 or t>=1:
		return
	for i in range(6,0,-1):
		draw_circle(heart,i*(2.0+t),Color(1,.54,.08,.062*sin(t*PI)))
	for i in 10:
		var a := t*PI+i*2.4
		var at := heart+Vector2(cos(a)*(9+i%6),sin(a)*7-t*20+7)
		draw_rect(Rect2(at.round(),Vector2(1,1+i%2)),Color(1,.8,.32,sin(t*PI)))

func _draw() -> void:
	presentation = null
	var owner_actor = get_parent()
	if rig.production and owner_actor.has_method("contact_rig") and owner_actor.get("game") and owner_actor.game.get("fx") and not debug:
		var layer = owner_actor.game.fx.get("contact_art")
		if layer and layer.chamber!="" and layer.chamber==owner_actor.game.current:
			presentation = layer
	if ink_shadow and isolate<0:
		draw_line(Vector2(-15,-0.5),Vector2(14,-0.5),Color("070512a4"),1)
	_thread()
	var placed := false
	var taking: bool = clip=="take" and kit.selected[5]==Kit.CUDGEL and not rig.stitch.is_empty()
	for part in rig.data.frames[pose].parts:
		if rig.leg_pose>=0 and part.slot in ["legs","boots"]:
			if not placed:
				for piece in rig.data.frames[rig.leg_pose].parts:
					if piece.slot in ["legs","boots"]:
						_part(piece)
				placed = true
			continue
		if taking and part.key=="arms_0_front_arm" and rig.stitch.cuts.has("baton"):
			_part(rig.stitch.cuts.baton)
		_part(part)
	if taking and rig.stitch.cuts.has("body_0_key"):
		_part(rig.stitch.cuts.body_0_key)
	if clip=="drink" and glow_enabled and isolate<0:
		_amber_light()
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
	# B displays the active control geometry, including A's unmodified roll.
	var actor = get_parent()
	var live := actor.has_method("contact_rig")
	var physics_rig = actor.contact_rig() if live else rig
	for box in physics_rig.regions(pose):
		draw_rect(box,Color("ff303d40"))
		draw_rect(box,Color("ff3541"),false,0.72)
	for bone in physics_rig.legs(pose):
		var normal: Vector2 = (bone[1]-bone[0]).normalized().orthogonal()*bone[2]
		draw_line(bone[0],bone[1],Color("ff303d63"),2*bone[2])
		for side in [-1,1]:
			draw_line(bone[0]+normal*side,bone[1]+normal*side,Color("ff3541"),0.7)
		draw_arc(bone[1],bone[2],0,TAU,18,Color("ff3541"),0.6)
	var body := rig.physical()
	if live and actor.low_slide: body = Rect2(-8,-23,16,23)
	draw_rect(body,Color("43ff85"),false,0.86)
	var edge := rig.blade(pose,kit.selected[5],stretch)
	if live and actor.variant==1:
		edge = physics_rig.blade(pose,3 if kit.selected[5]==5 else kit.selected[5],actor.original_stretch)
	if tuned and kit.selected[5]==0 and (clip in ATTACKS if rig.production else live):
		draw_circle(rig.joint(pose,"main_grip"),4,Color("ff930f") if live_edge else Color("7a93b6"),false,1)
	if not edge.is_empty():
		draw_line(edge[0],edge[1],Color("ff7b1649"),6 if kit.selected[5]==Kit.CUDGEL else 3)
		draw_line(edge[0],edge[1],Color("ff930f") if live_edge else Color("7a93b6"),1.15)
		for v in edge:
			draw_circle(v,1.5,Color("ff7a12") if live_edge else Color("7a93b6"))
