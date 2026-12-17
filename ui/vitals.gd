extends "res://assets/paint.gd"

@onready var player := $"../../Knight"
const EDGE := Color("281928")
const GOLD := Color("c69558")
var vignette := GradientTexture2D.new()

func _ready() -> void:
	vignette.width = 256
	vignette.height = 144
	vignette.fill = GradientTexture2D.FILL_RADIAL
	vignette.fill_from = Vector2(0.5,0.5)
	vignette.fill_to = Vector2(1,1)
	vignette.gradient = Gradient.new()
	vignette.gradient.offsets = PackedFloat32Array([0,0.51,0.8,1])
	vignette.gradient.colors = PackedColorArray([Color("03031500"), Color("03031500"),
		Color("03031540"), Color("030315b0")])

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(vignette,get_viewport_rect(),false)
	_bar(18,132,8,player.health,Color("b5233b"),Color("ff7362"))
	_bar(30,106,6,player.stamina,Color("257c67"),Color("85e9ac"))
	for layer in [[19,EDGE],[14,GOLD],[12,Color("160f22")],[9,Color("8f1234")]]:
		var i: int = layer[0]
		var color: Color = layer[1]
		poly([28,26-i,28+i*0.8,26,28,26+i,28-i*0.8,26],color)
	poly([28,17,34,26,28,23,22,26],Color("ff775a"))
	poly([28,23,34,26,28,35],Color("cc2539"))
	box(27,21,2,3,Color("ffe2a2"))
	for y in [8,43]:
		box(27,y,2,3,GOLD)
	for x in [12,41]:
		box(x,25,4,2,GOLD)

func _bar(y: int,w: int,h: int,value: float,body: Color,shine: Color) -> void:
	var x := 34
	poly([x,y-2,x+w+8,y-2,x+w+2,y+h+2,x,y+h+2],EDGE)
	poly([x,y-1,x+w+6,y-1,x+w+1,y+h+1,x,y+h+1],GOLD)
	poly([x,y,x+w+4,y,x+w,y+h,x,y+h],Color("190f1c"))
	var fill := floorf(w*value/100)
	if fill > 0:
		box(x,y,fill,h,body.darkened(0.37))
		box(x,y+1,fill,h-3,body)
		box(x,y+1,fill,1,shine)
		box(x+fill-1,y+1,1,h-2,shine)
	for i in range(1,4):
		box(x+w*i*0.25,y,1,h,Color("180e214d"))
