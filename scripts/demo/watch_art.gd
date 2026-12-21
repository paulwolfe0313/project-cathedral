extends "res://assets/paint.gd"

@onready var foe := get_parent()
var clip := "idle"
var phase := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func sentinel_pose() -> void:
	phase = clampf(1.0-foe.timer/foe.duration,0,1)
	clip = {"stun":"hurt","dead":"defeat"}.get(foe.state,foe.state)

func geometry(f) -> void:
	var body: Rect2 = f.body_area()
	body.position -= f.position
	draw_rect(body,Color("86aaff"),false)
	for r in f.hurt_regions():
		r.position -= f.position
		draw_rect(r,Color("6ef5b6"),false)
	var edge = f.attack_edge()
	var col := Color("ff6436") if f.motion.active else Color("edc767")
	if f.motion.clip in f.motion.data.moves and f.motion.clip not in f.SHOTS and f.motion.clip not in f.SPELLS:
		line(edge[0]-f.position,edge[1]-f.position,Color(col,.5),f.contact_radius()*2)
	draw_circle(edge[1]-f.position,2,col)
	draw_arc(Vector2.ZERO,f.base[2],PI,TAU,40,Color("d5cdf566"))

func _draw() -> void:
	var f = foe
	var hot := Color("ff8847")
	var cold := Color("76ebe3")
	var magic: bool = f.kind in ["sister","wraith","antler"]
	var tone := cold if magic else hot
	var sparks: bool = not f.game.clean_view and f.game.fx.enabled
	var tip: Vector2 = f.world_at(f.motion.tip)-f.position
	var p := Vector2(0,-f.size_px.y-12)
	if f.boss: p = Vector2(f.face*62,-125)
	if f.intangible():
		modulate = Color(1,1,1,.14 if f.state=="strike" else .045)
	elif f.blink>0 and sparks:
		modulate = Color(2.2,1.45,1.38)
	else:
		modulate = Color.WHITE
	glow(Vector2.ZERO,f.size_px.x*.91,5,Color("020209d0"))
	if f.state=="tell":
		var t := clampf(1-f.timer/f.duration,0,1)
		if f.move=="bless" and f._ally():
			line(tip,f._ally().position-f.position-Vector2(0,36),Color("fcecbf99"))
		elif f.move in ["shift","veil"]:
			for sign_x in [-1,1]:
				draw_arc(Vector2(sign_x*13,-27),7+t*14,PI*.5,PI*1.5,16,Color(cold,.69))
		elif f.move in ["rush","dash"]:
			line(Vector2(0,-8),Vector2(f.face*(306 if f.move=="rush" else 155),-8),cold,1)
		elif f.move=="needles":
			for i in [-3,-2,-1,1,2,3]:
				var source := Vector2(f.aim.x-f.position.x+i*24,-178)
				line(source,source+Vector2(i*30,178),Color(cold,.28))
				line(source,source+Vector2(i*2,9),cold,2)
		elif f.move in f.SHOTS:
			line(tip,f.aim-f.position,Color(tone,.64))
		elif f.move in ["wax","curse"]:
			draw_arc(Vector2(f.aim.x-f.position.x,f.home_y-f.position.y),26,PI,TAU,16,tone,2)
		elif f.move not in f.SPELLS:
			line(Vector2(0,-2),Vector2(f.face*f.base[3],-2),Color(tone,.66))
		glow(p,12,12,Color(tone,.37))
		draw_arc(p,5,-PI/2,TAU*t-PI/2,18,tone,1.6)
		box(-1,p.y-2,2,4,Color("ffedbf"))
	if sparks and f.state=="tell" and f.move in ["star","curse","chime","bless"]:
		var radius := 3.0+9.0*clampf(1-f.timer/f.duration,0,1)
		var rune := Color("ffe88c") if f.move=="bless" else cold
		glow(tip,24,24,Color(rune,.45))
		var points := 4 if f.move=="curse" else 6
		for j in points:
			var ray := Vector2.from_angle(TAU*j/points+f.time*2)
			line(tip+ray*radius,tip+ray*(radius+3),rune)
		if f.move=="chime":
			draw_arc(tip,radius,0,TAU,16,cold)
	if f.state=="strike" and f.move not in f.SHOTS and f.move not in f.SPELLS and sparks and f.game.fx.options.trail:
		line(f.last_tip-f.position,tip,Color(tone,.47),2)
	if sparks and (magic or f.blessed>0 or f.kind=="pell") and f.hp>0:
		glow(f.world_at(f.motion.head)-f.position,32,35,Color(tone,.27))
		if f.blessed>0:
			draw_arc(p,4,0,TAU,12,Color("ffe4a4"))
	if not f.boss and f.hp<f.maximum and f.hp>0:
		box(-16,p.y-10,32,3,Color("151223"))
		box(-15,p.y-9,30.0*f.hp/f.maximum,1,hot)
	draw_set_transform(Vector2.ZERO,0,Vector2(f.face,1))
	f.motion.paint(self)
	if f.shrug>0 and f.state in ["tell","strike"] and f.hp>0 and sparks and f.game.fx.options.reaction:
		# Keep the arm and weapon on the active cel. A cropped shoulder
		# plate slips a pixel away from contact and settles back.
		var cursor = f.motion
		var nudge := -roundf(sin(f.shrug/.167*PI)*1.7)
		var fold := Rect2((cursor.heart-Vector2(9,11)).round(),Vector2(12,7))
		var cut := Rect2(fold.position+cursor.anchor,fold.size)
		cut = cut.intersection(Rect2(Vector2.ZERO,cursor.cell.size))
		if cut.has_area():
			var to := Rect2(cut.position-cursor.anchor+Vector2(nudge,0),cut.size)
			cut.position += cursor.cell.position
			draw_texture_rect_region(cursor.data.texture,to,cut)
	if f.phase==2 and f.hp>0 and f.state!="transform":
		var data: Dictionary = f.motion.data
		var crown: Dictionary = data.tags.crown
		var idx: int = crown.start+int(f.time/.088)%int(crown.count)
		var cell: Rect2 = data.cells[idx]
		var to: Vector2 = f.motion.head+Vector2(0,76)-data.anchors[idx]
		draw_texture_rect_region(data.texture,Rect2(to,cell.size),cell)
	draw_set_transform(Vector2.ZERO)
	if f.kind=="antler":
		if f.state=="tell" and f.move=="rush":
			draw_set_transform(Vector2.ZERO,0,Vector2(f.face,-.46))
			draw_texture_rect_region(f.motion.data.texture,Rect2(-f.motion.anchor,f.motion.cell.size),f.motion.cell,Color(.4,.93,.97,.36))
			draw_set_transform(Vector2.ZERO)
		for i in 4:
			var t := fposmod(f.time+i*.25,1.0)
			var x: float = (i%2*2-1)*30
			draw_arc(Vector2(x,2),t*22+5,PI*.13,PI*.87,16,Color(cold,(1-t)*.72))
			if f.state=="strike" or f.state=="intro":
				line(Vector2(x,-2),Vector2(x-f.face*t*22,-sin(t*PI)*16),Color(cold,.67))
	if f.opening>0 and f.hp>0:
		var mark := p-Vector2(0,17)
		draw_polyline(PackedVector2Array([mark+Vector2(-5,0),mark+Vector2(0,-6),mark+Vector2(5,0),mark+Vector2(0,6),mark+Vector2(-5,0)]),Color("ffcf79"),1.5)
		draw_circle(mark,2,Color("fff0ba"))
	if f.game.fx.geometry:
		geometry(f)
		draw_string(ThemeDB.fallback_font,p-Vector2(41,26),"%s %.1f/%.1f" % [f.state,f.poise,f.maximum_poise],0,-1,10,Color("ffe0a6"))
