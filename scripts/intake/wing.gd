extends Node2D
# Ninth Intake presentation. All positions and completed actions come from intake.gd.
const WALL = preload("res://assets/environment/veyr/linen.png")
const SEAL = preload("res://scripts/veyr/seal.gd")
const KIT = preload("res://scripts/veyr/cell.gd")
var works := KIT.new()
const ATLAS = preload("res://assets/environment/intake/rigging.png")
const DETAIL = preload("res://assets/environment/intake/returns.png")
const INK := Color("080b15")
const BRASS := Color("b87743")
const GOLD := Color("f4cc82")
const HONEY := Color("fff1b9")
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
	works.update(i.game,delta)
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
	KIT.rear(self,true,i.game.hud.prefs.values[4] or not i.effects)
	draw_texture(WALL,Vector2.ZERO)
	_steps()
	if view.y<585: _landing()
	if view.y+get_viewport_rect().size.y>584: _laundry()
	if not actor_free:
		if i.has("mara"): _mara()
		_boot(i.p)
		if patrol:
			_lamplight()

func _steps() -> void:
	for j in range(1,12):
		var y := roundi(302+j*51.5)
		if y<view.y-24 or y>view.y+get_viewport_rect().size.y+6: continue
		var x := 660-45*j if view.x<900 else 1610+45*(j-1)
		_detail(x,y-3,80+68*(j%3),170,53,18,Color(1,1,1,.72))

		KIT.place(self,"ARC",13,x+28,y,KIT.SMOKE)

func _landing() -> void:
	_detail(802,145,396,0,28,65,Color(.68,.82,.96,.78))
	_detail(985,326,89,202,32,36)
	_detail(1285,326,89,202,32,36)
	works.cells(self,i)
	works.east(self,i)
	KIT.place(self,"ARC",14,1582,302,KIT.SMOKE)
	KIT.place(self,"ARC",15,689,302,KIT.SMOKE)
	KIT.place(self,"DEP",13,994,119)
	KIT.place(self,"DEP",13,1307,119)
	KIT.place(self,"STN",12,970,111,KIT.DARK)
	KIT.place(self,"STN",2,1368,100,KIT.DARK)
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
	# The count bell and the counterweight share a single paired return.
	KIT.prop(self,5,2,1002,318,KIT.SMOKE)
	KIT.prop(self,5,2,1299,318,KIT.SMOKE)
	if run>.98:
		KIT.place(self,"ARC",10,1028,302)
		KIT.place(self,"ARC",10,1272,302)
		KIT.place(self,"IRN",2,1291,338,KIT.SMOKE)
	KIT.place(self,"TIM",7,1150,y+50,KIT.SMOKE)
	_chain(1131,0,131)
	var bell := clampf(i.count-.8,0,3.2)
	var sway := roundi(sin(bell*10)*9*(1-bell/3.2))
	_cut(1107+sway,125,571,0,48,60,Color(.78,.82,.9))
	_chain(1120,98,34)
	_chain(1140,98,34)
	_chain(866,84,114)
	if not i.last: _cut(836,207-90*smoothstep(.79,1.,i.door),447,0,31,95)
	preload("res://scripts/count/records.gd").fittings(self,i)
	if not i.last and not i.game.second.has("keyring"): _keys()
	_cut(1309,265,336,0,33,35)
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
	if i.last: i.last.plates(self)
	_knocks()

func _line_to_winch(x: int,run: float) -> void:
	var d := x-987 if x<1100 else x-1311
	for y in 2: draw_line(Vector2(x,124+y),Vector2(x-d,122+y),BRASS if y==0 else INK)
	for j in 6:
		var u := Vector2.from_angle(j*TAU/6+run*12)*9
		draw_line(Vector2(x,126),Vector2(x+u.x,126+u.y).round(),BRASS)

func _keys() -> void:
	var point := Vector2(988,298).lerp(Vector2(960,288),smoothstep(.24,.93,i.pull))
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
	var moving := t if i.effects and not i.game.hud.prefs.values[4] else 0.
	works.hall(self,i)
	SEAL.linen(self,i)
	for j in 7:
		var x: int = [236,288,363,421,485,544,721][j]
		var y: int = [793,795,793,788,782,785,797][j]
		var which := (j*7)%4
		for yy in range(0,78,6):
			var sway := sin(moving*2+yy*.052+x)*1.8+15*draft
			_cut(x+yy*.012*sway,y+yy-roundf(draft*yy*.08),which*52,48+yy,52,6)
	if view.x<770:
		if not i.last and not i.has("cudgel"):
			_fire(Vector2(395,912),37,.4)
			_cut(376,898,535,118,39,18)
			_spark(390,906,HONEY,1 if sin(t*2)<.84 else 3)
		if not i.has("vial") and not (i.action=="vial" and i.phase>=i.phase_total*.54):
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
		_detail(1070,677,0,0,64,241)
	_detail(1321,639,64,0,283,145,Color(.94,.98,1,.85))
	_fire(Vector2(1880,856),70,.27)
	works.checkpoint(self,i)

func _witness() -> void:
	SEAL.press(self,i)

func _mara() -> void:
	SEAL.mara(self,i)

func _boot(body) -> void:
	var pt: Vector2 = body.position.round()
	if not body.is_on_floor(): return
	_box(pt.x-12,pt.y-2,24,3,Color("05081570"))
	_box(pt.x-9,pt.y-1,18,2,Color("050815bc"))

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
	if i.effects and not i.game.hud.prefs.values[4]:
		var slip := roundi(view.x*.027)
		for x in [675,694,954,1267,1510,1760]:
			var tint := Color(.29,.35,.47,.52)
			_chain(x-slip,view.y-6,34+x%60,false,0,tint,front)
	if patrol:
		_fire(lamp,31,.44*lamp_strength,front)
		_fire(lamp,65,.29*lamp_strength,front)
	if view.y>430 and view.x<1200:
		_detail(1070,677,0,0,64,241,Color(.66,.71,.81,pier_fade),front)
