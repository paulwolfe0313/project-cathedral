extends CharacterBody2D

const Art = preload("opponent_art.gd")
# HP, speed, view, reach, damage, tell, recovery, brass, poise
const STATS := {
	"sentinel":[54,74,235,52,17,0.49,0.73,14,1.0],
	"archer":[41,67,280,240,14,0.66,1.03,16,1.0],
	"guardian":[124,47,245,81,32,0.89,1.05,32,2.6],
	"antler":[805,94,980,91,42,0.85,0.86,186,8.0],
	"pell":[420,63,900,99,24,0.76,0.94,94,6.0]
}
const TITLES := {"sentinel":"Fallen Sentinel", "archer":"Wick Archer", "guardian":"Hollow Guardian",
	"antler":"The Antler Below", "pell":"Pell, Keeper of Wicks"}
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

func setup(session, key: String, row: Array) -> void:
	game = session
	uid = key
	kind = row[0]
	base = STATS[kind]
	maximum = base[0]
	hp = maximum
	boss = kind in ["pell","antler"]
	patrol = Vector2(row[2],row[3])
	position = Vector2(row[1],game.room.ground-0.2)
	size_px = Vector2(69,94) if boss else (Vector2(32,55) if kind=="guardian" else Vector2(22,39))
	collision_mask = 1
	collision_layer = 8
	var body := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size_px
	body.shape = rect
	body.position.y = -size_px.y/2
	add_child(body)
	add_child(Art.new())
	z_index = 3

func hurtbox() -> Rect2:
	return Rect2(position-Vector2(size_px.x/2,size_px.y),size_px)

func change_state(next: String, seconds: float) -> void:
	state = next
	timer = seconds
	duration = maxf(seconds,0.001)

func receive(amount: int, force: float) -> void:
	if hp<=0:
		return
	if boss and not active:
		_engage()
	hp = maxi(0,hp-amount)
	blink = 0.115
	game.fx.impact(position-Vector2(0,size_px.y*0.67),Color("ffcb70"),amount)
	poise += force
	decay = 1.1
	if hp==0:
		change_state("dead",0.55)
		game.defeated(self)
	elif poise>=base[8] and state not in ["stun","transform"] and (not boss or state=="recover"):
		poise = 0
		change_state("stun",0.29 if not boss else 0.52)
		velocity.x = signf(position.x-game.hero.position.x)*104

func _engage() -> void:
	active = true
	game.boss = self
	game.say(TITLES[kind])
	change_state("intro",1.35)

func _plan() -> void:
	cycle += 1
	aim = game.hero.position-Vector2(0,18)
	landed = false
	var tell: float = base[5]
	match kind:
		"antler":
			move = ["rush","root","rush","tines" if phase==2 else "root"][cycle%4]
			tell = 1.08 if move=="rush" else 0.84
			caught = false
			_mirror_pattern()
		"archer":
			move = "arrow"
		"pell":
			move = ["shears","wax","cut","wax","shears"][cycle%5]
			if cycle==1:
				move = "shears"
			tell = 0.96 if move=="wax" else (0.68 if move=="shears" else 0.84)
		_:
			move = "cut"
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

func _release() -> void:
	change_state("strike",0.25)
	var pos := position-Vector2(0,28)
	match move:
		"rush":
			change_state("strike",0.52)
		"arrow":
			game.fx.arrow(pos,aim,base[4])
		"wax":
			var target_x := clampf(aim.x,156,game.room.dim.x-66)
			game.fx.trap("wax",target_x,0.5,1.95,19)
			if phase==2:
				game.fx.trap("wax",clampf(target_x-face*102,156,game.room.dim.x-66),0.86,2.35,21)
		"shears","cut":
			if boss and phase==2:
				game.fx.trap("wick",position.x-face*42,0.42,2.25,16)

func hit_zone() -> Rect2:
	var reach: float = base[3]
	var height: float = 26 if move=="shears" else (69 if boss else size_px.y)
	if move=="shears":
		reach += 17
	return Rect2(position+Vector2(-8 if face>0 else -reach,-height),Vector2(reach+8,height))

func _act(delta: float) -> void:
	var offset: Vector2 = game.hero.position-position
	var distance := absf(offset.x)
	var step := 0.0
	if state in ["stun","recover","intro","transform"]:
		if state=="stun":
			step = move_toward(velocity.x,0,515*delta)
		if timer<=0:
			state = "patrol"
	elif state=="tell":
		if timer<=0:
			_release()
	elif state=="strike":
		if move in ["cut","shears","rush"]:
			step = face*(156 if boss else 86)
			if move=="rush":
				step = face*(598 if phase==2 else 526)
				if game.room.drained and absf(position.x-520)<58:
					game.room.drained = false
					game.room.props.queue_redraw()
					caught = true
					step = 0
					timer = 0
			if not caught and not landed and game.hero.receives(hit_zone()):
				game.hero.hit(base[4]+(3 if phase==2 else 0),face)
				landed = true
		if timer<=0:
			change_state("recover",2.05 if caught else float(base[6])*(0.83 if phase==2 else 1.0))
	elif boss and not active:
		if distance<380 or (kind=="pell" and game.hero.position.x>206):
			_engage()
	elif boss and hp<=maximum/2 and phase==1:
		phase = 2
		change_state("transform",1.25)
		game.fx.burst(position-Vector2(0,64),Color("ff7228") if kind=="pell" else Color("85ffff"))
		game.say("The mould breaks" if kind=="pell" else "The water mirrors your step")
	elif boss or (distance<base[2] and absf(offset.y)<112):
		state = "chase"
		face = 1 if offset.x>=0 else -1
		if kind=="antler" and distance<405:
			_plan()
		elif kind=="archer" and distance<114 and position.x-face*8>patrol.x and position.x-face*8<patrol.y:
			step = -face*base[1]
		elif distance<base[3]-8 and (kind=="archer" or absf(offset.y)<size_px.y+12):
			_plan()
		elif boss and distance<330 and cycle%2==1:
			_plan()
			move = "wax"
		else:
			step = face*base[1]
	else:
		state = "patrol"
		if position.x<=patrol.x+2:
			face=1
		if position.x>=patrol.y-2:
			face=-1
		step=face*base[1]*0.38
	velocity.x = step
	velocity.y = minf(500,velocity.y+1100*delta)
	move_and_slide()
	position.x = clampf(position.x,patrol.x,patrol.y)

func _physics_process(delta: float) -> void:
	if not game.playing():
		return
	var before := position.x
	timer -= delta
	time += delta
	blink = maxf(0,blink-delta)
	decay -= delta
	if decay<=0:
		poise = 0
	if state=="dead":
		if timer<=0:
			visible = false
			set_physics_process(false)
	else:
		_act(delta)
	if kind=="sentinel":
		get_child(1).march(position.x-before)
	get_child(1).queue_redraw()
