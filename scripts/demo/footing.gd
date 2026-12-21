extends RefCounted

# The actors keep their existing world masks. Horizontal movement is swept
# against a separate, foot-anchored lane. No dynamic body becomes a floor.
const Trace := preload("trajectory.gd")
const PLAYER := Vector2(16,54)
const EPS := .001

static func bounds(center: Vector2,size: Vector2) -> Rect2:
	return Rect2(center - Vector2(size.x*.5,size.y),size)

static func solid(f) -> bool:
	return is_instance_valid(f) and f.hp>0 and f.holds_lane()

static func level(at: Vector2,height: float,other: Vector2,other_height: float) -> bool:
	return at.y>other.y-other_height+EPS and other.y>at.y-height+EPS

# Clamp to the first side plane, even if one tick would clear the far side.
# An actor touching or retreating from an edge never carries the other body.
static func sweep(x: float,dx: float,center: float,radius: float) -> float:
	if dx>0 and x<=center: return minf(dx,maxf(0,center-radius-x))
	if dx<0 and x>=center: return maxf(dx,minf(0,center+radius-x))
	return dx

static func clear_spot(p,at: Vector2,skip) -> bool:
	var box := bounds(at,PLAYER).grow(-EPS)
	for f in p.game.foes:
		if f!=skip and solid(f) and box.intersects(f.body_area()):
			return false
	var tr: Transform2D = p.global_transform
	tr.origin = at
	return not p.test_move(tr,Vector2.ZERO,null,.01,true)

static func grounded(p,at: Vector2) -> bool:
	var tr: Transform2D = p.global_transform
	tr.origin = at
	return p.test_move(tr,Vector2(0,3))

static func denial(p,f,from: Vector2,to: Vector2) -> String:
	if f.massive():
		if f.kind!="rusk": return "planted"
		if p.crossing!=f and (not f.slide_allowed(p) or (p.roll_tick>0 and not p.slide)): return "planted"
		if p.crossing==f and (not p.slide or f.airborne<28): return "lowering"
	var r: float = (PLAYER.x+f.size_px.x)*.5
	if (to.x-f.position.x)*p.roll_heading<r+EPS: return "short"
	if p.test_move(p.global_transform,to-from): return "wall"
	# During a contextual slide the physical body is temporarily shorter.
	# Revalidate the standing exit envelope as the room changes around it.
	if p.low_slide:
		for shoulder in [-7.9,0,7.9]:
			if not Trace.clear(p.game.room,to+Vector2(shoulder,-22),to+Vector2(shoulder,-54)):
				return "headroom"
	var start := from-Vector2(0,19)
	if not Trace.clear(p.game.room,start,to-Vector2(0,19)): return "door"
	var path := bounds(from,PLAYER).merge(bounds(to,PLAYER)).grow(-EPS)
	for other in p.game.foes:
		if other!=f and solid(other) and path.intersects(other.body_area()): return "crowd"
	# Both feet at exit, a supported path over the crossing. Reject a pit
	# before committing even when the far platform has enough room.
	for offset in [-6,6]:
		if Trace.clear(p.game.room,to+Vector2(offset,-2),to+Vector2(offset,4)): return "edge"
	for i in ceili(absf(to.x-from.x)/10):
		if not grounded(p,Vector2(from.x+p.roll_heading*10*i,from.y)): return "gap"
	return ""

static func begin_roll(p) -> void:
	p.crossing = null
	p.crossed = false
	p.body_stop = ""
	p.roll_exit = p.position+Vector2(p.roll_heading*p.ROLL_DISTANCE,0)
	p.roll_tick = 0
	if p.game and p.game.current=="yard":
		p.slide = false
		for f in p.game.foes:
			if f.kind=="rusk" and solid(f) and f.slide_allowed(p) and denial(p,f,p.position,p.roll_exit)=="":
				# Reserve both sides through the low portion. The first two
				# ticks tuck in place, so rechecking at first overlap is late.
				p.slide = true
				p.crossing = f
				p.entry_point = p.position
				break

static func abort(p,reason: String) -> void:
	var f = p.crossing
	p.crossing = null
	if not solid(f): return
	var r: float = (f.size_px.x+PLAYER.x)*.5
	if absf(p.position.x-f.position.x)>=r-EPS: return
	# Reserve the near side throughout the overlap. Never add distance on
	# interruption, even if the hero's pivot already passed the enemy pivot.
	var near := Vector2(f.position.x-r*p.roll_heading,p.position.y)
	if clear_spot(p,near,f) and not p.test_move(p.global_transform,near-p.position):
		p.position.x = near.x
	elif clear_spot(p,p.entry_point,f):
		p.position = p.entry_point
	p.body_stop = reason
	p.velocity.x = 0

static func can_step(p,to: Vector2) -> bool:
	for f in p.game.foes:
		if solid(f) and f.body_area().intersects(bounds(to,PLAYER).merge(bounds(p.position,PLAYER)).grow(-EPS)):
			return false
	return true

static func move_hero(p,delta: float) -> void:
	var start: Vector2 = p.position
	var dx: float = p.velocity.x*delta
	var y: float = p.position.y+p.velocity.y*delta
	if p.rolling>0:
		p.roll_tick += 1
		if p.crossing!=null:
			if not solid(p.crossing):
				p.crossing = null
				p.crossed = true
			else:
				var why := denial(p,p.crossing,start,p.roll_exit)
				if why!="":
					abort(p,why)
					dx = 0
	else:
		if p.crossing!=null: abort(p,"ended")
		p.body_stop = ""
	for f in p.game.foes:
		if not solid(f) or p.crossing==f: continue
		if not level(start,PLAYER.y,f.position,f.size_px.y) and not level(Vector2(start.x,y),PLAYER.y,f.position,f.size_px.y): continue
		var r: float = (PLAYER.x+f.size_px.x)*.5
		var stop := sweep(start.x,dx,f.position.x,r)
		if absf(dx-stop)<EPS: continue
		if p.rolling>0 and not p.crossed and p.crossing==null and dx*p.roll_heading>0 and p.body_stop=="":
			p.body_stop = denial(p,f,start,p.roll_exit)
			if p.body_stop=="":
				p.entry_point = Vector2(start.x+stop,start.y)
				p.crossing = f
				continue
		if p.body_stop=="": p.body_stop = "body"
		dx = stop
	p.velocity.x = dx/delta
	p.move_and_slide()
	if p.crossing!=null:
		var f = p.crossing
		var r: float = (PLAYER.x+f.size_px.x)*.5
		if (p.position.x-f.position.x)*p.roll_heading>=r-EPS:
			p.crossing = null
			p.crossed = true
		elif p.is_on_wall() or not p.is_on_floor():
			abort(p,"obstruction")
	resolve_hero(p,start)

# A jump may cross with genuine vertical clearance. Release the landing to
# the nearest free flank if vertical descent would put feet inside a body.
static func resolve_hero(p,prior: Vector2) -> void:
	for f in p.game.foes:
		if not solid(f) or f==p.crossing or not f.body_area().intersects(bounds(p.position,PLAYER).grow(-EPS)): continue
		var r: float = (PLAYER.x+f.size_px.x)*.5
		var side := 1 if prior.x>f.position.x else -1
		for direction in [side,-side]:
			var at := Vector2(f.position.x+direction*r,p.position.y)
			if clear_spot(p,at,f) and not p.test_move(p.global_transform,at-p.position):
				p.position.x = at.x
				p.velocity.x = 0
				p.body_stop = "landing"
				break

static func limit_enemy(f,dx: float) -> float:
	if not solid(f): return dx
	var p = f.game.hero
	var r: float = (PLAYER.x+f.size_px.x)*.5
	if p.health>0 and level(f.position,f.size_px.y,p.position,PLAYER.y):
		if p.crossing!=f:
			dx = sweep(f.position.x,dx,p.position.x,r)
			if p.crossing!=null:
				dx = sweep(f.position.x,dx,p.entry_point.x,r)
		else:
			# Allow the attack to continue while the hero rolls through,
			# but preserve both the exit and a fallback for interruption.
			var after: float = f.position.x+dx
			if (p.roll_exit.x-after)*p.roll_heading<r+EPS or (after-p.entry_point.x)*p.roll_heading<r-EPS:
				dx = 0
	for other in f.game.foes:
		if other==f or not solid(other): continue
		if level(f.position,f.size_px.y,other.position,other.size_px.y):
			dx = sweep(f.position.x,dx,other.position.x,(f.size_px.x+other.size_px.x)*.5)
	return dx
