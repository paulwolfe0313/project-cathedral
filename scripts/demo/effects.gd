extends "res://assets/paint.gd"
const Trace := preload("trajectory.gd")
var stuck := []
var wake := PackedVector2Array()
var game
var sparks: Array = []
var shots: Array = []
var traps: Array = []
var numbers: Array = []
var contact_art := preload("res://scripts/veyr/marks.gd").new()

const HIT_ART := preload("res://assets/effects/last/contact.png")
const IVORY := preload("res://scripts/impact/ivory.gdshader")
const MARKS := ["linen","cheek","ash","iron","plate","trace","brace","buckle","injury","blood","grit","shield"]
var streaks := []
var highlights := {}
var confirmation := {}

func _accent(kind: String,at: Vector2,side: int) -> void:
	if not enabled or game.clean_view or not at.is_finite(): return
	streaks.append([MARKS.find(kind),at.round(),side,0,Engine.get_physics_frames()])
	queue_redraw()

func _flash(foe,amount: float) -> void:
	if not enabled or game.clean_view or not options.reaction: return
	var piece: CanvasItem = foe.figure if foe.has_meta("turnkey") else foe.art
	if not is_instance_valid(piece): return
	var id := piece.get_instance_id()
	if not highlights.has(id):
		var tint := ShaderMaterial.new()
		tint.shader = IVORY
		if not foe.has_meta("turnkey") and foe.motion and "data" in foe.motion:
			tint.set_shader_parameter("atlas",foe.motion.data.texture.get_size())
		highlights[id] = [weakref(piece),piece.material,tint,0,amount,Engine.get_physics_frames()]
		piece.material = tint
	var row: Array = highlights[id]
	row[4] = maxf(row[4],amount)
	row[2].set_shader_parameter("amount",row[4])

func _age_marks() -> void:
	if game.mode!="play": return
	# Independent of hit stop. The bright exposure occupies two physics
	# intervals even with a single rendered sample at 30 FPS.
	var now := Engine.get_physics_frames()
	for id in highlights.keys():
		var row: Array = highlights[id]
		if row[5]==now: continue
		var piece = row[0].get_ref()
		row[3] += 1
		if row[3]>=5 or not piece or not enabled or not options.reaction:
			if piece and piece.material==row[2]: piece.material = row[1]
			highlights.erase(id)
		else:
			row[2].set_shader_parameter("amount",row[4]*[1.,1.,.69,.34,.14][row[3]])
	for i in range(streaks.size()-1,-1,-1):
		var row: Array = streaks[i]
		if row[4]==now: continue
		row[3] += 1
		if row[3]>=12: streaks.remove_at(i)
		queue_redraw()

func _contact_art() -> void:
	if game.clean_view or not enabled: return
	for row in streaks:
		var cel: int = [0,1,2,3,3,4,4,4,5,5,5,5][row[3]]
		draw_set_transform(row[1],0,Vector2(row[2],1))
		draw_texture_rect_region(HIT_ART,Rect2(-10,-10,20,20),Rect2(cel*20,row[0]*20,20,20))
	if not streaks.is_empty(): draw_set_transform(Vector2.ZERO)

func _stop(at: Vector2,amount: int,weight: int,hurt: bool) -> void:
	if not game.clean_view and game.settings[1]:
		numbers.append([at,amount,.58,Color("ff8463") if hurt else Color("ffda96")])
	if options.stop:
		game.freeze = maxf(game.freeze,[.033,.05,.059][weight])
	if weight>0 and enabled and options.shake and game.settings[0] and not game.clean_view:
		game.shake = maxf(game.shake,.08+.02*weight)

func clatter(hit: Dictionary,side: int) -> void:
	if options.spark: _accent("iron" if hit.surface=="metal" else "grit",hit.at,-side)
	if hit.body and hit.body.has_method("absorb"): hit.body.absorb("blade")

func wounded(at: Vector2,amount: int,side: int) -> void:
	if options.reaction: _accent("injury",at,side)
	_stop(at,amount,int(amount>=25),true)

func confirm(foe,amount: int,outcome: String,at: Vector2) -> void:
	if not at.is_finite(): at = foe.position-Vector2(0,foe.size_px.y*.61)
	var side := 1 if foe.position.x>game.hero.position.x else -1
	var strong: bool = game.hero.heavy
	var hard: bool = foe.kind in ["guardian","halberdier","pell","sentinel","rusk"]
	var kind := "ash" if game.gear.weapon=="cudgel" else "linen"
	if at.y<foe.position.y-foe.size_px.y*.70: kind = "cheek"
	if hard: kind = "iron" if game.gear.weapon in ["","cudgel"] else "plate"
	if foe.kind in ["sister","wraith"]: kind = "trace"
	match outcome:
		"resist": kind = "brace"
		"block": kind = "shield"
		"break","critical": kind = "buckle"
	confirmation = {"at":at,"outcome":outcome,"material":kind,"amount":amount,"target":foe.get_instance_id(),"tick":Engine.get_physics_frames()}
	var dim: bool = game.hud.prefs.values[4]
	if outcome!="block":
		_flash(foe,.25 if dim or outcome=="resist" else .95)
	if (options.armor if hard else options.spark) or (kind=="buckle" and options["break"]):
		_accent(kind,at,side)
	if options.blood and strong and not hard and kind in ["ash","cheek"]:
		_accent("blood",at,side)
	_stop(at,amount,2 if outcome=="critical" else int(strong or outcome=="break"),false)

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
	if effect=="armor" and game.physical and game.current in contact_art.DISTRICT and game.hero.art.kit.selected[5]==6:
		contact_art.mark(5,at,side)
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
	if kind=="blade" and material=="metal" and game.physical and game.current in contact_art.DISTRICT and options.spark:
		contact_art.mark(6,point,side)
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
	_age_marks()
	if not game.playing(): return
	contact_art.tick(self)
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
	if game.physical:
		contact_art.draw(self)
		_contact_art()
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
