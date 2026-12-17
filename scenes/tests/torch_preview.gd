extends "res://assets/paint.gd"

@onready var native: AnimatedSprite2D = $Native
@onready var detail: AnimatedSprite2D = $Detail
var lights: Array[PointLight2D] = []
var lit := true
var time := 0.0
var flicker := 1.0


func _ready() -> void:
	get_window().title = "Project Cathedral  |  Gothic Torch"
	get_viewport().size_changed.connect(_center)
	_center()
	# One playback clock drives both scales, including pauses and manual steps.
	native.frame_changed.connect(_sync)
	_sync()
	var radial := GradientTexture2D.new()
	radial.width = 256
	radial.height = 256
	radial.fill = GradientTexture2D.FILL_RADIAL
	radial.fill_from = Vector2(0.5,0.5)
	radial.fill_to = Vector2(1,0.5)
	radial.gradient = Gradient.new()
	radial.gradient.offsets = PackedFloat32Array([0,0.23,0.49,0.77,1])
	radial.gradient.colors = PackedColorArray([Color.WHITE, Color("bdbdbd"), Color("4e4e4e"),
		Color("141414"), Color.BLACK])
	for sprite: AnimatedSprite2D in [native,detail]:
		var light := PointLight2D.new()
		light.texture = radial
		light.texture_scale = 0.97 if sprite == native else 1.19
		light.position = sprite.position - Vector2(0,5) * sprite.scale
		light.color = Color("ff7426")
		light.range_item_cull_mask = 1
		light.range_z_min = -1
		light.range_z_max = -1
		add_child(light)
		lights.append(light)


func _center() -> void:
	position = ((get_viewport_rect().size - Vector2(640,360)) / 2).floor()


func _sync() -> void:
	detail.frame = native.frame
	$Captions.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_L:
			lit = not lit
			for light in lights:
				light.enabled = lit
		KEY_SPACE:
			if native.is_playing():
				native.pause()
			else:
				native.play()
		KEY_LEFT, KEY_RIGHT:
			native.pause()
			var count := native.sprite_frames.get_frame_count(native.animation)
			var step := 1 if event.keycode == KEY_RIGHT else -1
			native.frame = posmod(native.frame + step, count)
		KEY_ESCAPE:
			get_tree().quit()
		_:
			return
	queue_redraw()
	$Captions.queue_redraw()


func _process(delta: float) -> void:
	if not lit or not native.is_playing():
		return
	time += delta
	flicker = 1.0 + 0.055*sin(time*12) + 0.032*sin(time*23.7) + 0.027*cos(time*8)
	for light in lights:
		light.energy = (5.1 if light == lights[0] else 4.0) * flicker
		light.offset = Vector2(sin(time*7),cos(time*9)) * light.texture_scale * 2
	queue_redraw()


func _draw() -> void:
	if not is_node_ready():
		return
	for sprite: AnimatedSprite2D in [native, detail]:
		var s := sprite.scale.x
		var at := sprite.position
		var corner := at - Vector2(16,24)*s
		if not lit:
			# Exact sprite bounds. Neither the sprites nor this grid receive light.
			box(corner.x-1,corner.y-1,32*s+2,48*s+2,Color("070913"))
			for row in 12:
				for col in 8:
					var ink := Color("303547") if (col+row)%2 == 0 else Color("3b4153")
					box(corner.x+col*s*4,corner.y+row*s*4,4*s,4*s,ink)
			for dx in [-1,1]:
				for dy in [-1,1]:
					var p := at+Vector2(dx*16,dy*24)*s+Vector2(dx,dy)*4
					line(p,p-Vector2(dx*6,0),Color("e1b575"))
					line(p,p-Vector2(0,dy*6),Color("e1b575"))
			continue
		# Cast only the fixed ironwork onto the wall.
		var frame := sprite.sprite_frames.get_frame_texture(&"burn",0) as AtlasTexture
		var cast := Rect2(at+Vector2(-15,2)*s,Vector2(32,24)*s)
		draw_texture_rect_region(frame.atlas,cast,Rect2(0,24,32,24),Color("050414ad"))
		var fire := at - Vector2(0,10)*s
		glow(fire,47*s*flicker,45*s*flicker,Color("fb49151d"))
		glow(fire,21*s*flicker,26*s*flicker,Color("ff661656"))
		glow(fire,12*s,16*s,Color("ffb02359"))
		for i in 13:
			var u := fposmod(i*0.347 + time*(0.32+i*0.009),1.0)
			var x := sin(i*23.4+u*3)*(9+10*u) * sqrt(s)
			var y := (6-u*63)*sqrt(s)
			box(roundf(fire.x+x),roundf(fire.y+y),1,1,Color(1,0.57,0.21,0.74*sin(u*PI)))
