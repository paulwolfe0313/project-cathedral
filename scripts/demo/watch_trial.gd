extends "res://scripts/demo/opponent.gd"

# Production and the revised comparisons share this actor. The original
# motion atlas and the four-way control markers remain separate.
const Trial := preload("res://scripts/player/trial_mode.gd")
const REELS := "res://assets/characters/enemies/watch_trial/"
static var control_marks := {}
var tuned := false
var deferred_melee := false
var evaded := false
var flinch := 0.0
var trial_art := false

func setup(session, key: String, row: Array) -> void:
	tuned = Trial.tuned(session)
	super.setup(session,key,row)

func create_motion():
	var cursor = Motion.new(kind,REELS)
	# B shares the trial texture but uses the original four anatomical markers.
	# Loading just those numbers avoids retaining a second set of full atlases.
	if not tuned:
		if not control_marks.has(kind):
			var path := Motion.PATH+kind+".points.json"
			control_marks[kind] = JSON.parse_string(FileAccess.get_file_as_string(path)).frames
		cursor.data = cursor.data.duplicate()
		cursor.data.marks = control_marks[kind]
		cursor.seek("idle",0)
	trial_art = true
	return cursor

func _plan() -> void:
	evaded = false
	super._plan()
	if tuned and move in SHOTS:
		aim = game.hero.regions()[1].get_center()

func _act(delta: float) -> float:
	var tracking := tuned and state=="tell" and move in SHOTS and timer>duration*.45
	var speed := super._act(delta)
	# The fixed -21 target is below the standing player's last region at -25.
	# Aim at the moving torso, still honoring loss of sight and the 55% lock.
	if tracking and state=="tell" and (game.hero.position.x-position.x)*face>=0:
		aim = game.hero.regions()[1].get_center()
	return speed

func _release() -> void:
	evaded = false
	if tuned and kind=="wraith":
		# The parent updates hovering after release. Sample the same height
		# before firing so a chime leaves the drawn palm on the launch tick.
		position.y = home_y-16+sin(time*2.9)*10
	super._release()

func receive(amount: int, force: float, execution := false) -> void:
	var prior := hp
	super.receive(amount,force,execution)
	if tuned and hp>0 and hp<prior and state in ["chase","guard","idle","patrol","investigate","retreat"]:
		# Never delay a transition, truncate a telegraph or add stun-lock.
		flinch = .15
		_pose()
		art.queue_redraw()

func _pose() -> void:
	super._pose()
	if flinch>0 and state in ["chase","guard","idle","patrol","investigate","retreat"]:
		motion.seek("hurt",1.0-flinch/.15)

func _strike() -> float:
	# Time the separate ground shock to stone contact. The original clock
	# requests it as soon as 31% of the arc elapses, often still in midair.
	if tuned and move in ["slam","crush"] and not volley and motion.tip.y < -14 and timer>0:
		volley = true
		var speed := super._strike()
		volley = false
		return speed
	var speed := super._strike()
	if tuned and kind=="sentinel" and move=="cut" and state=="recover" and not landed:
		# A full roll through a missed cut leaves ~78 px to close. Sixteen
		# ticks only bought the turn. Give the miss ten more recovery ticks.
		duration = 26.0/60.0
		timer = duration
		cooldown = duration
	return speed

func has_contact(target: Rect2) -> bool:
	return not deferred_melee and not evaded and super.has_contact(target)

func _physics_process(delta: float) -> void:
	if not tuned or not game.playing():
		super._physics_process(delta)
		return
	flinch = maxf(0,flinch-delta)
	# Resolve swinging weapons against the actual post-slide position.
	var pre_move := swing_epoch
	deferred_melee = true
	super._physics_process(delta)
	deferred_melee = false
	if hp<=0 or not game.playing() or state!="strike" or move in SHOTS or move in SPELLS or landed or evaded or caught or not motion.active:
		sweep_edge.clear()
		return
	if game.physical and pre_move!=swing_epoch:
		sweep_edge.clear()
	var token := swing_epoch
	for region in game.hero.regions():
		if not has_contact(region):
			continue
		# Consume the contact even when protected. Preserve the longer
		# Guardian whiff recovery unless it actually caused injury.
		if token!=swing_epoch or state!="strike" or hp<=0: return
		var before: int = game.hero.health
		var edge := attack_edge()
		game.hero.hit(base[4]+(3 if phase==2 else 0)+(5 if blessed>0 else 0),
			-face if move=="grab" else face,kind,impact_point if game.physical else region.get_center(),
			absf(velocity.x)+edge[0].distance_to(edge[1])/maxf(.1,duration))
		landed = game.hero.health<before
		evaded = not landed
		break
	if game.physical: sweep_edge = attack_edge()
