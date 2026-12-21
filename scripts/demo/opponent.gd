extends CharacterBody2D

const Trace := preload("trajectory.gd")
const Footing := preload("footing.gd")
const Art = preload("watch_art.gd")
const Motion = preload("foe_motion.gd")
# HP, speed, view, reach, damage, tell, recovery, brass, poise
const STATS := {
	"watchman":[91,100,221,56,15,.49,.68,0,3.0],
	"sentinel":[54,74,235,52,17,0.49,0.73,14,1.0],
	"archer":[41,67,280,240,14,0.66,1.03,16,1.0],
	"guardian":[124,47,245,81,32,0.89,1.05,32,2.6],
	"penitent":[49,89,165,52,14,0.41,0.73,14,1.2],
	"halberdier":[84,71,230,106,21,0.65,0.86,23,1.8],
	"sister":[56,64,259,220,18,0.76,1.24,26,1.0],
	"hound":[36,127,207,103,13,0.44,0.63,10,1.0],
	"wraith":[59,85,229,184,16,0.68,0.90,21,1.0],
	"antler":[805,94,980,91,42,0.85,0.86,186,8.0],
	"pell":[420,63,900,99,24,0.76,0.94,94,6.0]
}
const TITLES := {"sentinel":"Fallen Sentinel", "archer":"Wick Archer", "guardian":"Hollow Guardian",
	"penitent":"Drowned Penitent","halberdier":"Cathedral Halberdier","sister":"Veiled Sister",
	"hound":"Carrion Hound","wraith":"Bell Wraith","antler":"The Antler Below", "pell":"Pell, Keeper of Wicks"}
var game
var kind: String
var uid: String
var base: Array
var hp: int
var maximum: int
var boss := false
var phase := 1
var face := -1
var patrol: Vector2
var state := "patrol"
var timer := 0.0
var duration := 1.0
var time := 0.0
var blink := 0.0
var poise := 0.0
var decay := 0.0
var cycle := 0
var move := ""
var aim := Vector2.ZERO
var landed := false
var size_px: Vector2
var active := false
var caught := false

# Body footprint, torso and head radii. The two latter shapes follow the cels.
const REGIONS := {
	"watchman":[22,56,11,15,7],
	"sentinel":[19,44,10,13,6], "archer":[16,49,9,14,7], "guardian":[34,77,19,22,11],
	"penitent":[17,46,10,12,6], "halberdier":[20,61,12,15,7], "sister":[18,56,11,16,7],
	"hound":[43,27,15,9,8], "wraith":[17,48,10,13,7],
	"pell":[56,94,28,31,14], "antler":[82,80,39,22,16]
}
const SHOTS := ["arrow","fire","star","chime"]
const SPELLS := ["wax","root","tines","needles","curse","bless","shift","veil"]
const HEAVIES := ["guardian","pell","antler"]
var motion
var home_y: float
var memory := 0.0
var point := 0.0
var cooldown := 0.0
var blessed := 0.0
var gait := 0.0
var guard_break := false
var step_clock := 0.0
var volley := false
var last_tip := Vector2.ZERO
var cadence := 0
var art: Node2D

# A posture break creates a timed opening. Re-entry is locked until the
# defender has had time to stand. Heavy enemies brace late in their tell.
const RESOLVE := {
	"watchman":[3.0,.58,.91,true],
	"sentinel":[1.0,.44,.8,true],"archer":[.8,.51,.84,true],"hound":[.73,.42,.7,false],
	"penitent":[1.22,.44,.87,true],"wraith":[1.55,.63,.72,false],"sister":[1,.4,1.0,true],
	"halberdier":[2.65,.68,.89,true],"guardian":[5.15,.86,1.12,true],
	"pell":[9.2,1.4,1.24,false],"antler":[11.7,1.65,1.32,false]}
var maximum_poise := 1.0
var poise_rate := 1.0
var poise_delay := 1.25
var stagger_span := .7
var break_lock := 0.0
var susceptible := false
var opening := 0.0
var alert_pressure := 0.0
var exposed := 0.0
var rethink := 0.0
var shift_dir := 1
var resistance := .54
var punish_scale := 1.28
var brace_time := .31
var swing_epoch := 0
var sweep_edge := PackedVector2Array()
var impact_point := Vector2.INF
var reaction := ""
var shrug := 0.0

func _drop_contact() -> void:
	swing_epoch += 1
	sweep_edge.clear()
	impact_point = Vector2.INF

func can_critical(p) -> bool:
	if not susceptible or hp<=0 or intangible() or state in ["intro","dormant"] or not p.is_on_floor(): return false
	var dx: float = p.position.x-position.x
	if absf(dx)<17 or absf(dx)>43 or absf(p.position.y-position.y)>12 or dx*p.facing>=0: return false
	var unaware := state in ["idle","turn","patrol","return"] and memory<=0 and dx*face<0
	return (unaware or opening>0) and _clear(p.position-Vector2(0,27),position-Vector2(0,27))

func open_guard(hold: float) -> void:
	opening = 0
	guard_break = true
	velocity.x = 0
	break_lock = maxf(break_lock,hold+1.0)
	change_state("stun",hold)

func braced() -> bool:
	return kind in HEAVIES and (state=="strike" or (state=="tell" and timer<brace_time))

func firing_lane(to: Vector2) -> bool:
	var origin := world_at(motion.tip)
	return _clear(world_at(motion.heart),origin) and _clear(origin,to)

func seek_lane() -> void:
	if rethink<=0:
		shift_dir = 1 if position.x<(patrol.x+patrol.y)*.5 else -1
		rethink = .65
	cooldown = maxf(cooldown,.32)
	change_state("flank",.38)

func setup(session, key: String, row: Array) -> void:
	game = session
	# The existing controller resolves paid actions before incoming checks,
	# independently of child order. Already accepted hits stay committed.
	if session.physical: process_physics_priority = 1
	uid = key
	kind = row[0]
	base = STATS[kind]
	var profile: Array = RESOLVE[kind]
	maximum_poise = profile[0]
	poise_rate = profile[1]
	stagger_span = profile[2]
	susceptible = profile[3]
	poise = maximum_poise
	maximum = base[0]
	hp = maximum
	boss = kind in ["pell","antler"]
	patrol = Vector2(row[2],row[3])
	home_y = float(row[4] if row.size()>4 else game.room.ground)
	position = Vector2(row[1],home_y-.2)
	time = fposmod(float(key.hash()),337.0)*.013
	cadence = key.hash()%67
	point = position.x
	var sizes: Array = REGIONS[kind]
	size_px = Vector2(sizes[0],sizes[1])
	collision_mask = 0 if kind=="wraith" else 5
	collision_layer = 8
	var body := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size_px
	body.shape = rect
	body.position.y = -size_px.y/2
	add_child(body)
	motion = create_motion()
	art = create_art()
	add_child(art)
	z_index = 3
	if kind=="penitent" or (kind=="sister" and game.current=="cell"):
		change_state("dormant",0)
	else:
		_pose()

func create_art() -> Node2D:
	return Art.new()

func create_motion():
	return Motion.new(kind)

func world_at(socket: Vector2) -> Vector2:
	return position+socket*Vector2(face,1)

func body_area() -> Rect2:
	return Rect2(position-Vector2(size_px.x/2,size_px.y),size_px)

func holds_lane() -> bool:
	return not intangible()

func massive() -> bool:
	return kind in HEAVIES and state!="stun"

func intangible() -> bool:
	return (move in ["veil","shift"] and state=="strike") or (state=="dormant" and kind=="sister")

func hurt_regions() -> Array:
	if intangible():
		return []
	var r: Array = REGIONS[kind]
	var chest: Vector2 = world_at(motion.heart)
	var head: Vector2 = world_at(motion.head)
	var boxes := [Rect2(chest,Vector2.ZERO).grow_individual(r[2],r[3],r[2],r[3]),
		Rect2(head,Vector2.ZERO).grow(r[4])]
	if kind in ["hound","antler"]:
		var rump := world_at(Vector2(-size_px.x*.29,-size_px.y*.60))
		boxes.append(Rect2(rump,Vector2.ZERO).grow(size_px.x*.24))
	elif kind!="wraith" and state!="dormant":
		boxes.append(Rect2(position-Vector2(size_px.x*.42,size_px.y*.54),Vector2(size_px.x*.84,size_px.y*.49)))
	return boxes

func hurtbox() -> Rect2:
	var boxes := hurt_regions()
	var outer := Rect2(position,Vector2.ZERO)
	for box in boxes:
		outer = outer.merge(box)
	return outer

func touched_by(player,bounds: Rect2) -> bool:
	if game.physical and player.active_contact(): return player.melee_contact(self,bounds)
	if absf(player.position.x-position.x)>bounds.size.x+size_px.x+45: return false
	var edge: PackedVector2Array = player.edge()
	for zone in hurt_regions():
		if not bounds.intersects(zone): continue
		if edge.is_empty():
			if player.blade_touches(zone,bounds) and _clear(player.position-Vector2(0,26),zone.get_center()): return true
			continue
		if player.blade_touches(zone,bounds) and Trace.contact(game.room,player.position-Vector2(0,27),edge,zone,3):
			return true
	return false

func _clear(a: Vector2,b: Vector2) -> bool:
	return Trace.clear(game.room,a,b)

func change_state(next: String, seconds: float) -> void:
	if state=="strike" or next=="strike": _drop_contact()
	if game and is_inside_tree() and state!=next: game.foley.enemy(self,next)
	state = next
	timer = seconds
	duration = maxf(seconds,0.001)
	_pose()
	if art:
		art.queue_redraw()

func _pose() -> void:
	if not motion:
		return
	var t := clampf(1.0-timer/duration,0,1)
	match state:
		"tell": motion.segment(move,0,7,t)
		"strike": motion.segment(move,7,11,t)
		"recover": motion.segment(move,11,16,t)
		"intro": motion.seek("emerge",t)
		"dead": motion.seek("death" if timer>0 else "corpse",t)
		"stun": motion.seek("stagger" if guard_break else "hurt",t)
		"transform","alert","turn","land": motion.seek(state,t)
		"dormant":
			motion.seek("dormant" if kind=="penitent" else "idle",fposmod(time/1.6,1.0))
		_:
			if kind=="hound" and velocity.y>65 and position.y<home_y-3:
				motion.seek("fall",clampf(velocity.y/190,0,1))
			elif kind=="antler" and not active:
				motion.seek("emerge",0)
			elif absf(velocity.x)>1:
				motion.seek("run" if absf(velocity.x)>79 else "march",gait)
			elif state=="guard":
				motion.seek("guard",fposmod(time/.64,1.0))
			elif state in ["idle","investigate"]:
				motion.seek("look",fposmod(time,1.0))
			else:
				motion.seek("idle",fposmod(time/1.32,1.0))

func armored() -> bool:
	return kind in ["guardian","sentinel","halberdier","pell"]

func receive(amount: int, force: float, execution:=false) -> void:
	if hp<=0 or intangible():
		return
	if boss and not active:
		_engage()
	var back: bool = (game.hero.position.x-position.x)*face<0
	var armor := armored()
	var blocked := not execution and kind=="guardian" and not back and amount<maximum
	var planted := braced() or boss or (kind=="watchman" and move=="overhead" and state in ["tell","strike"] and timer<.32)
	var accepted := hp
	if not execution and kind=="guardian" and amount<maximum:
		amount = roundi(amount*(1.35 if back else .68))
	if kind=="halberdier" and absf(position.x-game.hero.position.x)<48:
		force *= 1.9
	if kind=="sister" and state=="recover":
		amount = roundi(amount*1.3)
	hp = maxi(0,hp-amount)
	if hp>0 and kind!="watchman": game.sound.one(kind+"_pain",global_position)
	blink = 0.115 if game.fx.options.reaction and not game.physical else 0.0
	var where := position-Vector2(0,size_px.y*.61)
	reaction = "block" if blocked else ("resist" if planted else "hurt")
	if not game.physical:
		game.fx.impact(where,Color("ffe9b4") if execution else Color("ffcb70"),amount,2 if execution else int(force>=2.0))
		game.fx.emit("armor" if armor else ("magic" if kind in ["sister","wraith"] else "blood"),where,-face)
	elif game.hero.active_contact() and game.hero.struck.has(self) and game.hero.strike_point.is_finite():
		where = game.hero.strike_point
	if execution:
		if not game.physical: game.fx.emit("critical",where,-face)
		opening = 0
	elif break_lock<=0 and state not in ["stun","transform","intro"]:
		var weight := resistance if braced() else (punish_scale if state=="recover" else 1.0)
		poise = maxf(0,poise-force*weight)
		decay = poise_delay
	alert_pressure = minf(3.0,alert_pressure+.85)
	point = game.hero.position.x
	memory = 2.1
	if hp==0:
		reaction = "critical" if execution else "down"
		_drop_contact()
		change_state("dead",1.0 if boss else .72)
		if not game.physical: game.fx.emit("death",where,face)
		game.defeated(self)
	elif execution or (poise<=0 and break_lock<=0 and state not in ["stun","transform","intro"]):
		guard_break = true
		opening = stagger_span*.85 if susceptible and not execution else 0.0
		break_lock = stagger_span+.6
		reaction = "critical" if execution else "break"
		_drop_contact()
		if not game.physical: game.fx.emit("break",where,face)
		change_state("stun",stagger_span if not execution else .52)
		velocity.x = signf(position.x-game.hero.position.x)*(86 if execution else 40) if game.fx.options.knockback else 0.0
	elif state=="dormant":
		change_state("intro",.48)
	elif game.physical and state in ["tell","strike"]:
		if planted or blocked:
			shrug = .167
		else:
			# Cancel the one exposed check, no free critical or timer refresh.
			_drop_contact()
			guard_break = false
			landed = true
			volley = true
			velocity.x = signf(position.x-game.hero.position.x)*36 if game.fx.options.knockback else 0.0
			change_state("stun",.18)
	if game.physical:
		if reaction=="block":
			where.x = position.x+face*size_px.x*.5
		game.fx.confirm(self,accepted-hp,reaction,where)

func _engage() -> void:
	active = true
	game.boss = self
	game.say(TITLES[kind])
	change_state("intro",1.35)

func _plan() -> void:
	cycle += 1
	aim = game.hero.position-Vector2(0,21)
	landed = false
	volley = false
	var dx := absf(aim.x-position.x)
	var tell: float = base[5]
	match kind:
		"antler":
			move = ["rush","root","rush","tines" if phase==2 else "root"][cycle%4]
			if phase==2 and cycle%4==1: move = "needles"
			tell = 1.08 if move in ["rush","needles"] else 0.84
			caught = false
			_mirror_pattern()
		"pell":
			move = "wax" if dx>108 else ["shears","shears","wax","cut","wax"][cycle%5]
			tell = 0.96 if move=="wax" else (0.68 if move=="shears" else 0.84)
		"archer":
			move = "bash" if dx<=42 else ("fire" if cycle%3==0 else "arrow")
			if move=="bash": tell = .39
		"guardian":
			move = ["crush","slam","sweep"][cycle%3]
			if dx<51 and cycle>1: move = "sweep"
			if move=="crush": tell += .35
		"halberdier":
			move = "low" if dx<59 else ("thrust" if game.hero.velocity.x*face< -38 else ["low","thrust","cleave"][cycle%3])
		"sister":
			move = "shift" if dx<65 and cycle%2==1 else ("star" if cycle%2 else "curse")
			if cycle%3==0 and dx>65 and _ally():
				move = "bless"
		"penitent":
			move = "lunge" if dx>51 else ("grab" if cycle%3==0 else "hook")
			if move=="grab": tell += .39
		"hound":
			move = "pounce" if dx>46 else ("bite" if cycle%2 else "snap")
		"wraith":
			move = ["veil","chime","dash"][cycle%3]
		_:
			move = "delay" if alert_pressure>1.35 and cycle%2==1 else ["delay","cut","return"][cycle%3]
			if move=="delay": tell += .33
	change_state("tell",tell)

func _mirror_pattern() -> void:
	var cx := clampf(aim.x,104,875)
	# The second ripple rebounds about the committed hoof, never retargets.
	if move=="root":
		game.fx.trap("eruption",cx,0.85,0.32,39)
		if phase==2:
			game.fx.trap("eruption",clampf(2*position.x-cx,90,894),1.29,0.35,41)
	elif move=="tines":
		for i in [-2,-1,1,2]:
			var x: float = cx+83*i
			if x>61 and x<926:
				game.fx.trap("eruption",x,0.94,0.39,43)

func _ally():
	for other in game.foes:
		if other!=self and other.hp>0 and other.position.distance_to(position)<240:
			return other
	return null

func _release() -> void:
	var span := float({"rush":.52,"dash":.39,"pounce":.34,"shift":.32,"veil":.66}.get(move,.23))
	change_state("strike",span)
	game.fx.commit_gap = .58 if kind!="archer" else .84
	var pos: Vector2 = world_at(motion.tip)
	match move:
		"arrow","fire","chime","star":
			if firing_lane(aim):
				game.fx.arrow(pos,aim,base[4]+(4 if move=="fire" else 0),move)
		"needles":
			for lane in [-3,-2,-1,1,2,3]:
				var mark := Vector2(aim.x+lane*54,home_y)
				game.fx.arrow(Vector2(aim.x+lane*24,home_y-178),mark,29,"needle")
		"curse","wax":
			var target_x := clampf(aim.x,64,game.room.dim.x-66)
			game.fx.trap(move,target_x,.5,1.95,19)
			if phase==2:
				game.fx.trap("wax",clampf(target_x-face*102,156,game.room.dim.x-66),0.86,2.35,21)
		"bless":
			var friend = _ally()
			if friend:
				friend.blessed = 7.0
				game.fx.emit("magic",friend.position-Vector2(0,28),1)
		"shears","cut":
			if boss and phase==2:
				for n in [42,128]:
					game.fx.trap("wick",clampf(position.x-face*n,55,941),0.42+n*.002,2.25,16)
		"pounce":
			velocity.y = -159

func contact_radius() -> float:
	return {"guardian":12,"penitent":7,"hound":8,"wraith":12,"antler":19,"pell":8}.get(kind,5)

func attack_edge() -> PackedVector2Array:
	return PackedVector2Array([world_at(motion.hilt),world_at(motion.tip)])

func hit_zone() -> Rect2:
	var edge := attack_edge()
	return Rect2(edge[0],Vector2.ZERO).expand(edge[1]).grow(contact_radius())

func has_contact(target: Rect2) -> bool:
	if move in SPELLS or move in SHOTS or landed or caught or state!="strike":
		return false
	if not motion.active:
		return false
	if game.physical:
		impact_point = Trace.swept_contact(game.room,position-Vector2(0,22),sweep_edge,attack_edge(),[target],contact_radius())
		return impact_point.is_finite()
	return Trace.contact(game.room,position-Vector2(0,22),attack_edge(),target,contact_radius())

func _strike() -> float:
	var speed: float = {"cut":86,"return":62,"delay":106,"lunge":202,"grab":92,
		"pounce":205,"dash":366,"shears":137,"thrust":56,"rush":598 if phase==2 else 526}.get(move,0)
	if move=="rush" and game.room.drained and absf(position.x-520)<58:
		game.room.drained = false
		game.room.props.queue_redraw()
		caught = true
		timer = 0
		speed = 0
	if move in ["veil","shift"] and timer<duration*.5 and not volley:
		volley = true
		var tx := clampf(position.x-face*112,patrol.x,patrol.y)
		if absf(position.x-tx)<42:
			tx = clampf(position.x+face*112,patrol.x,patrol.y)
		if _clear(position-Vector2(0,15),Vector2(tx,position.y-15)) and _floor(tx):
			position.x = tx
			game.fx.emit("magic",position-Vector2(0,30),face)
			game.sound.one("magic",position,-4,1.18,.15)
	if move in ["slam","crush"] and timer<duration*.69 and not volley:
		volley = true
		var at: Vector2 = world_at(motion.tip)
		at.y = home_y
		game.fx.emit("debris",at,face)
		if _clear(position-Vector2(0,25),at-Vector2(0,5)):
			game.foley.impact(kind,"stone",at,base[4],330.0,true)
			if game.room.world: game.room.world.ripple(at,1.8,true)
			game.fx.wave(at,face,17)
	if not landed and move not in SHOTS and move not in SPELLS:
		for zone in game.hero.regions():
			if has_contact(zone):
				game.hero.hit(base[4]+(3 if phase==2 else 0)+(5 if blessed>0 else 0),-face if move=="grab" else face,
					kind,zone.get_center(),absf(speed)+attack_edge()[0].distance_to(attack_edge()[1])/maxf(.1,duration))
				landed = true
				break
	if timer<=0:
		var recovery: float = base[6]*(.83 if phase==2 else 1.0)
		if move=="cut" and not boss: recovery = .26
		if kind=="guardian" and not landed: recovery += .46
		change_state("recover",2.05 if caught else recovery)
		cooldown = duration+(.24 if move!="cut" else 0)
		speed = 0
	return face*speed

func _floor(x: float) -> bool:
	if kind=="wraith":
		return true
	for r in game.room.stones:
		if absf(home_y-r.position.y)<1 and x>=r.position.x+4 and x<=r.end.x-4:
			return true
	return false

func _can_commit() -> bool:
	if cooldown>0 or game.fx.commit_gap>0:
		return false
	if position.distance_to(game.hero.position)>75 and (absf(game.track.x-position.x)>310 or absf(game.track.y-position.y+25)>172):
		return false
	for other in game.foes:
		if other!=self and other.hp>0 and other.state in ["tell","strike"] and other.position.distance_to(game.hero.position)<300:
			return false
	return true

func _pursue(dx: float,dy: float) -> float:
	var d := absf(dx)
	var run: float = base[1]
	var sees: bool = d<base[2] and absf(dy)<(154 if kind in ["archer","sister","wraith"] else 72)
	var noisy: bool = absf(game.hero.velocity.x)>87 or game.hero.swing_time>0
	var heard := noisy and d<175 and absf(dy)<86
	if not boss and game.room.marks.has("font") and absf(game.hero.position.x-game.room.marks.font.x)<112:
		sees = false
		heard = false
	sees = (sees or boss) and (boss or memory>0 or dx*face>=0 or d<base[2]*.68)
	if dx*face<0 and memory<=0 and not boss and game.hero.quiet_steps>0 and not noisy and d>=17: sees = false
	if sees:
		sees = _clear(position-Vector2(0,size_px.y*.55),game.hero.position-Vector2(0,21))
	if sees and (game.hero.healing>0 or (game.hero.heavy and game.hero.attack_phase() in ["follow","recovery"]) or game.hero.velocity.x*face>98):
		exposed = minf(.45,exposed+get_physics_process_delta_time())
	else: exposed = 0
	if sees:
		if exposed>.18: run *= 1.18
		var fresh := memory<=0
		point = game.hero.position.x
		memory = 1.65
		face = 1 if dx>=0 else -1
		if fresh and not boss and d>base[3]*.9:
			change_state("alert",.21)
			return 0
		state = "chase"
		if boss:
			if (kind=="antler" and d<405) or d<105 or (kind=="pell" and d<330 and cycle%2==1):
				_plan()
				return 0
			return face*run
		var room_behind := position.x-face*16>patrol.x and position.x-face*16<patrol.y
		if room_behind and exposed<.18 and ((kind=="hound" and cooldown>0 and d<65) or (kind=="sister" and d>64 and d<108) or (kind=="archer" and d<110 and d>42) or (kind=="halberdier" and d<60 and cooldown>0)):
			state = "retreat"
			return -face*run
		var reach: float = base[3]
		if kind=="penitent":
			run *= 1.0+.39*sin(time*7.6)
			reach = 83
		if d<=reach and (absf(dy)<size_px.y*.72 or kind in ["archer","sister","wraith"]):
			if _can_commit():
				if kind in ["archer","sister","wraith"] and d>42 and not firing_lane(game.hero.position-Vector2(0,21)):
					seek_lane()
				else: _plan()
			else:
				state = "guard"
			return 0
		return face*run
	if heard:
		memory = .98
		point = game.hero.position.x
	if memory>0:
		if state!="investigate": game.foley.enemy(self,"investigate")
		state = "investigate"
		var tx := clampf(point,patrol.x,patrol.y)-position.x
		if absf(tx)<5:
			return 0
		face = int(signf(tx))
		return face*run*.62
	if state not in ["patrol","idle","turn","return"]:
		state = "return"
	if state=="return":
		if absf(patrol.x+patrol.y-2*position.x)>10:
			face = 1 if position.x<patrol.x*.5+patrol.y*.5 else -1
			return face*run*.51
	if (position.x<=patrol.x+2 and face<0) or (position.x>=patrol.y-2 and face>0):
		face *= -1
		change_state("turn",.24)
		return 0
	if fposmod(time+cadence*.3,6.28)<.86:
		state = "idle"
		return 0
	state = "patrol"
	return face*run*.38

func _act(delta: float) -> float:
	var offset: Vector2 = game.hero.position-position
	var distance := absf(offset.x)
	if state=="flank" and timer>0:
		return shift_dir*float(base[1])
	if state=="dormant":
		if distance<(155 if kind=="sister" else 121) and absf(offset.y)<78:
			change_state("intro" if kind=="penitent" else "alert",.71)
		return 0
	if state in ["stun","recover","intro","transform","turn","alert","land"]:
		if timer>0:
			if state=="stun":
				return move_toward(velocity.x,0,515*delta)
			if state=="recover" and kind in ["hound","archer","halberdier","sentinel"] and move!="cut" and timer<duration*.58:
				return -face*float(base[1])*.65
			return 0
		state = "chase"
	elif state=="tell":
		if move in SHOTS or (kind=="sister" and move=="curse"):
			var eye: Vector2 = game.hero.position-Vector2(0,21)
			if not _clear(world_at(motion.head),eye):
				seek_lane()
				return 0
			if timer>duration*.45 and offset.x*face>=0:
				aim = eye
			if move in SHOTS and not firing_lane(aim):
				seek_lane()
				return 0
		if timer<=0:
			_release()
		return 0
	elif state=="strike":
		return _strike()
	if boss and not active:
		if distance<380 or (kind=="pell" and game.hero.position.x>206):
			_engage()
		return 0
	if boss and hp<=maximum/2 and phase==1:
		phase = 2
		change_state("transform",1.25)
		game.fx.burst(position-Vector2(0,64),Color("ff7228") if kind=="pell" else Color("85ffff"))
		game.say("The mould breaks" if kind=="pell" else "The water mirrors your step")
		return 0
	return _pursue(offset.x,offset.y)

func _physics_process(delta: float) -> void:
	if not game.playing():
		return
	time += delta
	if not boss and kind!="watchman" and state in ["idle","patrol","dormant"] and absf(game.hero.position.x-position.x)>498:
		# Cheap distant patrol. No ray casts, AI targeting or animation sampling.
		if state=="patrol":
			var next_x: float = position.x+face*base[1]*delta*.38
			if next_x<patrol.x or next_x>patrol.y or not _floor(next_x):
				face *= -1
			else:
				if game.physical: position.x += Footing.limit_enemy(self,next_x-position.x)
				else: position.x = next_x
		return
	var before := position
	var dropping := velocity.y>70
	timer -= delta
	cooldown -= delta
	blessed -= delta
	memory -= delta
	blink = maxf(0,blink-delta)
	shrug = maxf(0.0,shrug-delta)
	decay -= delta
	opening = maxf(0,opening-delta)
	rethink -= delta
	alert_pressure = maxf(0,alert_pressure-delta*.43)
	if break_lock>0:
		break_lock -= delta
		if break_lock<=0:
			poise = maximum_poise
	elif decay<=0:
		poise = minf(maximum_poise,poise+poise_rate*delta)
	if state=="dead":
		if position.y<home_y-1:
			position.y = minf(home_y,position.y+delta*120)
		_pose()
		art.queue_redraw()
		if timer<=0:
			set_physics_process(false)
		return
	if motion:
		last_tip = world_at(motion.tip)
	_pose()
	var speed := _act(delta)
	if not game.physical and not boss and state not in ["strike","tell","dormant","stun"]:
		for other in game.foes:
			if other==self or other.hp==0 or absf(other.position.y-position.y)>26:
				continue
			var gap: float = position.x-other.position.x
			if absf(gap)<(size_px.x+other.size_px.x)*.5+8:
				speed = (signf(gap) if gap!=0 else (1.0 if uid>other.uid else -1.0))*39
	var nx := position.x+speed*delta
	if nx<patrol.x or nx>patrol.y or not _floor(nx+signf(speed)*size_px.x*.36):
		speed = 0
	if game.physical: speed = Footing.limit_enemy(self,speed*delta)/delta
	velocity.x = speed
	if kind=="wraith":
		position.x += speed*delta
		position.y = home_y-16+sin(time*2.9)*10
	else:
		velocity.y = minf(500,velocity.y+1100*delta)
		move_and_slide()
		if dropping and is_on_floor() and state in ["chase","return","patrol"]:
			change_state("land",.15)
	position.x = clampf(position.x,patrol.x,patrol.y)
	if game.physical and holds_lane(): Footing.resolve_hero(game.hero,game.hero.position)
	var dx := absf(position.x-before.x)
	if dx>0:
		var length := (60.0 if absf(speed)>79 else 44.0)*size_px.y/56.0
		if kind=="hound": length = 60 if absf(speed)>79 else 40
		var previous_foot := int(gait*2)
		gait = fposmod(gait+dx/length,1.0)
		if is_on_floor() and previous_foot!=int(gait*2): game.foley.enemy_step(self)
		step_clock += dx
		if kind in HEAVIES and step_clock>length*.5:
			step_clock = 0
			game.fx.emit("dust",position,-face)
	_pose()
	art.queue_redraw()
