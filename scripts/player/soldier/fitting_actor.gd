extends "res://scripts/player/keeper.gd"

const Soldier = preload("soldier_art.gd")
const Rig = preload("soldier_rig.gd")
var art
var bonus := Vector4i.ZERO

func _enter_tree() -> void:
	art = $Art
	art.set_script(Soldier)
	art.position = Vector2.ZERO
	# The instanced prototype owns a shared shape resource. Never mutate it.
	$Body.shape = RectangleShape2D.new()
	scale_body(1)

func scale_body(index: int) -> void:
	art.rig.select(index)
	var body: Rect2 = art.rig.physical()
	$Body.shape.size = body.size
	$Body.position = body.get_center()

func apply_jewelry() -> void:
	# Apply changes only to this disposable actor, relative to its current build.
	var next: Vector4i = art.kit.bonuses()
	max_hp += next.x-bonus.x
	max_sp += next.y-bonus.y
	stamina_rate += next.z-bonus.z
	flask_value += next.w-bonus.w
	health = mini(health,max_hp)
	stamina = minf(stamina,max_sp)
	bonus = next

func regions() -> Array[Rect2]:
	var boxes: Array[Rect2] = art.rig.regions(art.pose)
	for i in boxes.size():
		var rect := boxes[i]
		if facing<0:
			rect.position.x = -rect.end.x
		rect.position += position
		boxes[i] = rect
	return boxes

func receives(zone: Rect2) -> bool:
	var local := Rect2(zone.position-position,zone.size)
	if facing<0:
		local.position.x = -local.end.x
	return art.rig.takes_hit(art.pose,local)

func struck_by_bolt(point: Vector2) -> bool:
	return receives(Rect2(point-Vector2(3,3),Vector2(6,6)))

func edge() -> PackedVector2Array:
	var segment: PackedVector2Array = art.rig.blade(art.pose,art.kit.selected[5],swing_angle() if swing_time>0 else INF)
	for i in segment.size():
		segment[i] = position+segment[i]*Vector2(facing,1)
	return segment

func blade() -> Rect2:
	var seg := edge()
	if seg.is_empty():
		return Rect2(position,Vector2.ZERO)
	return Rect2(seg[0],seg[1]-seg[0]).abs().grow(1.5)

func blade_touches(target: Rect2,_bounds: Rect2) -> bool:
	return Rig.overlaps(edge(),target)

func _strike(force: float) -> void:
	if art.kit.selected[5]==0:
		_cancel()
		return
	super._strike(force)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	art.playing = game.playing() and is_on_floor() and absf(velocity.x)<1 and swing_time<=0
	art.angle = swing_angle() if swing_time>0 else INF
	art.live_edge = swing_time>0 and active_contact()
	art.modulate = Color(1.75,1.1,1.1) if hurt>0 else Color.WHITE
