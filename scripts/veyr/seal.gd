extends RefCounted
# Draw on the original world planes. Only the intake state changes these props.
const PRESS := preload("res://assets/veyr/motion/seal.png")
const LINEN := preload("res://assets/veyr/motion/linen.png")
const MARA := preload("res://assets/environment/intake/mara.png")

static func press(node, i) -> void:
	if node.view.x > 920 or node.view.x + node.get_viewport_rect().size.x < 790: return
	var stage := 9 if i.has("bound") else 0
	if i.binding > .1:
		stage = clampi(1 + floori((i.binding - .1) * 10), 1, 8)
	var mark := Vector2(855, 808)
	var strength := maxf(sin(i.binding * PI), i.glow)
	if i.effects:
		node._haze(mark, 104, 114, Color(1.4,.75,.32,.21 + .28 * strength))
	node.draw_texture_rect_region(PRESS, Rect2(791,760,128,160), Rect2(128 * stage,0,128,160))
	if not i.effects: return
	var near := clampf(1 - node.hero.distance_to(Vector2(855,920)) / 130., 0, 1)
	node._haze(Vector2(855,886), 43, 23, Color(1.8,.6,.14,.18 + .52 * near))
	if stage > 0:
		node._haze(mark, 35, 46, Color(1.65,.73,.29,.22 + .44 * strength))
	if i.game.hud.prefs.values[4]: return
	if i.glow > 0:
		for j in 13:
			var origin := mark + Vector2.from_angle(j * 2.4) * 35
			var end: Vector2 = node.hero + Vector2(j % 5 * 3 - 6, -5 - j * 39 % 44)
			var pos := origin.lerp(end, smoothstep(.26,.96,1 - i.glow + (j%4)*.09))
			node._box(pos.x,pos.y,1,1 + j%2,Color(1,.89,.68,minf(1,i.glow * 4)))

static func mara(node, i) -> void:
	var foot: Vector2 = i.mara_pos.round()
	if foot.x < node.view.x-42 or foot.x > node.view.x + node.get_viewport_rect().size.x + 42: return
	if i.action == "mara":
		foot.x -= roundf(smoothstep(.0,.20,i.phase)*9)
	elif i.mara_walk and foot.y == 302:
		foot.x -= roundf(smoothstep(770,811,foot.x)*9)
	var phase := posmod(floori(i.clock*4),4)
	var gesture := -1
	var face: int = i.mara_face
	var voice: String = i.words.speech
	if i.mara_walk: phase = 4+posmod(floori(i.clock/.042),8)
	elif voice in ["wait","now","first","freed","mark","late","shutter"]:
		gesture = posmod(floori(i.clock/.104),8)
		if voice == "late" and i.words.left > 4.8: face = 1
	elif voice == "confide" or (not i.has("mara") and i.clock < 6.4 and i.shift < 1):
		gesture = 16 + posmod(floori(i.clock/.22),4)
	elif not i.has("mara") or i.shutter >= 1:
		var needle := posmod(floori(i.clock/.175),22)
		gesture = 8 + (needle % 8) if needle < 16 else 16 + needle % 4
	if i.shutter > 0 and i.shutter < 1:
		face = 1
		gesture = -1
		phase = 12 + mini(5,floori(i.shutter*6))
	node._box(foot.x-10,foot.y-1,18,2,Color("070c15a0"))
	node.draw_set_transform(foot,0,Vector2(face,1))
	if gesture < 0:
		node.draw_texture_rect_region(MARA,Rect2(-32,-60,64,64),Rect2(phase*64,0,64,64))
	else:
		node.draw_texture_rect_region(LINEN,Rect2(-44,-64,88,68),Rect2(gesture%8*88, floori(gesture/8.)*68,88,68))
	node.draw_set_transform(Vector2.ZERO)

static func linen(node, i) -> void:
	if not node.get_viewport_rect().grow(75).has_point(Vector2(600,790)-node.view): return
	var cel := 20 + posmod(floori(i.clock/.18),12) if i.effects and not i.game.hud.prefs.values[4] else 20
	node.draw_texture_rect_region(LINEN,Rect2(556,726,88,68),Rect2(cel%8*88,floori(cel/8.)*68,88,68),Color(.66,.74,.85))

static func pipe(node, second) -> void:
	if not second.echo or second.g.clean_view or second.g.hud.prefs.values[4]: return
	var dt: float = second.pipe - .89 - (second.echo-1)*.31
	if second.echo == 3 and second.speech.note.begins_with("Below"):
		dt = 1.65 - second.speech.note_time
	if dt < 0 or dt > .27: return
	for j in 8:
		var x := 459 + (j*13%9-4) * (1+dt*4)
		var y := 245 + j%3 + dt*dt*(230+j*15)
		node.draw_rect(Rect2(roundf(x),roundf(y),1+j%2,1),Color(.87,.74,.59,1-dt*3.6))
