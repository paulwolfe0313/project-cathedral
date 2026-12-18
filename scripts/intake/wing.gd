extends Node2D
# Ninth Intake presentation. All positions and completed actions come from intake.gd.
const WALL = preload("res://assets/environment/intake/ninth.png")
const DISTANCE = preload("res://assets/environment/intake/beyond.png")
const ATLAS = preload("res://assets/environment/intake/rigging.png")
const DETAIL = preload("res://assets/environment/intake/returns.png")
const MARA = preload("res://assets/environment/intake/mara.png")
const INK := Color("080b15")
const BRASS := Color("b87743")
const GOLD := Color("f4cc82")
const HONEY := Color("fff1b9")
const WATER := Color("81c2c9")
var i
var actor_free := false
var front := Node2D.new()
var view := Vector2.ZERO
var t := 0.0
var hero := Vector2.ZERO
var lamp := Vector2.ZERO
var patrol := false
var lamp_strength := 1.0
var pier_fade := 1.0

func mount(intake) -> void:
	i = intake
	z_index = 0
	texture_filter = TEXTURE_FILTER_NEAREST
	front.z_index = 6
	front.draw.connect(_rim)
	add_child(front)

func _process(delta: float) -> void:
	if not i or not is_instance_valid(i.p) or DisplayServer.get_name()=="headless": return
	t = i.clock
	hero = i.p.position.round()
	view = (-get_canvas_transform().origin).round()
	patrol = not actor_free and is_instance_valid(i.watch) and i.watch.hp>0
	if patrol:
		lamp = i.watch.lamp().round()
		var shielded: bool = i.watch.motion.clip=="shield" or (i.watch.move=="overhead" and i.watch.state=="tell")
		lamp_strength = .4 if shielded else 1.
	var clear := absf(hero.x-1100) < 66 or (patrol and absf(lamp.x-1100)<83)
	pier_fade = move_toward(pier_fade,.14 if clear else 1.0,delta*7)
	queue_redraw()
	front.queue_redraw()

func _box(x: float, y: float, width: float, height: float, tint: Color, plane: CanvasItem=self) -> void:
	plane.draw_rect(Rect2(roundf(x),roundf(y),width,height),tint)

func _cut(x: float, y: float, u: int, v: int, width: int, height: int, tint:=Color.WHITE, plane: CanvasItem=self) -> void:
	plane.draw_texture_rect_region(ATLAS,Rect2(roundf(x),roundf(y),width,height),Rect2(u,v,width,height),tint)

func _detail(x: float,y: float,u: int,v: int,width: int,height: int,tint:=Color.WHITE,plane: CanvasItem=self) -> void:
	plane.draw_texture_rect_region(DETAIL,Rect2(roundf(x),roundf(y),width,height),Rect2(u,v,width,height),tint)

func _fire(p: Vector2,size: float,intensity: float,plane: CanvasItem=self) -> void:
	if not i.effects: return
	var edge := Vector2.ONE * roundf(size)
	plane.draw_texture_rect_region(ATLAS,Rect2((p-edge).round(),edge*2),Rect2(270,172,210,210),Color(1,1,1,intensity))

func _haze(p: Vector2,w: float,h: float,tint: Color) -> void:
	if not i.effects: return
	draw_texture_rect_region(ATLAS,Rect2((p-Vector2(w,h)).round(),2*Vector2(w,h)),Rect2(270,172,210,210),tint)

func _chain(x: float,y: float,height: int,bright:=false,shift:=0,tint:=Color.WHITE,plane: CanvasItem=self) -> void:
	var start := posmod(shift,6)
	while height>0:
		var span := mini(height,132)
		_cut(x-1,y,378 if bright else 372,start,3,span,tint,plane)
		y += span
		height -= span

func _spark(x: float,y: float,color: Color,r: int) -> void:
	_box(x-r,y,r*2+1,1,color)
	_box(x,y-r,1,r*2+1,color)
	_box(x,y,1,1,Color.WHITE)

func _draw() -> void:
	if not i: return
	# Keep the horizon in sensor pixels. The rear gallery shifts slowly with descent.
	var par := Vector2(roundf(view.x*.11),roundf(view.y*.18)) if i.effects else Vector2.ZERO
	var rear := view - par
	_box(-200,-200,2650,1400,Color("102234"))
	draw_texture(DISTANCE,rear)
	if get_viewport_rect().size.x>758:
		draw_texture(DISTANCE,rear+Vector2(960,0))
	if view.y<555:
		_well(rear)
	draw_texture(WALL,Vector2.ZERO)
	_steps()
	if view.y<585: _landing()
	if view.y+get_viewport_rect().size.y>584: _laundry()
	if not actor_free:
		_mara()
		_boot(i.p)
		if patrol:
			_lamplight()

func _steps() -> void:
	for j in range(1,12):
		var y := roundi(302+j*51.5)
		if y<view.y-24 or y>view.y+get_viewport_rect().size.y+6: continue
		var x := 660-45*j if view.x<900 else 1610+45*(j-1)
		_detail(x,y-3,80+68*(j%3),170,53,18,Color(1,1,1,.72))

func _well(rear: Vector2) -> void:
	# A tide-fed open well behind the lift. Its moving water is fixed to the local count.
	var level := roundi(387-i.water*29)
	if i.effects: level += roundi(sin(2.1*t)*1.5)
	if view.y>level+130: return
	_box(976,level,360,558-level,Color("152d40"))
	for j in range(0,104,3):
		var a := .44*(1-j/104.)
		var x := roundf(3*sin(j*4+t*1.6)) if i.effects else 0.
		var y := clampf(level-rear.y-j*.59,0,495)
		draw_texture_rect_region(DISTANCE,Rect2(999,level+j,303,3),Rect2(999-rear.x+x,roundf(y),303,3),Color(.66,.85,1,a))
	_box(996,level,310,1,Color("618e96"))
	for j in 44:
		var u := fposmod(29.0*j+(t if i.effects else 0.)*(1+j%6),290.)
		_box(1000+u,level+j*j%71,3+(j*3)%23,1,Color(.35,.66,.7,.35))

func _landing() -> void:
	_detail(802,145,396,0,28,65,Color(.68,.82,.96,.78))
	_detail(985,326,89,202,32,36)
	_detail(1285,326,89,202,32,36)
	_detail(837,195,470,0,42,99,Color(.74,.78,.86))
	# Counterweight descends on the far side of a paired chain while the truss rises.
	var run := smoothstep(.17,.955,i.bridge)
	var taut := smoothstep(.0,.16,i.bridge)
	var y := roundi(537-235*run)
	if i.bridge>.95: y += roundi(sin((1-i.bridge)*125)*2)
	for x in [1009,1291]:
		var sign_x := -1 if x<1100 else 1
		var bow := roundi((1-taut)*8)
		_chain(x,28,103)
		if bow>0:
			for j in range(126,y,6):
				_chain(x+sign_x*bow*sin(PI*(j-126.)/(y-126)),j,6,true)
		else: _chain(x,126,y-126,true,-y)
		var weight := roundi(139+201*run)
		_chain(x+27*sign_x,126,weight-126,false,weight)
		_cut(x-17+27*sign_x,weight,525,0,35,72)
		_box(x-13,120,26,14,Color("191c2b"))
		_cut(x-16,108,300,0,33,35)
		_line_to_winch(x,run)
		# Retract the guard rail into its chase as the bridge seats.
		var gate_y := 234+roundi(70*smoothstep(.83,.98,i.bridge))
		if gate_y<302: _cut(x+sign_x*8-4,gate_y,448,4,9,302-gate_y)
	_cut(1000,y-8,0,0,300,43)
	# The bell and downstream slats move out of phase with the waterline.
	_chain(1131,0,131)
	var bell := clampf(i.count-.8,0,3.2)
	var sway := roundi(sin(bell*10)*9*(1-bell/3.2))
	_cut(1107+sway,125,571,0,48,60,Color(.78,.82,.9))
	_chain(1120,98,34)
	_chain(1140,98,34)
	for j in 2:
		var x := 1002 if j==0 else 1299
		if i.water>0:
			var count := 7 if i.effects else 1
			for u in count:
				var travel: float = 24*i.water*sin(u*.4)
				var drop := fposmod(t*101+u*19,maxf(6,35-26*i.water))
				_box(x+(travel+u)*(1-j*2),347+drop,1+u%2,4+u%9,Color(.52,.79,.82,.52))
	# Hinged cell door and lock.
	var swing := smoothstep(.79,1.,i.door)
	_chain(866,84,114)
	_cut(836,207-90*swing,447,0,31,95)
	_cut(953,262,0,150,68,40)
	_detail(963,303,536,17,43,14)
	# Edrin's hand is aligned independently of the door's vanishing point.
	var end := 978+roundi(17*swing)
	for q in range(0,32,2):
		var x := 960+q+(end-960-q)*swing
		var rise := roundi((31-q)*.3*swing)
		_cut(x,207-rise,447+q,0,2,95)
	var bolt := smoothstep(.70,.81,i.door)
	if swing<.92:
		_cut(954+roundi(bolt*13)+15*swing,270,443,100,35-roundi(31*swing),11)
	_cut(953,262,0,150,24,40)
	_keys()
	preload("res://scripts/count/records.gd").fittings(self,i)
	if not i.has("mara"):
		var lift := smoothstep(.34,.66,i.phase) if i.action=="mara" else .0
		_cut(792,207-roundf(95*lift),447,0,32,95)
	var ratchet := roundi(94*smoothstep(.33,.94,i.gate))
	_chain(1499+5*(1-smoothstep(0,.3,i.gate)),96,116-ratchet,true,ratchet)
	_cut(1482,207-ratchet,484,0,35,94)
	_cut(1523,236,302 if i.has("clothes") else 336,62,33,66)
	_cut(1309,265,336,0,33,35)
	if i.has("bridge"):
		_fire(Vector2(1581,256),64,.43)
		_box(1583,241,1,49,GOLD)
		_detail(1567,210,339,204,29,29)
	else: _cut(1568,212,484,0,35,90)
	if i.tally:
		for j in 5: _box(1470+j*2,268,1,6,BRASS)
		draw_line(Vector2(1469,274),Vector2(1480,268),GOLD)
	_sealed(946,151)
	var out := smoothstep(1.43,1.85,i.count)*(1.-smoothstep(20.,21.,i.count))
	if not actor_free and not i.has("keys"):
		# Hands withdraw into an occupied bay behind the nearest upright.
		for j in 2:
			var hand_y := 251+j*12
			_box(849+roundf(out*7),hand_y+1,8,4,Color(.22,.15,.17,1-out))
			_cut(839+out*8,hand_y,5,175,16,10,Color(.72,.71,.68,1-out))
	_knocks()

func _line_to_winch(x: int,run: float) -> void:
	var d := x-987 if x<1100 else x-1311
	for y in 2: draw_line(Vector2(x,124+y),Vector2(x-d,122+y),BRASS if y==0 else INK)
	for j in 6:
		var u := Vector2.from_angle(j*TAU/6+run*12)*9
		draw_line(Vector2(x,126),Vector2(x+u.x,126+u.y).round(),BRASS)

func _keys() -> void:
	var point := Vector2(965,292)
	var shine := clampf(1-absf(lamp.x-1373)*.025,0,1) if patrol and lamp.y<302 else 0.
	_fire(point,23,.21+.76*shine)
	_box(point.x,point.y,3,2,GOLD)
	_spark(point.x+1,point.y,HONEY,2 if shine>.5 else 1)

func _sealed(x: int,y: int) -> void:
	_cut(x,y,389,101,49,44)

func _knocks() -> void:
	if i.knock<=0: return
	var x := 874 if i.sound_phase>1 else 1324
	for j in 17:
		_box(x+j*3,192+(1-i.knock)*(23+j%12)+j%5*3,1+j%2,1,Color(.77,.8,.77,i.knock))

func _laundry() -> void:
	preload("res://scripts/count/records.gd").laundry(self,i)
	# Cloth is cut in horizontal strips. The hem trails the pegs by five animation beats.
	var draft := smoothstep(5.4,5.8,i.count)*(1-smoothstep(6.1,7.6,i.count))
	var moving := t if i.effects else 0.
	for j in 7:
		var x: int = [236,288,363,421,485,544,721][j]
		var y: int = [793,795,793,788,782,785,797][j]
		var which := (j*7)%4
		for yy in range(0,78,6):
			var sway := sin(moving*2+yy*.052+x)*1.8+15*draft
			_cut(x+yy*.012*sway,y+yy-roundf(draft*yy*.08),which*52,48+yy,52,6)
	if view.x<770:
		_cut(337,880,75,150,82,40)
		if not i.has("cudgel"):
			_fire(Vector2(395,912),37,.4)
			_cut(376,898,535,118,39,18)
			_spark(390,906,HONEY,1 if sin(t*2)<.84 else 3)
		if not i.has("vial"):
			_fire(Vector2(500,910),27,.47)
			_cut(494,902,489,105,11,15)
			_spark(497,911,HONEY,1)
		for j in range(0,68,4):
			_cut(598+sin(i.post*15)*i.post*(1-j/68.)*9,852+j,252,56+j,44,4)
		_chain(680,797,41)
		_chain(701,796,42)
		for j in range(0,76,4):
			var pull: float = i.cloth*sin(i.cloth*8)*17+draft*4
			var swing := sin(moving*1.5+j*.07)+pull
			_cut(674+swing*j/76.,837+j,215,48+j,32,4)
	if view.x<1150:
		_witness()
		_cut(958,775,175,145,72,135)
		_cut(966,811-roundi(i.shutter*88),388,0,51,96)
		_chain(996,750,122+roundi(24*i.shutter),true,roundi(-24*i.shutter))
		_sealed(1121,835)
		_detail(1070,677,0,0,64,241)
		if i.count<4.7:
			var step := fposmod(2*t,1.)
			_box(302,816+step*60,1,4,WATER)
	_detail(1321,639,64,0,283,145,Color(.94,.98,1,.85))
	_fire(Vector2(1880,856),70,.27)
	if not i.has("pass"):
		_cut(1923,826,484,0,35,94)
		if i.has("dead"):
			_fire(i.pass_pos-Vector2(0,10),30,.48)
			_cut(i.pass_pos.x-5,900,509,105,11,16)
			_spark(i.pass_pos.x,904,HONEY,2 if sin(t*4)>.81 else 1)
	# Water catches the upper bevel. Show the depth change even on the low setting.
	var y := roundi(973-23*i.water)
	_box(0,y,2240,1001-y,Color("112232df"))
	_box(0,y,2240,1,Color("588492"))
	for j in 42:
		var u := posmod(109*j,725)
		_box(view.x+u,y+posmod(j*5,34),2+j%15,1,Color("265067"))
	if i.effects:
		for j in 80:
			var x := 19+j*28+roundf(sin(t*.7+j)*2)
			_box(x,914+j%6,3+j%17,1,Color(.44,.74,.78,.28+.1*sin(2*t+j*4)))

func _witness() -> void:
	var near := clampf(1-hero.distance_to(Vector2(855,920))/123.,0,1)
	var marked: bool = i.has("bound")
	var active: bool = i.game.bound=="witness"
	var shine := maxf(sin(i.binding*PI),i.glow)
	var wave := fposmod(t*.4,1.)
	var bead := Vector2(855+roundf(sin(wave*TAU)*3),roundf(886-wave*62))
	var center := Vector2(855,808)
	_haze(center,75,92,Color(.12,1.55,3,.35+.25*near+.35*shine))
	_haze(Vector2(855,884),55,39,Color(.18,1.4,3,.28+.38*near))
	if marked or i.binding>.59:
		_cut(848,800,450,121,15,15,Color(1,1,1,(.76 if active else .4)+.24*shine))
		_cut(838,895,450,121,15,15,Color(.8,.81,.78,.42))
	if active:
		draw_arc(center,24,-1.8,-1.35,12,HONEY)
		_spark(855,783,HONEY,3)
	if i.binding>.1:
		var f := smoothstep(.15,.73,i.binding)
		for j in 5:
			var u := Vector2(849+j*3,895).lerp(center,maxf(0,f-fmod(j*.06,.21))).round()
			_box(u.x,u.y,1,3+j%2,WATER)
		draw_arc(Vector2(855,890),f*20+1,0,PI,12,Color(.57,.89,.82,1-f))
	if i.glow>0:
		for j in 7:
			var p: Vector2 = center+Vector2.from_angle(j*.9)*(1-i.glow)*50
			_box(p.x,p.y,1,2,Color(.83,.97,.95,i.glow))
	_haze(bead,11,11,Color(.24,1.75,3,.75))
	_box(bead.x-1,bead.y-1,3,3,WATER)
	_box(bead.x,bead.y,1,4,WATER)
	_box(bead.x+1,bead.y-1,1,2,HONEY)
	_box(846,890,9+roundi(sin(t*4)*2),1,WATER)

func _mara() -> void:
	var foot: Vector2 = i.mara_pos.round()
	if i.action=="mara":
		foot.x -= roundf(smoothstep(.0,.20,i.phase)*9)
	elif i.mara_walk and foot.y==302:
		foot.x -= roundf(smoothstep(770,811,foot.x)*9)
	var phase := posmod(floori(t*4),4)
	if i.mara_walk: phase = 4+posmod(floori(t/.042),8)
	var face: int = i.mara_face
	if i.shutter>0 and i.shutter<1:
		face = 1
		phase = 12+mini(5,floori(i.shutter*6))
	_box(foot.x-10,foot.y-1,18,2,Color("070c15a0"))
	draw_set_transform(foot,0,Vector2(face,1))
	draw_texture_rect_region(MARA,Rect2(-32,-60,64,64),Rect2(phase*64,0,64,64))
	draw_set_transform(Vector2.ZERO)
	if not i.has("mara"):
		var slide := roundi(smoothstep(.34,.66,i.phase)*95) if i.action=="mara" else 0
		for x in [792,798,817,823]:
			_cut(x,207-slide,448,0,3,95,Color(.76,.79,.86,.72))
		_cut(798,272-slide,447,65,26,5)

func _boot(body) -> void:
	var pt: Vector2 = body.position.round()
	if not body.is_on_floor(): return
	_box(pt.x-12,pt.y-2,24,3,Color("05081570"))
	_box(pt.x-9,pt.y-1,18,2,Color("050815bc"))
	if pt.y<917 or absf(body.velocity.x)<12 or not i.effects: return
	var f := fposmod(t*5,1.)
	var back := signf(body.velocity.x)
	for j in 5:
		_box(pt.x-back*(f*16+j*2),pt.y-2-(j+2)*sin(f*PI),2,1,Color(.57,.78,.81,1-f))
	_box(pt.x-9,pt.y,7,1,WATER)

func _lamplight() -> void:
	if not i.effects: return
	var flux := (.92+sin(13*t)*.04+sin(t*4)*.04)*lamp_strength
	_fire(lamp,145,.76*flux)
	_fire(lamp,51,.69*flux)
	_cut(lamp.x-83,lamp.y+20-29,478,208,161,58,Color(1,1,1,.42))
	for j in 16:
		_box(lamp.x-61+j*7,lamp.y+20+(j%7),j%6+3,1,Color(1,.64,.22,.29))
	# Thin metal reflections, occluded as the lamp clears the opening.
	for x in [1330,1385,1431,1460,1481,1501,1511,1882,1935,1942,1949]:
		var y := 249 if x<1550 else 866
		var d := lamp.distance_to(Vector2(x,y))
		if d<95:
			_box(x,y+5,1,32,Color(1,.65,.28,.68*(1-d/95)))

func _rim() -> void:
	if not i: return
	# Foreground chains only in the overhead band. The pier clears before contact.
	if i.effects:
		var slip := roundi(view.x*.027)
		for x in [675,694,954,1267,1510,1760]:
			var tint := Color(.29,.35,.47,.52)
			_chain(x-slip,view.y-6,34+x%60,false,0,tint,front)
	if patrol:
		_fire(lamp,31,.44*lamp_strength,front)
		_fire(lamp,65,.29*lamp_strength,front)
	if i.binding>.12 and not actor_free:
		var phase := smoothstep(.1,.26,i.binding)*(1-smoothstep(.73,.94,i.binding))
		for j in 4:
			var top := 899-roundi(phase*(j%2+4))
			_box(851+j*2,top,1,1,WATER,front)
			_box(851+j*2,top+2,1,2,Color(.46,.81,.83,.59*phase),front)
	if view.y>430 and view.x<1200:
		_detail(1070,677,0,0,64,241,Color(.66,.71,.81,pier_fade),front)
