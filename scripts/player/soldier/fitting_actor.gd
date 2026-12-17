extends "res://scripts/player/soldier/motion_actor.gd"

var bonus := Vector4i.ZERO

func sync_equipment() -> void:
	# Fitting has its own ten slots and no persistent equipment.
	pass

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
	reach = REACH[art.kit.selected[5]]
	super._strike(force)
