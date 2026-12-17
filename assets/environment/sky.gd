extends "res://assets/paint.gd"

var rng := RandomNumberGenerator.new()

func _draw() -> void:
	rng.seed = 1308
	box(-640,-480,2300,1120,Color("091123"))
	for y in range(-70,341,2):
		box(-640,y,2300,2,Color("0b1429").lerp(Color("76acb4"),smoothstep(-70,240,y)))
	for i in 540:
		box(rng.randi_range(-300,1100),rng.randi_range(-100,190),1,1,Color(0.79,0.94,1,rng.randf_range(0.1,0.7)))

	var moon := Vector2(325, 107)
	glow(moon,250,235,Color("79d7ed95"))
	glow(moon,106,106,Color("c2fdf9bb"))
	draw_circle(moon,37,Color("daf8ea"))
	draw_circle(moon,35,Color("efffe8"))
	for i in 65:
		var p := moon + Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(5,31)
		draw_circle(p,rng.randf_range(1,5),Color("87bbbf26"))
	for i in 2:
		draw_arc(moon,44 + 3*i,0,TAU,96,Color("cdf6e767"),0.7)
	# Long shreds of cloud in front of the moon.
	for i in 74:
		var x := rng.randi_range(-175,1150)
		var y := rng.randi_range(44,204)
		var shade := Color("20375231") if i%3 else Color("b8e5e337")
		for j in 5:
			var w := rng.randi_range(28,111)
			var a := x + rng.randi_range(-55,55)
			var b := y + rng.randi_range(-5,5)
			poly([a,b,a+w*0.6,b-3,a+w,b-2,a+w*0.28,b+1],shade)
	for layer in 3:
		var color: Color = [Color("4a7082"),Color("2e4e65"),Color("1d354b")][layer]
		var ridge := PackedVector2Array([Vector2(-400,500)])
		for x in range(-400,1350,6):
			var height := 175 + layer*34 + sin(x*0.018+layer)*23 + cos(x*0.045)*11 + rng.randf_range(-6,6)
			ridge.append(Vector2(x,height))
		ridge.append(Vector2(1350,500))
		draw_colored_polygon(ridge,color)
		for x in range(-230,1200,16):
			if rng.randf() < 0.44:
				_tower(x, rng.randi_range(163,209)+layer*29, rng.randi_range(5,12),color)
		if layer == 1:
			for spire in [[191,135,18],[215,163,13],[173,171,10],[246,189,9],[446,125,16],[416,166,11],[470,158,13],[561,162,13],[653,149,16],[743,122,14]]:
				_tower(spire[0],spire[1],spire[2],color)
		glow(Vector2(333,237+layer*18),780,72,Color("9dd3ce65"))
	for i in 11:
		var x := rng.randi_range(269,360)
		var y := rng.randi_range(126,162)
		var size := rng.randf_range(1.5,4.2)
		line(Vector2(x-size,y-1),Vector2(x,y+1),Color("2e4757"))
		line(Vector2(x,y+1),Vector2(x+size,y-2),Color("2e4757"))

func _tower(x: int, y: int, w: int, color: Color) -> void:
	box(x-w,y,w*2,420-y,color)
	var tip := y - w*3.5
	poly([x-w,y,x-w*0.35,y-w*1.4,x,tip,x+w*0.4,y-w*1.35,x+w,y],color)
	box(x-1,tip-8,2,12,color)
	box(x-3,tip-5,6,1,color)
	box(x-w-2,y,2*w+4,3,color)
	box(x-w+1,y+3,3,90,color.lightened(0.055))
	for side in [-1,1]:
		var a: int = x + side*w
		box(a-2,y-6,4,92,color)
		poly([a-2,y-6,a,y-22,a+2,y-6],color)
	for j in 3:
		for i in range(x-w+4,x+w-2,5):
			var ink := Color("f3b562b8") if rng.randf() < 0.21 else color.darkened(0.32)
			box(i,y+6+j*19,2,rng.randi_range(4,11),ink)
		box(x-w-1,y+18+j*19,2*w+2,2,color.darkened(0.12))
