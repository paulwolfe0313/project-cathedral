extends RefCounted

# Geometry is in native pixels, relative to the planted feet. Regions change
# with the pose/scale, never the cosmetic surface or the shield silhouette.
const Last = preload("last_baton.gd")
const HEIGHTS := [48,56,64]
const PATH := "res://assets/characters/soldier/wanderer_%d"
const MOTION := "res://assets/characters/soldier/motion_56"
const BODY := [Vector2(14,46), Vector2(16,54), Vector2(18,62)]
static var cache := {}
var index := 1
var motion := false
var vial := false
var forms := false
var revised := false
var production := false
var data: Dictionary
var texture: Texture2D
# Per actor only. Cached metadata is never modified, including when two
# soldiers occupy different sub-frame positions in the same walk cycle.
var support := ""
var correction := 0.0
var leg_pose := -1
var step_first := 0
var stitch := {}
var stitch_at := -1

func _init(size_index:=1,animated:=false,defer_sheet:=false) -> void:
	motion = animated
	index = size_index
	if not defer_sheet: select(size_index)

func select(size_index: int,drink:=false,extra:=false) -> void:
	stitch = {}
	stitch_at = -1
	vial = drink
	forms = extra
	index = size_index
	var stem := MOTION if motion and index==1 else PATH % HEIGHTS[index]
	if vial:
		stem = "res://assets/characters/soldier/amber_vial"
	if extra: stem = "res://assets/characters/soldier/blade_forms"
	if (revised or production) and motion and index==1:
		stem = stem.get_base_dir()+("/count/" if production else "/trial/")+stem.get_file()
	if not cache.has(stem):
		var document = JSON.parse_string(FileAccess.get_file_as_string(stem+"_rig.json"))
		assert(document and document.version==1 and int(document.size)==HEIGHTS[index])
		cache[stem] = [document,load(stem+"_parts.png")]
	data = cache[stem][0]
	texture = cache[stem][1]
	for tag in data.tags:
		if tag[0]=="step":
			step_first = int(tag[1])

static func vec(pair: Array) -> Vector2:
	return Vector2(pair[0],pair[1])

static func rect(a: Array) -> Rect2:
	return Rect2(a[0],a[1],a[2],a[3])

func joint(frame: int,key: String) -> Vector2:
	# Fists have a dedicated braced wrist and elbow. The same marker
	# positions the glove, diagnostic circle and the swept contact.
	if frame==stitch_at and not stitch.is_empty() and key in Last.GRIPS:
		return vec(stitch.joints[key])
	var leg := key.ends_with("_foot") or key.ends_with("_ankle") or key.ends_with("_knee")
	var index_pose := leg_pose if leg and leg_pose>=0 else frame
	var point := vec(data.frames[index_pose].joints[key])
	if leg and support!="" and key.begins_with(support):
		point.x += correction
	return point

func plant(frame: int,gait: String,progress: float,travel: float) -> void:
	# Distribute the rounding remainder over the stance leg only. There is
	# no world-space root motion, and release precedes the toe leaving stone.
	var t := fposmod(progress*2.0,1.0)
	if t>=(0.5 if gait=="run" else 0.8):
		return
	support = "front" if progress<0.5 else "rear"
	var strike := 12.0 if gait=="run" else travel*0.25
	var foot := joint(frame,support+"_foot")
	correction = roundf(strike+2.0-t*travel*0.5-foot.x)

func reset_legs() -> void:
	support = ""
	correction = 0.0
	leg_pose = -1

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
	if motion and index==1 and (forms or vial or frame>=6):
		var sternum := joint(frame,"sternum")
		return [Rect2(head-Vector2(3,4),Vector2(7,8)),
			Rect2(neck,sternum-neck).abs().expand(hips).grow(5),
			Rect2(hips-Vector2(6,1),Vector2(12,9))]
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

func blade(frame: int,id: int,stretch:=1.0) -> PackedVector2Array:
	if id==0:
		return PackedVector2Array()
	var parts: Array = data.frames[frame].parts
	if id==6 and frame==stitch_at and not stitch.is_empty():
		parts = stitch.parts
	for part in parts:
		if part.slot=="weapon" and int(part.id)==id:
			var grip := joint(frame,"main_grip")
			var offset := vec(part.tip)-grip
			offset.x = roundf(offset.x*stretch)
			if id==6:
				# The weighted end of the cudgel is dangerous. The narrow
				# handle beside the fingers never resolves as a blade.
				var head := minf(8.0,offset.length()*.45)
				return PackedVector2Array([grip+offset-offset.normalized()*head,grip+offset])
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
