extends "res://assets/paint.gd"

const DARK := Color("10101c")
const STEEL := Color("566079")
const LIGHT := Color("a3bac9")
const WHITE := Color("edf4e9")
const GOLD := Color("d09748")
const RED := Color("a22137")
const SCARLET := Color("f24939")

@onready var knight := get_parent()
var time := 0.0
var stride := 0.0

func _process(delta: float) -> void:
	time += delta
	stride += absf(knight.velocity.x) * delta * 0.16
	modulate = Color(1.9, 1.3, 1.3) if knight.hurt > 0 else Color.WHITE
	queue_redraw()

func _draw() -> void:
	var air: bool = not knight.is_on_floor()
	var speed := clampf(absf(knight.velocity.x) / 180, 0, 1)
	var step := sin(stride) * speed
	var bob := roundf(absf(step) * 2 + (1 - speed) * sin(time * 3) * 0.7)
	var lift := roundf(sin(time * 5) * 2 - speed * 10)
	var roll: float = knight.rolling / knight.ROLL_TIME
	if not air:
		glow(Vector2(0,19), 23, 4, Color("03040aff"))
	if roll > 0:
		draw_set_transform(Vector2(0,5), TAU * (1 - roll), Vector2(0.83, 0.69))
		lift = -8
	else:
		draw_set_transform(Vector2(roundf(speed * 2), -bob))
	# Torn cape and split tails.
	poly([-5,-12,-16,-3+lift,-30,8+lift,-23,7+lift,-28,13+lift,-12,9,-3,13,4,-6], DARK)
	poly([-5,-11,-16,-2+lift,-27,6+lift,-20,5+lift,-25,11+lift,-10,7,-3,11,1,-6], Color("67182f"))
	poly([-4,-10,-17,lift,-26,5+lift,-16,3+lift,-8,0,-12,6,-4,3], RED)
	line(Vector2(-7,-10),Vector2(-23,3+lift),SCARLET)
	for side in [-1,1]:
		var foot: float = side * (5 + step * 8) - roundf(speed * 2)
		var ground := 19.0 + bob - maxf(0, side * cos(stride) * speed * 7)
		if air:
			ground = 13 + side * 3
			foot = side * 7
		line(Vector2(side * 3, 3), Vector2(foot,ground-3), DARK, 8)
		box(foot-3,ground-10,6,8,STEEL)
		box(foot-3,ground-10,5,2,LIGHT)
		box(foot-4,ground-4,10,4,DARK)
		box(foot-2,ground-4,7,2,LIGHT)
	# Cuirass and tassets.
	box(-9,-10,17,18,DARK)
	box(-6,-9,13,10,STEEL)
	poly([-4,-8,7,-8,6,-3,2,0,-3,-3],LIGHT)
	box(1,-7,5,2,WHITE)
	box(-8,1,16,2,Color("75442b"))
	box(1,1,4,3,GOLD)
	poly([-7,3,-1,4,-4,10,-10,8],STEEL)
	box(-8,4,6,1,LIGHT)
	poly([-1,4,5,4,4,12,0,10],RED)
	# Plume and closed visor.
	poly([3,-19,0,-26,-7,-28,-15,-26,-21,-20+lift*0.4,-10,-22,0,-18],RED)
	poly([1,-24,-6,-28,-15,-26,-19,-23,-9,-25],SCARLET)
	box(-3,-23,6,4,GOLD)
	box(-7,-18,15,10,DARK)
	box(-5,-21,11,13,DARK)
	box(-5,-19,12,9,STEEL)
	box(-3,-20,8,3,LIGHT)
	box(0,-20,4,2,WHITE)
	box(-5,-18,12,2,LIGHT)
	box(1,-20,2,5,GOLD)
	box(-3,-15,12,3,DARK)
	box(2,-14,6,1,Color("ffbf52"))
	poly([-3,-12,8,-13,7,-8,3,-6,-3,-8],LIGHT)
	box(6,-12,2,4,WHITE)
	for x in [0,2,4]:
		box(x,-11,1,3,DARK)
	box(-8,-9,9,3,RED)
	box(-8,-9,7,1,SCARLET)
	box(-11,-7,10,8,DARK)
	box(-10,-6,9,5,STEEL)
	box(-9,-7,7,2,WHITE)
	box(-10,-5,8,2,LIGHT)
	box(-11,-2,10,1,GOLD)
	box(-9,0,5,5,STEEL)
	box(-9,1,5,1,LIGHT)
	_weapon(speed,bob,roll,air)

func _weapon(speed: float,bob: float,roll: float,air: bool) -> void:
	# The hand leads the blade through a short arc.
	var swing: float = knight.swinging / knight.SWING_TIME
	var angle := 0.48 - speed * 0.38
	var reach := Vector2(10, 1)
	if swing > 0:
		var phase := smoothstep(0.84, 0.42, swing)
		angle = lerpf(-2.0, 0.85, phase)
		reach = Vector2(10,-3) + Vector2.from_angle(angle) * 7
		if phase > 0.05 and swing > 0.27:
			for i in 9:
				draw_arc(Vector2(7,-4), 41-i, angle-1.8+0.09*i, angle, 20, Color(0.91,0.95,0.85,0.88-i*0.095), 1.3)
	elif air:
		angle = -0.5
	line(Vector2(5,-5), reach, DARK, 7)
	line(Vector2(5,-5), reach, STEEL, 4)
	var pivot := Vector2(roundf(speed * 2), -bob)
	if roll > 0:
		return
	draw_set_transform(pivot + reach, angle)
	box(-6,-2,11,4,DARK)
	box(-6,-1,3,2,GOLD)
	poly([3,-3,26,-3,34,0,26,3,3,3],DARK)
	poly([4,-2,26,-2,33,0,26,2,4,2],LIGHT)
	poly([4,-2,26,-2,33,0,4,0],WHITE)
	box(2,-6,2,12,GOLD)
	box(1,-2,4,4,Color("ffe9a0"))
