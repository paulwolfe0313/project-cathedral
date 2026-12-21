extends "res://assets/environment/masonry.gd"

const District = preload("res://scripts/demo/district.gd")
const Sconce := preload("res://scenes/demo/wall_torch.tscn")
const Ornament := preload("ornament.gd")
const Air := preload("atmosphere.gd")
var props := preload("interactions.gd").new()
var game
static var vaults := {}

static func warm() -> void:
	if vaults.is_empty():
		for key in District.ROOMS:
			if key=="intake" or District.WING.has(key): continue
			vaults[key] = load("res://assets/environment/vaults/"+key+".png")

var world
var baking := false
var drained := false
var id: String
var spec: Dictionary
var dim: Vector2
var ground: int
var ladders: Array
var marks: Dictionary
var doorways: Array[String] = []
var pits: Array[Rect2] = []

func build(session, key: String, bake:=false) -> void:
	baking = bake
	game = session
	id = key
	spec = District.ROOMS[id]
	dim = spec.size
	ground = 300 if id=="yard" else int(dim.y)-80
	marks = spec.marks.duplicate()
	if id=="nave" and not game.flags.has("intake.bridge") and not (game.physical and not game.flags.has("intake.lot")): marks.erase("intake")
	for k in marks:
		if District.ROOMS.has(k): doorways.append(k)
	ladders = spec.ladders
	if id=="intake":
		add_child(props)
		props.visible = false
		for n in range(1,12):
			var y := roundi(302+51.5*n)
			_stone(Rect2(660-45*n,y,53,10))
			_stone(Rect2(1610+45*(n-1),y,53,10))
	elif District.WING.has(id):
		add_child(props)
		props.visible = false
	elif baking:
		var backdrop := Ornament.new()
		backdrop.z_index = -4
		add_child(backdrop)
		props.free()
	elif ResourceLoader.exists("res://assets/environment/architecture/"+id+".png"):
		world = preload("res://scenes/world/region.tscn").instantiate()
		add_child(world)
		add_child(props)
		props.z_index = 0
		# Retain the hand-animated burn and mount it on the new posts.
		var mounts: Array = {"loft":[[36,644],[432,636],[828,498],[1026,386],[234,203],[630,186]],
			"nave":[[408,402],[916,402]],"cell":[[145,221]],"sump":[[364,563],[910,397],[1456,563]],
			"kiln":[[165,209],[827,209]]}.get(id,[])
		for mount in mounts: _mount(mount[0],mount[1])
	else:
		warm()
		var stone := Sprite2D.new()
		stone.centered = false
		stone.texture = vaults[id]
		stone.texture_filter = TEXTURE_FILTER_NEAREST
		var blend := CanvasItemMaterial.new()
		blend.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
		stone.material = blend
		add_child(stone)
		add_child(props)
		var air := Air.new()
		air.z_index = 2
		add_child(air)
		for x in range(50,int(dim.x),BAY):
			_mount(x,ground-91)
			if ground>590:
				_mount(x,ground-396)
	if id=="nave" and not baking and marks.has("intake"):
		var threshold := Node2D.new()
		threshold.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		threshold.draw.connect(preload("res://scripts/veyr/stones.gd").nave.bind(threshold))
		add_child(threshold)
	var start := 0
	for gap in spec.gaps:
		_stone(Rect2(start,ground,gap[0]-start,118))
		pits.append(Rect2(gap[0],ground+45,gap[1],90))
		start = gap[0]+gap[1]
	_stone(Rect2(start,ground,dim.x-start,118))
	for ledge in spec.ledges:
		_stone(Rect2(ledge[0],ledge[1],ledge[2],52 if id=="intake" else 12))
	_solid(Rect2(-20,-150,45,dim.y+320),false)
	_solid(Rect2(dim.x-25,-150,45,dim.y+320),false)

func _mount(x: int,y: int) -> void:
	var light := Sconce.instantiate()
	light.position = Vector2(x,y)
	add_child(light)

func _stone(r: Rect2) -> void:
	stones.append(r)
	_solid(r,r.size.y<50)

func _solid(r: Rect2, platform: bool) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 4 if platform else 1
	var shape := RectangleShape2D.new()
	shape.size = r.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.one_way_collision = platform
	body.position = r.get_center()
	body.add_child(collision)
	add_child(body)

func near(p: Vector2) -> String:
	if id=="intake": return game.intake.near(p) if game.intake else ""
	if game.second and District.WING.has(id): return game.second.near(p)
	var best := 43.0
	var result := ""
	for key in marks:
		if game.flags.has("loot."+key):
			continue
		var distance := p.distance_to(marks[key])
		if distance < best:
			best = distance
			result = key
	return result

func _draw() -> void:
	if not baking:
		return
	rng.seed = hash(id)
	box(0,-200,dim.x,dim.y+400,Color(Color(spec.tint).darkened(0.8),0.21))
	for x in range(50-BAY,int(dim.x)+BAY,BAY):
		draw_set_transform(Vector2(0,ground-286))
		_arch(x)
		_pillar(x)
		_banner(x+47,31)
		_chain(x+65,x+270,-15,62)
		if ground>590:
			draw_set_transform(Vector2(0,ground-587))
			_arch(x)
			_pillar(x)
			_chain(x+20,x+390,19,73)
			_banner(x+51,77)
			_banner(x+367,46)
			for i in range(x+100,x+355,91):
				poly([i-33,226,i-33,114,i,63,i+33,114,i+33,226],INK)
				poly([i-28,223,i-28,114,i,75,i+28,114,i+28,223],Color("234359"))
				for j in 5:
					diamond(i,118+j*21,14,10,Color("41808a") if j%2 else RIM)
				box(i,88,2,135,INK)
	draw_set_transform(Vector2.ZERO)
	for stone in stones:
		_platform(stone)
	for ladder in ladders:
		var x: int = ladder[0]
		for y in range(ladder[1],ladder[2],10):
			box(x-10,y,21,4,INK)
			box(x-10,y,20,2,BRASS)
		for dx in [-11,9]:
			box(x+dx,ladder[1]-8,4,ladder[2]-ladder[1]+8,INK)
			box(x+dx+1,ladder[1]-8,2,ladder[2]-ladder[1]+8,PALE)
