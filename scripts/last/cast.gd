extends RefCounted
# Coordinates from hidden guide layers, durations from each saved Aseprite frame.
# Keep these sheets nearest-filtered and untrimmed, including the origin padding.
const ORIGIN := Vector2(96,104)
const SIZE := Vector2(192,160)
const COLUMNS := 12
const GUARD := preload("res://assets/characters/last_cast/guard.png")
const MASK := preload("res://assets/characters/last_cast/mask.png")
const GUARD_SCORE := preload("res://assets/characters/last_cast/guard_marks.json")
const MASK_SCORE := preload("res://assets/characters/last_cast/mask_marks.json")

static func _book(who: String) -> Dictionary:
	return MASK_SCORE.data if who == "mask" else GUARD_SCORE.data

static func frame(who: String, pose: String, progress: float, looted: bool = false) -> int:
	var book := _book(who)
	if pose == "down" and looted: pose = "empty"
	var tag: Array = book.tags.get(pose,book.tags.walk)
	var tick := floori(clampf(progress,0,1)*int(tag[1])+0.00001)
	for i in range(2,tag.size()):
		if tick < int(tag[i]): return int(tag[0])+i-2
	return int(tag[0])+tag.size()-3

static func mark(pose: String, progress: float, key: String, looted: bool = false, who: String = "guard") -> Vector2:
	var book := _book(who)
	var pair: Array = book.marks[frame(who,pose,progress,looted)][key]
	return Vector2(pair[0],pair[1])

static func tip(pose: String, progress: float) -> Vector2:
	return mark(pose,progress,"tip")

static func grip(pose: String, progress: float) -> Vector2:
	return mark(pose,progress,"grip")

static func paint(n: CanvasItem, who: String, at: Vector2, facing: int, pose: String, progress: float, looted: bool = false) -> void:
	var i := frame(who,pose,progress,looted)
	var uv := Vector2(i%COLUMNS,floori(float(i)/COLUMNS))*SIZE
	n.draw_set_transform(at.round(),0,Vector2(1 if facing >= 0 else -1,1))
	n.draw_texture_rect_region(MASK if who=="mask" else GUARD,Rect2(-ORIGIN,SIZE),Rect2(uv,SIZE))
	n.draw_set_transform(Vector2.ZERO)
