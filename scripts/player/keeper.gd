extends "res://scripts/player/knight.gd"
# Reuse the knight's collider, visual contract and resource timers.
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

func hit(amount: int, direction: int) -> void:
	if inspect_safe or invulnerable > 0 or not game.playing():
		return
	var taken := maxi(2,amount-defense)
	health = maxi(0,health-taken)
	invulnerable = 0.85
	hurt = 0.21
	_cancel()
	ladder = []
	fresh_jump = false
	velocity = Vector2(direction*177,-141)
	game.fx.impact(position-Vector2(0,20),Color("ff5645"),taken)
	if health <= 0:
		game.die()

func _cancel() -> void:
	attack_buffer = 0
	swing_time = 0
	swinging = 0
	combo_window = 0
	charge = 0
	healing = 0
	jump_buffer = 0

func _strike(force: float) -> void:
	heavy = force>0
	airborne = not is_on_floor()
	attack_line = int(signf(Input.get_axis("north","south")))
	combo = 0 if heavy else (combo%3 + 1 if combo_window>0 else 1)
	var finisher := combo==3
	var cost := (25.0+force*10) if heavy else (18.0 if finisher else 13.0)
	if stamina < cost:
		charge = 0
		attack_buffer = 0
		return
	_spend(cost)
	swing_total = (0.51 if heavy else (0.37 if finisher else 0.276))/speed_factor
	swing_time = swing_total
	combo_window = swing_total+0.34
	var multiplier: float = (1.65+force*1.32)*heavy_bonus if heavy else [1.0,1.0,1.14,1.56][combo]
	swing_damage = roundi(power_base*multiplier*(1.23 if airborne else 1.0))
	attack_buffer = 0
	charge = 0
	struck.clear()

func blade() -> Rect2:
	var width := reach+(14 if heavy else 0)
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
	sample_strike()
	if not active_contact():
		return
	game.break_seal()
	var area := blade()
	for foe in game.foes:
		if foe.hp<=0 or struck.has(foe) or not foe.touched_by(self,area):
			continue
		struck[foe] = true
		foe.receive(swing_damage,stagger_power*(2.8 if heavy else (1.7 if combo==3 else 1.0)))
	game.fx.cut(area)

func _combat(delta: float, floor_now: bool) -> void:
	if floor_now and Input.is_action_just_pressed("drink") and flasks>0 and health<max_hp:
		healing = drink_duration
		consumed = false
		charge = 0
		attack_buffer = 0
	elif charge>0:
		charge = minf(0.77,charge+delta)
		if not Input.is_action_pressed("power") or charge>=0.77:
			_strike(charge/0.77)
	elif Input.is_action_just_pressed("power") and stamina>=26:
		charge = 0.01
	elif attack_buffer>0:
		_strike(0.0)

func sip(delta: float) -> void:
	amber = maxf(0,amber-delta)
	if healing<=0:
		return
	healing = maxf(0,healing-delta)
	if not consumed and 1.0-healing/drink_duration+0.00001>=SIP:
		consumed = true
		if health>0 and health<max_hp and flasks>0:
			flasks -= 1
			health = mini(max_hp,health+flask_value)
			amber = 0.54

func place(at: Vector2) -> void:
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

func _physics_process(delta: float) -> void:
	if not game or not game.playing():
		return
	var axis := Input.get_axis("move_left","move_right")
	var vertical := Input.get_axis("north","south")
	for field in ["rolling","invulnerable","hurt","recovery","dropping","jump_buffer","grace","combo_window","attack_buffer","last_roll","landed"]:
		set(field,maxf(0,get(field)-delta))
	sip(delta)
	var jump := Input.is_action_just_pressed("jump")
	if healing<=0 and Input.is_action_just_pressed("attack"):
		attack_buffer = 0.22
	_attack_step(delta)
	var floor_now := is_on_floor() and dropping == 0
	if floor_now:
		grace = 0.095
		fresh_jump = false
	if jump:
		jump_buffer = 0.125
	if hurt == 0 and rolling == 0 and swing_time == 0 and healing == 0:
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
		if Input.is_action_just_pressed("roll") and floor_now and stamina >= roll_cost:
			charge = 0
			last_roll = 0.62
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
		var sprint := healing<=0 and Input.is_action_pressed("stride") and not exhausted and absf(axis)>0.1
		if sprint and floor_now:
			_spend(21*delta)
		var speed := RUN if sprint else (73.0 if Input.is_action_pressed("step") else WALK)
		speed *= move_factor
		if healing>0:
			speed = 0
		elif swinging>0 or charge>0:
			speed *= 0.28
		var accel := 1860 if axis == 0 else 1450
		velocity.x = move_toward(velocity.x,speed*axis,accel*delta)
	if recovery <= 0:
		stamina = minf(max_sp,stamina+stamina_rate*delta)
		if stamina >= 24:
			exhausted = false
	set_collision_mask_value(3,dropping<=0)
	velocity.y = minf(640,velocity.y+GRAVITY*delta)
	move_and_slide()
	if not floor_now and is_on_floor():
		landed = 0.45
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
