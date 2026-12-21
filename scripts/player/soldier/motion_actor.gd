extends "res://scripts/player/keeper.gd"

const Soldier = preload("soldier_art.gd")
const Rig = preload("soldier_rig.gd")
const CYCLES := {"step":40.0,"walk":56.0,"run":80.0}
const BLADES := {"blade":1,"knife":4,"shears":2,"tine":3,"great":3,"cudgel":6}
const REACH := [32,60,73,81,47,78,46]
const INTAKE_DURATION := {"keys":.8,"unlock":.6,"take":.5,"palm":1.0,"pull":1.2}
var intake_action := ""
var intake_left := 0.0
# B renders the new cels but resolves every marker on the matching original.
var original
var brake_left := 0.0
var previous_dx := 0.0
var original_stretch := 1.0
var art
var stride_phase := 0.0
var climbing := 0.0
var last_face := 1
var was_grounded := false
var landing := 0.0
var equipment := ""

func _enter_tree() -> void:
	variant = Trial.version(self)
	tuned = variant>=2
	roll_duration = [ROLL_TIME,ROLL_TIME,24.0/60,22.0/60][variant]
	if variant==1: original = Rig.new(1,true)
	art = $Art
	art.set_script(Soldier)
	art.rig.revised = variant>0
	art.kit.revised = variant>0
	art.rig.production = Trial.production(self)
	art.kit.production = art.rig.production
	drink_cancel_enabled = art.rig.production and not ("--trial" in OS.get_cmdline_user_args() and "--classic-sip" in OS.get_cmdline_user_args())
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

func contact_rig():
	if original==null: return art.rig
	var current = art.rig
	if original.index!=current.index or original.vial!=current.vial or original.forms!=current.forms:
		original.select(current.index,current.vial,current.forms)
	original.leg_pose = current.leg_pose
	return original

func regions() -> Array[Rect2]:
	var boxes: Array[Rect2] = contact_rig().regions(art.pose)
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
	return contact_rig().takes_hit(art.pose,local)

func struck_by_bolt(point: Vector2) -> bool:
	return receives(Rect2(point-Vector2(3,3),Vector2(6,6)))

# The controller still supplies the original maximum reach, directional box,
# damage, hit history and timing. Constrain that box to the sampled steel.
func edge() -> PackedVector2Array:
	var id: int = art.kit.selected[5]
	if variant==1 and id==5: id = 3
	var segment: PackedVector2Array = contact_rig().blade(art.pose,id,original_stretch if original else art.stretch)
	for i in segment.size():
		segment[i] = position+segment[i]*Vector2(facing,1)
	return segment

func blade_touches(target: Rect2,bounds: Rect2) -> bool:
	if art.kit.selected[5]==0:
		if tuned:
			var hand: Vector2 = art.rig.joint(art.pose,"main_grip")
			return target.grow(4).has_point(position+hand*Vector2(facing,1)) and bounds.intersects(target)
		return bounds.intersects(target)
	var radius := 3.0 if art.kit.selected[5]==6 else 1.5
	return bounds.intersects(target) and Rig.overlaps(edge(),target.intersection(bounds),radius)

func weapon_index(key: String) -> int:
	return 5 if key=="tine" and variant>0 else BLADES.get(key,0)

func barefoot() -> bool:
	return game!=null and game.flags.has("intake.lot") and not game.flags.has("intake.clothes")

func vial_visible() -> bool:
	# The bottle rests on the belt on cels 1–4. The wrist starts to lift
	# and the cork tilts away from the hem on cel 6, tick 15.
	return art.is_visible_in_tree() and art.clip=="drink" and art.rig.vial and art.pose>=5 and art.pose<14 and healing>0

func story_ready() -> bool:
	return super.story_ready() and intake_left<=0 and not (game.intake and game.intake.busy())

func sync_equipment() -> void:
	var key: String = game.gear.armor+"/"+game.gear.weapon+("/lot" if barefoot() else "")
	if key==equipment:
		return
	equipment = key
	var next := weapon_index(game.gear.weapon)
	if art.rig.production and art.kit.selected[5]!=next: weapon_changed()
	art.kit.outfit(game.gear.armor,next,barefoot())

func weapon_changed() -> void:
	# A paused inventory swap cannot transfer a paid attack's force to a
	# different weapon or a fist. Changing kit does not buy a free cancel.
	if swing_time>0:
		var remaining := maxf(swing_time,recovering)
		if missed: remaining += whiff_duration
		_cancel()
		recovering = remaining
		art.stretch = 1
		art.sample("idle",0)
	combo_window = 0

func intake_phase() -> float:
	if intake_left<=0: return 1.0
	return 1.0-intake_left/float(INTAKE_DURATION[intake_action])

func play_intake(action: String) -> void:
	if not INTAKE_DURATION.has(action) or not art.rig.production or intake_left>0:
		return
	_cancel()
	intake_action = action
	intake_left = INTAKE_DURATION[action]
	velocity = Vector2.ZERO
	brake_left = 0
	previous_dx = 0
	art.scale.x = facing
	art.stretch = 1
	art.sample(action,0)

func place(at: Vector2) -> void:
	super.place(at)
	intake_left = 0
	intake_action = ""
	stride_phase = 0
	climbing = 0
	landing = 0
	brake_left = 0
	previous_dx = 0
	original_stretch = 1
	was_grounded = false
	art.modulate = Color.WHITE
	art.stretch = 1
	art.sample("idle",0)
	sync_equipment()

func hit(amount: int,direction: int,source: String="strike",at:=Vector2.INF,speed:=220.0) -> void:
	var previous := health
	super.hit(amount,direction,source,at,speed)
	if health<previous:
		intake_left = 0
		intake_action = ""
		art.stretch = 1
		art.rear_hurt = hurt_side==facing
		art.wound_lift = 0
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
	var at := phase
	if tuned and missed and heavy and phase>.72:
		at = .72+(phase-.72)*.5
	art.sample(attack_name(),at)
	art.live_edge = active_contact()
	# In Passing and Mirror Tine change reach without a new inventory slot.
	# Apply the same grip-relative projection to the pixels and the tip.
	art.stretch = 1.0
	original_stretch = 1.0
	if art.clip in ["rise","plunge"] or art.kit.selected[5]==0:
		return
	var id: int = art.kit.selected[5]
	if original:
		original_stretch = projection(contact_rig(),3 if id==5 else id,phase)
	art.stretch = projection(art.rig,id,phase)

func projection(rig,id: int,phase: float) -> float:
	var delta_reach: int = reach-REACH[id]
	if heavy and airborne and id!=6:
		delta_reach += 14
	if delta_reach!=0:
		var tip: Vector2 = rig.blade(art.pose,id)[1]
		var grip: Vector2 = rig.joint(art.pose,"main_grip")
		var line := tip.x-grip.x
		if line>9:
			var blend := smoothstep(0.14,0.36,phase)*(1-smoothstep(0.60,0.79,phase))
			return 1.0+delta_reach*blend/line
	return 1.0

func _travel_pose(dx: float,gait: String,carry:=false) -> void:
	var distance: float = CYCLES[gait]
	var next_phase := -1.0
	# A stride fraction describes a different ankle position at each speed.
	# Transfer the last planted world-space toe into the next stride's coordinates.
	if tuned and not carry and art.clip in CYCLES and (art.clip!=gait or last_face!=facing) and art.rig.support!="":
		var foot: String = art.rig.support
		var local_x: float = (art.rig.joint(art.pose,foot+"_foot").x*last_face-dx)*facing
		var plant_x := 14.0 if gait=="run" else distance*.25+2.0
		var offset := (plant_x-local_x)/distance
		var release := .25 if gait=="run" else .40
		# Allow half a pixel of support rounding at the far edge of stance.
		if offset>=0 and offset<release+.5/distance:
			next_phase = minf(offset,release-.0001)+(.5 if foot=="rear" else 0.0)
	if last_face!=facing:
		stride_phase = fposmod(0.5-stride_phase,1.0)
	last_face = facing
	var old_foot := floori(stride_phase*2)
	stride_phase = next_phase if next_phase>=0 else fposmod(stride_phase+dx*facing/distance,1.0)
	# Sample at the nearest of the 20 authored steps, preserving the true
	# phase for contact. A moving windup keeps the upper action's timer.
	var nearest := fposmod(stride_phase+0.025,1.0)
	if carry:
		art.rig.leg_pose = art.rig.step_first+floori(nearest*20)
	else:
		art.sample(gait,nearest)
	art.rig.plant(art.pose,gait,stride_phase,distance)
	if original:
		var reference = contact_rig()
		reference.support = ""
		reference.correction = 0
		reference.plant(art.pose,gait,stride_phase,distance)
	if is_on_floor() and old_foot!=floori(stride_phase*2) and dx*facing>0:
		game.foley.step(self,gait)

func _animate(delta: float,travel: Vector2) -> void:
	var floor_now := is_on_floor() and ladder.is_empty() and dropping<=0
	if floor_now and not was_grounded and art.clip in ["jump","apex","fall","plummet"]:
		landing = 0.15
	was_grounded = floor_now
	landing = maxf(0.0,landing-delta)
	art.stretch = 1
	original_stretch = 1
	if original: original.reset_legs()
	if tuned:
		brake_left = maxf(0,brake_left-delta)
		if floor_now and art.clip in ["run","walk","step"] and absf(previous_dx)>.1 and (absf(travel.x)<.05 or previous_dx*travel.x<0):
			brake_left = .12
		if absf(travel.x)>.05: brake_left = 0
		previous_dx = travel.x
	art.ink_shadow = floor_now
	art.glow_enabled = not game.clean_view
	art.scale.x = facing
	art.modulate = Color.WHITE
	if hurt>0 and not game.clean_view:
		if not art.rig.production:
			art.modulate = Color(1.75,1.1,1.1)
		elif game.fx.enabled and game.fx.options.reaction:
			# Hold the first two samples. Keep enough headroom for ivory folds.
			art.modulate = Color(1.24,1.04,.94).lerp(Color.WHITE,smoothstep(.035,.084,hurt_age))
	if art.rig.index!=1:
		return
	if fall_brace>0:
		art.sample("brace",1.0-fall_brace/brace_total)
	elif hurt>0 or (art.rig.production and hurt_age<.39 and floor_now and absf(travel.x)<.12 and rolling<=0 and swing_time<=0 and charge<=0 and healing<=0 and interact_left<=0):
		# The last ten ticks only settle the cloth. Fresh movement and strikes win.
		var t := clampf(hurt_age/.39,0,1) if art.rig.production else 1.0-hurt/.21
		art.wound_lift = roundi(sin(t*PI)*(2.0 if hurt_high else -1.0 if hurt_low else 1.0))
		art.sample("hurt",t)
	elif slide and rolling>0:
		art.sample("slide",(roll_tick-.5)/22.0)
	elif rolling>0:
		art.sample("roll",roll_phase())
	elif swing_time>0:
		sample_strike()
	elif tuned and recovering>0 and missed and heavy and whiff_duration>0:
		art.sample(form,1.0-.14*minf(recovering/whiff_duration,1))
		art.live_edge = false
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
		elif fall.active and (fall.gasp or fall.distance>168):
			art.sample("plummet",minf(1,(fall.distance-90)/320.0))
		else:
			art.sample("fall",(velocity.y-78)/200.0)
	elif tuned and interact_left>0 and absf(travel.x)<.05:
		art.sample("interact",1.0-interact_left/.18)
	elif tuned and brake_left>0:
		art.sample("brake",1.0-brake_left/.12)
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
		if fall.active:
			if health>0: fall.lost(self,delta)
			else: fall.reset(self)
		art.modulate = Color.WHITE
		art.stretch = 1
		# A struck actor recoils. Impact with the floor goes immediately
		# into the bent knees of the same fall-to-prone sequence.
		var progress: float = (1.8-game.transition)/.85
		art.sample("death",.29+progress if fatal_impact else progress)
		return
	sync_equipment()
	if story_locked:
		if game.mode in ["cinema","play"]:
			art.scale.x = facing
			art.sample("idle",fposmod(art.phase+delta*.625,1.0))
		return
	if not game.playing():
		if game.mode!="play": fall.silence(self)
		if tuned and game.mode=="play" and game.freeze>0 and not game.closing_menu:
			_request()
		return
	if intake_left>0:
		invulnerable = maxf(0,invulnerable-delta)
		intake_left = maxf(0,intake_left-delta)
		if intake_left<.00001: intake_left = 0
		art.sample(intake_action,intake_phase())
		if intake_left==0: intake_action = ""
		return
	if game.room.world and game.room.world.rope and game.room.world.rope.move_rider(self,delta):
		if game.physical: fall.reset(self)
		if tuned:
			clear_intent()
			invulnerable = maxf(0,invulnerable-delta)
			art.ink_shadow = false
		art.sample("grip" if tuned else "ladder",fposmod(game.room.world.clock*.38,1))
		return
	var before := position
	super._physics_process(delta)
	if game.mode=="dead":
		art.ink_shadow = is_on_floor()
		art.sample("death",.29 if fatal_impact else 0)
		return
	_animate(delta,position-before)
	game.foley.motion(self,delta)
