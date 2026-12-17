extends "res://assets/paint.gd"

var time := 0.0
var candles: Array[Vector2] = []

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var center := get_viewport().get_camera_2d().get_screen_center_position()
	var half := get_viewport_rect().size.x/2
	for x in range(108,2653,424):
		if absf(center.x-x) > half + 130:
			continue
		var y := 178
		box(x-4,y,8,41,Color("090b14"))
		box(x-2,y,2,37,Color("a16034"))
		poly([x-12,y,x+12,y,x+5,y+12,x-5,y+12],Color("110c17"))
		box(x-12,y,24,2,Color("f6af55"))
		box(x-7,y+8,14,2,Color("9f5531"))
		for i in [-10,-5,0,5,10]:
			box(x+i,y-5,2,9,Color("4c2b20"))
		_flame(x,y,1.0)
	for pos in candles:
		if absf(center.x-pos.x) > half + 60:
			continue
		for i in [-6,0,5]:
			var h := 11 if i == 0 else 6
			box(pos.x+i,pos.y-h,3,h,Color("cfb389"))
			box(pos.x+i+2,pos.y-h,1,h,Color("80534a"))
			_flame(pos.x+i+1,pos.y-h,0.23)
	for i in 130:
		var x := fposmod(i*153.26 + time*5 + sin(i+time)*5,1000) + center.x*0.75 - 280
		var y := fposmod(i*51 + time*8,460)-145
		box(x,y,1,1,Color(1,0.92,0.71,0.42+0.36*sin(i+time*2)))

func _flame(x: float,y: float,s: float) -> void:
	var t := time*10+x
	var power := (1+sin(t)*0.08+sin(3.3*t)*0.05)*s
	var p := Vector2(x,y-10*s)
	glow(p,92*power,121*power,Color("fd702141"))
	glow(p,52*power,64*power,Color("fa520483"))
	glow(p,28*power,38*power,Color("ffac22be"))
	for i in 3:
		var base := x+s*(i-1)*5
		var width := (6-i)*s
		var h := power*(26 if i==1 else 15)
		var tip := base + sin(t*0.76+i)*s*5
		poly([base-width,y-3*s,base-width*0.8,y-h*0.52,tip,y-h,base+width,y-h*0.45,base+width*0.6,y],Color("ff8714"))
		poly([base-width*0.7,y,base,y-h*0.63,base+width*0.6,y],Color("ffef8b"))
	if s < 1:
		return
	for i in 11:
		var rise := fposmod(time*26+i*12.3,49)
		box(x+sin(time*4+i)*9,y-8-rise,1,2,Color(1,0.77,0.24,1-rise/49))
