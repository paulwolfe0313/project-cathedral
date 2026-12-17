extends "res://assets/environment/masonry.gd"

# Architecture is cached in the canvas until a room is rebuilt.
var room

func _ready() -> void:
	room = get_parent()

func _draw() -> void:
	rng.seed = hash(room.id)
	var ground: int = room.ground
	var underground: bool = room.id in ["sump","weir","cell"]
	var furnace: bool = room.id=="kiln"
	if underground or furnace:
		box(-50,-350,room.dim.x+100,room.dim.y+400,Color("121528"))
		for y in range(-16,ground,21):
			for x in range(-32+posmod(y,2)*23,int(room.dim.x),46):
				var grain := Color("182235").lightened(rng.randf()*0.035)
				box(x,y,44,19,grain)
				box(x,y,42,1,Color("35344a"))
				for i in 5:
					box(x+rng.randi_range(1,41),y+rng.randi_range(1,17),2,1,DEEP)
	for a in range(-162,int(room.dim.x)+185,BAY):
		draw_set_transform(Vector2(a,ground))
		if underground:
			var tone := Color("9773be") if room.id=="cell" else Color("408493")
			for k in [-1,0,1]:
				var x: int = k*87
				poly([x-42,0,x-42,-153,x,-206+absi(k)*34,x+42,-153,x+42,0],INK)
				poly([x-36,0,x-36,-145,x,-197+absi(k)*34,x+36,-145,x+36,0],DEEP)
				box(x-3,-154,6,154,INK)
				glow(Vector2(x,-94),62,138,Color(tone,0.43))
				for j in 3:
					box(x-33,-120+j*39,66,3,INK)
				_vine(x+36,-181)
			if room.id!="sump":
				_rose(Vector2(0,-168),62,tone,Color("cec28a"))
				for side in [-1,1]:
					_statue(127*side)
		elif furnace:
			for i in range(-4,5):
				_candle(i*36,96+rng.randi_range(0,109),14)
			_rose(Vector2(0,-175),73,Color("bd372f"),Color("ffc86d"))
		elif room.id=="nave":
			for side in [-1,1]:
				_statue(side*122)
			_rose(Vector2(0,-174),72,Color("267c93"),Color("ecac62"))
		elif room.id=="court":
			for side in [-1,1]:
				_statue(side*101)
				for i in 9:
					_candle(side*(128+i*7),16+rng.randi_range(0,28),3)
			_rose(Vector2(0,-172),51,Color("b1424d"),Color("f3cb88"))
		elif room.id=="market":
			_market()
		elif room.id=="loft":
			for k in [-110,0,96]:
				box(k,-510,6,434,INK)
				for j in range(-510,-91,7):
					box(k+2,j,3,4,BRASS)
				poly([k-9,-89,k,-109,k+9,-89,k+7,-39,k-6,-39],INK)
				box(k-7,-85,14,6,BRASS)
		for x in range(-208,211,14):
			box(x,-32,2,33,DEEP)
			if x%3==0:
				diamond(x,-36,3,9,DEEP)
		box(-212,-30,424,3,DEEP)
		box(-212,-32,424,1,FACE)
		for side in [-1,1]:
			_vine(side*165,-198)
	draw_set_transform(Vector2.ZERO)

func _rose(c: Vector2,r: int,a: Color,b: Color) -> void:
	glow(c,r*2.4,r*2.4,Color(a,0.43))
	draw_circle(c,r+7,INK)
	draw_circle(c,r+4,FACE)
	draw_circle(c,r+1,INK)
	for i in 16:
		var axis := Vector2.from_angle(i*TAU/16.0)
		var sideways := axis.orthogonal()
		var tip := c+axis*r*0.91
		var base := c+axis*r*0.24
		var mid := c+axis*r*0.68
		var side := sideways*r*0.112
		var tint := a if i%2 else b
		draw_colored_polygon(PackedVector2Array([base,mid+side,tip,mid-side]),Color(tint,0.86))
		line(mid+side,mid-side,tint.darkened(0.6),1)
		line(base,tip,Color(PAPER_LIGHT,0.52))
		var end := c+axis.rotated(PI/16)*r*0.82
		draw_circle(end,r*0.067,tint.darkened(0.33))
		draw_circle(end,r*0.033,tint.lightened(0.37))
		draw_circle(c+axis*(r+4),2,BRASS)
		if i%2==0:
			draw_arc(c+axis*r*0.61,r*0.319,0,TAU,32,Color("101729"),2)
	for k in [0.22,0.48,0.96]:
		draw_arc(c,r*k,0,TAU,56,BRASS,1.5)
	draw_circle(c,r*0.2,a)
	for i in 8:
		line(c,c+Vector2.from_angle(i*TAU/8.0)*r*0.18,b,2)
	draw_circle(c,4,PAPER_LIGHT)
	glow(c,r,r,Color(a,0.24))

const PAPER_LIGHT := Color("ffe1ac")

func _statue(x: int) -> void:
	# Blind flood saints, bearing a ring and a sword.
	draw_arc(Vector2(x,-137),24,0,TAU,48,Color("c59660"),2)
	poly([x-13,-125,x-12,-145,x,-158,x+12,-145,x+13,-125,x+23,-114,x+28,-29,x-28,-29,x-23,-114],INK)
	poly([x-11,-128,x-9,-144,x,-154,x+10,-142,x+11,-126,x,-118],RIM)
	poly([x-9,-136,x,-147,x+7,-136,x+4,-124,x,-120,x-6,-126],DEEP)
	box(x-8,-137,16,3,BRASS)
	for k in [-1,1]:
		poly([x+k*3,-116,x+k*13,-123,x+k*21,-111,x+k*25,-34,x+k*7,-47],FACE)
		line(Vector2(x+k*12,-115),Vector2(x+k*19,-45),RIM,2)
		line(Vector2(x+k*16,-108),Vector2(x+k*4,-92),INK,11)
		line(Vector2(x+k*16,-108),Vector2(x+k*4,-92),RIM,7)
	box(x-2,-104,4,67,RIM)
	box(x-10,-87,20,3,BRASS)
	diamond(x,-104,4,6,PALE)
	for i in 3:
		box(x-34+i*3,-38+i*11,68-i*6,11,INK)
		box(x-33+i*3,-37+i*11,66-i*6,3,FACE)

func _vine(x: int,y: int) -> void:
	for i in 3:
		var offset := x+rng.randi_range(-17,17)
		var depth := rng.randi_range(36,130)
		for j in range(0,depth,6):
			var k := offset+roundi(sin(j/16.0+i)*6)
			box(k,y+j,2,8,Color("152331"))
			var sign_x: int = [-1,1][(i+j/6)%2]
			poly([k,y+j,k+sign_x*6,y+j+3,k+sign_x*8,y+j+10,k+sign_x*2,y+j+6],Color("274549") if j%4 else Color("193339"))

func _candle(x: int,h: int,w: int) -> void:
	box(x-w-2,-h,w*2+4,h,INK)
	box(x-w,-h,w*2,h,Color("67353b"))
	box(x-w,-h,w*2,h*0.36,Color("9e5640"))
	box(x-w,-h,w*2,4,Color("eea04c"))
	for i in w:
		box(x-w+i*2,-h,1,rng.randi_range(1,w*3),Color("cc7844"))
	glow(Vector2(x,-h),w*4+13,w*5+17,Color("ff612388"))
	diamond(x,-h-6,3 if w<6 else 6,6 if w<6 else 14,Color("ff9429"))
	box(x-1,-h-7,3,6,Color("ffeb8a"))

func _market() -> void:
	for k in [-121,121]:
		box(k-5,-146,10,146,INK)
		box(k-3,-146,3,146,BRASS)
		diamond(k,-146,7,17,PALE)
	box(-122,-140,244,7,INK)
	for i in 14:
		var x := -140+i*20
		var y := -108+roundi(14*sin(i*PI/13))
		var dye := Color("783140") if i%2==0 else Color("4d2033")
		poly([x+14-i*2,-136,x+32-i*2,-136,x+20,y,x+10,y+12,x,y],dye)
		line(Vector2(x,y),Vector2(x+10,y+12),BRASS,2)
		line(Vector2(x+10,y+12),Vector2(x+20,y),BRASS,2)
		box(x+9,y+11,2,5,PALE)
	box(-99,-43,198,44,INK)
	for i in range(-94,95,12):
		box(i,-40,10,39,Color("392231"))
		var height := rng.randi_range(9,37)
		box(i,-43-height,6,height,Color("af6943"))
		box(i,-43-height,5,5,Color("d99959"))
		diamond(i+3,-48-height,2,6,Color("ffbf59"))
		glow(Vector2(i,-48-height),23,33,Color("ff810054"))
	box(-101,-45,203,5,BRASS)
