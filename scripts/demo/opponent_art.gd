extends "res://assets/paint.gd"

const INK := Color("100e1b")
const CLOTH := Color("552139")
const MAIL := Color("4d4c61")
const RIM := Color("9da0ac")
const BRASS := Color("c7874b")
const HOT := Color("ff7934")
const WAX := Color("e6bb7d")
const BONE := Color("ffedb5")
const Sentinel := preload("res://assets/characters/enemies/fallen_sentinel_frames.tres")
@onready var foe := get_parent()
var distance := 0.0
var moving := false
var clip := "idle"
var phase := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func march(dx: float) -> void:
	moving = absf(dx)>0.005
	if moving and foe.state in ["chase","patrol"]:
		distance = fposmod(distance+absf(dx)/40.0,1.0)

static func sample(id: String,progress: float) -> Texture2D:
	var count := Sentinel.get_frame_count(id)
	var total := 0.0
	for i in count:
		total += Sentinel.get_frame_duration(id,i)
	var t := progress*total
	for i in count:
		t -= Sentinel.get_frame_duration(id,i)
		if t<0:
			return Sentinel.get_frame_texture(id,i)
	return Sentinel.get_frame_texture(id,count-1)

func sentinel_pose() -> void:
	phase = clampf(1.0-foe.timer/foe.duration,0,1)
	match foe.state:
		"tell":
			clip = "tell"
			# The AI tests a hit one tick after release. Lead with the
			# accelerating frames during the last 53 ms of the warning.
			if foe.timer<=0.053:
				clip = "strike"
				phase = (0.053-foe.timer)/0.25
		"strike":
			clip = "strike"
			phase = lerpf(0.212,1.0,phase)
		"recover":
			clip = "recover"
		"stun":
			clip = "hurt"
		"dead":
			clip = "defeat"
		_:
			clip = "march" if moving else "idle"
			phase = distance if moving else fposmod(foe.time/1.32,1.0)

func _draw() -> void:
	var f = foe
	var tell: bool = f.state=="tell"
	var attack: bool = f.state=="strike"
	var ratio: float = clampf(f.timer/f.duration,0,1)
	var bob := roundf(sin(f.time*4)*1.1)
	var stride := sin(f.time*10)*clampf(absf(f.velocity.x)/46,0,1)*4
	var scale_y := 1.0
	if f.state=="dead" and f.kind!="sentinel":
		scale_y = maxf(0.01,ratio)
		modulate = Color(1,0.57,0.33,ratio)
	elif f.blink>0 and not f.game.clean_view:
		modulate = Color(2.5,1.5,1.6)
	else:
		modulate = Color.WHITE
	var base := Vector2(0,bob if f.hp>0 else 0)
	glow(Vector2.ZERO,39 if f.boss else 22,5,Color("020209ed"))
	if tell:
		var zone: Rect2 = f.hit_zone()
		zone.position -= f.position
		if f.move in ["cut","shears"]:
			box(zone.position.x,zone.position.y,zone.size.x,zone.size.y,Color(1,0.27,0.12,0.08+0.13*(1-ratio)))
			line(Vector2(zone.position.x,-2),Vector2(zone.end.x,-2),HOT,2)
		elif f.move=="rush":
			var ray := Vector2(f.face*313,0)
			line(Vector2.ZERO,ray,Color("80f8f2"),2)
			for i in 5:
				var x: float = f.face*(20+i*54+24*(1-ratio))
				line(Vector2(x,-9),Vector2(x+9*f.face,-4),Color("a3ffff"),2)
		elif f.move=="arrow":
			line(Vector2(0,-28),f.aim-f.position,Color("ff9f5f8c"))
		elif f.move=="wax":
			var x: float = clampf(f.aim.x,156,f.game.room.dim.x-66)-f.position.x
			draw_arc(Vector2(x,0),26,PI,TAU,16,HOT,2)
		var point := Vector2(0,-f.size_px.y-16)
		glow(point,16,16,Color("ff642986"))
		draw_arc(point,6,-PI/2,TAU*(1-ratio)-PI/2,16,BONE,2)
		box(-1,point.y-3,2,4,HOT)
	if not f.boss and f.hp<f.maximum and f.hp>0:
		var y: float = -f.size_px.y-23
		box(-17,y,34,4,INK)
		box(-16,y+1,32.0*f.hp/f.maximum,2,HOT)
	if f.kind=="sentinel":
		sentinel_pose()
		draw_set_transform(Vector2.ZERO,0,Vector2(f.face,1))
		draw_texture(sample(clip,phase),Vector2(-72,-80))
		return
	var tilt := -0.19 if f.state=="stun" else 0.0
	draw_set_transform(base,tilt*f.face,Vector2(f.face,scale_y))
	if f.kind=="antler":
		_antler(tell,attack,stride)
	elif f.kind=="pell":
		_pell(tell,attack,stride)
	else:
		var size := 1.36 if f.kind=="guardian" else 1.0
		draw_set_transform(base,tilt*f.face,Vector2(size*f.face,size*scale_y))
		_soldier(tell,attack,stride)

func _soldier(tell: bool, strike: bool, stride: float) -> void:
	var archer: bool = foe.kind=="archer"
	var guard: bool = foe.kind=="guardian"
	var cloth := Color("235357") if archer else (Color("4d2c27") if guard else CLOTH)
	poly([-7,-33,-19,-10,-16,-12,-18,-3,1,-12,7,-25],INK)
	poly([-7,-30,-16,-10,-7,-15,0,-11],cloth)
	for side in [-1,1]:
		var x: float = side*(6+stride)
		line(Vector2(side*5,-16),Vector2(x,-3),INK,8)
		box(x-3,-10,6,6,MAIL)
		box(x-3,-4,9,4,INK)
		box(x-3,-11,5,2,RIM)
	box(-9,-32,18,21,INK)
	box(-7,-31,14,16,MAIL)
	for y in [-28,-23,-18]:
		box(-7,y,14,2,BRASS if guard else RIM)
		box(-5,y+2,11,2,INK)
	poly([-6,-14,6,-14,4,-4,-1,-8,-6,-5],cloth)
	poly([-11,-29,-9,-41,-3,-48,6,-44,11,-34,6,-27],INK)
	poly([-9,-32,-7,-40,-3,-46,5,-43,9,-36],cloth if archer else MAIL)
	box(-6,-41,10,2,BRASS if guard else RIM)
	box(-2,-36,10,1,HOT)
	box(5,-36,2,2,BONE)
	box(-5,-31,14,3,cloth)
	if archer:
		var reach := 17 if tell else 11
		line(Vector2(1,-25),Vector2(reach,-25),RIM,4)
		draw_arc(Vector2(reach-9,-25),13,-1.36,1.36,10,BRASS,2)
		for side in [-1,1]:
			line(Vector2(reach-6,-25+side*13),Vector2(-5 if tell else 8,-25),BONE)
		if not strike:
			line(Vector2(-6,-25),Vector2(25,-25),HOT,2)
		return
	var grip := Vector2(9,-21)
	var end := grip+Vector2.from_angle(-2.12 if tell else (0.12 if strike else -0.79))*(48 if guard else 35)
	line(grip,end,INK,6)
	line(grip,end,HOT if tell or strike else RIM,3)
	if guard:
		box(end.x-9,end.y-11,18,22,INK)
		box(end.x-7,end.y-9,14,18,MAIL)
		box(end.x-6,end.y-6,12,3,BRASS)
		box(end.x-6,end.y+4,12,2,BRASS)
		poly([-14,-30,2,-30,6,-14,-6,-6,-16,-14],INK)
		poly([-12,-28,0,-28,3,-15,-6,-9,-14,-15],BRASS)
		poly([-10,-26,-2,-26,1,-16,-6,-12,-12,-16],MAIL)
		box(-7,-24,2,9,WAX)
	else:
		box(-12,-28,9,9,INK)
		box(-11,-27,7,4,MAIL)
		box(-11,-27,7,1,RIM)

func _pell(tell: bool, strike: bool, stride: float) -> void:
	var enraged: bool = foe.phase==2
	var hot := Color("ff4229") if enraged else HOT
	for side in [-1,1]:
		var x: float = side*(18+stride)
		box(x-7,-30,14,29,INK)
		box(x-5,-19,10,11,MAIL)
		box(x-5,-18,9,2,BRASS)
		box(x-7,-8,19,8,INK)
		box(x-6,-7,17,2,RIM)
	poly([-16,-76,-32,-61,-39,-13,-18,-21,-9,-7,2,-15,12,-9,34,-17,26,-55,17,-74],INK)
	poly([-14,-70,-28,-60,-36,-20,-21,-26,-12,-12,2,-20,12,-13,30,-19,23,-57],Color("742137") if enraged else Color("77402f"))
	for i in 8:
		var x := -25+i*7
		line(Vector2(x*0.62,-60),Vector2(x,-19+i%3*3),Color("421d30"),4)
		box(x,-23+i%3*3,4,2,BRASS)
	box(-18,-67,37,28,INK)
	for i in 4:
		box(-15,-65+i*6,30,4,MAIL)
		box(-12,-65+i*6,24,1,BRASS)
	glow(Vector2(1,-46),35,44,Color(hot,0.5))
	for i in 5:
		box(-9+i*5,-57,2,15,hot)
	for y in [-65,-38]:
		box(-22,y,44,4,INK)
		box(-19,y,38,2,BRASS)
	# Shoulders of dripped wax supporting a crown of burning wicks.
	for side in [-1,1]:
		draw_circle(Vector2(side*23,-63),14,INK)
		draw_circle(Vector2(side*23,-63),12,BRASS)
		box(side*23-11,-71,21,8,WAX)
		for i in 4:
			box(side*23-10+i*5,-65,3,5+i%3*4,WAX)
	poly([-17,-87,17,-88,13,-68,2,-60,-14,-68],INK)
	poly([-14,-86,14,-86,11,-69,3,-63,-11,-70],BRASS)
	box(-10,-83,22,11,INK)
	box(-6,-79,17,3,hot)
	box(4,-79,5,2,BONE)
	for x in [-6,-1,4,9]:
		box(x,-73,2,6,INK)
	for i in 5:
		var x := -15+7*i
		var y := -90-4*(i%2)
		box(x,y,6,9,WAX)
		box(x+1,y,2,7,BONE)
		var h := 10+4*sin(foe.time*11+i)+(13 if enraged else 0)
		poly([x,y,x+3+3*sin(foe.time*7+i),y-h,x+7,y],hot)
		box(x+2,y-5,3,5,BONE)
	var grip := Vector2(32,-47)
	if tell and foe.move=="cut":
		grip.y -= 33
	if strike:
		grip = Vector2(43,-18)
	if foe.move=="wax":
		grip.y -= 25
	line(Vector2(23,-57),grip,INK,13)
	line(Vector2(23,-57),grip,BRASS,7)
	for side in [-1,1]:
		draw_arc(grip+Vector2(-10,side*8),8,0,TAU,20,BRASS,4)
		var a: float = (0.0 if strike else (-1.1 if tell and foe.move=="cut" else -0.23))+side*(0.04 if strike else (0.59 if tell else 0.19))
		var end := grip+Vector2.from_angle(a)*68
		line(grip,end,INK,9)
		line(grip,end,hot if tell else RIM,5)
		line(grip+Vector2(1,1),end,Color("ffefd1"),1)
	draw_circle(grip,6,INK)
	draw_circle(grip,4,BRASS)

func _antler(tell: bool,strike: bool,stride: float) -> void:
	var enraged: bool = foe.phase==2
	var water := Color("6edbdc") if not enraged else Color("f9a3cf")
	var hide := Color("183041")
	var ridge := Color("376078") if not enraged else Color("6b465f")
	var ivory := Color("c5dad2")
	var down: bool = foe.move=="rush" and (tell or strike)
	var ghost := 0.6+sin(foe.time*5)*0.14
	glow(Vector2(5,-64),111,110,Color(water,0.19))
	for i in 14:
		var h := fmod(i*53.0+foe.time*29,116)
		var x := i*8-49+sin(i*5+h/23)*11
		box(x,-h,2,5,Color(water,0.6-h/210))
	# Split hooves and hock joints.
	for i in 4:
		var x: float = [-33,-20,16,27][i]
		var knee := Vector2(x+(7 if x>0 else -11),-24)
		var toe := Vector2(x+stride*(1 if i%2==0 else -1)*2,-6)
		for seg in [[Vector2(x,-49),knee],[knee,toe]]:
			line(seg[0],seg[1],INK,10)
			line(seg[0],seg[1],ridge if i%2==0 else hide,5)
			line(seg[0]+Vector2(2,0),seg[1],ivory)
		box(toe.x-5,-7,11,7,INK)
		box(toe.x-5,-6,10,2,water)
	poly([-55,-78,-28,-66,0,-69,23,-78,39,-65,30,-37,7,-35,-5,-42,-31,-34,-41,-48],INK)
	poly([-51,-74,-26,-63,1,-65,22,-74,34,-61,25,-47,-3,-49,-26,-43,-39,-51],hide)
	for i in 7:
		var x := -29+i*8
		var y := -58-absf(i-3)*2
		line(Vector2(x-6,y-4),Vector2(x+1,y+3),ridge,5)
		line(Vector2(x,y+2),Vector2(x-3,y+18),ridge,5)
		line(Vector2(x-2,y+2),Vector2(x-5,y+14),water,1)
	for i in 5:
		var xy := Vector2(-47+i*9,-70+i%2*4)
		poly([xy.x-15,xy.y-16,xy.x+6,xy.y+6,xy.x-3,xy.y+5],ridge)
	var h := Vector2(48,-44) if down else Vector2(31,-94+sin(foe.time*4)*3)
	if foe.state in ["recover","stun"]:
		h.y += 27
	var shoulder := Vector2(15,-55)
	line(shoulder,h,INK,32)
	line(shoulder,h,hide,24)
	line(shoulder+Vector2(12,2),h+Vector2(9,1),ridge,7)
	# A bridge of bone branches behind the silver mask.
	for side in [-1,1]:
		var start := h+Vector2(side*6,-3)
		for j in 4:
			var end := start+Vector2(side*(12-j*2),-6-j*3)
			var tip := start+Vector2(side*(3-j*4),-15-j*3)
			line(start,end,INK,8-j)
			line(start,end,ivory,5-j)
			line(start,tip,ivory,3)
			line(tip,tip+Vector2(side*4,-6),water,1.5)
			if j%2==0:
				var point := end+Vector2(side*8,16)
				line(end,point,BRASS)
				draw_circle(point,3,water)
				glow(point,10,12,Color(water,ghost))
			start = end
	var x := h.x
	var y := h.y
	poly([x-22,y-11,x-6,y-6,x+7,y-9,x+18,y-3,x+25,y+24,x+12,y+29,x-4,y+13],INK)
	poly([x-16,y-9,x+1,y-3,x+12,y-6,x+16,y-1,x+23,y+22,x+14,y+25,x-1,y+12],ivory)
	poly([x-7,y-2,x+9,y+4,x+17,y+22,x,y+10],ridge)
	poly([x-2,y+2,x+13,y+4,x+5,y+11],INK)
	box(x+4,y+5,7,2,water)
	box(x+17,y+18,2,6,INK)
	box(x+21,y+18,2,6,INK)
	glow(h+Vector2(7,5),19,15,Color(water,0.55))
	if enraged:
		draw_arc(h,31,0,TAU,42,Color(water,0.5),1.4)
	if foe.state=="dead":
		return
	# Surface image lowers its head a beat before the real charge.
	draw_set_transform(Vector2(0,3),0,Vector2(foe.face,-0.44))
	var reflected := Color(water,0.38)
	for xx in [-33,-20,16,27]:
		line(Vector2(xx,0),Vector2(xx,-44),reflected,5)
	line(Vector2(-36,-53),Vector2(27,-56),reflected,25)
	line(Vector2(18,-52),h,reflected,20)
	for side in [-1,1]:
		line(h,h+Vector2(36*side,-44),reflected,5)
		for k in 3:
			line(h+Vector2(k*10*side,-k*12),h+Vector2(k*10*side,-k*12-17),reflected,3)
	for i in 8:
		box(-59+sin(foe.time*6+i)*15,-6-i*17,111,4,Color("0e2a428a"))
