extends RefCounted
# OP-01/02/05. A single saved plate repeats the real Count timelines and
# adds arm-only alternates for the two punches, charge and low-hand recoil.
const SOURCE := "res://assets/characters/last_hero/"
const GRIPS := ["main_grip","front_wrist","front_elbow","front_shoulder","rear_elbow","rear_wrist","off_grip"]
static var data: Dictionary
static var atlas: Texture2D
static var portrait: Texture2D
static var tracks := {}

static func icon(canvas: CanvasItem,center: Vector2) -> void:
	if portrait==null: portrait = load(SOURCE+"baton.png")
	canvas.draw_texture(portrait,center.round()-Vector2(11,11))

static func readback() -> void:
	if atlas!=null: return
	data = JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"linen_rig.json"))
	atlas = load(SOURCE+"linen_parts.png")
	for t in data.tags:
		tracks[t[0]] = [int(t[1]),int(t[2])]
	for f in data.frames:
		var cuts := {}
		for row in f.parts:
			cuts[row.key] = row
			if row.slot=="weapon": cuts["baton"] = row
		f["cuts"] = cuts

static func sample(art) -> Dictionary:
	if not art.rig.production or art.rig.index!=1: return {}
	var kit: Array = art.kit.selected
	var grip: int = kit[5]
	var tag: String = art.clip
	var i: int = art.pose-art.first_pose
	if tag=="hurt" and grip in [0,6]:
		tag = "bare_rear_hurt" if art.rear_hurt else "bare_hurt"
		i = clampi(floori(art.phase*8),0,7)
	elif grip==0 and tag in ["cross","return","thrust","charge","heavy"]:
		tag = "bare_"+tag
	elif art.rig.vial:
		tag = "vial_"+tag
	if grip not in [0,6] and 3 not in kit.slice(0,5): return {}
	readback()
	if tag not in tracks: return {}
	var track: Array = tracks[tag]
	assert(track[0]+i<=track[1])
	return data.frames[track[0]+i]
