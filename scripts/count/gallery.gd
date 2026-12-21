extends Node2D
# Room plates use a common perspective and anchors. The run-time layers below
# follow the real car, crew, eyes of the locks and dust screen position.
const ART := "res://assets/environment/count/"
const RIG = preload("res://assets/environment/count/rig.png")
const CREW = preload("res://assets/environment/count/crew.png")
const TOUCH = preload("res://assets/environment/count/signatures.png")
const RECEIPTS = preload("res://scripts/count/records.gd")
const SCALE = preload("res://assets/environment/count/scales.png")
const WING = preload("res://assets/environment/intake/rigging.png")
const KIT = preload("res://scripts/veyr/aisles.gd")
var works := KIT.new()
var p
var g
var second
var plate: Texture2D
var fore := Node2D.new()
var view := Vector2.ZERO
var effects := true
var reduced := false
var crew_time := 0.0
var released := -1.0
var t := 0.0

func mount(places) -> void:
	p = places
	g = p.g
	second = g.second
	plate = load("res://assets/environment/veyr/foundry.png" if p.zone=="cistern" else ART+p.zone+".png")
	texture_filter = TEXTURE_FILTER_NEAREST
	z_index = -1
	fore.z_index = 7
	fore.draw.connect(_near)
	add_child(fore)
	if second.has("dead"): released = 4.

func _process(dt: float) -> void:
	t = p.clock
	works.update(g,dt)
	if p.zone=="yard":
		if second.intro: crew_time = second.elapsed
		if second.has("dead") and released<0: released = 0
		if released>=0 and g.playing(): released = minf(4.,released+dt)
	view = (-get_canvas_transform().origin).round()
	reduced = g.hud.prefs.values[4]
	effects = not g.clean_view
	fore.queue_redraw()
	queue_redraw()

func _cut(x: float,y: float,u: int,v: int,w: int,h: int,tint:=Color.WHITE,layer: CanvasItem=self) -> void:
	layer.draw_texture_rect_region(RIG,Rect2(roundf(x),roundf(y),w,h),Rect2(u,v,w,h),tint)

func _detail(x: float,y: float,u: int,v: int,w: int,h: int,tint:=Color.WHITE) -> void:
	draw_texture_rect_region(TOUCH,Rect2(roundf(x),roundf(y),w,h),Rect2(u,v,w,h),tint)

func _worn(x: int,y: int,id: int) -> void:
	_detail(x,y-9,id*112,260,112,43,Color(1,1,1,.62))

func _glow(x: float,y: float,r: int,value: float,cold:=false) -> void:
	if not effects: return
	var m := value if reduced else value*(.97+.03*sin(t*8+x))
	draw_texture_rect_region(RIG,Rect2(roundf(x)-r,roundf(y)-r,2*r,2*r),Rect2(766,294,197,197) if cold else Rect2(550,288,210,210),Color(1,1,1,m))

func _chain(x: float,y: float,h: int,bright:=false,shift:=0,layer: CanvasItem=self) -> void:
	while h>0:
		var length := mini(165,h)
		_cut(x-1,y,314 if bright else 322,posmod(shift,6),3,length,Color.WHITE,layer)
		y += length
		h -= length

func _rungs(x: int,y: int,length: int) -> void:
	while length>0:
		var n := mini(154,length)
		_cut(x-14,y,278,0,29,n)
		y += n
		length -= n

func _sign(x: int,y: int,id: int) -> void:
	_cut(x-20,y-48,638+56*id,0,41,48)
	_glow(x,y-16,38,.36)

func _draw() -> void:
	if not p: return
	if p.zone=="ropewalk":
		KIT.rear(self,false,reduced or not effects)
	draw_texture(plate,Vector2.ZERO)
	match p.zone:
		"yard": _yard()
		"office": _office()
		"ropewalk": _walk()
		"cistern": _cistern()
		"lift": _lift()
		"archive": _archive()
	for ladder in g.room.ladders:
		_rungs(ladder[0],ladder[1]-2,ladder[2]-ladder[1]+2)

func _hand(x: int,y: int,alpha: float) -> void:
	draw_texture_rect_region(WING,Rect2(x-7,y-8,15,15),Rect2(450,121,15,15),Color(1,1,1,alpha))

func _office() -> void:
	_detail(28,83,289,6,136,94)
	_detail(267,217,444,60,22,39)
	_detail(596,212,472,56,24,41)
	works.office(self)
	_glow(320,209,88,.48)
	_glow(122,162,61,.36)
	_glow(813,208,62,.46)
	_sign(109,217,3)
	_sign(768,211,2)
	if second.has("bolt"):
		_glow(501,264,44,.32)
		_hand(477,238,.65)
	if second.has("rubbing"):
		_cut(302,239,556,184,34,28)
		_hand(311,214,.45)

func _walk() -> void:
	var x := roundi(p.deck_point.x)
	for offset in [-47,47]:
		_chain(x+offset,65,152)
		_cut(x+offset-18,63,652,210,37,39)
	_cut(x-55,210,333,0,110,39)
	# The ballast hangs in the shaft, clear of the landing and safety ladder.
	var cy := 50+roundi(128*(637.-x)/184.)
	_chain(662,28,cy-28,true,-cy)
	_cut(641,cy,577,0,43,112,Color(.74,.78,.83))
	works.walk(self)
	_detail(166,109,160,0,48,106)
	for idx in 4:
		var y: int = [344,466,592,714][idx]
		_worn(208+idx*5,y,idx%3)
		_detail(216,y-25,212,35,50,20,Color(1.,.88,.72,.6))
		_detail(210,y+26,395+idx*59,132,42,31)
	_detail(71,791,395,132,42,31)
	_worn(83,820,2)
	if view.x<615:
		_sign(242,159,4)
		_glow(165,186,41,.45)
		for j in 5:
			_cut(238+j*8,205+j%2,874,191,14,12,Color(.73,.72,.68,.84))
		if view.y<446:
			var drift := roundi(3*sin(t*.8)) if not reduced else 0
			_chain(528+drift,0,90)
			_cut(483+drift,75,480,0,91,155,Color(.64,.72,.87,.22))
	if view.x>190:
		_glow(1259,165,83,.61)
		_sign(1061,173,1)
		_sign(1235,116,2)
		draw_texture_rect_region(SCALE,Rect2(1117,11,128,96),Rect2(896,0,128,96))
		var open: float = p.stair
		_cut(1059,74+roundi(open*104),353,126,126,149)
		_cut(1113,170+roundi(open*28),738,76,31,45)
		for j in 4: _hand(1247+10*j,196-j%2*26,.35+j*.1)
		_detail(1266,210,212,5,68,22)
		if second.has("dead"): _glow(1300,179,73,.28,true)

func _cistern() -> void:
	works.foundry(self)

func _lift() -> void:
	var y := roundi(p.deck_point.y)
	for x in [441,552]:
		_chain(x,0,y,true,-y)
	_chain(419,0,670-y,false,y)
	_cut(398,613-y,577,0,43,112)
	_cut(430,y-8,333,58,134,46)
	_cut(371,245,738 if y!=300 else 774,76,31,45)
	_cut(502,543,738,76,31,45)
	_glow(395,265,43,.4)
	_glow(514,568,44,.4)
	_glow(623,260,121,.4,true)
	_glow(734,527,88,.38,true)
	works.lift(self)
	_worn(275,600,1)
	_detail(548,544,396,132,46,36)
	_detail(207,208,248,60,22,17)
	_sign(118,188,2)
	_sign(709,492,3)
	if second.has("strips"):
		_cut(167,195,556,185,34,26)
		_hand(212,223,.55)

func _archive() -> void:
	preload("res://scripts/veyr/seal.gd").pipe(self,second)
	_detail(101,185,428,6,142,34)
	works.archive(self)
	_detail(260,157,470,61,22,32)
	_glow(301,225,87,.46)
	_glow(459,242,57,.35)
	if second.has("proof"):
		_cut(295,215,556,185,34,26)
		_hand(275,233,.76)
	if second.pipe>0:
		_glow(459,245,30,.69,true)

func _yard() -> void:
	var rusk = second.rusk
	for idx in 3:
		var frame := 10
		if crew_time<6 and second.intro and not second.replay:
			frame = posmod(floori(crew_time*6.5)+idx*2,8)
		elif second.intro and not second.replay: frame = clampi(8+floori((crew_time-6.-idx*.15)*7),8,10)
		elif second.has("dead"): frame = clampi(14+floori((released-.5-idx*.54)*6),13,17)
		elif rusk and rusk.phase==2: frame = 13
		var target := Vector2(217+idx*57,116)
		draw_texture_rect_region(CREW,Rect2(target,Vector2(64,64)),Rect2((frame%8)*192+idx*64,floori(frame/8.)*64,64,64))
		_chain(261+idx*57,0,159)
	for x in [225,327]:
		_cut(x,165,333,12,108,10,Color(.55,.61,.64))
	works.yard(self)
	for j in 4:
		_detail(94+j*128,301,395+j*59,132,42,29,Color(.64,.72,.85,.57))
	_glow(320,82,91,.23,true)
	_glow(78,175,71,.37)
	_glow(558,175,71,.37)

func _near() -> void:
	if not g: return
	if p.zone=="yard":
		for x in [8,625]:
			_chain(x,-2,164,false,0,fore)
		if second.intro and not second.replay and second.elapsed<1.3 and not reduced:
			var x := 370+roundi(315*smoothstep(.18,1.30,second.elapsed))
			for j in 2: _cut(x+151*j,0,0,0,154,360,Color.WHITE,fore)
	elif not reduced and effects:
		for x in [17,284,632,886,1108]:
			_chain(x-roundi(view.x*.035),view.y-5,36+(x%55),false,0,fore)
