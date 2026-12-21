extends RefCounted
# A primary and a previous good snapshot. Tests inject a unique private path.
const SAVE := "user://cathedral_pilgrimage_v1.json"
const VERSION := 2
const Arsenal = preload("arsenal.gd")

static func review_run() -> bool:
	var args := OS.get_cmdline_args()
	return DisplayServer.get_name()=="headless" or "--trial" in OS.get_cmdline_user_args() or "--script" in args or "-s" in args or "--quit-after" in args or "--write-movie" in args

static func snapshot(g) -> Dictionary:
	var lot: bool = g.flags.has("intake.lot")
	return {"version":VERSION if lot else 1,"capacity":g.hero.flask_capacity,"bound":g.bound,"flags":g.flags,"seen":g.seen,"survey":g.survey,"pins":g.pins,"high":g.high,
		"attributes":g.attributes,"items":g.items,"gear":g.gear,"brass":g.brass,"skills":g.skills}

static func _read(path: String):
	var parser := JSON.new()
	return parser.data if parser.parse(FileAccess.get_file_as_string(path))==OK else null

static func occupied(path: String) -> bool:
	return not path.is_empty() and (FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"))

static func future(path: String) -> bool:
	if path.is_empty(): return false
	for name in [path,path+".bak"]:
		if not FileAccess.file_exists(name): continue
		var d = _read(name)
		if d is Dictionary and str(d.get("version",0)).to_int()>VERSION: return true
	return false

static func primary_ok(path: String) -> bool:
	return not path.is_empty() and FileAccess.file_exists(path) and _valid(_read(path))

static func load_slot(path: String) -> Dictionary:
	if path.is_empty() or future(path):
		return {}
	for candidate in [path,path+".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var data = _read(candidate)
		if _valid(data):
			return data
	return {}

static func _valid(d) -> bool:
	if not d is Dictionary or (d.get("version")!=1 and d.get("version")!=VERSION):
		return false
	if not d.get("flags") is Dictionary or not d.get("seen") is Dictionary or not d.get("gear") is Dictionary:
		return false
	if not d.get("items") is Array or not d.get("skills") is Array or not d.get("attributes") is Array:
		return false
	if d.attributes.size()!=6 or not d.get("high") is bool:
		return false
	if not (d.get("brass") is int or d.get("brass") is float) or d.brass<0 or floorf(d.brass)!=d.brass:
		return false
	if d.version==1:
		if d.get("bound") not in ["nave","court"] or not d.items.has("blade") or d.items.has("cudgel"): return false
		for flag in d.flags:
			if str(flag).begins_with("intake.") or str(flag).begins_with("count."): return false
	else:
		if not _intake_valid(d): return false
	for v in d.attributes:
		if not (v is float or v is int) or v<0 or v>999:
			return false
	for key in d.items:
		if not key is String or not Arsenal.ITEMS.has(key) or d.items.count(key)!=1:
			return false
	for slot in ["weapon","armor","relic"]:
		if not d.gear.has(slot):
			return false
		var key = d.gear[slot]
		if key!="" and (not d.items.has(key) or Arsenal.ITEMS[key][0]!=slot):
			return false
	if not d.get("pins",{}) is Dictionary or not d.get("survey",{}) is Dictionary:
		return false
	for k in d.get("pins",{}):
		var mark = d.pins[k]
		if not mark is Array or mark.size()!=2: return false
		for point in mark:
			if not (point is int or point is float) or point<0 or point>1: return false
	for mask in d.get("survey",{}).values():
		if not (mask is int or mask is float) or mask<0 or mask>63: return false
	var used := []
	for id in d.skills:
		if not id is String or not Arsenal.eligible(id,used):
			return false
		used.append(id)
	return true

static func _intake_valid(d: Dictionary) -> bool:
	var f: Dictionary = d.flags
	if d.get("bound") not in ["lot47","witness","nave","court"] or not f.has("intake.lot"): return false
	for key in f:
		if str(key).begins_with("intake.") and f[key]!=true: return false
	if f.has("last.revision"):
		if f["last.revision"]!=1: return false
		if f.has("intake.keys")!=f.has("intake.cudgel"): return false
		for pair in [["subdued","wicket"],["keys","subdued"],["service","keys"],["vial","service"],["bound","service"],["dead","service"]]:
			if f.has("intake."+pair[0]) and not f.has("intake."+pair[1]): return false
		if f.has("last.rest_x") and typeof(f["last.rest_x"]) not in [TYPE_INT,TYPE_FLOAT]: return false
	if d.bound=="witness" and not f.has("intake.bound"): return false
	if d.bound in ["nave","court"] and not f.has("intake.bridge"): return false
	if f.has("intake.clothes")!=d.items.has("blade") or f.has("intake.cudgel")!=d.items.has("cudgel"): return false
	var capacity := 3 if f.has("intake.upgrade") else (2 if f.has("intake.vial") else 0)
	if d.get("capacity")!=capacity: return false
	for pair in [["mara","keys"],["shutter","mara"],["cudgel","keys"],["vial","keys"],["upgrade","vial"],
		["bound","keys"],["dead","keys"],["pass","dead"],["gate","pass"],["bridge","gate"],["clothes","pass"],["wages","ledger"],["ledger","keys"],["drawn","keys"]]:
		if pair[0]=="pass" and f.has("count.legacy") and f.has("intake.clothes") and f.has("intake.upgrade") and f.has("intake.bridge"): continue
		if f.has("intake."+pair[0]) and not f.has("intake."+pair[1]): return false
	for key in ["introduced","freight","proof","rubbing","sluice","stair","knocks","told"]:
		if f.has("count."+key) and not f.has("intake.bridge"): return false
	for pair in [["keyring","drawer"],["dead","introduced"],["tally","dead"],["freight","tally"],["hatch","tally"],["bolt","hatch"],["proof","hatch"],["shortcut","sluice"],["stash","sluice"],["reply","hatch"]]:
		if f.has("count."+pair[0]) and not f.has("count."+pair[1]): return false
	for key in f:
		if str(key).begins_with("count.") and f[key]!=true: return false
	return true

static func write(path: String, g) -> bool:
	if path.is_empty():
		return true
	if path==SAVE and (review_run() or g.get_tree().current_scene!=g):
		return false
	if future(path): return false
	var temp := path+".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(JSON.stringify(snapshot(g)))
	file.flush()
	if file.get_error()!=OK: return false
	file.close()
	if not _valid(_read(temp)):
		return false
	var dir := DirAccess.open(path.get_base_dir())
	if dir==null: return false
	# Archive the actual recoverable character before either generation can rotate.
	var primary := primary_ok(path)
	if g.flags.has("intake.lot"):
		var source := path if primary else path+".bak"
		if FileAccess.file_exists(source):
			var previous = _read(source)
			if _valid(previous) and previous.version==1:
				var archive := path+".v1"
				var serial := 0
				while FileAccess.file_exists(archive) and FileAccess.get_sha256(archive)!=FileAccess.get_sha256(source):
					serial += 1
					archive = path+".v1."+str(serial)
				if not FileAccess.file_exists(archive) and dir.copy(source,archive)!=OK: return false
				if not primary_ok(archive) or FileAccess.get_sha256(archive)!=FileAccess.get_sha256(source): return false
	if primary and dir.rename(path,path+".bak")!=OK: return false
	return dir.rename(temp,path)==OK and primary_ok(path)
