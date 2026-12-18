extends "res://scripts/demo/watch_art.gd"

# The officer has a single health bar in the prison HUD. Keep the space
# above the brim clear for the delayed backswing and the posture signal.
func _draw() -> void:
	var f = foe
	var row: Array = f.motion.data.marks[f.motion.index]
	var clean: bool = f.game.clean_view or not f.game.fx.enabled
	var light: Vector2 = f.lamp()-f.position
	var shielded: bool = f.motion.clip=="shield" or (f.move=="overhead" and f.state=="tell")
	var ink := Color("ffc569")
	var strength := .0 if f.hp<=0 else (.36 if shielded else .9)
	if f.lower: modulate = Color(1.9,1.43,1.36) if f.blink>0 and not clean else Color.WHITE
	else: modulate = Color(.87,.91,1.0)
	if not clean and strength>0 and not f.game.intake.wing:
		glow(light,30,23,Color(1,.55,.21,.21*strength))
		glow(Vector2(light.x,0),36,7,Color(1,.62,.29,.29*strength))
	glow(Vector2.ZERO,25,5,Color("08070fbc"))
	for idx in [13,15]:
		var sole := Vector2(row[idx]*f.face,row[idx+1])
		if sole.y< -2: continue
		glow(Vector2(sole.x,0),9,2,Color("030409cc"))
		if f.lower and not clean and absf(f.velocity.x)>35:
			var w := fmod(f.gait*2,1.0)
			var origin := Vector2(sole.x-f.face*6*w,2)
			line(origin-Vector2(6*w+2,0),origin+Vector2(5*w+1,0),Color(.58,.81,.93,.53*(1-w)))
			if w<.3: box(sole.x-4*f.face,-2,2,1,Color("aad0de"))
	draw_set_transform(Vector2.ZERO,0,Vector2(f.face,1))
	f.motion.paint(self)
	draw_set_transform(Vector2.ZERO)
	if strength>0 and not clean and not f.game.intake.wing:
		var brightness: float = (.64+.10*sin(f.time*13)+.07*sin(f.time*21))*strength
		glow(light,12,11,Color(1,.68,.27,brightness*.74))
		glow(light,6,6,Color(1,.96,.66,brightness))
	if f.state=="tell" and not clean:
		var progress := clampf(1.0-f.timer/f.duration,0,1)
		var warning := Vector2(f.face*20,-67)
		draw_arc(warning,4,-PI*.5,TAU*progress-PI*.5,16,ink,1)
		box(warning.x-1,warning.y-2,2,4,ink)
	if f.opening>0 and f.hp>0:
		draw_polyline(PackedVector2Array([Vector2(-6,-74),Vector2(0,-81),Vector2(6,-74),Vector2(0,-67),Vector2(-6,-74)]),Color("ffdb95"),1.5)
	if f.game.fx.geometry:
		geometry(f)
		draw_string(ThemeDB.fallback_font,Vector2(-49,-95),"%s %.1f/%.1f" % [f.state,f.poise,f.maximum_poise],0,-1,10,Color("ffe0a6"))
