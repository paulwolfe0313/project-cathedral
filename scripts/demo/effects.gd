extends "res://assets/paint.gd"
var game
var sparks: Array = []
var shots: Array = []
var traps: Array = []
var numbers: Array = []

var commit_gap := 0.0
var geometry := false
var enabled := true
var options := {"spark":true,"armor":true,"blood":true,"dust":true,"debris":true,
	"reaction":true,"knockback":true,"trail":true,"stop":true,"magic":true,"projectile":true,"death":true,"shake":true}
const TINT := {"armor":"f6e7af","blood":"a63838","dust":"877467","debris":"b79372",
	"magic":"88e8e8","projectile":"ffae50","death":"a67555"}

func emit(effect: String,at: Vector2,side: int) -> void:
	if not enabled or game.clean_view or not options[effect]:
		return
	var count := 8 if effect in ["death","debris"] else 4
	for i in count:
		var velocity := Vector2(side*randf_range(-17,76),-randf_range(30,96))
		sparks.append([at,velocity,.32 if count==8 else .19,Color(TINT[effect])])

func burst(p: Vector2,c: Color) -> void:
	if not enabled or game.clean_view or not options.spark:
		return
	for i in 8:
		sparks.append([p,Vector2.from_angle(TAU*i/8)*randf_range(48,158),0.32,c])

func impact(p: Vector2, color: Color, amount: int) -> void:
	if not game.clean_view:
		burst(p,color)
		numbers.append([p,amount,0.58,color])
	game.freeze = 0.045 if options.stop else 0.0
	game.shake = 0.0 if game.clean_view or not enabled or not options.shake else 0.13

func arrow(at: Vector2,target: Vector2,damage: int,kind: String="arrow") -> void:
	var speed := 184.0 if kind in ["chime","star"] else 274.0
	shots.append([at,(target-at).normalized()*speed,damage,kind,3.3])

func wave(at: Vector2,face: int,amount: int) -> void:
	shots.append([at-Vector2(0,5),Vector2(face*225,0),amount,"wave",.62])

func trap(kind:String,x:float,delay:float,life:float,damage:int) -> void:
	traps.append({"kind":kind,"x":x,"delay":delay,"life":life,"damage":damage,"landed":false})

func cut(area: Rect2) -> void:
	if game.current=="weir" and not game.room.drained and area.has_point(Vector2(520,game.room.ground-42)):
		game.room.drained = true
		game.room.props.queue_redraw()
		game.say("Pier drained   /   Lure a charge here")
		burst(Vector2(520,game.room.ground-42),Color("96ffee"))
	for t in traps.duplicate():
		if t.kind=="wick" and area.has_point(Vector2(t.x,game.room.ground-10)):
			traps.erase(t)
			burst(Vector2(t.x,game.room.ground-10),Color("ffd671"))

func _physics_process(dt: float) -> void:
	queue_redraw()
	if not game.playing():
		return
	commit_gap -= dt
	for s in sparks.duplicate():
		s[0] += s[1]*dt
		s[1].y += 310*dt
		s[2] -= dt
		if s[2]<=0:
			sparks.erase(s)
	for n in numbers.duplicate():
		n[0].y -= dt*57
		n[2] -= dt
		if n[2]<=0:
			numbers.erase(n)
	for a in shots.duplicate():
		var last: Vector2 = a[0]
		a[0] += a[1]*dt
		a[4] -= dt
		var wall := not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(last,a[0],1)).is_empty()
		if wall or a[4]<=0:
			emit("projectile",last,1)
			shots.erase(a)
		elif game.hero.struck_by_bolt(a[0]):
			emit("magic" if a[3] in ["chime","star"] else "projectile",a[0],1)
			game.hero.hit(a[2],int(signf(a[1].x)))
			shots.erase(a)
		elif not Rect2(Vector2.ZERO,game.room.dim).has_point(a[0]) or a[0].y>game.room.ground:
			shots.erase(a)
	for t in traps.duplicate():
		t.delay -= dt
		if t.delay>0:
			continue
		t.life -= dt
		var height := 19 if t.kind!="eruption" else 94
		if not t.landed and game.hero.invulnerable<=0 and game.hero.receives(Rect2(t.x-24,game.room.ground-height,48,height+1)):
			t.landed = true
			game.hero.hit(t.damage,1 if game.hero.position.x>=t.x else -1)
		if t.life<=0:
			traps.erase(t)

func _draw() -> void:
	var p = game.hero
	var base: Vector2 = p.position-Vector2(0,23)
	if p.charge>0 and not game.clean_view:
		glow(base,44,44,Color(1,0.69,0.17,p.charge))
		draw_arc(base,31,-PI/2,-PI/2+TAU*p.charge/0.77,32,Color("ffd981"),2)
	for a in shots:
		var v: Vector2 = a[1].normalized()
		match a[3]:
			"chime","star","needle":
				glow(a[0],15,15,Color("70faff94"))
				line(a[0],a[0]-v*11,Color("c3fbff"),2)
				if a[3]=="chime": draw_arc(a[0],7,v.angle()-1.5,v.angle()+1.5,14,Color("affffe"),2)
			"wave":
				for i in 4:
					var pos: Vector2 = a[0]-v*6*i
					line(pos+Vector2(0,5),pos-Vector2(v.x*3,12-i*3),Color("ffc076"),3)
			_:
				line(a[0],a[0]-v*23,Color("9f412c"),3)
				line(a[0],a[0]-v*16,Color("ffdea0"),1)
				if a[3]=="fire": glow(a[0],17,13,Color("ff6000fa"))
	for t in traps:
		var x: float = t.x
		var y: float = game.room.ground
		var col := Color("70ebef") if t.kind in ["eruption","curse"] else Color("ff7627")
		glow(Vector2(x,y-4),48,32,Color(col,0.58))
		box(x-24,y-3,48,3,col)
		if t.delay>0:
			draw_arc(Vector2(x,y),24+15*t.delay,PI,TAU,24,col)
			if t.kind=="eruption":
				for i in 2:
					var r: float = 44*fmod(t.delay+i*0.5,1.0)
					draw_arc(Vector2(x,y+4),r,0,PI,22,col)
					line(Vector2(x,y+9),Vector2(x+(i*2-1)*18,y+37),Color(col,0.6),3)
		else:
			for i in 7:
				var left := x-24+i*7
				var h := (94.0 if t.kind=="eruption" else 18.0)*(0.73+0.27*sin(t.life*12+i))
				poly([left,y,left+6,y-h,left+7,y],col)
				box(left+3,y-h*0.42,2,h*0.42,Color("fffbc7"))
	if game.clean_view:
		return
	for s in sparks:
		line(s[0],s[0]-s[1]*0.036,s[3],1.6)
	if not game.settings[1]:
		return
	for n in numbers:
		draw_string(ThemeDB.fallback_font,n[0],str(n[1]),0,-1,13,n[3])
