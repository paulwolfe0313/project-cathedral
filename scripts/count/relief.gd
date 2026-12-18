extends "res://scripts/intake/watchman.gd"
# Trial-only relief officer. Reuse the royal patrol's two real commitments.
# Rusk is visibly suspended above the lane until this exchange is settled.
var chief

func create_art() -> Node2D:
	return Art.new()

func setup(session,key: String="yard.relief",row: Array=[]) -> void:
	super.setup(session,key,row)
	position = Vector2(593,299.85)
	patrol = Vector2(39,596)
	lower = true
	home_y = 300
	danger = true
	face = -1
	collision_layer = 8
	z_index = 3
	hp = 48
	maximum = hp
	change_state("confirm",.41)

func _sound(id: String) -> void:
	if id=="watch_swing": game.second.sound("check",position)
	if id=="watch_fall": game.second.sound("rusk_hurt",position)

func hurt_regions() -> Array:
	if hp==0: return []
	return [Rect2(world_at(motion.heart)-Vector2(11,15),Vector2(22,30)),
		Rect2(world_at(motion.head)-Vector2(7,7),Vector2(14,14)),
		Rect2(position-Vector2(10,27),Vector2(20,27))]

func has_contact(area: Rect2) -> bool:
	return not deferred_melee and not landed and not evaded and state=="strike" and motion.active and Trace.contact(game.room,position-Vector2(0,22),attack_edge(),area,contact_radius())

func receive(amount: int,force: float,_execution:=false) -> void:
	if hp<=0: return
	hp = maxi(0,hp-amount)
	game.fx.impact(position-Vector2(0,34),Color("f2cb97"),amount)
	if hp<=0: change_state("dead",.7)
	elif force>=2.5: change_state("stun",.38)

func _act(dt: float) -> float:
	if state in ["tell","strike","recover","stun","confirm","turn"] and (timer>0 or state in ["tell","strike"]):
		return super._act(dt)
	if state=="turn": face = facing_next
	state = "chase"
	var dx: float = game.hero.position.x-position.x
	if absf(dx)<56 and dx*face>0:
		_plan()
		return 0
	return _toward(game.hero.position.x,107)
