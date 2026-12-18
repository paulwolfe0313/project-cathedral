extends "res://assets/paint.gd"
const Trace := preload("trajectory.gd")
var stuck := []
var wake := PackedVector2Array()
var game
var sparks: Array = []
var shots: Array = []
var traps: Array = []
var numbers: Array = []

var commit_gap := 0.0
var geometry := false
var enabled := true
var options := {"break":true,"critical":true,"spark":true,"armor":true,"blood":true,"dust":true,"debris":true,
	"reaction":true,"knockback":true,"trail":true,"stop":true,"magic":true,"projectile":true,"death":true,"shake":true}
const TINT := {"break":"ffc960","critical":"ffffcb","armor":"f6e7af","blood":"a63838","dust":"877467","debris":"b79372",
	"magic":"88e8e8","projectile":"ffae50","death":"a67555"}

func emit(effect: String,at: Vector2,side: int) -> void:
	if not enabled or game.clean_view or not options[effect]:
		return
	var count := 13 if effect in ["break","critical"] else 8 if effect in ["death","debris"] else 4
	for i in count:
		var velocity := Vector2(side*randf_range(-17,76),-randf_range(30,96))
		sparks.append([at,velocity,.32 if count==8 else .19,Color(TINT[effect])])

func burst(p: Vector2,c: Color) -> void:
	if not enabled or game.clean_view or not options.spark:
		return
	for i in 8:
		sparks.append([p,Vector2.from_angle(TAU*i/8)*randf_range(48,158),0.32,c])

func impact(p: Vector2, color: Color, amount: int,weight:=0) -> void:
	if not game.clean_view:
		burst(p,color)
		if game.settings[1]: numbers.append([p,amount,0.58,color])
	game.freeze = [0.035,0.065,0.085][weight] if options.stop else 0.0
	game.shake = 0.0 if game.clean_view or not enabled or not options.shake else .09+.025*weight

func launch(at: Vector2,speed: Vector2,damage: int,kind: String,friendly:=false,life:=3.3) -> void:
	shots.append([at,speed,damage,kind,life,friendly])
	if kind in ["arrow","fire"]: game.sound.one("flight",at)

func surface(hit: Dictionary,kind: String,direction: Vector2) -> void:
	var magic := kind in ["chime","star","needle","spell"]
	var material: String = hit.surface
	var point: Vector2 = hit.at
	var side := -1 if direction.x>0 else 1
	emit("magic" if magic else ("armor" if material=="metal" else "dust"),point,side)
	if material=="wood" and kind in ["arrow","bolt","fire"]:
		var body = hit.body
		if body:
			stuck.append([weakref(body),body.to_local(point),direction.normalized(),2.7])
	if hit.body and hit.body.has_method("absorb"):
		hit.body.absorb(kind)

func advance(a: Array,dt: float) -> bool:
	if a[4]<=0: return false
	var from: Vector2 = a[0]
	var to: Vector2 = from+a[1]*minf(dt,a[4])
	var ally: bool = a.size()>5 and a[5]
	var hit := Trace.first(game,from,to,ally)
	a[4] -= dt
	a[0] = hit.get("at",to)
	if hit.is_empty():
		return a[4]>0 and Rect2(Vector2.ZERO,game.room.dim).has_point(to)
	a[4] = 0.0 # Consume before dispatch so a repeated callback cannot replay the collision.
	var point := to_global(hit.at)
	var speed: float = a[1].length()
	if hit.has("actor"):
		emit("magic" if a[3] in ["chime","star","needle"] else "projectile",hit.at,1)
		if ally:
			var prior: int = hit.actor.hp
			hit.actor.receive(a[2],1)
			if hit.actor.hp<prior:
				game.foley.impact(a[3],game.foley.armor_of(hit.actor),point,prior-hit.actor.hp,speed)
		else:
			game.hero.hit(a[2],int(signf(a[1].x)),a[3],point,speed)
	else:
		surface(hit,a[3],a[1])
		game.foley.impact(a[3],hit.surface,point,0,speed)
		if game.room.world: game.room.world.ripple(hit.at,.8,true)
	return false

func arrow(at: Vector2,target: Vector2,damage: int,kind: String="arrow") -> void:
	var speed := 184.0 if kind in ["chime","star"] else 274.0
	launch(at,(target-at).normalized()*speed,damage,kind)

func wave(at: Vector2,face: int,amount: int) -> void:
	shots.append([at-Vector2(0,5),Vector2(face*225,0),amount,"wave",.62])

func trap(kind:String,x:float,delay:float,life:float,damage:int) -> void:
	traps.append({"kind":kind,"x":x,"delay":delay,"life":life,"damage":damage,"landed":false})

func cut(area: Rect2) -> void:
	if game.current=="weir" and not game.room.drained and Trace.clear(game.room,game.hero.position-Vector2(0,25),Vector2(520,game.room.ground-42)) and area.has_point(Vector2(520,game.room.ground-42)):
		game.room.drained = true
		game.room.props.queue_redraw()
		game.say("Pier drained   /   Lure a charge here")
		burst(Vector2(520,game.room.ground-42),Color("96ffee"))
	for i in range(traps.size()-1,-1,-1):
		var t: Dictionary = traps[i]
		if t.kind=="wick" and area.has_point(Vector2(t.x,game.room.ground-10)) and Trace.clear(game.room,game.hero.position-Vector2(0,24),Vector2(t.x,game.room.ground-10)):
			traps.remove_at(i)
			burst(Vector2(t.x,game.room.ground-10),Color("ffd671"))

func _physics_process(dt: float) -> void:
	if not game.playing(): return
	queue_redraw()
	if enabled and options.trail and not game.clean_view and game.gear.weapon not in ["","cudgel"] and game.hero.active_contact():
		var edge: PackedVector2Array = game.hero.edge()
		if edge.size()==2:
			wake.append(edge[1])
			if wake.size()>5: wake.remove_at(0)
	elif not wake.is_empty():
		wake.remove_at(0)
	commit_gap -= dt
	for i in range(sparks.size()-1,-1,-1):
		var s: Array = sparks[i]
		s[0] += s[1]*dt
		s[1].y += 310*dt
		s[2] -= dt
		if s[2]<=0:
			sparks.remove_at(i)
	for i in range(numbers.size()-1,-1,-1):
		var n: Array = numbers[i]
		n[0].y -= dt*57
		n[2] -= dt
		if n[2]<=0:
			numbers.remove_at(i)
	for i in range(shots.size()-1,-1,-1):
		if not advance(shots[i],dt): shots.remove_at(i)
	for i in range(stuck.size()-1,-1,-1):
		stuck[i][3] -= dt
		if not stuck[i][0].get_ref() or stuck[i][3]<=0: stuck.remove_at(i)
	for i in range(traps.size()-1,-1,-1):
		var t: Dictionary = traps[i]
		t.delay -= dt
		if t.delay>0:
			continue
		if t.delay+dt>0 and game.room.world:
			if t.kind=="eruption": game.room.world.ripple(Vector2(t.x,game.room.ground),2.1,true)
			else: game.sound.one("wax",Vector2(t.x,game.room.ground),-3,1,.26)
		t.life -= dt
		var height := 19 if t.kind!="eruption" else 94
		if not t.landed and game.hero.invulnerable<=0 and game.hero.receives(Rect2(t.x-24,game.room.ground-height,48,height+1)):
			t.landed = true
			game.hero.hit(t.damage,1 if game.hero.position.x>=t.x else -1,t.kind)
		if t.life<=0:
			traps.remove_at(i)

func _draw() -> void:
	var p = game.hero
	if geometry and game.physical:
		_footprints(p)
	var base: Vector2 = p.position-Vector2(0,23)
	if p.charge>0 and not game.clean_view:
		glow(base,44,44,Color(1,0.69,0.17,p.charge))
		draw_arc(base,31,-PI/2,-PI/2+TAU*p.charge/0.77,32,Color("ffd981"),2)
	if options.trail and not game.clean_view:
		for i in range(1,wake.size()):
			line(wake[i-1],wake[i],Color(1,.88,.63,.10*i),1)
	for bolt in stuck:
		var parent = bolt[0].get_ref()
		if parent:
			var end: Vector2 = parent.to_global(bolt[1])
			line(end,end-bolt[2]*16,Color("cc9956"))
			line(end-bolt[2]*14,end-bolt[2]*17,Color("e7d0ac"),2)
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

func _footprints(p) -> void:
	var cyan := Color("6aeefc")
	var amber := Color("ffbc69")
	var center: Vector2 = p.position
	var target := "—"
	for f in game.foes:
		if not p.Footing.solid(f): continue
		draw_rect(f.body_area(),amber if f.massive() else cyan,false)
		if p.crossing==f: target = f.kind
		if f.state=="strike" and f.motion.active and f.move not in f.SHOTS and f.move not in f.SPELLS:
			var v: PackedVector2Array = f.attack_edge()
			line(v[0],v[1],Color("ff4f4fab"),f.contact_radius()*2)
	draw_rect(p.Footing.bounds(center,p.Footing.PLAYER),cyan,false)
	if p.rolling>0: draw_rect(p.Footing.bounds(p.roll_exit,p.Footing.PLAYER),amber,false)
	var protected_ticks := ceili(maxf(p.invulnerable-.00001,0)*60)
	var label := "%d protected  •  roll %d  •  %s  %s" % [protected_ticks,p.roll_tick,target,p.body_stop]
	draw_rect(Rect2(center-Vector2(101,92),Vector2(210,15)),Color("110e1be0"))
	draw_string(ThemeDB.fallback_font,center-Vector2(99,81),label,0,208,10,cyan)
