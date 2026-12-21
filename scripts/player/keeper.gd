extends "res://scripts/player/knight.gd"
signal injured(source: String, amount: int)
# Reuse the knight's collider, visual contract and resource timers.
const Forms := preload("forms.gd")
const Trace := preload("res://scripts/demo/trajectory.gd")
const Trial := preload("res://scripts/player/trial_mode.gd")
var variant := 0
var tuned := false
var roll_duration := ROLL_TIME
var interact_left := 0.0
var whiff_duration := 0.0
var roll_heading := 1
const Footing := preload("res://scripts/demo/footing.gd")
const Descent := preload("res://scripts/player/descent.gd")
var fall := Descent.new()
var fall_brace := 0.0
var fatal_impact := false
var brace_total := 0.0
var slide := false
var low_slide := false
var story_locked := false
var blocked_input := -1
# Only an axis already in use at the collection handoff waits for recentering.
var await_neutral := false
# The caption actions share D-pad left/right with walking. Only the direction
# that handled the caption is consumed, ending when the button is released.
var caption_press := ""
var drink_cancel_enabled := true
var drink_cancels := 0
var crossing
var crossed := false
var entry_point := Vector2.ZERO
var roll_exit := Vector2.ZERO
var roll_tick := 0
var body_stop := ""

# Integral of an ease-out. Fixed end points preserve the original 20-tick
# displacement at 60 Hz, with a planted boot instead of a seven-tick skid.
const ROLL_DISTANCE := 102.583333333

func roll_path(progress: float) -> float:
	var t := clampf(progress,0,1)
	# Contextual slide plants for two ticks, travels while physically low
	# on ticks 3 through 18, then rises on the far side with four planted
	# ticks. Duration, protection, distance, cost and ordinary rolls persist.
	if slide: t = clampf((22*t-2)/16,0,1)
	return ROLL_DISTANCE*t*(1.6-.2*t-.4*t*t)

func roll_phase() -> float:
	var t := 1.0-rolling/roll_duration
	if not tuned: return t
	# Get the shoulder down early. Leave the final quarter for a visible catch.
	return t+.13*sin(t*PI)

func can_dodge() -> bool:
	return not story_locked and fall_brace<=0 and is_on_floor() and dropping==0 and stamina>=roll_cost and not exhausted

func drop_view() -> float:
	if not game.physical or story_locked or not ladder.is_empty(): return 0
	if fall.active: return smoothstep(44,194,fall.distance)*90
	return 46.0 if fall.glance else 0.0

func block_input_tick() -> void:
	clear_intent()
	blocked_input = Engine.get_physics_frames()

func story_ready() -> bool:
	return is_on_floor() and health>0 and ladder.is_empty() and not story_locked and \
		maxf(rolling,hurt)<=0 and swing_time+recovering+charge+healing+fall_brace+dropping<=0

func set_story_lock(hold: bool) -> void:
	if hold==story_locked: return
	clear_intent()
	story_locked = hold
	if hold:
		velocity = Vector2.ZERO
		combo_window = 0
		last_roll = 0
		fall.reset(self)

func _lower_body(low: bool) -> void:
	if low_slide==low: return
	low_slide = low
	var height := 23.0 if low else 54.0
	$Body.shape.size = Vector2(16,height)
	$Body.position.y = -height*.5

func impact_floor(amount: int) -> void:
	# A real impact bypasses combat invulnerability and armor. Reuse the
	# injury event and death path without the horizontal launch or hit cry.
	_cancel()
	velocity = Vector2.ZERO
	hurt = 0
	grace = 0
	fresh_jump = false
	injured.emit("fall",amount)
	health = maxi(0,health-amount)
	game.fx.impact(position-Vector2(0,12),Color("ff704e"),amount,1)
	if health<=0:
		fatal_impact = true
		game.die()
		return
	fall_brace = .30 if amount<max_hp*.35 else .42
	brace_total = fall_brace
	invulnerable = maxf(invulnerable,fall_brace+.1)

func pending_lock(dodge_request:=false) -> float:
	var remain := maxf(rolling,maxf(swing_time,recovering))
	if dodge_request and form in ["cross","return"] and not struck.is_empty() and swing_time>0:
		remain = maxf(rolling,maxf(recovering,swing_time-swing_total*.12))
	if swing_time>0 and missed:
		remain = maxf(remain,swing_time+whiff_duration)
	return remain
@export_range(.1,.15,.005) var buffer_seconds := .14
var form := ""
var critical
var queued := ""
var poise_force := 0.0
var quiet_steps := 0.0
var low_stamina := 0.0
var recovering := 0.0
var missed := false
var hit_stone := false
var hurt_age := 1.0
var hurt_side := 1
var hurt_high := false
var hurt_low := false
# Each currently supported form owns one strike. A paid continuation is
# another action. Object identity is essential for identical combatants.
var action_id := 0
var strike_point := Vector2.INF
var edge_sweep := PackedVector2Array()
var live_edge := PackedVector2Array()
var contact_radius := 0.0
var sample_action := -1
var last_contact := {}

func _forget_edge() -> void:
	sample_action = -1
	live_edge.clear()
	edge_sweep.clear()
	strike_point = Vector2.INF

func _edge_sample() -> void:
	if sample_action!=action_id: _forget_edge()
	edge_sweep = live_edge
	var slot: int = $Art.kit.selected[5]
	if slot==0:
		var hand: Vector2 = position+$Art.rig.joint($Art.pose,"main_grip")*Vector2(facing,1)
		live_edge = PackedVector2Array([hand,hand])
		contact_radius = 4.0
	else:
		live_edge = edge()
		contact_radius = 3.0 if slot==6 else 1.5
	sample_action = action_id

func melee_contact(foe,bounds: Rect2) -> bool:
	if health<=0 or foe.hp<=0 or struck.has(foe) or not active_contact() or hit_stone:
		return false
	if sample_action!=action_id: _edge_sample()
	var regions: Array[Rect2] = []
	for area: Rect2 in foe.hurt_regions():
		if area.intersects(bounds):
			regions.append(area.intersection(bounds))
	if regions.is_empty(): return false
	var point := Trace.swept_contact(game.room,position-Vector2(0,27),edge_sweep,live_edge,regions,contact_radius)
	if not point.is_finite(): return false
	strike_point = point
	return true
var swing_heard := false
var game
var ladder: Array = []
var dropping := 0.0
var max_hp := 100
var max_sp := 100.0
var flasks := 3
var flask_capacity := 3
var fresh_jump := false
var power_base := 20
var speed_factor := 1.0
var defense := 0
var reach := 60
var stagger_power := 1.0
var stamina_rate := 33.0
var move_factor := 1.0
var flask_value := 46
var heavy_bonus := 1.0
var roll_cost := 24.0
var protection := 0.27
var combo := 0
var combo_window := 0.0
var attack_buffer := 0.0
var swing_time := 0.0
var swing_total := 0.0
var swing_damage := 0
var attack_line := 0
var heavy := false
var airborne := false
var struck := {}
var charge := 0.0
@export_range(0.6,2.5,0.05) var drink_duration := 1.30
const SIP := 14.0/26.0
var healing := 0.0
var consumed := false
var amber := 0.0
var inspect_safe := false
var last_roll := 0.0
var landed := 0.0

# Resolve visuals against the controller's tick before checking contact.
func edge() -> PackedVector2Array:
	return PackedVector2Array()

func sample_strike() -> void:
	pass

func hurtbox() -> Rect2:
	return Rect2(position-Vector2(9,38),Vector2(18,38))

# Geometry hooks keep the demo's original single-rectangle behavior.
func receives(zone: Rect2) -> bool:
	return hurtbox().intersects(zone)

func struck_by_bolt(point: Vector2) -> bool:
	return hurtbox().grow(3).has_point(point)

func blade_touches(target: Rect2,bounds: Rect2) -> bool:
	return bounds.intersects(target)

func active_contact() -> bool:
	if swing_time<=0:
		return false
	var progress := 1.0-swing_time/swing_total
	if tuned: return Forms.contact(form,progress)
	return progress>=0.30 and progress<=0.63

func hit(amount: int, direction: int, source: String="strike", at:=Vector2.INF, speed:=220.0) -> void:
	if story_locked or inspect_safe or invulnerable > 0 or not game.playing():
		return
	if fall.active: fall.staggered = true
	var taken := maxi(2,amount-defense)
	injured.emit(source,taken)
	health = maxi(0,health-taken)
	game.foley.hurt(self,taken,source,at,speed)
	invulnerable = 0.85
	hurt = 0.21
	_cancel()
	ladder = []
	fresh_jump = false
	if game.physical:
		hurt_age = 0
		hurt_side = direction if direction!=0 else -facing
		var point := at if at.is_finite() else position-Vector2(0,28)
		hurt_high = point.y<=position.y-39
		hurt_low = point.y>=position.y-18
		# Keep soles on stone and preserve existing descent in air. Injury
		# never gives a jump or refunds the previous swing's cost.
		# The short check compresses inside the cell. Keep the existing
		# heavier lateral shove elsewhere so a ledge remains a real risk.
		var push := 96.0 if source=="cudgel" else 177.0
		velocity = Vector2(hurt_side*push if game.fx.options.knockback else 0.0,0.0 if is_on_floor() else velocity.y)
		game.fx.wounded(point,taken,hurt_side)
	else:
		velocity = Vector2(direction*177,-141)
		game.fx.impact(position-Vector2(0,20),Color("ff5645"),taken)
	if health <= 0:
		game.die()

func clear_intent() -> void:
	if crossing!=null and game.mode!="play": Footing.abort(self,"paused")
	attack_buffer = 0
	queued = ""
	charge = 0
	jump_buffer = 0

func _cancel() -> void:
	_forget_edge()
	if tuned:
		struck.clear()
		combo = 0
		heavy = false
		attack_line = 0
	if crossing!=null: Footing.abort(self,"interrupted")
	slide = false
	_lower_body(false)
	clear_intent()
	if tuned:
		rolling = 0
		last_roll = 0
		interact_left = 0
	swing_time = 0
	swinging = 0
	combo_window = 0
	healing = 0
	critical = null
	recovering = 0
	form = ""
	missed = false

func attack_phase() -> String:
	if swing_time>0: return Forms.phase(1.0-swing_time/swing_total,form if tuned else "")
	return "recovery" if recovering>0 else "neutral"

func _request() -> void:
	if hurt>0 or healing>0 or health<=0 or fall_brace>0 or blocked_input==Engine.get_physics_frames(): return
	if charge>0 and not (tuned and Input.is_action_just_pressed("roll")): return
	if attack_buffer>0: return
	if tuned:
		if pending_lock(Input.is_action_just_pressed("roll"))>buffer_seconds+.00001: return
	elif swing_time+recovering>buffer_seconds or rolling>buffer_seconds: return
	if tuned and Input.is_action_just_pressed("roll") and can_dodge(): queued = "roll"
	elif Input.is_action_just_pressed("power"): queued = "heavy"
	elif Input.is_action_just_pressed("attack"): queued = "light"
	else: return
	if tuned: jump_buffer = 0
	attack_buffer = buffer_seconds

func _select(strong: bool) -> String:
	if critical: return "mercy"
	if airborne:
		return "plunge" if strong or attack_line>0 else "air_cut"
	if attack_line<0 and not strong: return "rise"
	if last_roll>0 and not strong: return "counter"
	if Input.is_action_pressed("stride") and absf(velocity.x)>WALK+8:
		return "pierce" if strong else "running_cut"
	if combo_window>0 and Forms.FOLLOW.has(form):
		if form!="heavy" or strong or combo_window>.17:
			return Forms.FOLLOW[form]["heavy" if strong else "light"]
	return "heavy" if strong else "cross"

func _strike(force: float) -> void:
	heavy = force>0
	airborne = not is_on_floor()
	attack_line = 0 if await_neutral else int(signf(Input.get_axis("north","south")))
	var next := _select(heavy)
	var move: Array = Forms.DATA[next]
	var paid := clampf((force-.30)/.70,0,1) if next=="heavy" else 0.0
	var cost: float = move[1]+Forms.CHARGE_COST*paid
	clear_intent()
	if stamina+.0001<cost or exhausted:
		low_stamina = .35
		critical = null
		return
	_spend(cost)
	recovery = Forms.RECOVERY
	if stamina<Forms.DATA.cross[1]: exhausted = true
	form = next
	action_id += 1
	_forget_edge()
	swing_heard = false
	last_roll = 0
	combo = 1 if not heavy else 0
	if form=="return": combo = 2
	if form=="thrust": combo = 3
	attack_line = -1 if form=="rise" else (1 if form=="plunge" else 0)
	swing_total = float(move[0])/speed_factor
	whiff_duration = float(move[6])/speed_factor
	if tuned:
		var weapon_id := int($Art.kit.selected[5])
		swing_total += Forms.windup_delta(weapon_id,next)
		whiff_duration = maxf(.016,whiff_duration+Forms.miss_delta(weapon_id,next))
	swing_time = swing_total
	combo_window = swing_total+.34
	swing_damage = roundi(power_base*(float(move[2])+paid*1.32)*(heavy_bonus if heavy else 1.0))
	poise_force = stagger_power*(float(move[3])+paid*1.35)
	missed = false
	hit_stone = false
	struck.clear()
	if form=="plunge":
		velocity.y = 426
	if critical:
		facing = int(signf(critical.position.x-position.x))
		var correction := Vector2(clampf(critical.position.x-position.x-facing*31,-9,9),0)
		var step := position+correction
		if (not game.physical or Footing.can_step(self,step)) and not test_move(global_transform,correction) and Trace.clear(game.room,position-Vector2(0,18),step-Vector2(0,18)) and not Trace.clear(game.room,step-Vector2(0,2),step+Vector2(0,3)):
			move_and_collide(correction)
		critical.open_guard(swing_total*.62)
	velocity.x = 0 if form=="mercy" else velocity.x

func critical_target():
	if not is_on_floor() or swing_time>0 or rolling>0 or hurt>0 or healing>0 or recovering>0:
		return null
	for foe in game.foes:
		if foe.can_critical(self):
			return foe
	return null

func blade() -> Rect2:
	var width: int = reach+(int(Forms.DATA[form][5]) if Forms.DATA.has(form) else 0)
	if attack_line<0:
		return Rect2(position+Vector2(-30,-80),Vector2(60,74))
	if attack_line>0 and airborne:
		return Rect2(position-Vector2(28,24),Vector2(56,69))
	return Rect2(position+Vector2(-5 if facing>0 else -width,-48),Vector2(width+5,50))

func _attack_step(delta: float) -> void:
	if swing_time<=0:
		swinging = 0
		return
	swing_time = maxf(0,swing_time-delta)
	swinging = SWING_TIME*swing_time/swing_total
	if swing_time<=0:
		_forget_edge()
		critical = null
		if heavy and (not game.physical or $Art.kit.selected[5] not in [0,6]):
			game.sound.one("draw_sword",global_position,-7,.85)
		if missed and (tuned or queued=="" or form not in Forms.FOLLOW):
			recovering = maxf(recovering,whiff_duration if tuned else float(Forms.DATA[form][6])/speed_factor)
		return
	sample_strike()
	# The rig accelerates from commit (.14) into contact (.30). Sample once per paid swing.
	if not swing_heard and 1.0-swing_time/swing_total>=.16:
		swing_heard = true
		game.foley.cut(self)
	if not active_contact():
		_forget_edge()
		missed = (1.0-swing_time/swing_total>Forms.window(form).y if tuned else swing_time<swing_total*.36) and struck.is_empty()
		return
	game.break_seal()
	var area := blade()
	if game.physical:
		if hit_stone: return
		_edge_sample()
	var paid_id := action_id
	for foe in game.foes:
		if action_id!=paid_id or swing_time<=0 or health<=0: return
		if foe.hp<=0 or struck.has(foe) or (critical and critical!=foe) or not foe.touched_by(self,area):
			continue
		struck[foe] = paid_id
		var damage := swing_damage
		if form=="plunge" and foe.is_on_floor(): damage = roundi(damage*1.22)
		var previous_hp: int = foe.hp
		foe.receive(damage,poise_force,form=="mercy")
		if foe.hp<previous_hp:
			last_contact = {"action":paid_id,"strike":0,"form":form,"target":foe.get_instance_id(),
				"at":strike_point,"amount":previous_hp-foe.hp,"tick":Engine.get_physics_frames()}
			game.foley.contact(self,foe,previous_hp-foe.hp)
	if not hit_stone and struck.is_empty():
		var edge: PackedVector2Array = live_edge if game.physical else self.edge()
		if edge.size()>1:
			var hit := Trace.terrain(game.room,position-Vector2(0,24),edge[1])
			if not hit.is_empty():
				hit_stone = true
				if game.physical:
					game.fx.clatter(hit,facing)
				elif $Art.kit.selected[5]!=6:
					game.fx.surface(hit,"blade",Vector2(facing,0))
				game.foley.impact(game.gear.weapon,hit.surface,hit.at,0,reach/maxf(.1,swing_total*.62),heavy)
	if game.physical and $Art.kit.selected[5] in [0,6]:
		# Trap triggers check a rectangle. Restrict it to the fist or ash knot.
		var tip: PackedVector2Array = self.edge()
		if tip.size()==2:
			area = area.intersection(Rect2(tip[0],tip[1]-tip[0]).abs().grow(3))
		else:
			var hand: Vector2 = position+$Art.rig.joint($Art.pose,"main_grip")*Vector2(facing,1)
			area = area.intersection(Rect2(hand-Vector2(4,4),Vector2(8,8)))
	game.fx.cut(area)

func _combat(delta: float, floor_now: bool) -> void:
	if blocked_input==Engine.get_physics_frames(): return
	if floor_now and Input.is_action_just_pressed("critical"):
		critical = critical_target()
		if critical:
			_strike(0)
			return
	if floor_now and Input.is_action_just_pressed("drink") and flasks>0 and health<max_hp:
		healing = drink_duration
		game.sound.one("pouch",global_position)
		consumed = false
		clear_intent()
	elif charge>0:
		charge = minf(.77,charge+delta)
		if not Input.is_action_pressed("power") or charge>=.77:
			_strike(charge/.77)
	elif attack_buffer>0:
		if queued=="light": _strike(0)
		elif queued=="heavy":
			if not floor_now or (combo_window>0 and Forms.FOLLOW.has(form)) or Input.is_action_pressed("stride") or not Input.is_action_pressed("power"):
				_strike(.01)
			elif stamina>=Forms.DATA.heavy[1] and not exhausted:
				clear_intent()
				charge = .01
			else:
				low_stamina = .35
				clear_intent()

func sip(delta: float) -> void:
	amber = maxf(0,amber-delta)
	if healing<=0:
		return
	var prior := (1.0-healing/drink_duration)*26
	healing = maxf(0,healing-delta)
	var frame := (1.0-healing/drink_duration)*26
	for beat in [5,10,18,23]:
		if prior<beat and frame>=beat and (not game.physical or beat!=10):
			game.sound.one({5:"cork",10:"drink",18:"relief",23:"pouch"}[beat],global_position)
	if not consumed and 1.0-healing/drink_duration+0.00001>=SIP:
		consumed = true
		if health>0 and health<max_hp and flasks>0:
			flasks -= 1
			health = mini(max_hp,health+flask_value)
			amber = 0.54
			if game.physical: game.sound.one("drink",global_position)
			game.sound.one("heal",global_position)

func place(at: Vector2) -> void:
	await_neutral = false
	caption_press = ""
	hurt_age = 1.0
	last_contact.clear()
	fall.reset(self)
	fall_brace = 0
	fatal_impact = false
	story_locked = false
	blocked_input = -1
	crossing = null
	crossed = false
	body_stop = ""
	roll_exit = Vector2.ZERO
	roll_tick = 0
	quiet_steps = 0
	amber = 0
	_cancel()
	position = at
	velocity = Vector2.ZERO
	ladder = []
	dropping = 0
	hurt = 0
	rolling = 0
	swinging = 0
	grace = 0
	jump_buffer = 0
	fresh_jump = false
	collision_mask = 37 if game and game.current=="intake" else 5
	invulnerable = 0.65

func rest() -> void:
	health = max_hp
	stamina = max_sp
	exhausted = false
	recovery = 0
	flasks = flask_capacity

const TIMERS := ["rolling","invulnerable","hurt","recovery","dropping","jump_buffer","grace","combo_window","attack_buffer","last_roll","landed","recovering","low_stamina"]

func _physics_process(delta: float) -> void:
	if not game or not game.playing() or story_locked:
		return
	hurt_age = minf(1.0,hurt_age+delta)
	var axis := Input.get_axis("move_left","move_right")
	var vertical := Input.get_axis("north","south")
	if caption_press!="":
		if not Input.is_action_pressed(caption_press):
			caption_press = ""
		elif caption_press=="hush":
			axis = maxf(axis,0)
		else:
			axis = minf(axis,0)
	if await_neutral:
		await_neutral = absf(axis)>.05 or absf(vertical)>.05
		axis = 0
		vertical = 0
	var finishing_roll := tuned and rolling>0 and rolling<=delta+.00001
	for field in TIMERS:
		set(field,maxf(0,get(field)-delta))
	if tuned:
		interact_left = maxf(0,interact_left-delta)
		if finishing_roll:
			rolling = 0
			slide = false
			_lower_body(false)
			velocity.x = 0
	if fall_brace>0:
		fall_brace = maxf(0,fall_brace-delta)
		if fall_brace<=.00001:
			fall_brace = 0
			Descent.cue(self,"fall_breath")
			if game.physical: fall.last["ready"] = Engine.get_physics_frames()
		else:
			axis = 0
			vertical = 0
	sip(delta)
	if tuned and healing<.000001: healing = 0
	var fresh := blocked_input!=Engine.get_physics_frames() and fall_brace<=0
	var jump := fresh and Input.is_action_just_pressed("jump")
	# Resolve the sip first. The cancel is a fresh dodge request only and
	# enters the existing roll path, with one payment and no extra protection.
	var leave_drink: bool = game.physical and drink_cancel_enabled and fresh and healing>0 and not consumed and \
		Input.is_action_just_pressed("roll") and can_dodge() and ladder.is_empty() and \
		rolling+swing_time+recovering+hurt<=0 and health>0
	if leave_drink:
		healing = 0
		drink_cancels += 1
		clear_intent()
		jump = false
	if attack_buffer<=0: queued = ""
	if not tuned:
		_request()
		_attack_step(delta)
	else:
		# Resolve movement first. Damage is tested at the drawn root this tick.
		if swing_time<=delta: _attack_step(delta)
		_request()
	var floor_now := is_on_floor() and dropping == 0
	if floor_now:
		grace = 0.095
		fresh_jump = false
	if jump and (not tuned or (hurt<=0 and attack_buffer==0)):
		jump_buffer = 0.125
	# A connected opener can roll out only in the last part of recovery.
	var dodge := queued=="roll" if tuned else Input.is_action_just_pressed("roll")
	if floor_now and swing_time>0 and swing_time<swing_total*.12 and form in ["cross","return"] and not struck.is_empty():
		if dodge and stamina>=roll_cost and not exhausted:
			_cancel()
	var continuing_strike := swing_time>0
	if hurt == 0 and rolling == 0 and swing_time == 0 and recovering<=0 and healing == 0 and fall_brace<=0:
		if jump and vertical > 0.45 and ((floor_now and _on_platform()) or not ladder.is_empty()):
			dropping = 0.19
			velocity.y = 115
			ladder = []
			jump_buffer = 0
			grace = 0
		if not leave_drink and charge<=0 and _climb(vertical,jump,delta):
			if game.physical: fall.reset(self)
			return
		if absf(axis) > 0.05 and (not tuned or absf(velocity.x)<45 or velocity.x*axis>=0 or dodge or attack_buffer>0):
			facing = int(signf(axis))
		if dodge and floor_now and stamina >= roll_cost and not exhausted:
			charge = 0
			clear_intent()
			last_roll = 0.56
			_spend(roll_cost)
			rolling = roll_duration
			roll_heading = facing
			if game.physical:
				Footing.begin_roll(self)
				if slide: Descent.cue(self,"slide")
			invulnerable = maxf(invulnerable,protection)
		elif jump_buffer > 0 and grace > 0 and charge<=0:
			velocity.y = JUMP
			grace = 0
			jump_buffer = 0
			fresh_jump = true
		else:
			_combat(delta,floor_now)
	if fresh_jump and not Input.is_action_pressed("jump"):
		velocity.y = maxf(velocity.y,-180)
		fresh_jump = false
	if hurt > 0:
		velocity.x = move_toward(velocity.x,0,490*delta)
	elif rolling > 0:
		if tuned:
			var t := 1.0-rolling/roll_duration
			velocity.x = roll_heading*(roll_path(t+delta/roll_duration)-roll_path(t))/delta
		else:
			velocity.x = facing * (235+144*rolling/ROLL_TIME)
	else:
		var sprint := swing_time<=0 and charge<=0 and recovering<=0 and healing<=0 and Input.is_action_pressed("stride") and not exhausted and absf(axis)>0.1
		if sprint and floor_now:
			_spend(Forms.SPRINT_PER_SECOND*delta)
		var speed := RUN if sprint else (73.0 if Input.is_action_pressed("step") else WALK)
		speed *= move_factor
		if healing>0 or form=="mercy" and swing_time>0 or (tuned and recovering>0 and missed and heavy):
			speed = 0
		elif swinging>0 or charge>0:
			speed *= 0.28
		var accel := 1860 if axis == 0 else 1450
		if tuned and floor_now:
			if axis==0: accel = 2640
			elif velocity.x*axis<0: accel = 2850
			if healing>0: accel = 3600
		velocity.x = move_toward(velocity.x,speed*axis,accel*delta)
	if swing_time>0 and form!="":
		var t := 1.0-swing_time/swing_total
		var push: float = Forms.DATA[form][4]
		if push>0 and t>.14 and t<.59:
			velocity.x = facing*push/(.45*swing_total)
	if recovery <= 0 and swing_time<=0:
		stamina = minf(max_sp,stamina+stamina_rate*delta)
		if stamina >= Forms.EXHAUSTION:
			exhausted = false
	set_collision_mask_value(3,dropping<=0)
	velocity.y = minf(640,velocity.y+GRAVITY*delta)
	if game.physical:
		var before := position
		var down := velocity.y
		_lower_body(slide and roll_tick>=2 and roll_tick<18)
		Footing.move_hero(self,delta)
		fall.update(self,before,down)
	else: move_and_slide()
	if tuned and continuing_strike:
		_attack_step(delta)
	# A short grace after a quiet approach lets the player plant their feet.
	if swing_time>0 or hurt>0 or rolling>0 or not is_on_floor() or absf(velocity.x)>87:
		quiet_steps = 0
	elif absf(velocity.x)>2:
		quiet_steps = .28
	else:
		quiet_steps = maxf(0,quiet_steps-delta)
	if not floor_now and is_on_floor():
		landed = 0.45
		if form=="plunge" and (swing_time>0 or combo_window>0):
			recovering = maxf(recovering,swing_time+.17)
			game.fx.emit("dust",position,1)
			game.fx.emit("dust",position,-1)
	$Art.scale.x = facing

func _on_platform() -> bool:
	for r in game.room.stones:
		if r.size.y<50 and absf(position.y-r.position.y)<2 and position.x>r.position.x-9 and position.x<r.end.x+9:
			return true
	return false

func _climb(dir: float, jump: bool, delta: float) -> bool:
	if game.intake and game.intake.stair(dir,jump,delta): return true
	if not ladder.is_empty() and jump:
		ladder = []
		grace = 0.08
		return false
	if dropping>0 or jump or fresh_jump:
		return false
	if ladder.is_empty() and absf(dir)>0.5:
		for shaft in game.room.ladders:
			if absf(position.x-shaft[0])>16:
				continue
			var next := position.y+dir*2
			if next>shaft[1] and next<shaft[2]:
				ladder = shaft
				break
	if ladder.is_empty():
		return false
	var rung := Vector2(ladder[0],clampf(position.y+dir*121*delta,ladder[1],ladder[2]))
	if not game.physical or Footing.can_step(self,rung):
		position = rung
	velocity = Vector2.ZERO
	grace = 0
	jump_buffer = 0
	if position.y<=ladder[1] or position.y>=ladder[2]:
		ladder = []
		position.y -= 0.1
		return false
	return true
