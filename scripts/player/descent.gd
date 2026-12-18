extends RefCounted

# Distances are measured along +Y from the last solid foot support. Never
# integrate airborne time or substitute the high point of a jump for takeoff.
const H := 56.0
const HEIGHTS := [168,224,336,448,560]
const LOSS := [0.0,.10,.38,.75,1.0]
const MIN_SPEED := 285.0
var active := false
var start_y := 0.0
var distance := 0.0
var peak := 0.0
var cry_tick := -1
var gasp := false
var voiced := false
var staggered := false
var last := {}
var impacts := 0
var event_count := 0
var glance := false

static func cost(height: float,speed: float,maximum: int) -> int:
	var px := roundi(height)
	if px<=HEIGHTS[0] or speed<MIN_SPEED: return 0
	if px>=HEIGHTS[-1]: return maximum
	for i in range(1,HEIGHTS.size()):
		if px<=HEIGHTS[i]:
			var t := inverse_lerp(HEIGHTS[i-1],HEIGHTS[i],px)
			return clampi(roundi(lerpf(LOSS[i-1],LOSS[i],t)*maximum),1,maximum-1)
	return 0

func silence(p) -> void:
	if voiced:
		var director = p.game.get("second")
		if director: director.stop_cry()
		voiced = false

func lost(p,delta: float) -> void:
	# Unsupported death at a district pit. Fade only this fall's cry,
	# never a different clip that has since borrowed its sound slot.
	var d = p.game.get("second")
	if voiced and d and is_instance_valid(d.cry) and d.cry.stream==d.cry_clip:
		d.cry.volume_db -= delta*64
		if d.cry.volume_db> -40: return
	reset(p)

func reset(p) -> void:
	silence(p)
	active = false
	distance = 0
	peak = 0
	cry_tick = -1
	gasp = false
	staggered = false
	glance = false

func translate(offset_y: float) -> void:
	# For continuous geometry only. A true warp goes through place() instead.
	if active: start_y += offset_y

static func cue(p,id: String) -> void:
	var director = p.game.get("second")
	if director: director.sound(id,p.global_position)

func clear_below(p,dx: float,depth: float) -> bool:
	var from: Vector2 = p.global_position+Vector2(dx,-1)
	var ray := PhysicsRayQueryParameters2D.create(from,from+Vector2(0,depth+1),p.collision_mask)
	return p.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func update(p,before: Vector2,down: float) -> void:
	if p.is_on_floor():
		if active: land(p,down)
		# Probe only every few ticks while standing beside an exposed lip.
		if Engine.get_physics_frames()%5==0:
			glance = clear_below(p,p.facing*24,3*H)
		return
	if not active:
		active = true
		start_y = before.y
	distance = maxf(0,p.position.y-start_y)
	peak = maxf(peak,down)
	if down<MIN_SPEED or distance<1.65*H or cry_tick>=0: return
	# The caller is unsupported. Respect narrow ledges on either side and
	# the actual drop-through collision mask; no scream on a short jump.
	# Include the half-pixel rounding tolerance and collision safe margin.
	var probe := maxf(60,3*H+.75-distance)
	for dx in [-7,0,7]:
		if not clear_below(p,dx,probe): return
	if not gasp:
		gasp = true
		cue(p,"fall_gasp")
		cue(p,"fall_air")
	if distance>=2.5*H:
		cry_tick = Engine.get_physics_frames()
		voiced = true
		cue(p,"fall_cry")

func land(p,down: float) -> void:
	var floor_v := 0.0
	var surface: String = p.game.foley.surface(p.global_position)
	for i in p.get_slide_collision_count():
		var contact: KinematicCollision2D = p.get_slide_collision(i)
		if contact.get_normal().dot(Vector2.UP)<.7: continue
		floor_v = contact.get_collider_velocity().y
		var body = contact.get_collider()
		if body: surface = body.get_meta("surface",surface)
		break
	var loss: int = roundi(p.position.y-start_y)
	var relative := down-floor_v
	var actual := maxf(relative,peak-floor_v) if staggered else relative
	var damage := cost(loss,actual,p.max_hp)
	var tick := Engine.get_physics_frames()
	var lethal: bool = damage>=p.health and damage>0
	var impact := ("fall_crunch" if lethal else "fall_hard") if damage else ""
	impacts += 1
	last = {"start":start_y,"contact":p.position.y,"loss":loss,"speed":relative,
		"support_speed":floor_v,"surface":surface,"hp":p.health,"charge":damage,
		"voice":cry_tick,"gasp":gasp,"tick":tick,"impact":impact,"bound":p.game.bound}
	reset(p)
	if damage<=0 or p.health<=0: return
	event_count += 1
	cue(p,impact)
	if lethal and not p.game.sound.library.available("fall_crunch"):
		# The catalog fallback is a sharp metal hit. Give it a lower body
		# at the same contact tick until a dedicated crunch replaces it.
		p.game.sound.play_cue("land",p.global_position,{"pitch":.61,"db":4,"priority":6,"loop":false})
	p.game.sound.one(surface,p.global_position,-2,.94)
	if p.game.gear.armor!="" or p.game.gear.weapon!="": cue(p,"fall_gear")
	p.impact_floor(damage)
	last["after"] = p.health
	last["brace"] = p.fall_brace
