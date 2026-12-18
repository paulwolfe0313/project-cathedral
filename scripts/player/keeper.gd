extends "res://scripts/player/knight.gd"
# Reuse the knight's collider, visual contract and resource timers.
const Forms := preload("forms.gd")
const Trace := preload("res://scripts/demo/trajectory.gd")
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
var swing_heard := false
var game
var ladder: Array = []
var dropping := 0.0
var max_hp := 100
var max_sp := 100.0
var flasks := 3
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
	return progress>=0.30 and progress<=0.63

func hit(amount: int, direction: int, source: String="strike", at:=Vector2.INF, speed:=220.0) -> void:
	if inspect_safe or invulnerable > 0 or not game.playing():
		return
	var taken := maxi(2,amount-defense)
	health = maxi(0,health-taken)
	game.foley.hurt(self,taken,source,at,speed)
	invulnerable = 0.85
	hurt = 0.21
	_cancel()
	ladder = []
	fresh_jump = false
	velocity = Vector2(direction*177,-141)
	game.fx.impact(position-Vector2(0,20),Color("ff5645"),taken)
	if health <= 0:
		game.die()

func clear_intent() -> void:
	attack_buffer = 0
	queued = ""
	charge = 0
	jump_buffer = 0

func _cancel() -> void:
	clear_intent()
	swing_time = 0
	swinging = 0
	combo_window = 0
	healing = 0
	critical = null
	recovering = 0
	form = ""
	missed = false

func attack_phase() -> String:
	if swing_time>0: return Forms.phase(1.0-swing_time/swing_total)
	return "recovery" if recovering>0 else "neutral"

func _request() -> void:
	if hurt>0 or healing>0 or health<=0 or charge>0: return
	if attack_buffer>0: return
	if swing_time+recovering>buffer_seconds or rolling>buffer_seconds: return
	if Input.is_action_just_pressed("power"): queued = "heavy"
	elif Input.is_action_just_pressed("attack"): queued = "light"
	else: return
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
	attack_line = int(signf(Input.get_axis("north","south")))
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
	swing_heard = false
	last_roll = 0
	combo = 1 if not heavy else 0
	if form=="return": combo = 2
	if form=="thrust": combo = 3
	attack_line = -1 if form=="rise" else (1 if form=="plunge" else 0)
	swing_total = float(move[0])/speed_factor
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
		if not test_move(global_transform,correction) and Trace.clear(game.room,position-Vector2(0,18),step-Vector2(0,18)) and not Trace.clear(game.room,step-Vector2(0,2),step+Vector2(0,3)):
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
		critical = null
		if heavy: game.sound.one("draw_sword",global_position,-7,.85)
		if missed and (queued=="" or form not in Forms.FOLLOW):
			recovering = maxf(recovering,float(Forms.DATA[form][6])/speed_factor)
		return
	sample_strike()
	# The rig accelerates from commit (.14) into contact (.30). Sample once per paid swing.
	if not swing_heard and 1.0-swing_time/swing_total>=.16:
		swing_heard = true
		game.foley.cut(self)
	if not active_contact():
		missed = swing_time<swing_total*.36 and struck.is_empty()
		return
	game.break_seal()
	var area := blade()
	for foe in game.foes:
		if foe.hp<=0 or struck.has(foe) or (critical and critical!=foe) or not foe.touched_by(self,area):
			continue
		struck[foe] = true
		var damage := swing_damage
		if form=="plunge" and foe.is_on_floor(): damage = roundi(damage*1.22)
		var previous_hp: int = foe.hp
		foe.receive(damage,poise_force,form=="mercy")
		if foe.hp<previous_hp:
			game.foley.contact(self,foe,previous_hp-foe.hp)
	if not hit_stone and struck.is_empty():
		var edge: PackedVector2Array = self.edge()
		if edge.size()>1:
			var hit := Trace.terrain(game.room,position-Vector2(0,24),edge[1])
			if not hit.is_empty():
				hit_stone = true
				game.fx.surface(hit,"blade",Vector2(facing,0))
				game.foley.impact(game.gear.weapon,hit.surface,hit.at,0,reach/maxf(.1,swing_total*.62),heavy)
	game.fx.cut(area)

func _combat(delta: float, floor_now: bool) -> void:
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
		if prior<beat and frame>=beat:
			game.sound.one({5:"cork",10:"drink",18:"relief",23:"pouch"}[beat],global_position)
	if not consumed and 1.0-healing/drink_duration+0.00001>=SIP:
		consumed = true
		if health>0 and health<max_hp and flasks>0:
			flasks -= 1
			health = mini(max_hp,health+flask_value)
			amber = 0.54
			game.sound.one("heal",global_position)

func place(at: Vector2) -> void:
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
	collision_mask = 5
	invulnerable = 0.65

func rest() -> void:
	health = max_hp
	stamina = max_sp
	exhausted = false
	recovery = 0
	flasks = 3

const TIMERS := ["rolling","invulnerable","hurt","recovery","dropping","jump_buffer","grace","combo_window","attack_buffer","last_roll","landed","recovering","low_stamina"]

func _physics_process(delta: float) -> void:
	if not game or not game.playing():
		return
	var axis := Input.get_axis("move_left","move_right")
	var vertical := Input.get_axis("north","south")
	for field in TIMERS:
		set(field,maxf(0,get(field)-delta))
	sip(delta)
	var jump := Input.is_action_just_pressed("jump")
	if attack_buffer<=0: queued = ""
	_request()
	_attack_step(delta)
	var floor_now := is_on_floor() and dropping == 0
	if floor_now:
		grace = 0.095
		fresh_jump = false
	if jump:
		jump_buffer = 0.125
	# A connected opener can roll out only in the last part of recovery.
	if floor_now and swing_time>0 and swing_time<swing_total*.12 and form in ["cross","return"] and not struck.is_empty():
		if Input.is_action_just_pressed("roll") and stamina>=roll_cost and not exhausted:
			_cancel()
	if hurt == 0 and rolling == 0 and swing_time == 0 and recovering<=0 and healing == 0:
		if jump and vertical > 0.45 and ((floor_now and _on_platform()) or not ladder.is_empty()):
			dropping = 0.19
			velocity.y = 115
			ladder = []
			jump_buffer = 0
			grace = 0
		if charge<=0 and _climb(vertical,jump,delta):
			return
		if absf(axis) > 0.05:
			facing = int(signf(axis))
		if Input.is_action_just_pressed("roll") and floor_now and stamina >= roll_cost and not exhausted:
			charge = 0
			clear_intent()
			last_roll = 0.56
			_spend(roll_cost)
			rolling = ROLL_TIME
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
		velocity.x = facing * (235+144*rolling/ROLL_TIME)
	else:
		var sprint := swing_time<=0 and charge<=0 and recovering<=0 and healing<=0 and Input.is_action_pressed("stride") and not exhausted and absf(axis)>0.1
		if sprint and floor_now:
			_spend(Forms.SPRINT_PER_SECOND*delta)
		var speed := RUN if sprint else (73.0 if Input.is_action_pressed("step") else WALK)
		speed *= move_factor
		if healing>0 or form=="mercy" and swing_time>0:
			speed = 0
		elif swinging>0 or charge>0:
			speed *= 0.28
		var accel := 1860 if axis == 0 else 1450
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
	move_and_slide()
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
	position.x = ladder[0]
	position.y = clampf(position.y+dir*121*delta,ladder[1],ladder[2])
	velocity = Vector2.ZERO
	grace = 0
	jump_buffer = 0
	if position.y<=ladder[1] or position.y>=ladder[2]:
		ladder = []
		position.y -= 0.1
		return false
	return true
