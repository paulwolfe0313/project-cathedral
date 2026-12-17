extends "res://assets/paint.gd"

const WATER := preload("res://scripts/demo/water.gdshader")
var room
var clock := 0.0

func _ready() -> void:
	room = get_parent()
	if room.id in ["sump","weir"]:
		var plane := ColorRect.new()
		plane.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plane.position = Vector2(0,room.ground+4)
		plane.size = Vector2(room.dim.x,82)
		plane.z_index = 4
		var shader := ShaderMaterial.new()
		shader.shader = WATER
		plane.material = shader
		add_child(plane)

func _process(delta: float) -> void:
	if room.game.mode not in ["play","dead","travel","victory"]: return
	clock += delta
	queue_redraw()

func _draw() -> void:
	var g = room.game
	var water: bool = room.id in ["sump","weir"]
	var fire: bool = room.id in ["kiln","market"]
	var hue := Color("ff8137") if fire else (Color("58c4cb") if water else Color("869fbb"))
	var view := Rect2(g.camera.position-get_viewport_rect().size*.5,get_viewport_rect().size)
	var left: int = floori(view.position.x/112)-1
	var floor_y: int = room.ground
	for i in range(left,ceili(view.end.x/112)+2):
		var x := i*112+cos(clock*0.24+i*13)*41
		glow(Vector2(x,floor_y-30+sin(i+clock*0.45)*25),143,39,Color(hue,0.095))
		if water:
			for j in 5:
				var foam := i*112+j*21.0+sin(clock+j*3+i)*7
				box(foam,floor_y+2+sin(clock*3+j+i)*2,18,1,Color(hue,0.69))
		for j in 8:
			var t := fposmod(clock*(0.052+j*0.013)+i*0.43+j*0.37,1.0)
			var px := i*112+(j*53)%105+sin(t*8+i)*13
			var py := floor_y-t*maxf(365,floor_y)
			var tint := Color("ffb063") if fire or j%4==2 else hue
			box(px,py,1,2 if j%3==0 else 1,Color(tint,0.88*sin(t*PI)))
			if j%4==2:
				glow(Vector2(px,py),5,5,Color(tint,0.36*sin(t*PI)))
		if room.id=="kiln":
			glow(Vector2(i*112,floor_y+67),100,102,Color("ff450046"))
	if room.id=="loft" and view.position.y<202 and view.end.y>114:
		for i in range(floori((view.position.x-76)/287),ceili((view.end.x+12)/287)):
			var center := Vector2(i*287+32,158)
			for ring in [24,32,36]:
				draw_arc(center,ring,0,TAU,48,Color("735738"),3)
			for j in 12:
				var dir := Vector2.from_angle(j*PI/6+i+clock*0.2)
				line(center+dir*7,center+dir*32,Color("473839"),4)
				line(center+dir*35,center+dir*42,Color("805836"),5)
			draw_circle(center,7,Color("be9459"))
	if g.ride and g.mode=="travel":
		var p: Vector2 = g.hero.position.round()
		for side in [-1,1]:
			var x: float = p.x+side*28
			box(x,-5,3,p.y+5,Color("130f21"))
			for j in range(int(p.y),0,-8):
				box(x,j,2,4,Color("b99c68"))
		box(p.x-35,p.y,70,12,Color("110f17"))
		box(p.x-35,p.y,70,3,Color("ebc48e"))
		for j in 9:
			box(p.x-33+j*8,p.y+5,4,3,Color("8f6351"))
