extends RefCounted
# A primary and a previous good snapshot. Tests inject a unique private path.
const SAVE := "user://cathedral_pilgrimage_v1.json"
const VERSION := 1
const Arsenal = preload("arsenal.gd")

static func snapshot(g) -> Dictionary:
	return {"version":VERSION,"bound":g.bound,"flags":g.flags,"seen":g.seen,"high":g.high,
		"attributes":g.attributes,"items":g.items,"gear":g.gear,"brass":g.brass,"skills":g.skills}

static func _read(path: String):
	var parser := JSON.new()
	return parser.data if parser.parse(FileAccess.get_file_as_string(path))==OK else null

static func load_slot(path: String) -> Dictionary:
	if path.is_empty():
		return {}
	for candidate in [path,path+".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var data = _read(candidate)
		if _valid(data):
			return data
	return {}

static func _valid(d) -> bool:
	if not d is Dictionary or d.get("version")!=VERSION or d.get("bound") not in ["nave","court"]:
		return false
	if not d.get("flags") is Dictionary or not d.get("seen") is Dictionary or not d.get("gear") is Dictionary:
		return false
	if not d.get("items") is Array or not d.get("skills") is Array or not d.get("attributes") is Array:
		return false
	if d.attributes.size()!=6 or not d.get("high") is bool:
		return false
	if not (d.get("brass") is int or d.get("brass") is float) or d.brass<0 or not d.items.has("blade"):
		return false
	for v in d.attributes:
		if not (v is float or v is int) or v<0 or v>999:
			return false
	for key in d.items:
		if not Arsenal.ITEMS.has(key):
			return false
	for slot in ["weapon","armor","relic"]:
		if not d.gear.has(slot):
			return false
		var key = d.gear[slot]
		if key!="" and (not d.items.has(key) or Arsenal.ITEMS[key][0]!=slot):
			return false
	var used := []
	for id in d.skills:
		if not Arsenal.eligible(id,used):
			return false
		used.append(id)
	return true

static func write(path: String, g) -> bool:
	if path.is_empty():
		return true
	var temp := path+".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(JSON.stringify(snapshot(g)))
	file.close()
	if not _valid(_read(temp)):
		return false
	var dir := DirAccess.open(path.get_base_dir())
	if FileAccess.file_exists(path):
		var previous = _read(path)
		if _valid(previous):
			if dir.rename(path,path+".bak")!=OK:
				return false
		elif previous is Dictionary and str(previous.get("version",0)).to_int()>VERSION:
			return false
	return dir.rename(temp,path)==OK
