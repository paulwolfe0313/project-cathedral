extends RefCounted

# Geometry is in native pixels, relative to the planted feet. Regions change
# with the pose/scale, never the cosmetic surface or the shield silhouette.
const HEIGHTS := [48,56,64]
const PATH := "res://assets/characters/soldier/wanderer_%d"
const BODY := [Vector2(14,46), Vector2(16,54), Vector2(18,62)]
static var cache := {}
var index := 1
var data: Dictionary
var texture: Texture2D

func _init(size_index:=1) -> void:
	select(size_index)

func select(size_index: int) -> void:
	index = size_index
	if not cache.has(index):
		var stem := PATH % HEIGHTS[index]
		var document = JSON.parse_string(FileAccess.get_file_as_string(stem+"_rig.json"))
		assert(document and document.version==1 and int(document.size)==HEIGHTS[index])
		cache[index] = [document,load(stem+"_parts.png")]
	data = cache[index][0]
	texture = cache[index][1]

static func vec(pair: Array) -> Vector2:
	return Vector2(pair[0],pair[1])

static func rect(a: Array) -> Rect2:
	return Rect2(a[0],a[1],a[2],a[3])

func joint(frame: int,key: String) -> Vector2:
	return vec(data.frames[frame].joints[key])

func physical() -> Rect2:
	var size: Vector2 = BODY[index]
	return Rect2(Vector2(-size.x/2,-size.y),size)

func regions(frame: int) -> Array[Rect2]:
	var head := joint(frame,"head")
	var neck := joint(frame,"neck")
	var hips := joint(frame,"waist")
	var scale: float = HEIGHTS[index]/56.0
	var crown := head.y-roundf(3.5*scale)
	var chest_width := roundf(7*scale)
	var mid := hips.y+4
	return [Rect2(head.x-3,crown,6,neck.y-crown),
		Rect2(1-chest_width,neck.y,chest_width*2,mid-neck.y),
		Rect2(-chest_width,mid-1,2*chest_width,4)]

# The lower region has a pelvic cap and four short bone segments. A loose hem,
# sabaton toe and the negative space below the knees are never damage targets.
func legs(frame: int) -> Array:
	var result := []
	var scale: float = HEIGHTS[index]/56.0
	var hip := joint(frame,"waist")+Vector2(0,5)
	for side in [-1,1]:
		var name := "rear" if side<0 else "front"
		var knee := joint(frame,name+"_knee")
		var ankle := joint(frame,name+"_ankle")
		result.append([hip+Vector2(3*side,0),knee,3.15*scale])
		result.append([knee,ankle,2.45*scale])
	return result

func takes_hit(frame: int,target: Rect2) -> bool:
	for rect in regions(frame):
		if rect.intersects(target):
			return true
	for bone in legs(frame):
		if overlaps(PackedVector2Array([bone[0],bone[1]]),target,bone[2]):
			return true
	return false

func blade(frame: int,id: int,angle: float=INF) -> PackedVector2Array:
	if id==0:
		return PackedVector2Array()
	for part in data.frames[frame].parts:
		if part.slot=="weapon" and int(part.id)==id:
			var grip := joint(frame,"main_grip")
			var offset := vec(part.tip)-grip
			if is_finite(angle):
				offset = Vector2.from_angle(angle)*offset.length()
			return PackedVector2Array([grip+offset.normalized()*5,grip+offset])
	return PackedVector2Array()

# Segment against a padded rectangle. The actor owns the active window.
static func overlaps(edge: PackedVector2Array,target: Rect2,radius:=1.5) -> bool:
	if edge.is_empty():
		return false
	var expanded := target.grow(radius)
	if expanded.has_point(edge[0]) or expanded.has_point(edge[1]):
		return true
	var lo := expanded.position
	var hi := expanded.end
	var corners := [lo,Vector2(hi.x,lo.y),hi,Vector2(lo.x,hi.y)]
	for i in 4:
		if Geometry2D.segment_intersects_segment(edge[0],edge[1],corners[i],corners[(i+1)%4])!=null:
			return true
	return false
