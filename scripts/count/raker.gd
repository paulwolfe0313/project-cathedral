extends "res://scripts/demo/opponent.gd"
# A grate tender. Preserve the existing soft enemy footprint, poise and roll
# reservations, but only the bent tooth on the *return* is a damaging edge.
const RAKE := "res://assets/characters/enemies/count/raker"
const SHEET = preload("res://assets/characters/enemies/count/raker.png")
const STATION := 571.
const STRIDE := 44.
const Marks := preload("res://scripts/veyr/marks.gd")
var previous := -1

class Reel extends RefCounted:
	var index := 0
	var clip := ""
	var heart := Vector2.ZERO
	var head := Vector2.ZERO
	var hilt := Vector2.ZERO
	var tip := Vector2.ZERO
	var active := false
	var marks: Array
	var spans := {}

	func _init() -> void:
		marks = JSON.parse_string(FileAccess.get_file_as_string(RAKE+".points.json")).frames
		for tag in JSON.parse_string(FileAccess.get_file_as_string(RAKE+".json")).meta.frameTags:
			spans[tag.name] = Vector2i(tag.from,1+tag.to-tag.from)

	func seek(tag: String,t: float) -> void:
		clip = tag
		var span: Vector2i = spans[tag]
		index = span.x+clampi(floori(span.y*t),0,span.y-1)
		var row: Array = marks[index]
		heart = Vector2(row[0],row[1])
		head = Vector2(row[2],row[3])
		hilt = Vector2(row[4],row[5])
		tip = Vector2(row[6],row[7])
		active = row[8]

func create_motion():
	return Reel.new()

func create_art() -> Node2D:
	return Node2D.new()

func setup(session,key: String,row: Array) -> void:
	super.setup(session,key,row)
	# Borrow the unarmoured revenant pain and death sounds only.
	base = [62,60,184,91,16,.805,.85,10,1.22]
	maximum = base[0]
	hp = maximum
	move = "rake"
	art.texture_filter = TEXTURE_FILTER_NEAREST
	art.draw.connect(_paint)
	change_state("idle",0)

func _paint() -> void:
	art.draw_set_transform(Vector2.ZERO,0,Vector2(face,1))
	var idx: int = motion.index
	var src := Rect2(idx%8*176,floori(idx/8.)*96,176,96)
	var dye := Color(1.6,1.18,1.1) if blink>.06 else Color.WHITE
	if motion.clip=="set" or motion.clip=="listen" or (motion.clip=="idle" and floori(time/1.4)%3==2):
		Marks.stance(art,idx+8 if idx<12 else idx,Vector2.ZERO,dye)
		return
	art.draw_texture_rect_region(SHEET,Rect2(-56,-88,176,96),src,dye)
	var row: Array = motion.marks[idx]
	if motion.clip!="collapse":
		Marks.acting(art,6,motion.tip,idx%8 if motion.clip=="idle" else 5)
	if motion.clip=="reap":
		var stage := clampi(idx-20,0,7)
		var near_hand := Vector2(row[9],row[10])
		var far_hand := Vector2(row[11],row[12])
		Marks.acting(art,4,near_hand,stage)
		Marks.acting(art,4,far_hand,7-stage)
	if game.clean_view or not game.fx.enabled or game.hud.prefs.values[4]: return
	if motion.clip=="idle" and idx>=3:
		Marks.contact(art,3,Vector2(motion.tip.x*face,0),idx-3,face)
	if motion.clip=="wade":
		var foot := 13 if idx<16 else 15
		Marks.contact(art,3,Vector2(row[foot]*face,0),floori(fposmod(gait*2,1)*6),face)
	if idx>=29 and idx<=34:
		Marks.contact(art,11,Vector2(motion.tip.x*face,0),idx-29,-face)

func change_state(next: String,seconds: float) -> void:
	state = next
	timer = seconds
	duration = maxf(seconds,.001)
	if next=="tell": game.second.sound("drain_warn",position)
	if next=="strike":
		landed = false
		cycle += 1
	_pose()
	art.queue_redraw()

func _pose() -> void:
	if not motion: return
	var t := clampf(1.-timer/duration,0,1)
	match state:
		"alert","turn": motion.seek("listen",t)
		"tell": motion.seek("set",t)
		"strike": motion.seek("reap",t)
		"recover": motion.seek("haul",t)
		"stun": motion.seek("break",t)
		"dead": motion.seek("collapse",t)
		"chase","return": motion.seek("wade",gait)
		_: motion.seek("idle",fposmod(time/1.4,1.))

func _act(dt: float) -> float:
	# Both the line of attack and the heavy rake's orientation are committed
	# through the warning, extension, pull and release.
	if state=="tell":
		if timer<=0: change_state("strike",.276)
		return 0
	if state=="strike":
		if timer<=0: change_state("recover",.85)
		return 0
	if timer>0:
		if state=="stun": return move_toward(velocity.x,0,515*dt)
		return 0
	var target: Vector2 = game.hero.position
	var dx := target.x-position.x
	var sees := absf(target.y-position.y)<42 and absf(dx)<float(base[2]) and _clear(world_at(motion.head),target-Vector2(0,20))
	if sees:
		var fresh := memory<=0 or dx*face<0
		memory = 1.35
		if fresh:
			face = 1 if dx>0 else -1
			change_state("alert",.4)
			return 0
		if absf(dx)<=float(base[3]):
			change_state("tell",.805)
			return 0
		if position.x+face*2>patrol.x and position.x+face*2<patrol.y:
			state = "chase"
			return face*60.
	if absf(position.x-STATION)>1.5:
		state = "return"
		face = 1 if position.x<STATION else -1
		return face*45.
	state = "idle"
	face = -1
	return 0

func contact_radius() -> float:
	return 4.

func _physics_process(dt: float) -> void:
	if not game.playing(): return
	var at := position.x
	var old_gait := gait
	super._physics_process(dt)
	if state=="dead": return
	# The artist planted each boot for half of a 44px stride.
	gait = fposmod(old_gait+absf(position.x-at)/STRIDE,1.)
	_pose()
	if previous!=motion.index:
		previous = motion.index
		if previous==29: game.second.sound("drain_hook",world_at(motion.tip))
		if previous==4 and absf(game.track.x-position.x)<343: game.second.sound("drain_rake",world_at(motion.tip))
	if state=="strike" and motion.active and not landed:
		for region in game.hero.regions():
			if has_contact(region):
				game.hero.hit(base[4],-face,"rake",region.get_center(),234.)
				landed = true
				break
