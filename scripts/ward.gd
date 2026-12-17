extends "res://assets/paint.gd"

# A suspended relic pulses once after winding up. Golden shrines are harmless.
var player: CharacterBody2D
var shrine := false
var hp := 2
var charge := 0.0
var flash := 0.0
var time := 0.0

func try_hit(bounds: Rect2) -> void:
	if hp > 0 and bounds.intersects(Rect2(global_position-Vector2(13,46),Vector2(26,46))):
		hp -= 1
		flash = 0.19
		charge = -0.3

func _physics_process(delta: float) -> void:
	time += delta
	flash = maxf(0,flash-delta)
	if hp <= 0:
		if flash <= 0:
			queue_free()
	elif not shrine:
		var offset := player.global_position-global_position
		if charge < 0 or offset.length() < 74:
			charge += delta
			if charge >= 0.89:
				if offset.length() <= 58:
					player.take_damage(1 if offset.x >= 0 else -1)
				charge = -1.0
		else:
			charge = 0
	queue_redraw()

func _draw() -> void:
	var p := Vector2(0,-20)
	var active := player.global_position.distance_to(global_position) < 33
	var color := Color("ff3857")
	if shrine:
		color = Color("fff2b0") if active else Color("ffb74c")
	if flash > 0:
		color = Color.WHITE
		for i in 13:
			var spark := Vector2.from_angle(i*2.4)
			var distance := (0.2-flash)*(125+13*(i%5))
			line(p+spark*distance,p+spark*(distance+5),Color("ffdd94"),2)
	if hp <= 0:
		return
	if charge > 0:
		draw_arc(p,58,0,TAU,64,Color("ff716e92"))
		draw_arc(p,58,-PI/2,-PI/2+TAU*charge/0.89,64,color,2)
	if charge < -0.82:
		draw_circle(p,58,Color("ff395a6b"))
	var y := -32 + sin(time*2+position.x)*2
	if shrine:
		y -= 17
		box(-18,-6,36,6,Color("131222"))
		box(-13,-10,26,5,Color("a37c53"))
		box(-8,-46,16,37,Color("1f2432"))
		box(-6,-46,3,35,Color("6b5e52"))
		box(-1,-76,2,46,color)
		box(-12,-63,24,2,color)
		draw_arc(Vector2(0,y),19,0,TAU,48,color)
	glow(Vector2(0,y),54,62,Color(color,0.36+charge*0.35))
	poly([-13,y-6,0,y-17,13,y-6,8,y+8,0,y+19,-8,y+8],Color("100d20"))
	for s in [-1,1]:
		poly([s*2,y-10,s*15,y-19,s*11,y-3,s*4,y+4],Color("926645"))
		poly([s*4,y+6,s*16,y-1,s*15,y+14,s*8,y+21],Color("242335"))
		line(Vector2(s*16,y-1),Vector2(s*8,y+14),Color("bb8d5b"))
		if hp > 1:
			box(s*13,y+4,1,5,color)
	poly([0,y-7,5,y,0,y+10,-5,y],color)
	box(-1,y-3,2,6,Color.WHITE)
