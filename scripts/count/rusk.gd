extends "res://scripts/demo/opponent.gd"

const Selector := preload("weighing.gd")
const Beds := preload("scales.gd")
const Painter := preload("rusk_art.gd")
const Relief := preload("relief.gd")
const ART := "res://assets/characters/enemies/count/"
const ORIGIN := Vector2(464,299.91)
const HEIGHT := 85.0
const RADIUS := 29.0
const FREE := 18
const OPEN_WARNING := 36
const PIN_TICKS := 121
const FLIGHT_SPEED := 792.0
var scales := Beds.new()
var choices = Selector.new()
var history: Array:
	get: return choices.history
var plate: int:
	get: return scales.index
var exposure: float:
	get: return timer if state in ["pin","recover","stun"] else 0.0
var events: Array[Dictionary] = []
var tick := 0
var preview := true
var elapsed := 0
var span := 1
var locked := false
var opener := true
var pinned := false
var pin_count := 0
var launch_x := 0.0
var stand_x := 0.0
var airborne := 0.0
var guard_until := 0
var prior_x := 0.0
var pressure := 0
var retreat := 0
var range_reset := -1
var last_reset := -1
var hurt_frame := 0
var reaction_until := 0
var noticed := -1
var saw_lift := false
var bottle_rose := false
var responding := false
var call_enabled := false
var called := false
var helper
var gate := 0.0
var packet := Vector2.ZERO
var projectile := Vector2.ZERO
var flying := false
var first_tick := 0
var blunted := false
var cinema_t := 0.0
var queued_break := false
var walk_phase := 0.0

func setup(session,key: String="yard.rusk",_row: Array=[]) -> void:
	game = session
	uid = key
	kind = "rusk"
	boss = true
	base = [319,78,560,76,15,.46,.65,0,8.6]
	maximum = base[0]
	hp = maximum
	maximum_poise = base[8]
	poise = maximum_poise
	face = 1
	home_y = 300
	position = ORIGIN
	patrol = Vector2(49,591)
	size_px = Vector2(42,HEIGHT)
	collision_mask = 5
	collision_layer = 8
	var collider := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size_px
	collider.shape = rect
	collider.position.y = -HEIGHT*.5
	add_child(collider)
	floor_snap_length = 2.0
	motion = Motion.new("rusk",ART)
	art = Painter.new()
	scales.owner_boss = self
	add_child(art)
	z_index = 3
	if game.second.has("dead"):
		hp = 0
		preview = false
		position.x = 459
		scales.reset(true)
		_go("dead",1)
		elapsed = 1
		_pose()
	else: cinema("ledger",0)

func head_pos() -> Vector2:
	return world_at(motion.head)

func socket(i: int) -> Vector2:
	var a: Array = motion.data.marks[motion.index]
	return world_at(Vector2(a[i],a[i+1]))

func cue(id: String,at:=Vector2.INF) -> void:
	game.second.sound(id,position if at==Vector2.INF else at)

func mark(event: String) -> void:
	var item := {"at":tick,"event":event,"move":move,"x":snappedf(position.x,.1),
		"player":snappedf(game.hero.position.x,.1),"aim":snappedf(aim.x,.1),"hp":hp,"hero_hp":game.hero.health,
		"plate":plate,"state":state,"phase":phase}
	if event=="choose":
		item["rejected"] = choices.rejected.duplicate()
		item["scores"] = choices.weights.duplicate()
	if events.size()==512: events.pop_front()
	events.append(item)

func _go(next: String,ticks: int) -> void:
	state = next
	span = maxi(1,ticks)
	elapsed = 0
	timer = span/60.0
	duration = timer
	velocity = Vector2.ZERO
	_pose()
	art.queue_redraw()

func cinema(beat: String,t: float) -> void:
	if not preview or hp<=0: return
	var changed := state!=beat
	var was := 0.0 if changed else cinema_t
	state = beat
	cinema_t = clampf(t,0,1)
	face = 1 if beat in ["demo","ledger"] or (beat=="listen" and t<.68) else -1
	_pose()
	if beat=="demo": scales.show_test(cinema_t)
	if beat=="order" and was<.60 and t>=.60: cue("ledger")
	if beat=="brake" and was<.40 and t>=.40: cue("brake")
	if changed: mark(beat)
	art.queue_redraw()

func start(seed_value:=47,reinforce:=false) -> void:
	if not preview or hp<=0: return
	preview = false
	active = true
	call_enabled = reinforce and game.save_path.is_empty() and (game.has_meta("count_lab") or "--trial" in OS.get_cmdline_user_args())
	scales.reset()
	position = ORIGIN
	face = -1
	choices.rng.seed = seed_value
	prior_x = game.hero.position.x
	_go("ready",FREE)
	mark("control")

func _pose() -> void:
	if not motion: return
	var t := clampf(float(elapsed)/span,0,.9999)
	match state:
		"ledger","listen","recognize","order","brake": motion.seek(state,cinema_t)
		"demo":
			if cinema_t<.18: motion.segment("drive",0,10,cinema_t/.18)
			elif cinema_t<.64: motion.seek("strain",.15+.65*(cinema_t-.18)/.46)
			else: motion.seek("free",(cinema_t-.64)/.36)
		"tell": motion.segment(move,0,7,t)
		"strike": motion.segment(move,7,11,t)
		"recover":
			if move=="drive" and plate>=0 and not scales.landed: motion.seek("strain",.14)
			else: motion.segment(move,11,16,t)
		"lift": motion.seek("lift",t)
		"lower": motion.seek("lower",t)
		"pin": motion.seek("strain",fposmod(elapsed/47.0,1))
		"free","turn","whistle","phase": motion.seek(state,t)
		"dead": motion.seek("corpse" if elapsed>=span else "death",t)
		"stun": motion.seek("stagger",t)
		"yield","descend": motion.seek("lift",1)
		_:
			if hurt_frame>0: motion.seek("hurt",1-hurt_frame/12.0)
			elif absf(velocity.x)>1: motion.seek("march",walk_phase)
			else: motion.seek("idle",fposmod(tick/89.0,1))

func hurt_regions() -> Array:
	if preview or hp<=0: return []
	var chest := world_at(motion.heart)
	return [Rect2(chest-Vector2(18,20),Vector2(36,40)),Rect2(head_pos()-Vector2(10,11),Vector2(20,22)),
		Rect2(position-Vector2(18,38),Vector2(36,37))]

func holds_lane() -> bool:
	return not preview and hp>0 and airborne<54

func massive() -> bool:
	return true

func slide_allowed(p) -> bool:
	var toward: float = (position.x-p.position.x)*p.roll_heading
	return move=="hoist" and state=="strike" and airborne>=33 and elapsed<=span-18 and toward>=0 and (p.roll_exit.x-position.x)*p.roll_heading>=RADIUS+1

func armored() -> bool:
	return true

func contact_radius() -> float:
	return 8.0 if move=="hoist" else 7.0

func receive(amount: int,force: float,_execution:=false) -> void:
	if hp<=0 or preview: return
	var total := mini(hp,amount)
	hp -= total
	blink = 0.0 if game.physical else .105
	if game.physical:
		var where := position-Vector2(0,47)
		if game.hero.active_contact() and game.hero.struck.has(self): where = game.hero.strike_point
		game.fx.confirm(self,total,"down" if hp<=0 else ("resist" if state in ["strike","lift","lower"] else "hurt"),where)
	else:
		game.fx.impact(position-Vector2(0,47),Color("ffda94"),total,int(force>=2.5))
	cue("rusk_hurt")
	mark("hurt")
	if hp<=0:
		_cleanup()
		_go("dead",80)
		cue("rusk_death")
		mark("dead")
		game.second.remember("dead")
		game.second.rusk_dead(position)
		return
	if state=="whistle":
		called = true
		_go("stun",59)
		mark("cut_call")
		return
	if state in ["yield","stun","phase","pin","free","descend"]: return
	if guard_until>tick: return
	poise = maxf(0,poise-force*(.52 if state in ["strike","lift","lower"] else 1.0))
	if poise>0:
		hurt_frame = 12
		return
	if state in ["strike","lift","lower","recover"] or flying:
		queued_break = true
	else: _break_stance()

func _break_stance() -> void:
	queued_break = false
	poise = maximum_poise
	guard_until = tick+161
	if opener: opener = false
	_go("stun",62)
	mark("break")
	game.fx.emit("break",position-Vector2(0,48),-face)

func _cleanup() -> void:
	active = false
	pinned = false
	flying = false
	queued_break = false
	locked = false
	airborne = 0
	position.y = ORIGIN.y
	scales.reset(true)
	gate = 0
	if is_instance_valid(helper):
		helper.set_physics_process(false)
		game.foes.erase(helper)
		helper.queue_free()
		helper = null
	art.queue_redraw()

func pin() -> void:
	pin_count += 1
	pinned = true
	queued_break = false
	poise = maximum_poise
	_go("pin",PIN_TICKS)
	mark("pin")
	cue("strain")

func _step(dx: float) -> void:
	var from := position.x
	var end := clampf(position.x+dx,patrol.x,patrol.y)
	position.x += Footing.limit_enemy(self,end-position.x)
	velocity.x = (position.x-from)*60
	var old := int(walk_phase*2)
	walk_phase = fposmod(walk_phase+(position.x-from)*face/65.0,1.0)
	if old!=int(walk_phase*2) and state=="idle": cue("rusk_step")

func _perception() -> Dictionary:
	var p = game.hero
	var dx: float = p.position.x-position.x
	var d := absf(dx)
	var wall: float = p.position.x-34 if dx<0 else 606-p.position.x
	var sees := _clear(head_pos(),p.position-Vector2(0,29))
	return {"gap":d,"rise":absf(p.position.y-position.y),"front":dx*face>0,"sees":sees,
		"corner":wall<85,"hang":position.x>48 and position.x<592,
		"runway":wall>=85 and d>=76,"pressure":pressure>52,"retreat":retreat>25,
		"free":state=="idle" and not flying and (plate<0 or scales.landed),
		"tick":tick,"phase":phase,"bait":responding,
		"call":call_enabled and not called and phase==2 and _call_lane()}

func _call_lane() -> bool:
	var p = game.hero
	return p.position.x<473 and p.facing>0 and position.x<540 and position.x>p.position.x and not flying and plate<0

func _choose(id: String) -> void:
	move = id
	choices.record(id,tick)
	landed = false
	blunted = false
	locked = false
	noticed = -1
	cycle += 1
	aim = game.hero.position-Vector2(0,32)
	if id=="whistle":
		called = true
		_go("whistle",Selector.MOVES.whistle.warning)
		cue("whistle")
	else:
		_go("tell",OPEN_WARNING if opener else Selector.MOVES[id].warning)
		if id=="hoist": cue("grip")
		elif id=="drive": cue("drive")
		elif id=="throw": cue("breath")
	mark("choose")
	if responding and id=="throw":
		reaction_until = tick+600
		mark("bait")
	responding = false

func _neutral() -> void:
	if queued_break:
		_break_stance()
		return
	if phase==1 and hp*100<=maximum*55:
		phase = 2
		scales.armed[1] = true
		_go("phase",78)
		cue("brake")
		mark("phase")
		return
	var o := _perception()
	if not o.front:
		_go("turn",21)
		return
	if o.sees and bottle_rose:
		if tick>=reaction_until and choices.refusal("throw",o)=="" and choices.rng.randf()<.81:
			noticed = tick
			mark("noticed")
	if noticed>=0:
		if tick-noticed<8: return
		responding = true
		o.bait = true
	elif elapsed<span: return
	# A player holding exactly cudgel distance can otherwise force an
	# endless check / lift alternation. Break that rhythm by making
	# actual floor space for the next commitment, never by warping.
	var count := history.size()
	if not responding and not o.corner and count>=4 and not o.call and \
			last_reset!=count and history[-1]==history[-3] and history[-2]==history[-4] and \
			history[-1] in ["check","hoist"] and history[-2] in ["check","hoist"] and \
			(position.x>123 if face>0 else position.x<517):
		last_reset = count
		range_reset = tick+39
		mark("give_ground")
	if range_reset>tick and not responding and o.gap<86 and not o.corner and not o.call:
		_step(-face*1.83)
		return
	range_reset = -1
	var option: String = choices.choose(o)
	if option!="":
		_choose(option)
		return
	responding = false
	noticed = -1
	# Move to a useful band when the previous choice is still cooling.
	if not o.free: return
	if o.gap>357 or choices.last=="throw":
		_step(face*1.58)
	elif o.corner:
		_step(-face*1.76 if choices.last=="hoist" else face*1.58)
	elif o.gap>71 and choices.last=="drive":
		_step(face*1.58)
	elif o.gap<80: _step(-face*1.76)
	else: _step(face*1.58)

func _tell() -> void:
	var cutoff: int = 16 if opener else Selector.MOVES[move].lock
	if not locked:
		if _clear(head_pos(),game.hero.position-Vector2(0,32)):
			aim = game.hero.position-Vector2(0,32)
		if elapsed>=cutoff:
			locked = true
			mark("lock")
			if move=="drive": cue("heel")
	if elapsed<span: return
	if move=="hoist":
		cue("hoist")
		_go("lift",16)
		mark("grip")
		return
	_release()

func _release() -> void:
	launch_x = position.x
	stand_x = clampf(aim.x-face*30,patrol.x,patrol.y)
	if (stand_x-position.x)*face<0: stand_x = position.x
	_go("strike",Selector.MOVES[move].active)
	mark("release")
	if move=="throw":
		projectile = socket(9)
		var ray := aim-projectile
		if ray.x*face<=0 or absf(ray.x)<18: ray = Vector2(face,-.12)
		packet = ray.normalized()*FLIGHT_SPEED
		flying = true
		first_tick = tick
		cue("brass_throw",projectile)
	elif move=="check": cue("check")

func _advance_shot() -> void:
	var next := projectile+packet/60
	var contact := Trace.first(game,projectile,next)
	projectile = contact.get("at",next)
	if not contact.is_empty():
		flying = false
		if contact.has("actor"):
			_damage(projectile)
			mark("projectile_hit" if landed else "projectile_evaded")
		else:
			cue("weight_hit",projectile)
			mark("cover")
	elif tick-first_tick>58 or not Rect2(0,0,640,301).has_point(projectile):
		flying = false
		mark("miss")

func _damage(at: Vector2) -> void:
	if blunted: return
	var before: int = game.hero.health
	blunted = true
	game.hero.hit(Selector.MOVES[move].damage,face,"rusk",at,402)
	landed = game.hero.health<before
	mark("contact" if landed else "protected")

func _melee() -> void:
	if not motion.active or blunted: return
	for zone in game.hero.regions():
		if Trace.contact(game.room,world_at(motion.heart),attack_edge(),zone,contact_radius()):
			_damage(zone.get_center())
			return

func _active_move() -> void:
	var t := clampf(float(elapsed)/span,0,1)
	match move:
		"check":
			if elapsed<=7: _step(face*2.4)
			_melee()
		"drive":
			var destination := lerpf(launch_x,stand_x,smoothstep(0,.85,t))
			_step(clampf(destination-position.x,-17,17))
			_melee()
		"hoist":
			airborne = 36+sin(PI*t)*9
			position.y = ORIGIN.y-airborne
			var arc := launch_x+face*18*sin(PI*t)
			_step(clampf(arc-position.x,-1.5,1.5))
			if elapsed>=11 and elapsed<=38: _melee()
	if elapsed<span: return
	if move=="hoist":
		_go("lower",14)
		return
	if move=="drive":
		if not scales.latch(world_at(motion.tip)): cue("weight_hit",world_at(motion.tip))
	_recover()

func _recover() -> void:
	var spec: Dictionary = Selector.MOVES[move]
	var n: int = spec.hit if landed else spec.recover
	if opener: n = 81
	locked = false
	_go("recover",n)
	mark("recover")

func _whistle() -> void:
	if elapsed<span: return
	if not _call_lane():
		_go("idle",25)
		mark("gate_blocked")
		return
	_go("yield",35)
	cue("hoist")

func _relief() -> void:
	airborne = 126*smoothstep(0,29,elapsed)
	position.y = ORIGIN.y-airborne
	if elapsed<=span: return
	if helper==null:
		if not _call_lane():
			_go("descend",31)
			return
		gate = minf(1,gate+.04)
		if gate>=1:
			helper = Relief.new()
			helper.chief = self
			game.room.add_child(helper)
			helper.setup(game)
			game.foes.append(helper)
			mark("reinforced")
	elif helper.hp<=0:
		gate = 0
		if absf(game.hero.position.x-position.x)<66:
			position.x = move_toward(position.x,392 if game.hero.position.x<312 else 222,2)
		else: _go("descend",31)
	elif helper.position.x<565: gate = maxf(0,gate-.035)

func _physics_process(dt: float) -> void:
	if preview: return
	if game.mode=="dead":
		if active: _cleanup()
		return
	if not game.playing(): return
	if state=="dead":
		if elapsed<span:
			elapsed += 1
			if elapsed==48: cue("stamp")
			_pose()
			art.queue_redraw()
		return
	tick += 1
	time += dt
	blink = maxf(0,blink-dt)
	hurt_frame = maxi(0,hurt_frame-1)
	elapsed += 1
	timer = maxf(0,(span-elapsed)/60.0)
	var x: float = game.hero.position.x
	pressure = pressure+1 if absf(x-position.x)<89 else maxi(pressure-3,0)
	retreat = mini(retreat+3,80) if (x-prior_x)*face>1.5 else maxi(retreat-1,0)
	prior_x = x
	velocity.x = 0
	# A lift that began out of sight or during a commitment stays missed,
	# even if a later cel still carries the open vial in front of him.
	var visible_flask: bool = game.hero.vial_visible()
	bottle_rose = visible_flask and not saw_lift
	saw_lift = visible_flask
	if flying: _advance_shot()
	scales.advance()
	if game.hero.health<=0: return
	_pose()
	match state:
		"ready":
			if elapsed>=span and (game.hero.can_dodge() or elapsed>span+110): _choose("throw")
		"idle": _neutral()
		"turn":
			if elapsed>=span:
				face = 1 if game.hero.position.x>=position.x else -1
				_go("idle",8)
		"tell": _tell()
		"lift":
			airborne = 36*smoothstep(0,span,elapsed)
			position.y = ORIGIN.y-airborne
			if elapsed>=span: _release()
		"strike": _active_move()
		"lower","descend":
			airborne = (36 if state=="lower" else 126)*(1-smoothstep(0,span,elapsed))
			position.y = ORIGIN.y-airborne
			if elapsed>=span:
				gate = 0
				cue("heel")
				if state=="lower": _recover()
				else: _go("idle",30)
		"whistle": _whistle()
		"yield": _relief()
		"pin":
			if elapsed>=span:
				pinned = false
				_go("free",45)
				mark("unpin")
		"recover","phase","free","stun":
			if elapsed>=span and not flying:
				if opener: opener = false
				_go("idle",18 if state=="recover" else 12)
				mark("rest")
	if airborne<54: Footing.resolve_hero(game.hero,game.hero.position)
	_pose()
	art.queue_redraw()
