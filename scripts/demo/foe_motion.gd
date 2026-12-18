extends RefCounted

# Saved sheet and marker arrays are shared. A small cursor belongs to each
# actor or inspector. All draws and contact tests read that same cursor.
const PATH := "res://assets/characters/enemies/watch/"
static var library := {}
var data: Dictionary
var clip := "idle"
var phase := 0.0
var index := 0
var local := 0
var active := false
var anchor := Vector2.ZERO
var head := Vector2.ZERO
var heart := Vector2.ZERO
var hilt := Vector2.ZERO
var tip := Vector2.ZERO
var cell: Rect2

static func read_sheet(id: String, directory:=PATH) -> Dictionary:
	var path := directory+id
	if library.has(path):
		return library[path]
	var meta = JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	var guides = JSON.parse_string(FileAccess.get_file_as_string(path+".points.json"))
	var tags := {}
	var cells := []
	var anchors := []
	for b in guides.atlas:
		cells.append(Rect2(b[0],b[1],b[2],b[3]))
		anchors.append(Vector2(b[4],b[5]))
	for item in meta.meta.frameTags:
		var times := PackedInt32Array([0])
		for i in range(int(item.from),int(item.to)+1):
			times.append(times[-1]+int(meta.frames[i].duration))
		tags[item.name] = {"start":int(item.from),"times":times,"ms":times[-1],"count":times.size()-1}
	var texture: Texture2D = load(path+".page.png")
	assert(texture and cells.size()==guides.frames.size())
	library[path] = {"cells":cells,"texture":texture,"tags":tags,"marks":guides.frames,
		"anchors":anchors,"unique":guides.unique,"moves":guides.moves,"height":guides.height}
	return library[path]

func _init(id: String,directory:=PATH) -> void:
	data = read_sheet(id,directory)
	seek("idle",0)

func seek(tag: String,t: float) -> void:
	var slot: Dictionary = data.tags[tag]
	clip = tag
	phase = clampf(t,0,1)
	var clock: float = phase*slot.ms
	local = 0
	while local+1<slot.count and clock>=slot.times[local+1]-0.0001:
		local += 1
	index = slot.start+local
	var a: Array = data.marks[index]
	heart = Vector2(a[0],a[1])
	head = Vector2(a[2],a[3])
	hilt = Vector2(a[4],a[5])
	tip = Vector2(a[6],a[7])
	active = a[8]
	cell = data.cells[index]
	anchor = data.anchors[index]

func step(amount: int) -> void:
	var info: Dictionary = data.tags[clip]
	seek(clip,float(info.times[posmod(local+amount,info.count)])/info.ms)

func segment(tag: String,first: int,after: int,t: float) -> void:
	var info: Dictionary = data.tags[tag]
	var ms := lerpf(info.times[first],info.times[after],clampf(t,0,.9999))
	seek(tag,ms/info.ms)

func paint(node: Node2D) -> void:
	node.draw_texture_rect_region(data.texture,Rect2(-anchor,cell.size),cell)
