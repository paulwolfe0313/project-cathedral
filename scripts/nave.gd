extends Node2D

const WARD := preload("res://scripts/ward.gd")
const START := Vector2(236, 285)
const SHRINE := Vector2(1290, 286)
const FINISH := Vector2(2415, 286)
const STONES: Array[Rect2] = [
	Rect2(0,286,940,180), Rect2(1032,286,692,180), Rect2(1810,286,750,180),
	Rect2(417,230,142,20), Rect2(606,177,136,20), Rect2(801,129,130,20),
	Rect2(1012,180,136,20), Rect2(1151,232,94,20),
	Rect2(1400,232,128,20), Rect2(1570,174,140,20), Rect2(1782,198,136,20),
	Rect2(1970,146,114,20), Rect2(2130,211,146,20)
]

@onready var knight := $Knight
@onready var camera: Camera2D = $Camera
var checkpoint := START

func _ready() -> void:
	$Architecture.stones = STONES
	for stone in STONES:
		_solid(stone,stone.size.y < 50)
	_solid(Rect2(-12,-300,50,800),false)
	_solid(Rect2(2522,-300,50,800),false)
	$Fire.candles.assign([Vector2(75,286),Vector2(374,286),Vector2(510,230),
		Vector2(847,129),Vector2(1096,286),Vector2(1550,286),Vector2(1891,198),
		Vector2(2224,211),Vector2(2450,286)])
	for at in [Vector2(686,286),Vector2(1102,180),Vector2(1500,286),Vector2(2028,146),Vector2(2160,286)]:
		var ward := WARD.new()
		ward.position = at
		ward.player = knight
		add_child(ward)
		knight.sword_hit.connect(ward.try_hit)
	for at in [SHRINE, FINISH]:
		var altar := WARD.new()
		altar.position = at
		altar.player = knight
		altar.shrine = true
		add_child(altar)
	knight.died.connect(_return_to_checkpoint)
	_update_camera()
	camera.reset_smoothing()

func _solid(rect: Rect2, one_way: bool) -> void:
	var body := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	collision.one_way_collision = one_way
	body.position = rect.get_center()
	body.add_child(collision)
	add_child(body)

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("quit_game"):
		get_tree().quit()
	if knight.position.y > 400:
		_return_to_checkpoint()
	if knight.position.distance_to(SHRINE) < 33:
		checkpoint = SHRINE - Vector2(0,1)
		knight.health = 100
	if knight.position.distance_to(FINISH) < 33:
		knight.health = 100
	_update_camera()

func _process(_delta: float) -> void:
	var center := camera.get_screen_center_position()
	$Sky.position = ((center - Vector2(320,180)) * Vector2(0.84,0.73)).round()

func _update_camera() -> void:
	camera.position.x = knight.position.x
	# Hold the current sightline through the jump. Pan up on high landings
	# and start tracking down as soon as the knight falls below that ledge.
	var target_y := clampf(knight.position.y+4,130,180)
	if knight.is_on_floor() or target_y > camera.position.y:
		camera.position.y = target_y

func _return_to_checkpoint() -> void:
	knight.respawn(checkpoint)
	_update_camera()
	camera.reset_smoothing()
