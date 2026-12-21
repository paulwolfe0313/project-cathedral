extends Node2D
# A suspended route is transient. Only the permanent shortcuts live in Chronicle.
const Layout = preload("layout.gd")
const CAR_Y := 599.0
const TOP := 300.0
const LIFT_X := 497
const CYCLE := 8.0
const DWELL := 1.05
var g
var worker
var deck: AnimatableBody2D
var painter
var zone := ""
var clock := 0.0
var move_start := 0.0
var move_target := CAR_Y
var lift_elapsed := 0.0
var moving := false
var sluice := 0.0
var stair := 0.0
var pebble := -1.0
var stone_landed := false
var deck_point := Vector2.ZERO
var deck_index := -1

func mount(game) -> void:
	g = game
	zone = g.current
	texture_filter = TEXTURE_FILTER_NEAREST
	process_physics_priority = -35
	sluice = float(g.second.has("sluice"))
	stair = float(g.second.has("stair"))
	match zone:
		"ropewalk":
			# A filled pier under the vestibule stops down+jump dropping through
			# a great depth on the approach to the gate.
			g.room._stone(Rect2(858,218,502,602))
			_platform(Vector2(453,218),110)
		"lift":
			move_target = TOP if g.hero.position.y<350 else CAR_Y
			_platform(Vector2(LIFT_X,move_target),134)
		"cistern":
			# Short maintenance treads lead to the dry east gate under the gauge.
			for j in range(1,6):
				g.room._stone(Rect2(1029+j*19,344+j*24,21,9))
			if not g.fallen.has("cistern.raker") and ResourceLoader.exists("res://scripts/count/raker.gd"):
				worker = load("res://scripts/count/raker.gd").new()
				worker.setup(g,"cistern.raker",["penitent",571,325,827,492])
				g.room.add_child(worker)
				g.foes.append(worker)
	if ResourceLoader.exists("res://scripts/count/gallery.gd"):
		painter = load("res://scripts/count/gallery.gd").new()
		add_child(painter)
		painter.mount(self)

func _platform(at: Vector2,width: int) -> void:
	deck = AnimatableBody2D.new()
	deck.collision_layer = 4
	deck.collision_mask = 0
	deck.sync_to_physics = true
	deck.set_meta("surface","wood" if zone=="ropewalk" else "metal")
	var shape := CollisionShape2D.new()
	shape.one_way_collision = true
	shape.one_way_collision_margin = 3
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(width,12)
	shape.position = Vector2(0,6)
	deck.add_child(shape)
	deck_point = at
	deck.position = at
	add_child(deck)
	# The player uses this room-local list to allow deliberate drop-through.
	deck_index = g.room.stones.size()
	g.room.stones.append(Rect2(at-Vector2(width*.5,0),Vector2(width,12)))

func aboard() -> bool:
	return absf(g.hero.position.x-LIFT_X)<62 and absf(g.hero.position.y-deck_point.y)<4

func lift_prompt() -> String:
	if moving: return "Service lift in motion"
	if aboard(): return "Descend to the pit" if deck_point.y==TOP else "Ride to the landing"
	if absf(g.hero.position.y-deck_point.y)<5: return "Step onto the lift"
	return "Call the service lift"

func call_lift() -> bool:
	if zone!="lift" or moving or not g.hero.is_on_floor(): return false
	var on_landing: bool = absf(g.hero.position.y-TOP)<5
	if not on_landing and absf(g.hero.position.y-CAR_Y)>5: return false
	if absf(g.hero.position.y-deck_point.y)<5 and not aboard(): return false
	move_start = deck_point.y
	move_target = TOP if move_start>TOP else CAR_Y
	lift_elapsed = 0.0
	moving = true
	g.second.sound("lift_latch",deck_point)
	return true

func _physics_process(dt: float) -> void:
	if not g or not g.playing(): return
	clock += dt
	if g.second.has("sluice") and sluice<1:
		var old := sluice
		sluice = minf(1,sluice+dt*.38)
		if zone=="cistern":
			if old<.36 and sluice>=.36: g.sound.one("chain",Vector2(902,344),-5,.84)
			if sluice==1.0: g.sound.one("lock",Vector2(902,344),-3,.75)
	if g.second.has("stair"): stair = minf(1,stair+dt*.89)
	if zone=="ropewalk":
		# Dwell briefly flush with both edges, without a discontinuity at reversal.
		var phase := absf(fposmod(clock,CYCLE)-CYCLE*.5)
		var prior := absf(fposmod(clock-dt,CYCLE)-CYCLE*.5)
		if (prior<=DWELL and phase>DWELL) or (prior>=CYCLE*.5-DWELL and phase<CYCLE*.5-DWELL):
			g.sound.one("rope",deck_point,-7,.86)
		if (prior>DWELL and phase<=DWELL) or (prior<CYCLE*.5-DWELL and phase>=CYCLE*.5-DWELL):
			g.sound.one("wood",deck_point,-4,.71)
		deck_point.x = lerpf(637,453,smoothstep(DWELL,CYCLE*.5-DWELL,phase))
		deck.position = deck_point
		if pebble<0 and g.hero.position.x<355: pebble = 0
		if pebble>=0 and pebble<1.45:
			pebble += dt
			if pebble>=1.35 and not stone_landed:
				stone_landed = true
				g.second.sound("rope_drop",Vector2(110,819))
	elif zone=="lift" and moving:
		lift_elapsed += dt
		deck_point.y = lerpf(move_start,move_target,smoothstep(.16,2.8,lift_elapsed))
		deck.position = deck_point
		if lift_elapsed>=2.8:
			moving = false
			g.second.sound("lift_latch",deck_point)
	if deck_index>=0:
		var deck_size: Vector2 = g.room.stones[deck_index].size
		g.room.stones[deck_index] = Rect2(deck.position-Vector2(deck_size.x*.5,0),deck_size)
