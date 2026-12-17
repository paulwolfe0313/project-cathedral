extends CharacterBody2D

signal sword_hit(bounds: Rect2)
signal died

const WALK := 143.0
const RUN := 230.0
const GRAVITY := 1130.0
const JUMP := -441.0
const ROLL_TIME := 0.32
const SWING_TIME := 0.33

var health := 100
var stamina := 100.0
var facing := 1
var rolling := 0.0
var swinging := 0.0
var invulnerable := 0.0
var hurt := 0.0
var recovery := 0.0
var grace := 0.0
var jump_buffer := 0.0
var exhausted := false

func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	grace = 0.09 if is_on_floor() else maxf(0, grace - delta)
	jump_buffer = 0.12 if Input.is_action_just_pressed("jump") else maxf(0, jump_buffer - delta)
	rolling = maxf(0, rolling - delta)
	invulnerable = maxf(0, invulnerable - delta)
	hurt = maxf(0, hurt - delta)
	recovery = maxf(0, recovery - delta)
	var old_swing := swinging
	swinging = maxf(0, swinging - delta)

	if hurt <= 0 and rolling <= 0 and swinging <= 0:
		if absf(axis) > 0.01:
			facing = int(signf(axis))
		if Input.is_action_just_pressed("roll") and is_on_floor() and stamina >= 24:
			_spend(24)
			rolling = ROLL_TIME
			invulnerable = maxf(invulnerable, 0.27)
		elif Input.is_action_just_pressed("attack") and stamina >= 16:
			_spend(16)
			swinging = SWING_TIME
		elif jump_buffer > 0 and grace > 0:
			velocity.y = JUMP
			grace = 0
			jump_buffer = 0

	if hurt > 0:
		velocity.x = move_toward(velocity.x, 0, 560 * delta)
	elif rolling > 0:
		velocity.x = facing * (235 + 144 * rolling / ROLL_TIME)
	elif swinging > 0:
		velocity.x = move_toward(velocity.x, 0, delta * 950)
		if old_swing > 0.22 and swinging <= 0.22:
			sword_hit.emit(Rect2(global_position + Vector2(-5 if facing > 0 else -57, -47), Vector2(62, 48)))
	else:
		var sprint := Input.is_action_pressed("sprint") and not exhausted and absf(axis) > 0.01
		if sprint and is_on_floor():
			_spend(21 * delta)
		velocity.x = move_toward(velocity.x, axis * (RUN if sprint else WALK), 1400 * delta)

	if recovery <= 0:
		stamina = minf(100, stamina + 33 * delta)
		if stamina > 20:
			exhausted = false
	velocity.y = minf(630, velocity.y + GRAVITY * delta)
	move_and_slide()
	$Art.scale.x = facing

func _spend(amount: float) -> void:
	stamina = maxf(0, stamina - amount)
	recovery = 0.58
	exhausted = stamina <= 0

func take_damage(direction: float) -> void:
	if invulnerable > 0:
		return
	health = maxi(0, health - 25)
	invulnerable = 1.1
	hurt = 0.23
	swinging = 0
	velocity = Vector2(direction * 190, -138)
	if health == 0:
		died.emit()

func respawn(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	health = 100
	stamina = 100
	invulnerable = 0.8
	hurt = 0
	rolling = 0
	swinging = 0
	jump_buffer = 0
	exhausted = false
	facing = 1
