extends "res://assets/paint.gd"

const INK := Color("090c17")
const DEEP := Color("111727")
const FACE := Color("243043")
const RIM := Color("46566a")
const BRASS := Color("916639")
const PALE := Color("cc9b56")
const BAY := 424

var stones: Array[Rect2]
var rng := RandomNumberGenerator.new()

func _draw() -> void:
	rng.seed = 501
	for x in range(0,2560,16):
		var h := 26 if x%64 else 39
		box(x,286-h,2,h,DEEP)
		poly([x-2,287-h,x+1,279-h,x+4,287-h,x+1,291-h],DEEP)
		if x%64 == 0:
			box(x-3,256,8,28,DEEP)
			box(x-4,254,10,3,FACE)
		else:
			line(Vector2(x-7,263),Vector2(x+1,274),DEEP)
			line(Vector2(x+8,263),Vector2(x+1,274),DEEP)
	box(0,268,2560,3,DEEP)
	box(0,267,2560,1,RIM)
	box(0,278,2560,2,DEEP)
	for x in range(108-BAY,2653,BAY):
		_arch(x)
		_banner(x+44,36)
		_banner(x+BAY-44,23)
		_chain(x+56,x+163,-13,57)
		_chain(x+163,x+285,-13,34)
		_chain(x+285,x+BAY-51,-13,78)
	for x in range(108,2653,BAY):
		_pillar(x)
	# End walls.
	for x in [0,2522]:
		box(x,-280,38,610,INK)
		for j in range(-200,286,16):
			box(x+1,j,36,14,DEEP)
			box(x+1,j,36,1,FACE)
	for stone in stones:
		_platform(stone)

func _arch(cx: int) -> void:
	# Each half of the pointed vault curves into the pillar capital.
	for side: int in [-1,1]:
		var points := PackedVector2Array()
		for i in 33:
			var t := i / 32.0
			points.append(Vector2(cx+212+side*212*(2*t-t*t),-18+208*t))
		var fill := points.duplicate()
		fill.append(Vector2(cx+212+side*212,-360))
		fill.append(Vector2(cx+212,-360))
		draw_colored_polygon(fill,DEEP)
		for band in [[63,INK],[58,FACE],[53,DEEP],[42,INK],[37,RIM],[34,FACE],[28,DEEP],[23,INK],[17,FACE],[12,DEEP],[5,RIM],[2,Color("759098")]]:
			draw_polyline(points,band[1],band[0])
		for i in range(2,32,2):
			var p := points[i]
			var n := (points[i+1]-points[i-1]).normalized().orthogonal()*side
			line(p-n*7,p+n*24,INK,2)
			line(p-n*6+Vector2(0,2),p+n*23+Vector2(0,2),RIM)
			if i%6 == 0:
				draw_circle(p+n*9,4,INK)
				draw_circle(p+n*9,2,BRASS)
		for i in 21:
			var p := points[rng.randi_range(9,28)]
			var x := p.x - side*5
			var h := rng.randi_range(7,47)
			box(x,p.y,1,h,DEEP)
			for j in range(3,h,5):
				box(x+rng.randi_range(-2,0),p.y+j,3,2,DEEP)
	var apex := cx+212
	poly([apex-18,-50,apex+18,-50,apex+11,-14,apex,-3,apex-11,-14],INK)
	poly([apex-13,-46,apex+13,-46,apex+8,-15,apex,-7,apex-8,-15],FACE)
	diamond(apex,-20,6,9,BRASS)
	diamond(apex,-20,4,6,DEEP)
	diamond(apex,-20,2,4,PALE)

func diamond(x: int, y: int, w: int, h: int, color: Color) -> void:
	poly([x-w,y,x,y-h,x+w,y,x,y+h],color)

func _chain(a: int, b: int, y: int, drop: int) -> void:
	var prev := Vector2(a,y)
	for i in range(a,b+1,4):
		var u := float(i-a)/(b-a)
		var p := Vector2(i,y+4*drop*u*(1-u))
		line(prev,p,INK,2)
		box(p.x-1,p.y-1,3,3,INK)
		box(p.x,p.y-1,1,1,RIM)
		prev = p

func _pillar(x: int) -> void:
	box(x-29,-300,58,592,INK)
	for i in range(-270,280,20):
		box(x-26,i,52,19,FACE)
		box(x-21,i,42,19,DEEP)
		box(x-18,i,36,19,INK)
		box(x-13,i,26,19,DEEP)
		box(x-10,i,6,19,FACE)
		for j in 4:
			box(x+rng.randi_range(-22,22),i+rng.randi_range(2,17),2,2,INK)
	for dx in [-26,-18,10,21]:
		box(x+dx,-240,2,518,RIM)
		box(x+dx+2,-240,1,518,DEEP)
	for y in [-25,109,247]:
		for part in [[0,39,6],[6,35,5],[11,32,9],[20,29,4]]:
			var w: int = part[1]
			box(x-w,y+part[0],w*2,part[2],INK)
			box(x-w+1,y+part[0],w*2-2,part[2]-2,FACE)
			box(x-w+2,y+part[0],w*2-4,1,RIM)
		for k in range(-26,29,8):
			box(x+k,y+13,4,4,BRASS)
	box(x-41,271,82,17,DEEP)
	box(x-41,271,82,2,RIM)
	box(x-47,280,94,7,INK)

func _banner(x: int, y: int) -> void:
	box(x-23,y,46,4,INK)
	box(x-21,y,42,1,PALE)
	for i in range(-16,16):
		var length := 110 - absi(i)*2 + rng.randi_range(-6,5)
		var tone := Color("711d34").lerp(Color("290f23"),0.5+0.4*sin(i*0.48))
		box(x+i,y+3,1,length,tone)
		box(x+i,y+length-10,1,2,BRASS)
	for dx in [-14,13]:
		box(x+dx,y+4,1,73,BRASS)
	box(x-16,y+9,32,2,BRASS)
	var p := Vector2(x,y+43)
	draw_arc(p,10,0,TAU,20,BRASS,1.2)
	draw_arc(p,7,0,TAU,20,BRASS)
	poly([x-2,y+36,x,y+23,x+2,y+36,x,y+76],PALE)
	box(x-8,y+36,17,2,PALE)
	box(x-1,y+32,2,32,PALE)

func _platform(r: Rect2) -> void:
	var x := int(r.position.x)
	var y := int(r.position.y)
	var w := int(r.size.x)
	var floor_tile := r.size.y > 50
	var height := 200 if floor_tile else 19
	box(x,y,w,height,INK)
	if floor_tile:
		for i in range(x+3,x+w-43,48):
			box(i,y+24,42,100,DEEP)
			poly([i+4,y+44,i+21,y+29,i+38,y+44,i+38,y+122,i+4,y+122],Color("060911"))
			line(Vector2(i+4,y+44),Vector2(i+21,y+29),FACE,2)
			line(Vector2(i+38,y+44),Vector2(i+21,y+29),FACE,2)
			box(i+20,y+34,2,56,DEEP)
			box(i+41,y+25,3,67,FACE)
			box(i+39,y+25,7,5,RIM)
			draw_arc(Vector2(i+21,y+47),8,0,TAU,16,DEEP,2)
			diamond(i+21,y+47,4,6,DEEP)
			diamond(i+21,y+47,2,3,FACE)
			for j in range(31,96,13):
				box(i+39,y+j,7,1,INK)
			for j in rng.randi_range(2,6):
				var a := rng.randi_range(i,i+36)
				box(a,y+18,1,rng.randi_range(4,22),INK)
		box(x,y+21,w,2,FACE)
	else:
		for a in [x+19,x+w-19]:
			poly([a-18,y+17,a+18,y+17,a,y+38],INK)
			poly([a-11,y+18,a+11,y+18,a,y+31],FACE)
			box(a-1,y+20,2,7,BRASS)
		for a in range(x+14,x+w-10,13):
			box(a,y+18,1,rng.randi_range(3,13),INK)
	box(x,y+14,w,2,RIM)
	box(x,y+17,w,1,BRASS)
	var left := x
	while left < x+w:
		var span := mini(x+w-left,rng.randi_range(22,44))
		box(left,y,span-1,12,FACE)
		box(left,y,span-1,6,RIM)
		box(left,y,span-1,2,Color("a6b6b4"))
		box(left+1,y+7,1,5,RIM)
		for i in 13:
			box(left+rng.randi_range(0,span-1),y+rng.randi_range(2,10),1,1,DEEP)
		left += span
	for i in range(int(w/5.0)):
		var a := rng.randi_range(x+2,x+w-2)
		var h := rng.randi_range(1,5)
		box(a,y-h,2,h,FACE)
		if i%3 == 0:
			line(Vector2(a,y),Vector2(a-3,y-h*2),DEEP)
