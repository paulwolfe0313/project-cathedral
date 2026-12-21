extends "res://scripts/demo/watch_trial.gd"

# The duty gallery and rear stair are a recessed plane. The officer enters
# the playable lane at the sally port, independently of camera visibility.
const PORT := 1870.0
const WEST := 1150.0
const PIER := 1100.0
const FLOOR := 920.0
var lower := false
var danger := false
var calls := 0
var tally := false
var duty := 0
var hurried := false
var alarm := false
var pass_seen := false
var lock_played := false
var step := 0
var step_start := Vector2.ZERO
var facing_next := -1
var route_x := WEST

func setup(session,key: String="intake.watchman",_row: Array=[]) -> void:
	super.setup(session,key,["watchman",1365,1300,1610,302])
	base = base.duplicate()
	face = 1
	time = 0
	collision_layer = 0
	z_index = 1
	change_state("count",.53)

func create_art() -> Node2D:
	return preload("watchman_art.gd").new()

func lamp() -> Vector2:
	var row: Array = motion.data.marks[motion.index]
	return world_at(Vector2(row[9],row[10]))

func holds_lane() -> bool:
	return lower

func hurt_regions() -> Array:
	if not lower or game.hero.position.x<PIER or game.hero.position.x>1940: return []
	return super.hurt_regions()

func can_critical(p) -> bool:
	return lower and p.position.x>=PIER and super.can_critical(p)

func has_contact(target: Rect2) -> bool:
	return lower and game.hero.position.x>=PIER and game.hero.position.x<1940 and super.has_contact(target)

func _sound(id: String) -> void:
	game.intake.cue(id,position)

func change_state(next: String,seconds: float) -> void:
	if state=="strike" or next=="strike": _drop_contact()
	state = next
	timer = seconds
	duration = maxf(seconds,.001)
	match next:
		"strike": _sound("watch_swing")
		"confirm","suspicion": _sound("watch_alert")
		"dead":
			danger = false
			_sound("watch_fall")
		"stun":
			if guard_break: game.sound.one("block",position)
	_pose()
	if art: art.queue_redraw()

func _pose() -> void:
	if not motion: return
	var t := clampf(1-timer/duration,0,1)
	match state:
		"tell","strike","stun","dead": super._pose()
		"recover":
			if move=="overhead" and not landed: motion.seek("wrench",t)
			else: super._pose()
		"lock","tally","turn": motion.seek(state,t)
		"suspicion","confirm": motion.seek("shield",t)
		"search": motion.seek("search",t)
		"stairs": motion.seek("stairs",gait)
		_:
			if flinch>0: motion.seek("hurt",1-flinch/.15)
			elif absf(velocity.x)>1: motion.seek("run" if absf(velocity.x)>79 else "march",gait)
			else: motion.seek("idle",fposmod(time/1.35,1.0))

func noise(at: Vector2) -> void:
	if hp<=0: return
	if not lower:
		if not hurried:
			hurried = true
			point = WEST
			if state not in ["stairs","port"]:
				face = -1
				change_state("suspicion",.49)
		return
	if absf(at.y-FLOOR)>75 or absf(at.x-position.x)>205: return
	# Steps beyond the pier draw the patrol to its edge. They never confer
	# sight of the washhouse, including while searching the last known point.
	if at.x<PIER and absf(at.x-position.x)>102: return
	if state not in ["tell","strike","recover","stun","chase","confirm","turn","suspicion"]:
		point = clampf(at.x,WEST,PORT)
		if state not in ["investigate","search"]: alarm = true

func _advance(dx: float) -> void:
	var old := int(gait*2)
	gait = fposmod(gait+absf(dx)/(60.0 if hurried else 44.0),1.0)
	if old!=int(gait*2): _sound("watch_step")

func _walk(x: float,speed: float,dt: float) -> bool:
	face = 1 if x>=position.x else -1
	var before := position.x
	position.x = move_toward(before,x,speed*dt)
	velocity.x = (position.x-before)/dt
	_advance(position.x-before)
	return is_equal_approx(position.x,x)

func _descend(dt: float) -> void:
	var goal := Vector2(1635+45*step,roundf(302+(step+1)*51.5)-.2)
	var t := clampf(1-timer/duration,0,1)
	var old := position
	position.x = lerpf(step_start.x,goal.x,t)
	position.y = lerpf(step_start.y,goal.y,smoothstep(.15,.91,t))
	velocity = (position-old)/dt
	gait = fposmod((step+t)*.5,1.0)
	if timer>0: return
	_sound("watch_step")
	step += 1
	if step<12:
		step_start = position
		change_state("stairs",.31 if hurried else .49)
	else:
		face = -1
		change_state("port",.30)

func _rear(dt: float) -> void:
	time += dt
	timer -= dt
	velocity = Vector2.ZERO
	if not pass_seen and game.flags.has("intake.keys"):
		pass_seen = true
		noise(Vector2(975,302))
	match state:
		"count","suspicion":
			if timer<=0:
				if hurried: change_state("gallery",0)
				else:
					lock_played = false
					change_state("lock",.73)
		"lock":
			if not lock_played and timer<=duration*.52:
				calls += 1
				lock_played = true
				_sound("lock")
			if timer<=0:
				if calls%2==1: change_state("count",.21)
				else:
					duty += 1
					change_state("gallery",0)
		"gallery":
			var target := 1597 if hurried or duty>=3 else (1431 if duty==1 else 1530)
			if _walk(target,99 if hurried else 47,dt):
				if target==1597:
					step_start = position
					change_state("stairs",.31 if hurried else .49)
				elif duty==1: change_state("count",.17)
				else: change_state("tally",1.56)
		"tally":
			if timer<.89 and not tally:
				tally = true
				_sound("tally")
			if timer<=0:
				duty += 1
				change_state("gallery",0)
		"stairs": _descend(dt)
		"port":
			if timer<=0:
				var goal := PORT
				if absf(game.hero.position.y-FLOOR)<65 and absf(game.hero.position.x-PORT)<32:
					goal -= 45
				_walk(goal,107 if hurried else 60,dt)
				if position.x<=PORT and not body_area().grow(5).intersects(Footing.bounds(game.hero.position,Footing.PLAYER)):
					lower = true
					home_y = FLOOR
					patrol = Vector2(WEST,PORT)
					collision_layer = 8
					z_index = 3
					point = WEST
					change_state("investigate" if hurried else "patrol",0)
	_pose()
	art.queue_redraw()

func _sight() -> bool:
	var p: Vector2 = game.hero.position
	var dx := p.x-position.x
	if p.x<PIER or p.x>1940 or absf(p.y-position.y)>72: return false
	if absf(dx)>base[2] or (dx*face<0 and absf(dx)>25): return false
	return _clear(world_at(motion.head),p-Vector2(0,33))

func _toward(goal: float,speed: float) -> float:
	if absf(goal-position.x)<2: return 0
	var heading := 1 if goal>position.x else -1
	if heading!=face:
		facing_next = heading
		change_state("turn",.26)
		return 0
	return heading*speed

func _plan() -> void:
	cycle += 1
	move = "check" if cycle%2==1 else "overhead"
	base[4] = 15 if move=="check" else 27
	aim = game.hero.position
	landed = false
	evaded = false
	volley = false
	change_state("tell",.49 if move=="check" else 1.04)

func _act(dt: float) -> float:
	# Each commitment owns its direction and timer. No player input sampling.
	match state:
		"tell":
			if timer<=0:
				change_state("strike",.16 if move=="check" else .21)
			return 0
		"strike":
			if timer<=0:
				if not landed: _sound("watch_miss")
				var span := (.44 if landed else .65) if move=="check" else (.76 if landed else 1.31)
				change_state("recover",span)
				return 0
			return face*(64.0 if move=="check" else 28.0)
		"recover","stun":
			if timer>0: return move_toward(velocity.x,0,520*dt) if state=="stun" else 0.0
			change_state("chase",0)
		"turn":
			if timer>0: return 0
			face = facing_next
			change_state("investigate" if memory>0 or danger else "patrol",0)
		"suspicion","confirm":
			if timer>0: return 0
			if state=="confirm": danger = true
			change_state("investigate",0)
	var visible := _sight()
	if visible:
		point = game.hero.position.x
		memory = 2.0
		alarm = false
		if not danger:
			change_state("confirm",.25 if absf(point-position.x)<92 else .46)
			return 0
		state = "chase"
		if absf(point-position.x)<=base[3] and (point-position.x)*face>0 and absf(game.hero.position.y-position.y)<40:
			_plan()
			return 0
		return _toward(point,100)
	if alarm:
		alarm = false
		memory = 2.25
		change_state("suspicion",.34)
		return 0
	if state=="search":
		if timer>0: return 0
		danger = false
		route_x = 1790
		change_state("return",0)
	if state in ["investigate","chase"]:
		point = clampf(point,WEST,PORT)
		if absf(point-position.x)<4 or (memory<=0 and danger):
			danger = false
			change_state("search",1.53)
			return 0
		return _toward(point,88)
	if state=="return":
		if absf(position.x-1790)>3: return _toward(1790,55)
		route_x = WEST
		change_state("tally",1.56)
	if state=="tally":
		if timer>0: return 0
		tally = true
		_sound("tally")
		change_state("patrol",0)
	if absf(position.x-route_x)<4:
		route_x = 1790 if route_x==WEST else WEST
		if route_x==WEST:
			change_state("tally",1.56)
			return 0
	state = "patrol"
	return _toward(route_x,48)

func receive(amount: int,force: float,execution:=false) -> void:
	if not lower or hp<=0: return
	danger = true
	super.receive(amount,force,execution)
	if hp>0 and state in ["search","patrol","return","tally","investigate"]:
		change_state("chase",0)

func _physics_process(delta: float) -> void:
	if not game.playing(): return
	if not lower:
		_rear(delta)
		return
	super._physics_process(delta)
