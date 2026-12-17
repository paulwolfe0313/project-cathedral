extends "res://assets/paint.gd"

var clock := 0.0
var strength := 1.0

func _ready() -> void:
	clock = position.x*0.053
	$Burn.frame = posmod(roundi(position.x / 9),8)

func _process(dt: float) -> void:
	var camera := get_viewport().get_camera_2d()
	var half_view := get_viewport_rect().size*.5
	if camera and (absf(camera.position.x-position.x)>half_view.x+170 or absf(camera.position.y-position.y)>half_view.y+165):
		visible = false
		return
	visible = true
	clock += dt
	strength = 1+0.084*sin(clock*13)+0.053*cos(clock*29)
	$Firelight.energy = strength*1.32
	if halo and not $Firelight.texture:
		$Firelight.texture = halo
	queue_redraw()

func _draw() -> void:
	glow(Vector2(0,-9),82*strength,101*strength,Color("ff581947"))
	glow(Vector2(0,-8),27,33,Color("ffb1316e"))
	for i in 7:
		var t := fmod(clock*0.51+i*0.475,1.0)
		var p := Vector2(sin(t*5+clock+i)*9,-12-54*t)
		box(p.x,p.y,1,2,Color(1,0.61,0.09,1-t))
		glow(Vector2(p.x,-24-73*t),9+t*13,16,Color(0.08,0.055,0.09,0.22*(1-t)))
