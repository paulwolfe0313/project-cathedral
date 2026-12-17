extends "res://assets/paint.gd"
var game
var sparks: Array = []
var shots: Array = []
var traps: Array = []
var numbers: Array = []

func burst(p: Vector2,c: Color) -> void:
	for i in 14:
		sparks.append([p,Vector2.from_angle(TAU*i/14)*randf_range(48,158),0.32,c])

func impact(p: Vector2, color: Color, amount: int) -> void:
	burst(p,color)
	numbers.append([p,amount,0.58,color])
	game.freeze = 0.045
	game.shake = 0.13

func arrow(at: Vector2,target: Vector2,damage: int) -> void:
	shots.append([at,(target-at).normalized()*274,damage])

func trap(kind:String,x:float,delay:float,life:float,damage:int) -> void:
	traps.append({"kind":kind,"x":x,"delay":delay,"life":life,"damage":damage})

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
		a[0] += a[1]*dt
		if game.hero.hurtbox().grow(3).has_point(a[0]):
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
		if Rect2(t.x-24,game.room.ground-height,48,height+1).intersects(game.hero.hurtbox()):
			game.hero.hit(t.damage,1 if game.hero.position.x>=t.x else -1)
		if t.life<=0:
			traps.erase(t)

func _draw() -> void:
	var p = game.hero
	var base: Vector2 = p.position-Vector2(0,23)
	if p.charge>0:
		glow(base,44,44,Color(1,0.69,0.17,p.charge))
		draw_arc(base,31,-PI/2,-PI/2+TAU*p.charge/0.77,32,Color("ffd981"),2)
	if p.swing_time>0:
		var t: float = 1-p.swing_time/p.swing_total
		draw_set_transform(base,0,Vector2(p.facing,1))
		var end: float = p.swing_angle()
		var dir := -1.0 if p.combo==2 else 1.0
		for i in 8:
			var col := Color("ffb33f") if p.heavy else Color("ceffff")
			col.a = (1-i/8.0)*sin(t*PI)
			draw_arc(Vector2.ZERO,p.reach-i*1.5+(12 if p.heavy else 0),end+dir*(-1.83+i*0.19),end,24,col,1.6)
		draw_set_transform(Vector2.ZERO)
	for a in shots:
		var v: Vector2 = a[1].normalized()
		line(a[0],a[0]-v*23,Color("9f412c"),3)
		line(a[0],a[0]-v*16,Color("ffdea0"),1)
		glow(a[0],11,11,Color("ff7600a3"))
	for t in traps:
		var x: float = t.x
		var y: float = game.room.ground
		var col := Color("70ebef") if t.kind=="eruption" else Color("ff7627")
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
	for s in sparks:
		line(s[0],s[0]-s[1]*0.036,s[3],1.6)
	if not game.settings[1]:
		return
	for n in numbers:
		draw_string(ThemeDB.fallback_font,n[0],str(n[1]),0,-1,13,n[3])
