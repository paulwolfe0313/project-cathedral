extends RefCounted
# A weapon ray is always two-sided, including on jump-through ledges.
# Physics detects live bodies. The authored rects also catch internal starts,
# one-way backs, gate bars and lift decks that live in the prop layer.
const COVER_MASK := 1 | 4 | 16 | 32
const NONE := 2.0

static func entry(a: Vector2, d: Vector2, r: Rect2) -> float:
	var near_t := 0.0
	var far_t := 1.0
	for axis in 2:
		if is_zero_approx(d[axis]):
			if a[axis]<r.position[axis] or a[axis]>r.end[axis]:
				return NONE
			continue
		var lo := (r.position[axis]-a[axis])/d[axis]
		var hi := (r.end[axis]-a[axis])/d[axis]
		near_t = maxf(near_t,minf(lo,hi))
		far_t = minf(far_t,maxf(lo,hi))
		if near_t>far_t:
			return NONE
	return near_t

static func terrain(room,a: Vector2,b: Vector2) -> Dictionary:
	var delta := b-a
	var t := NONE
	var material := "stone"
	var obstacle
	if not delta.is_zero_approx():
		var ray := PhysicsRayQueryParameters2D.create(a,b,COVER_MASK)
		ray.hit_from_inside = true
		var hit := (room.get_world_2d() as World2D).direct_space_state.intersect_ray(ray)
		if not hit.is_empty():
			t = a.distance_to(hit.position)/delta.length()
			obstacle = hit.collider
			material = obstacle.get_meta("surface","stone")
	for r in room.stones:
		var u := entry(a,delta,r)
		if u<t-.00001:
			t = u
			material = "stone"
			obstacle = null
	for key in room.doorways:
		var p: Vector2 = room.marks[key]
		var lift: bool = room.District.rule(room.id,key)=="lift"
		if lift:
			var deck := p-Vector2(29,4)
			if room.game.ride and room.game.mode=="travel":
				deck.y = room.game.hero.position.y
			var u := entry(a,delta,Rect2(deck,Vector2(58,4)))
			if u<t:
				t = u
				material = "metal"
				obstacle = null
		if room.game.blocked(key).is_empty(): continue
		var plaster: bool = room.District.rule(room.id,key)=="seal"
		var ext := Vector2(26,60) if plaster else Vector2(17,49)
		var u := entry(a,delta,Rect2(p-ext,Vector2(ext.x*2,ext.y)))
		if u<t:
			t = u
			material = "stone" if plaster else "metal"
			obstacle = null
	if t>1: return {}
	return {"t":t,"at":a+delta*t,"surface":material,"body":obstacle}

static func clear(room,a: Vector2,b: Vector2) -> bool:
	return terrain(room,a,b).is_empty()

static func first(game,a: Vector2,b: Vector2,friendly:=false) -> Dictionary:
	var result := terrain(game.room,a,b)
	var best: float = result.get("t",NONE)
	var delta := b-a
	var actors: Array = game.foes if friendly else [game.hero]
	for actor in actors:
		if friendly and actor.hp<=0: continue
		for area in (actor.hurt_regions() if friendly else actor.regions()):
			var u := entry(a,delta,area)
			if u<best:
				best = u
				result = {"t":u,"at":a+delta*u,"actor":actor}
	return result

# Test the actual part of the edge inside the target. The origin is on
# the wielder, so an extended weapon cannot start on the far side of cover.
static func contact(room,origin: Vector2,edge: PackedVector2Array,area: Rect2,radius: float) -> bool:
	var delta := edge[1]-edge[0]
	var u := entry(edge[0],delta,area.grow(radius))
	if u>1: return false
	var pt := edge[0]+delta*u
	var inside := pt.clamp(area.position,area.end)
	return clear(room,origin,inside) and clear(room,edge[0],pt)

# Segment motion between consecutive *live* samples only. No extrapolation
# beyond the actual endpoints. Bound interpolation to half a collision
# diameter, testing terrain through the contact, not beyond the target.
static func swept_contact(room, origin: Vector2, previous: PackedVector2Array, edge: PackedVector2Array, areas: Array, radius: float) -> Vector2:
	if edge.size()!=2 or areas.is_empty(): return Vector2.INF
	var old := previous if previous.size()==2 else edge
	var distance := maxf(old[0].distance_to(edge[0]),old[1].distance_to(edge[1]))
	var steps := maxi(1,ceili(distance/maxf(1.0,radius)))
	# A room change or warp cannot project a strike across the map.
	if steps>72: steps = 1
	for i in range(1,steps+1):
		var t := float(i)/steps
		var a := old[0].lerp(edge[0],t)
		var d := old[1].lerp(edge[1],t)-a
		for box: Rect2 in areas:
			var u := entry(a,d,box.grow(radius))
			if u>1: continue
			var candidate := a+d*u
			var at := candidate.clamp(box.position,box.end)
			if clear(room,origin,at) and clear(room,a,candidate):
				return at
	return Vector2.INF
