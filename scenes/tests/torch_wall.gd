extends "res://assets/paint.gd"
## Static stonework. One draw list stays cached while the two lights flicker.

const BLACK := Color("080913")
const MORTAR := Color("101322")
const DARK := Color("191e30")
const MID := Color("2c354b")
const EDGE := Color("475472")
const SILVER := Color("647290")
const GOLD := Color("ae743f")
const BRASS := Color("664131")
const GLINT := Color("f5be64")
var rng := RandomNumberGenerator.new()


func _draw() -> void:
	rng.seed = 97103
	box(-640,-360,1920,1080,BLACK)
	# The rear wall continues behind the clustered shafts and spandrels.
	box(0,0,640,318,MORTAR)
	var y := 28
	for height in [19,22,25,19,24,22,25,22,20,23,20,24]:
		var x := -rng.randi_range(3,52)
		while x < 640:
			var w := rng.randi_range(39,74)
			_block(x,y,w,height)
			x += w
		y += height
	for cx in [174,466]:
		_arch(cx)
		_chain(cx-124,cx-40,34,38)
		_chain(cx+35,cx+135,34,47)
	for x in [28,320,612]:
		_pier(x)
		_pennant(x)
	_base()
	_cornice()


func _block(x: int, y: int, w: int, h: int) -> void:
	var shade := Color("2c3245").lerp(Color("171e30"),rng.randf_range(0.1,0.9))
	var chip := rng.randi_range(1,4)
	box(x,y,w-1,h-1,BLACK)
	box(x+1,y+1,w-3,h-3,shade.darkened(0.25))
	box(x+2,y+1,w-5,h-5,shade)
	box(x+chip,y+1,w-chip-4,1,shade.lightened(0.09))
	box(x+2,y+2,1,h-7,shade.lightened(0.045))
	box(x+3,y+h-4,w-8,1,shade.darkened(0.12))
	box(x+1,y+h-1,w-3,1,shade.darkened(0.50))
	box(x+1,y+1,chip,2,MORTAR)
	box(x+w-5,y+h-4,3,2,MORTAR)
	# Mineral seams, pocks and short beds of rough chisel marks.
	for j in 19:
		var px := x+rng.randi_range(3,w-12)
		var py := y+rng.randi_range(3,h-5)
		var length := rng.randi_range(1,8)
		box(px,py,length,1,shade.darkened(rng.randf_range(0.04,0.22)))
		if j%4 == 0:
			box(px+1,py+1,3,1,shade.lightened(0.05))
		if j%6 == 0:
			box(px-1,py-1,2,2,shade.darkened(0.35))
	if rng.randf() < 0.25:
		var px := x + rng.randi_range(15,w-16)
		for j in range(1,rng.randi_range(8,h-3)):
			px += rng.randi_range(-1,1)
			box(px,y+j,1,1,BLACK)
			box(px+1,y+j,1,1,shade.lightened(0.07))


func _arch(cx: int) -> void:
	for side: int in [-1,1]:
		var arc := PackedVector2Array()
		for i in 49:
			var t := i / 48.0
			arc.append(Vector2(cx+side*117*(2*t-t*t),49+132*t))
		var spandrel := arc.duplicate()
		spandrel.append(Vector2(cx+side*146,181))
		spandrel.append(Vector2(cx+side*146,0))
		spandrel.append(Vector2(cx,0))
		draw_colored_polygon(spandrel,MORTAR)
		for r in [12,19,24,26,33,37,42]:
			draw_arc(Vector2(cx+side*107,64),r,0,TAU,48,DARK,2)
		for band in [[57,BLACK],[52,EDGE],[49,DARK],[44,MID],[37,BLACK],[33,EDGE],
				[30,DARK],[26,MID],[15,BLACK],[11,SILVER],[9,MID],[6,DARK]]:
			draw_polyline(arc,band[1],band[0])
		for i in range(1,48,3):
			var normal := (arc[i+1]-arc[i-1]).normalized().orthogonal()*side
			var p := arc[i]
			var tangent := normal.orthogonal()*side
			line(p-normal*7,p+normal*22,BLACK,2)
			line(p-normal*6-tangent*2,p+normal*21-tangent*2,EDGE)
			if i%2 == 1:
				var inset := p+normal*10-tangent*5
				draw_circle(inset,3,BLACK)
				draw_circle(inset,1.7,GOLD)
				box(inset.x,inset.y-1,1,1,GLINT)
		for j in 12:
			var p := arc[rng.randi_range(23,45)] - Vector2(side*16,0)
			var length := rng.randi_range(5,24)
			box(p.x,p.y,1,length,MORTAR)
			for k in range(2,length,4):
				box(p.x+rng.randi_range(-2,0),p.y+k,3,2,DARK)
		# Dark recesses below the springing of each vault.
		for j in 7:
			var edge_x := cx + side*(98+3*j)
			box(edge_x,174,4,106,Color(0.02,0.03,0.08,j*0.1))
	# Cut keystone with a small bronze lozenge.
	poly([cx-17,33,cx+17,33,cx+10,51,cx,60,cx-10,51],BLACK)
	poly([cx-15,34,cx+15,34,cx+8,50,cx,57,cx-8,50],MID)
	poly([cx-11,37,cx+11,37,cx+6,48,cx,54,cx-6,48],DARK)
	_lozenge(cx,44,5,9,BRASS)
	_lozenge(cx,44,3,6,GOLD)
	_lozenge(cx,44,2,4,DARK)


func _chain(start: int, end: int, y: int, drop: int) -> void:
	var prev := Vector2(start,y)
	for x in range(start,end+1,3):
		var t := float(x-start)/(end-start)
		var p := Vector2(x,y+4*t*(1-t)*drop)
		line(prev,p,BLACK,2)
		box(x-2,p.y-1,4,3,BLACK)
		box(x-1,p.y-2,2,1,EDGE)
		prev = p


func _pier(x: int) -> void:
	box(x-31,33,62,253,BLACK)
	for side: int in [-1,1]:
		for offset in [0,14,23]:
			var a: int = x + side*offset
			box(a-6,35,13,246,DARK)
			box(a-4,35,8,246,MID)
			box(a+side*3,35,1,246,EDGE)
			box(a-side*5,35,2,246,BLACK)
			for y in range(50+offset,266,35):
				box(a-6,y,12,1,MORTAR)
				box(a-3,y+1,6,1,EDGE)
			for i in 26:
				box(a+rng.randi_range(-4,3),rng.randi_range(49,269),1,rng.randi_range(1,3),DARK)
	for y in [34,166,252]:
		for tier in [[0,38,5],[5,35,6],[11,31,9],[20,32,4]]:
			var w: int = tier[1]
			var top: int = y+tier[0]
			box(x-w,top,2*w,tier[2],BLACK)
			box(x-w+1,top,2*w-2,tier[2]-2,MID)
			box(x-w+2,top,2*w-4,1,EDGE)
		for dx in range(-24,25,8):
			_lozenge(x+dx,y+14,3,3,BLACK)
			_lozenge(x+dx,y+14,2,2,BRASS)
			box(x+dx-1,y+13,2,1,GOLD)
	for dy in [201,236]:
		_lozenge(x,dy,9,11,MORTAR)
		_lozenge(x,dy,7,9,EDGE)
		_lozenge(x,dy,6,8,DARK)
		_lozenge(x,dy,2,4,BRASS)


func _pennant(x: int) -> void:
	box(x-22,58,45,4,BLACK)
	box(x-22,58,45,1,GOLD)
	for dx in [-21,21]:
		_lozenge(x+dx,59,3,4,BRASS)
		_lozenge(x+dx,59,2,2,GLINT)
	for dx in range(-16,17):
		var length := 99 - absi(dx)*2 - rng.randi_range(0,5)
		var shade := Color("751c32").lerp(Color("2a0c21"),0.47 + sin(dx*0.45)*0.4)
		box(x+dx,61,1,length+1,BLACK)
		box(x+dx,61,1,length,shade)
		box(x+dx,149-absi(dx)*2,1,1,BRASS)
	for dx in [-14,14]:
		box(x+dx,61,1,60,BRASS)
	box(x-16,68,33,2,BRASS)
	draw_arc(Vector2(x,96),10,0,TAU,25,BRASS)
	draw_arc(Vector2(x,96),8,0,TAU,25,GOLD)
	_lozenge(x,96,4,23,BRASS)
	_lozenge(x,96,2,20,GOLD)
	box(x-8,88,17,2,GOLD)
	_lozenge(x,89,3,4,GLINT)
	_lozenge(x,89,2,3,Color("7a2031"))
	_lozenge(x,128,2,4,GOLD)


func _lozenge(x: int, y: int, w: int, h: int, ink: Color) -> void:
	poly([x-w,y,x,y-h,x+w,y,x,y+h],ink)


func _base() -> void:
	box(0,276,640,84,BLACK)
	for y in [277,282,310,316]:
		box(0,y,640,3,MID)
		box(0,y,640,1,EDGE)
	for x in range(0,650,32):
		box(x,277,2,6,MORTAR)
		box(x+14,310,2,8,MORTAR)
	for cx in [174,466]:
		poly([cx-101,296,cx-88,285,cx+88,285,cx+101,296,cx+88,308,cx-88,308],BRASS)
		poly([cx-99,296,cx-87,286,cx+87,286,cx+99,296,cx+87,307,cx-87,307],MORTAR)
		for side: int in [-1,1]:
			_lozenge(cx+side*82,296,4,6,GOLD)
			_lozenge(cx+side*82,296,2,4,BLACK)
			box(cx+side*82-1,295,2,2,GLINT)
	for cx in [28,320,612]:
		box(cx-33,276,66,36,BLACK)
		box(cx-31,277,62,33,MID)
		box(cx-29,279,58,29,DARK)
		box(cx-27,281,54,25,MORTAR)
		_lozenge(cx,294,12,12,BRASS)
		_lozenge(cx,294,10,10,BLACK)
		_lozenge(cx,294,6,8,Color("751c32"))
		_lozenge(cx,292,3,4,Color("ce4540"))
		box(cx-2,290,2,2,GLINT)


func _cornice() -> void:
	box(0,0,640,35,BLACK)
	box(0,1,640,1,BRASS)
	box(0,32,640,1,BRASS)
	for side: int in [-1,1]:
		var a: int = 320+side*93
		line(Vector2(a,17),Vector2(320+side*275,17),BRASS)
		for i in [0,9,15,174,182,188]:
			var x: int = a+side*i
			_lozenge(x,17,4,6,BRASS)
			_lozenge(x,17,2,4,GOLD if i in [0,182] else DARK)
		for j in 4:
			var x: int = 320+side*(120+10*j)
			line(Vector2(x,16),Vector2(x+side*6,12+j),BRASS)
			line(Vector2(x,18),Vector2(x+side*6,22-j),BRASS)
