extends "res://scripts/demo/opponent.gd"
# The collection guard lives on the cell landing. No Watchman pass or brass hook.
const Cast = preload("res://scripts/last/cast.gd")
const WEST := 746.0
const EAST := 986.0
const CHECK := 64
var director
var figure := Node2D.new()
var pose := "wait"
var fraction := 0.0
var age := 0
var remaining := 0
var attempt := 0
var resolution := ""
var edge_before := PackedVector2Array()
var offset := 0
var acting := true
var recede := false
var recent := 0
var reagain := 0
var release_age := 21
var response := ""
var impact_face := 1
var injury := "hurt"

func enlist(stage) -> void:
	director = stage
	game = stage.g
	kind = "turnkey"
	uid = "intake.turnkey"
	set_meta("turnkey",true)
	base = [40,86,270,49,18,.35,.50,0,1.5]
	hp = 40
	maximum = 40
	size_px = Vector2(20,54)
	maximum_poise = 1.48
	poise = maximum_poise
	face = 1
	active = true
	art = figure
	motion = {"active":false}
	state = "escort"
	process_physics_priority = 1
	collision_layer = 0
	collision_mask = 0
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(figure)
	figure.draw.connect(show_actor)

func show_actor() -> void:
	Cast.paint(figure,"guard",Vector2.ZERO,face,pose,fraction,director.i.has("keys"))

func play_at(x: float,dir: int,action: String,t: float) -> void:
	position = Vector2(x,301.90)
	face = dir
	pose = action
	fraction = clampf(t,0,1)
	figure.queue_redraw()

func start_duel() -> void:
	acting = false
	if director.i.has("subdued"):
		hp = 0
		var floor_x := clampf(float(game.flags.get("last.rest_x",835)),WEST+11,EAST-13)
		play_at(floor_x,1 if game.flags.get("last.right",true) else -1,"down",0)
		state = "down"
		return
	play_at(821,1,"wait",0)
	begin_state("wait",154)

func begin_state(next: String,span:=0) -> void:
	state = next
	age = 0
	remaining = span
	motion.active = false
	edge_before.clear()
	if next=="tell":
		attempt += 1
		resolution = ""
		director.record("cue",attempt)
		director.sound("leather",-4,.85)
	elif next=="reach":
		director.sound("canvas",-6,1.24)
	elif next=="turn":
		director.sound("stone",-7,1.12)
	elif next=="down":
		director.sound("ring",-4,.83)

func holds_lane() -> bool:
	return hp>0 and not acting

func intangible() -> bool:
	return not holds_lane()

func armored() -> bool:
	return false

func hurt_regions() -> Array:
	if intangible(): return []
	var dip := roundf(4*sin(PI*fraction)) if pose=="hurt" else 0.0
	var lean := 3.0 if state=="strike" else 0.0
	return [Rect2(world_at(Vector2(lean,-31+dip))-Vector2(11,13),Vector2(22,26)),
		Rect2(world_at(Vector2(3+lean,-47+dip))-Vector2(7,7),Vector2(14,14)),
		Rect2(position-Vector2(9,21),Vector2(18,19))]

func receive(amount: int,force: float,_execution:=false) -> void:
	if intangible(): return
	var p = game.hero
	var broken_left := remaining if state=="stun" else 0
	var cut := state in ["tell","strike"] and resolution.is_empty()
	if cut: resolution = "interrupted"
	amount = mini(hp,amount)
	hp -= amount
	if break_lock<=0: poise = maxf(0,poise-force)
	decay = 1.45
	impact_face = 1 if p.position.x<position.x else -1
	guard_break = hp>0 and poise<=0 and break_lock<=0
	response = "down" if hp==0 else ("break" if guard_break else "hurt")
	game.fx.confirm(self,amount,response,p.strike_point)
	director.record(("interrupt " if cut else "accept ")+response,attempt)
	director.i.remember("hit_heavy" if p.heavy else "hit_light")
	if hp==0:
		begin_state("fall",42)
		play_at(clampf(position.x,WEST+11,EAST-13),face,"fall",0)
		director.knockout()
		return
	if guard_break:
		break_lock = 1.35
		poise = maximum_poise

	# A living fighter can yield ground after a pair of clean contacts.
	# Actual floor and distance determine whether this creates a miss.
	recede = recent>0 and not guard_break and broken_left<=0 and position.x+impact_face*25>WEST and position.x+impact_face*25<EAST
	recent = 0 if recede else 38
	injury = "hurt_rear" if impact_face==face else "hurt_high" if cut and age>=11 and age<=26 else "hurt"
	begin_state("stun" if guard_break or broken_left>0 else "flinch",43 if guard_break else maxi(12,broken_left))
	play_at(position.x,face,injury,.03)
	reagain = 22

func attack_edge() -> PackedVector2Array:
	var pt := Cast.tip("strike",fraction)
	var grip := Cast.grip("strike",fraction)
	return PackedVector2Array([world_at(pt.move_toward(grip,minf(8,pt.distance_to(grip)*.45))),world_at(pt)])

func contact_radius() -> float:
	return 3.0

func strike_test(p) -> void:
	if not resolution.is_empty() or not motion.active: return
	var edge := attack_edge()
	var touch := Trace.swept_contact(game.room,world_at(Vector2(0,-29)),edge_before,edge,p.regions(),3.0)
	edge_before = edge
	if not touch.is_finite() or (touch.x-position.x)*face<0: return
	if p.invulnerable>0 or p.inspect_safe or p.story_locked:
		resolution = "dodge" if p.rolling>0 else "protected"
	else:
		var before: int = p.health
		p.hit(18,face,"cudgel",touch,225)
		resolution = "hit" if p.health<before else "denied"
	director.record(resolution,attempt)

func brake_step(dx: float) -> float:
	var travel := Footing.limit_enemy(self,clampf(position.x+dx,WEST,EAST)-position.x)
	position.x += travel
	gait = fposmod(gait+absf(travel)/42.0,1)
	return travel

func _physics_process(dt: float) -> void:
	if acting or not game.playing(): return
	var p = game.hero
	age += 1
	remaining -= 1
	recent = maxi(0,recent-1)
	decay = maxf(0,decay-dt)
	break_lock = maxf(0,break_lock-dt)
	if decay<=0: poise = move_toward(poise,maximum_poise,dt*.65)
	var dx: float = p.position.x-position.x
	var dist := absf(dx)
	var forward := dx*face
	var level := absf(p.position.y-position.y)<18
	match state:
		"fall":
			pose = "fall"
			fraction = age/42.0
			if age==22: director.sound("land",-1,.78)
			if age==29: director.sound("wood",-2,1.16)
			if remaining<=0: begin_state("down")
		"down":
			pose = "down"
			fraction = (age%164)/164.0
		"flinch","stun":
			if recede and age<=12: brake_step(impact_face*2.06)
			elif age<=5: brake_step(impact_face*(1.7 if guard_break else .9))
			pose = injury
			fraction = age/43.0 if guard_break else age/22.0
			if remaining<=0:
				director.record("ready",attempt)
				begin_state("consider")
		"wait":
			pose = "wait"
			fraction = (age%92)/92.0
			if age==52: director.sound("wood",-7,1.15)
			if remaining<=0 or dist<51: begin_state("reach",24)
		"reach":
			pose = "reach"
			fraction = age/24.0
			if forward>37: brake_step(face*1.35)
			if remaining<=0: begin_state("consider")
		"turn":
			pose = "turn"
			fraction = age/12.0
			if remaining<=0:
				face = -face
				begin_state("consider")
		"consider":
			if forward<0:
				begin_state("turn",12)
			elif level and dist<=37 and _clear(position-Vector2(0,28),p.position-Vector2(0,28)):
				if dist<32 and position.x-face*11>WEST and position.x-face*11<EAST:
					pose = "retreat"
					fraction = gait
					brake_step(-face*1.5)
				else:
					pose = "strike"
					fraction = 0
					begin_state("tell")
			else:
				pose = "walk" if dist>36 else "wait"
				if dist>35:
					brake_step(face*minf(1.56,(dist-34)*.24))
					if age%17==0: director.sound("stone",-7,.97)
				fraction = gait
		"tell","strike","recover":
			var tick := age
			if tick==release_age:
				state = "strike"
				director.record("release",attempt)
				director.sound("flight",-6,.86)
			var key := roundi(21.0*tick/release_age) if tick<release_age else tick-release_age+21
			if key==34:
				if resolution=="": resolution = "miss"
				director.record("recover "+resolution,attempt)
				state = "recover"
			pose = "strike"
			fraction = clampf(key/64.0,0,1)
			motion.active = key>=27 and key<34
			if motion.active: strike_test(p)
			if key>=CHECK:
				begin_state("consider")
				director.record("ready",attempt)
	if reagain>0:
		reagain -= 1
		if state=="consider" and reagain>0:
			pose = injury
			fraction = 1.0-reagain/22.0
	figure.queue_redraw()
