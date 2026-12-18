extends "res://scripts/player/keeper.gd"

const Soldier = preload("soldier_art.gd")
const Rig = preload("soldier_rig.gd")
const CYCLES := {"step":40.0,"walk":56.0,"run":80.0}
const BLADES := {"blade":1,"knife":4,"shears":2,"tine":3,"great":3}
const REACH := [32,60,73,81,47]
var art
var stride_phase := 0.0
var climbing := 0.0
var last_face := 1
var was_grounded := false
var landing := 0.0
var equipment := ""

func _enter_tree() -> void:
	art = $Art
	art.set_script(Soldier)
	art.position = Vector2.ZERO
	art.playing = false
	# The instanced prototype owns a shared shape resource. Never mutate it.
	$Body.shape = RectangleShape2D.new()
	scale_body(1)

func scale_body(index: int) -> void:
	art.rig.select(index)
	art.select_clip("idle")
	var body: Rect2 = art.rig.physical()
	$Body.shape.size = body.size
	$Body.position = body.get_center()

func regions() -> Array[Rect2]:
	var boxes: Array[Rect2] = art.rig.regions(art.pose)
	for i in boxes.size():
		var rect := boxes[i]
		if facing<0:
			rect.position.x = -rect.end.x
		rect.position += position
		boxes[i] = rect
	return boxes

func receives(zone: Rect2) -> bool:
	var local := Rect2(zone.position-position,zone.size)
	if facing<0:
		local.position.x = -local.end.x
	return art.rig.takes_hit(art.pose,local)

func struck_by_bolt(point: Vector2) -> bool:
	return receives(Rect2(point-Vector2(3,3),Vector2(6,6)))

# The controller still supplies the original maximum reach, directional box,
# damage, hit history and timing. Constrain that box to the sampled steel.
func edge() -> PackedVector2Array:
	var segment: PackedVector2Array = art.rig.blade(art.pose,art.kit.selected[5],art.stretch)
	for i in segment.size():
		segment[i] = position+segment[i]*Vector2(facing,1)
	return segment

func blade_touches(target: Rect2,bounds: Rect2) -> bool:
	if art.kit.selected[5]==0:
		return bounds.intersects(target)
	return bounds.intersects(target) and Rig.overlaps(edge(),target.intersection(bounds))

func sync_equipment() -> void:
	var key: String = game.gear.armor+"/"+game.gear.weapon
	if key==equipment:
		return
	equipment = key
	art.kit.dress({"coat":1,"plate":2}.get(game.gear.armor,0))
	art.kit.selected[5] = BLADES.get(game.gear.weapon,0)

func place(at: Vector2) -> void:
	super.place(at)
	stride_phase = 0
	climbing = 0
	landing = 0
	was_grounded = false
	art.modulate = Color.WHITE
	art.stretch = 1
	art.sample("idle",0)
	sync_equipment()

func hit(amount: int,direction: int,source: String="strike",at:=Vector2.INF,speed:=220.0) -> void:
	var previous := health
	super.hit(amount,direction,source,at,speed)
	if health<previous:
		art.stretch = 1
		art.sample("death" if health<=0 else "hurt",0)

func attack_name() -> String:
	if not form.is_empty(): return form
	if attack_line<0:
		return "rise"
	if attack_line>0 and airborne:
		return "plunge"
	if airborne:
		return "air_cut"
	if heavy:
		return "heavy"
	return ["cross","cross","return","thrust"][combo]

func sample_strike() -> void:
	if swing_time<=0:
		return
	var phase := 1.0-swing_time/swing_total
	art.sample(attack_name(),phase)
	art.live_edge = active_contact()
	# In Passing and Mirror Tine change reach without a new inventory slot.
	# Apply the same grip-relative projection to the pixels and the tip.
	art.stretch = 1.0
	if art.clip in ["rise","plunge"] or art.kit.selected[5]==0:
		return
	var delta_reach: int = reach-REACH[art.kit.selected[5]]
	if heavy and airborne:
		delta_reach += 14
	if delta_reach!=0:
		var tip: Vector2 = art.rig.blade(art.pose,art.kit.selected[5])[1]
		var grip: Vector2 = art.rig.joint(art.pose,"main_grip")
		var line := tip.x-grip.x
		if line>9:
			var blend := smoothstep(0.14,0.36,phase)*(1-smoothstep(0.60,0.79,phase))
			art.stretch += delta_reach*blend/line

func _travel_pose(dx: float,gait: String,carry:=false) -> void:
	if last_face!=facing:
		stride_phase = fposmod(0.5-stride_phase,1.0)
	last_face = facing
	var old_foot := floori(stride_phase*2)
	var distance: float = CYCLES[gait]
	stride_phase = fposmod(stride_phase+dx*facing/distance,1.0)
	# Sample at the nearest of the 20 authored steps, preserving the true
	# phase for contact. A moving windup keeps the upper action's timer.
	var nearest := fposmod(stride_phase+0.025,1.0)
	if carry:
		art.rig.leg_pose = art.rig.step_first+floori(nearest*20)
	else:
		art.sample(gait,nearest)
	art.rig.plant(art.pose,gait,stride_phase,distance)
	if is_on_floor() and old_foot!=floori(stride_phase*2) and dx*facing>0:
		game.foley.step(self,gait)

func _animate(delta: float,travel: Vector2) -> void:
	var floor_now := is_on_floor() and ladder.is_empty() and dropping<=0
	if floor_now and not was_grounded and art.clip in ["jump","apex","fall"]:
		landing = 0.15
	was_grounded = floor_now
	landing = maxf(0.0,landing-delta)
	art.stretch = 1
	art.ink_shadow = floor_now
	art.glow_enabled = not game.clean_view
	art.scale.x = facing
	art.modulate = Color(1.75,1.1,1.1) if hurt>0 and not game.clean_view else Color.WHITE
	if art.rig.index!=1:
		return
	if hurt>0:
		art.sample("hurt",1.0-hurt/0.21)
	elif rolling>0:
		art.sample("roll",1.0-rolling/ROLL_TIME)
	elif swing_time>0:
		sample_strike()
	elif charge>0 or healing>0:
		if charge>0:
			art.sample("charge",charge/0.77)
		else:
			art.sample("drink",1.0-healing/drink_duration)
		if charge>0 and floor_now and absf(travel.x)>0.015:
			_travel_pose(travel.x,"step",true)
	elif not ladder.is_empty():
		climbing = fposmod(climbing-travel.y/40.0,1.0)
		art.sample("ladder",climbing)
	elif not floor_now:
		if velocity.y< -78:
			art.sample("jump",(velocity.y-JUMP)/260.0)
		elif velocity.y<78:
			art.sample("apex",(velocity.y+78)/156.0)
		else:
			art.sample("fall",(velocity.y-78)/200.0)
	elif landing>0 and (absf(travel.x)<0.05 or landing>0.096):
		art.sample("land",1.0-landing/0.15)
	elif absf(travel.x)>0.015:
		var speed := absf(travel.x)/delta/move_factor
		var gait := "step" if speed<101 else ("run" if speed>181 else "walk")
		_travel_pose(travel.x,gait)
	else:
		if art.clip!="idle":
			art.select_clip("idle")
		art.seek(fposmod(art.phase+delta*1000.0/art.total_ms,1.0))

func _physics_process(delta: float) -> void:
	if not game:
		return
	if game.mode=="dead":
		art.modulate = Color.WHITE
		art.stretch = 1
		art.sample("death",(1.8-game.transition)/0.85)
		return
	sync_equipment()
	if not game.playing():
		return
	if game.room.world and game.room.world.rope and game.room.world.rope.move_rider(self,delta):
		art.sample("ladder",fposmod(game.room.world.clock*.38,1))
		return
	var before := position
	super._physics_process(delta)
	_animate(delta,position-before)
	game.foley.motion(self,delta)
