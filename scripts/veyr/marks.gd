extends RefCounted
# These presentation counters observe the authoritative pose, transactions and contact.
# They never write to the actor, replay sound or determine a hit.
const BITE := preload("res://assets/veyr/motion/bite.png")
const ACTING := preload("res://assets/veyr/motion/acting.png")
const STANCES := preload("res://assets/veyr/motion/stances.png")
const DISTRICT := ["intake","office","ropewalk","cistern","lift","yard","archive"]
var strikes := []
var chamber := ""
var steps := 0
var cancels := 0
var amber := 0.
var flask_hand := Vector2.ZERO
var heel := 0
var impact := false
var last_fall := 0
var last_cue := -1
var beat := -1
var gesture := -1
var prop := Vector2.ZERO
var gear_face := 1
var pivot := -1
var prior_face := 0
var distance_x := 0.
var previous_health := 0
var hard_hit := false
var blocked := false
var running := false
var listening := -1

static func stance(node: CanvasItem, idx: int, offset:=Vector2.ZERO, ink:=Color.WHITE) -> void:
	var anchor := Vector2(72,48) if idx<8 else Vector2(42,88)
	node.draw_texture_rect_region(STANCES,Rect2(offset-anchor,Vector2(144,96)),Rect2(idx%9*144,floori(idx/9.)*96,144,96),ink)

func posture(p, g) -> void:
	# Visual lag only. Never seek another rig frame or alter contact positions.
	var dx: float = p.position.x-distance_x
	blocked = p.rolling>0 and not p.low_slide and p.roll_tick>1 and p.roll_tick<19 and p.is_on_floor() and absf(dx)<.2
	if p.hurt>0 and p.health < previous_health:
		hard_hit = previous_health-p.health>=15
	elif p.hurt<=0: hard_hit = false
	if pivot>=0: pivot = pivot+1 if pivot<5 else -1
	if p.art.clip not in ["walk","step","run","brake","idle"] or absf(dx)>8: pivot = -1
	elif prior_face!=0 and prior_face!=p.facing:
		pivot = 0
		running = absf(dx)>1.7 or p.art.clip=="run"
	previous_health = p.health
	prior_face = p.facing
	distance_x = p.position.x
	listening = -1
	if p.art.clip=="idle" and g.intake and not g.intake.has("keys") and is_instance_valid(g.intake.watch):
		var guard = g.intake.watch
		if guard.state=="lock": listening = 6 if guard.timer>guard.duration*.68 else 7

func lead_head(a, part: Dictionary, dest: Rect2) -> bool:
	if part.slot=="head" and a.kit.selected[0] in [0,3] and (pivot>=0 or listening>=0):
		var at: Vector2 = a.rig.joint(a.pose,"head")
		if pivot>=0: at.x -= [4,3,2,1,0,0][pivot]
		stance(a,pivot if pivot>=0 else listening,at+Vector2(0,dest.position.y-part.at[1]))
		return true
	return false

func offset(piece: String, key: String) -> Vector2:
	if piece in ["boots","legs"]: return Vector2.ZERO
	if blocked: return Vector2(-1,1)
	if hard_hit: return Vector2(-1,2 if piece=="weapon" else 1)
	if pivot>=0:
		var x: int = [-1,-1,-1,0,0,0][pivot]
		if key.contains("belt") or key.contains("cord"): x = 0 if pivot<=1 else -1
		return Vector2(x,[0,1,2,2,1,0][pivot] if running else 0)
	if listening==7 and piece in ["chest","arms"]: return Vector2(1,0)
	return Vector2.ZERO

static func contact(node: CanvasItem, number: int, at: Vector2, frame: int, side:=1, alpha:=1.) -> void:
	if frame < 0 or frame > 5: return
	var n := (number-1)*6 + frame
	node.draw_set_transform(at.round(),0,Vector2(side,1))
	node.draw_texture_rect_region(BITE,Rect2(-32,-36,64,48),Rect2(n%12*64,floori(n/12.)*48,64,48),Color(1,1,1,alpha))
	node.draw_set_transform(Vector2.ZERO)

static func acting(node: CanvasItem, group: int, at: Vector2, index: int) -> void:
	node.draw_texture_rect_region(ACTING,Rect2(at.round()-Vector2(32,32),Vector2(64,64)),Rect2(index*64,group*64,64,64))

func mark(id: int, pos: Vector2, side:=1) -> void:
	if strikes.size() >= 17: strikes.pop_front()
	strikes.append([id,pos,side,0])

func tick(fx) -> void:
	var g = fx.game
	var p = g.hero
	if not g.physical or not g.current in DISTRICT:
		strikes.clear()
		chamber = ""
		return
	if chamber != g.current:
		strikes.clear()
		chamber = g.current
		steps = g.foley.steps
		cancels = p.drink_cancels
		amber = p.amber
		last_fall = p.fall.event_count
		gesture = -1
		last_cue = Engine.get_physics_frames()-1
		impact = false
		prior_face = 0
		pivot = -1
	posture(p,g)
	for j in range(strikes.size()-1,-1,-1):
		var hit: Array = strikes[j]
		hit[3] += 1
		if hit[3] >= (34 if hit[0]==2 else 14): strikes.remove_at(j)
	if g.foley.steps != steps and p.is_on_floor() and fx.options.dust:
		var support: String = p.art.rig.support
		if support.is_empty(): support = "front"
		var bare: bool = p.barefoot()
		if bare: support = "rear" if support=="front" else "front"
		var foot: Vector2 = p.art.rig.joint(p.art.pose,support+"_foot")
		mark(1 if bare else 2,p.position+Vector2(foot.x*p.facing,0),p.facing)
	steps = g.foley.steps
	if p.rolling>0 and p.is_on_floor() and fx.options.dust:
		if heel==0:
			mark(8 if p.low_slide else 7,p.position+Vector2(-6*p.roll_heading,0),p.roll_heading)
		heel = (heel+1)%6
	else: heel = 0
	if p.art.clip=="drink":
		var hand: Vector2 = p.art.rig.joint(p.art.pose,"off_grip")
		flask_hand = p.position+Vector2(hand.x*p.facing,hand.y)
	if p.amber > amber and p.consumed and fx.options.spark: mark(9,flask_hand)
	amber = p.amber
	if p.drink_cancels > cancels and fx.options.spark: mark(10,flask_hand,p.facing)
	cancels = p.drink_cancels
	if p.fall.event_count > last_fall and fx.options.dust: mark(16,p.position)
	last_fall = p.fall.event_count
	if g.intake:
		if g.intake.impact and not impact and p.art.kit.selected[5] == 6:
			var edge: PackedVector2Array = p.edge()
			var contact_y := clampf(edge[1].y,871,919) if edge.size()==2 else 897.
			mark(4,Vector2(620-8*p.facing,contact_y),p.facing)
		impact = g.intake.impact
	if gesture>=0:
		beat += 1
		if beat>=28 or p.art.clip not in ["idle","brake","step","interact"] or p.position.distance_to(prop)>59: gesture = -1
	if g.second and not g.second.cue_log.is_empty():
		var cues: Array = g.second.cue_log
		for index in range(cues.size()-1,maxi(-1,cues.size()-6),-1):
			var row: Array = cues[index]
			if row[1]<=last_cue: break
			var order := -1
			var anchor := Vector2.ZERO
			match chamber+"/"+str(row[0]):
				"office/paper":
					order = 0
					anchor = Vector2(320,265)
				"cistern/sluice_flow":
					order = 1
					anchor = Vector2(900,307)
				"yard/gate","lift/gate":
					order = 2
					anchor = Vector2(586 if chamber=="yard" else 65,265)
				"intake/lock":
					if g.second.has("hatch") and p.position.y < 340:
						order = 2
						anchor = Vector2(902,267)
				"archive/pipe":
					order = 3
					anchor = Vector2(459,245)
			if order<0: continue
			gesture = order
			beat = 0
			prop = anchor
			gear_face = 1 if anchor.x>=p.position.x else -1
			break
		last_cue = Engine.get_physics_frames()

func draw(node) -> void:
	if chamber != node.game.current: return
	var intake = node.game.intake
	if intake and intake.action in ["pass","vial"] and intake.phase>=.54*intake.phase_total:
		var actor = node.game.hero
		var local: Vector2 = actor.art.rig.joint(actor.art.pose,"main_grip")
		var hand: Vector2 = actor.position+Vector2(local.x*actor.facing,local.y)
		var origin := Vector2(500,910) if intake.action=="vial" else Vector2(intake.pass_pos.x,908)
		var t := smoothstep(.54,.83,intake.phase/intake.phase_total)
		var i := 0 if intake.action=="vial" else 4
		acting(node,7,origin.lerp(hand,t),i+roundi(3*t))
	if gesture>=0 and beat>=0 and beat<28:
		var actor = node.game.hero
		var grip: Vector2 = actor.art.rig.joint(actor.art.pose,"main_grip")
		var hand: Vector2 = actor.position+Vector2(grip.x*actor.facing,grip.y)
		var dest: Vector2 = prop - Vector2([8,9,11,16][gesture]*gear_face,[-6,0,-3,-3][gesture])
		var t := smoothstep(0,4,beat)*(1-smoothstep(21,27,beat))
		# Keep the wrist within one forearm when activated from the edge of the prompt.
		var reach := hand+(dest-hand).limit_length(20)*t
		var wrist := reach+Vector2(-4*gear_face,3)
		var length := ceili(hand.distance_to(wrist)/3)
		for k in length:
			acting(node,8,hand.lerp(wrist,float(k)/length),k%2)
		node.draw_set_transform(reach.round(),0,Vector2(gear_face,1))
		acting(node,gesture,Vector2.ZERO,mini(7,floori(beat/3.5)))
		node.draw_set_transform(Vector2.ZERO)
	if not node.enabled or node.game.clean_view or node.game.hud.prefs.values[4]: return
	for hit in strikes:
		var cel := floori(hit[3]/(5.67 if hit[0]==2 else 2.34))
		contact(node,hit[0],hit[1],cel,hit[2],1.0-cel*.09)
