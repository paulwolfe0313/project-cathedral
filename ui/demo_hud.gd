extends "res://ui/vesper.gd"

const TITLE := ["Continue","New Game","Settings","Controls","Credits","Quit"]
const PAUSE := ["Resume","Inventory","Character","Rose Window","World map","Settings","Controls","Return to title"]
@onready var book = $Journal
@onready var prefs = $Preferences
@onready var strip: HBoxContainer = $Strip
var command := ""
var mixer := false
var mix_row := 0
var return_to := ""
var hint := ""
var prompt_ids := []
var glyphs := {}
var modal := ""
var question := ""
var answer := 0
var overlay := preload("res://ui/vesper.gd").new()
var dragging := false
var origin := Vector2.ZERO
var smooth_hp := 1.0
var smooth_sp := 1.0
var boss_hp := 1.0
var boss_name := ""
var stage := ""
var fade := 0.0
var pointer := Vector2.ZERO

func bind(session) -> void:
	g = session
	prefs.bind(g)
	book.setup(g,self)
	overlay.g = g
	add_child(overlay)
	overlay.draw.connect(draw_question)
	overlay.visible = false

func turn_page() -> void:
	book.turn()
	dragging = false

func arm(action: String,title: String) -> void:
	modal = action
	answer = 0
	question = title
	hover = ""
	book.hover = ""
	command = ""

func confirm() -> void:
	match modal:
		"skill":
			if Gear.eligible(g.selected,g.skills) and g.points()>=Gear.cost(g.selected):
				g.invest(g.selected)
				book.chart.acquire(g.selected)
		"level": g.increase(g.cursor)
		"refund": g.refund()
		"equip":
			var key: String = book.selected()
			if key!="": g.equip(key)
			book.rebuild()
		"title":
			g.save_now()
			if not g.save_failed:
				g.enter("nave","font")
				g.mode = "title"
				g.cursor = 1 if g.resume_data.is_empty() else 0
	modal = ""

func _input(e: InputEvent) -> void:
	if not g or not is_visible_in_tree() or g.mode not in ["book","title","confirm","pause","settings","victory","credits"]: return
	if e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion:
		if e is InputEventJoypadMotion and absf(e.axis_value)<.45: return
		hover = ""
		book.hover = ""
		book.chart.hover = ""
		return
	if not (e is InputEventMouseButton or e is InputEventMouseMotion): return
	pointer = e.position-position
	var journal: bool = g.mode=="book"
	var chart = book.chart
	var on_chart: bool = journal and g.page in [2,3] and chart.get_rect().has_point(pointer)
	var key: String = book.pick(pointer) if journal else pick(pointer)
	if on_chart:
		var node: String = chart.pick(pointer-chart.position)
		key = "node"+node if node!="" else "paper"
		chart.hover = node
	for i in strip.get_child_count():
		if strip.visible and strip.get_child(i).get_rect().has_point(pointer-strip.position):
			key = prompt_ids[i]
	if modal!="": key = overlay.pick(pointer)
	hover = key
	book.hover = key
	if e is InputEventMouseMotion:
		if key.begins_with("choice") and modal=="" and g.mode in ["title","confirm","pause","settings"]:
			g.cursor = key.trim_prefix("choice").to_int()
		if dragging and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
			g.pan += e.relative
			if origin.distance_to(pointer)>3: origin = Vector2.INF
		return
	if not e.pressed:
		if dragging and e.button_index==MOUSE_BUTTON_LEFT:
			dragging = false
			if origin!=Vector2.INF and on_chart and g.page==3:
				g.pan -= pointer-chart.position-chart.ORIGIN
		return
	if e.button_index==MOUSE_BUTTON_LEFT:
		if key=="paper":
			dragging = true
			origin = pointer
		else: command = key
	elif e.button_index==MOUSE_BUTTON_RIGHT: command = "back"
	elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		var up: bool = e.button_index==MOUSE_BUTTON_WHEEL_UP
		if journal and g.page in [2,3]: command = "plus" if up else "minus"
		else: command = "up" if up else "down"

func pressed(a: String) -> bool:
	return Input.is_action_just_pressed(a)

func navigate() -> void:
	var key := command
	command = ""
	var ok := pressed("accept") or pressed("use") or key=="apply"
	var back := pressed("cancel") or pressed("quit_game") or key=="back"
	var x := int(pressed("move_right") or pressed("ui_right"))-int(pressed("move_left") or pressed("ui_left"))
	var y := int(pressed("south") or pressed("ui_down") or key=="down")-int(pressed("north") or pressed("ui_up") or key=="up")
	if x or y or key!="" or ok or back: prefs.sound(ok)
	if modal!="":
		if back: modal = ""
		elif x or y: answer = 1-answer
		elif key=="yes" or (ok and answer==1): confirm()
		elif ok or key=="no": modal = ""
		return
	if key.begins_with("choice"):
		g.cursor = key.trim_prefix("choice").to_int()
		ok = true
	match g.mode:
		"title":
			g.cursor = posmod(g.cursor+y,TITLE.size())
			if g.resume_data.is_empty() and g.cursor==0: g.cursor = 5 if y<0 else 1
			if ok:
				match g.cursor:
					0:
						if not g.resume_data.is_empty(): g.begin(true)
					1:
						if g.resume_data.is_empty(): g.begin(false)
						else:
							g.mode = "confirm"
							g.cursor = 0
					2,3,4: subpage(["settings","controls","credits"][g.cursor-2])
					5: preload("res://scripts/audio/sound_stage.gd").close_session(get_tree())
		"confirm":
			g.cursor = posmod(g.cursor+x+y,2)
			if back or (ok and not g.cursor):
				g.mode = "title"
				g.cursor = 0
			elif ok: g.begin(false)
		"pause":
			g.cursor = posmod(g.cursor+y,PAUSE.size())
			if back: g.mode = "play"
			elif ok:
				match g.cursor:
					0: g.mode = "play"
					1,2,3,4:
						return_to = ""
						g.book(g.cursor-1)
					5: subpage("settings")
					6: subpage("controls")
					7: arm("title","Return to the title screen?")
		"credits":
			if back or ok: leave_subpage()
		"settings":
			if pressed("next_tab") or pressed("prev_tab") or key=="details":
				mixer = not mixer
				return
			if mixer:
				if back: mixer = false
				elif key.begins_with("mix"):
					mix_row = int(key.substr(3))
					prefs.adjust_advanced(mix_row,1)
				elif x or ok: prefs.adjust_advanced(mix_row,-1 if x<0 else 1)
				else: mix_row = posmod(mix_row+y, prefs.advanced.size())
				return
			g.cursor = posmod(g.cursor+y,prefs.ROWS.size())
			if back or (g.cursor==11 and ok): leave_subpage()
			elif x or ok or key in ["less","more"]:
				prefs.adjust(g.cursor,-1 if x<0 or key=="less" else 1)
		"victory":
			if ok or back: g.mode = "play"
		"book": journal_input(key,x,y,ok,back)

func subpage(kind: String) -> void:
	g.previous = g.mode
	g.cursor = 0
	if kind=="controls":
		return_to = g.previous
		g.book(4)
	else: g.mode = kind

func leave_subpage() -> void:
	g.mode = g.previous
	g.cursor = 1 if g.mode=="title" and g.resume_data.is_empty() else 0

func journal_input(key: String,x: int,y: int,ok: bool,back: bool) -> void:
	var tab := int(pressed("pages") or pressed("next_tab") or key=="next")-int(pressed("prev_tab") or key=="prev")
	if back or (g.page<4 and pressed(["pack","stats","rose","atlas"][g.page])):
		g.from_font = false
		g.mode = return_to if return_to!="" else "play"
		g.cursor = 1 if g.mode=="title" and g.resume_data.is_empty() else 0
		return_to = ""
		return
	if return_to!="": return
	if tab or key.begins_with("tab"):
		g.book(posmod(g.page+tab,5) if tab else key.right(1).to_int(),g.from_font)
		return
	match g.page:
		0:
			if pressed("filter_items") or key=="filter" or key.begins_with("cat"):
				book.category = key.right(1).to_int() if key.begins_with("cat") else posmod(book.category+1,8)
				g.cursor = 0
				book.rebuild()
			elif pressed("reset_tree") or key=="sort":
				book.order = posmod(book.order+1,3)
				g.cursor = 0
				book.rebuild()
			elif key.begins_with("worn"):
				book.category = 0
				book.rebuild()
				g.cursor = maxi(0,book.list.find(key.substr(4)))
			elif book.list.size():
				if key.begins_with("item"): g.cursor = clampi(key.substr(4).to_int(),0,book.list.size()-1)
				elif x or y: g.cursor = posmod(g.cursor+x+y*4,book.list.size())
				if ok and key!="filter" and not pressed("filter_items"):
					var k: String = book.selected()
					var slot: String = Gear.ITEMS[k][0]
					if slot=="key": return
					arm("equip",("Remove " if k in g.gear.values() else "Use " if slot=="use" else "Equip ")+Gear.ITEMS[k][1]+"?")
		1:
			g.cursor = posmod(g.cursor+y,6)
			if key.begins_with("att"): g.cursor = key.right(1).to_int()
			if ok:
				if not g.from_font or g.brass<g.price(): g.increase(g.cursor)
				else: arm("level","Raise %s for %d brass?" % [Gear.ATTRIBUTES[g.cursor],g.price()])
		2,3: chart_input(key,x,y,ok)

func chart_input(key: String,x: int,y: int,ok: bool) -> void:
	var rose: bool = g.page==2
	if key.begins_with("node"):
		g.selected = key.substr(4)
	if key=="center" or pressed("center_view"):
		book.chart.focus()
	var old: float = g.zoom
	if key=="plus" or pressed("power") or Input.is_key_pressed(KEY_EQUAL): g.zoom = minf(2.65,g.zoom+.16)
	if key=="minus" or pressed("drink") or Input.is_key_pressed(KEY_MINUS): g.zoom = maxf(.84,g.zoom-.16)
	g.pan *= g.zoom/old
	for device in Input.get_connected_joypads():
		var stick := Vector2(Input.get_joy_axis(device,JOY_AXIS_RIGHT_X),Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y))
		if stick.length()>.3: g.pan -= 3*stick
	var dir := Input.get_vector("move_left","move_right","north","south")
	if not rose or Input.is_action_pressed("stride"):
		g.pan -= dir*3
		if dir==Vector2.ZERO: g.pan -= Vector2(x,y)*8
	elif x or y: g._move_glass(Vector2(x,y))
	var bounds: Vector2 = Vector2(215,134)*g.zoom
	g.pan = g.pan.clamp(-bounds,bounds)
	if rose:
		if (key=="refund" or pressed("reset_tree")) and not g.skills.is_empty():
			if g.from_font: arm("refund","Return all Rose points?")
			else: g.refund()
		elif ok and g.selected not in g.skills:
			if Gear.eligible(g.selected,g.skills) and g.points()>=Gear.cost(g.selected):
				arm("skill","Light %s for %d point%s?" % [Gear.NODES[g.selected][0],Gear.cost(g.selected),"s" if Gear.cost(g.selected)>1 else ""])
			else: g.invest(g.selected)
	elif ok: book.chart.mark()

func button_glyph(code: String) -> Texture2D:
	if not glyphs.has(code):
		var atlas := AtlasTexture.new()
		atlas.atlas = PROMPTS
		var column := maxi(0,["A","B","X","Y","R3","RS"].find(code))
		atlas.region = Rect2(32*column,0 if code in ["A","B","X","Y"] else 32,32,32)
		glyphs[code] = atlas
	return glyphs[code]

func prompts() -> void:
	strip.visible = not overlay.visible and g.mode in ["title","pause","confirm","book","credits","settings","victory"]
	if not strip.visible: return
	var signature := str([g.mode,g.page,g.use_pad,return_to,g.from_font])
	if signature==hint: return
	hint = signature
	var entries := []
	if g.mode=="book" and return_to=="":
		entries.append(["next","Z / Q","LB RB","Pages"])
		if g.page==0: entries.append(["sort","X","X","Sort"])
		if g.page in [2,3]:
			entries.append(["center","Home","R3","Focus"])
			entries.append(["plus","F / R","LT RT","Zoom"])
			entries.append(["","Shift + WASD","RS","Pan"])
	elif g.mode in ["settings","title","pause","confirm"]: entries.append(["down","W / S","D-pad","Select"])
	if g.mode!="book" or (return_to=="" and g.page<4): entries.append(["apply","Enter","A","Confirm"])
	if g.mode!="title": entries.append(["back","Esc","B","Back"])
	for child in strip.get_children():
		strip.remove_child(child)
		child.queue_free()
	prompt_ids.clear()
	for entry in entries:
		var cap := Label.new()
		var label := key_hint(entry[1],entry[2])
		cap.text = label+"  "+entry[3]
		if g.use_pad and label.length()<=2:
			cap.text = "       "+entry[3]
			var badge := TextureRect.new()
			badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			badge.texture = button_glyph(label)
			badge.size = Vector2(21,21)
			badge.position = Vector2(-2,-3)
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cap.add_child(badge)
			var letter := Label.new()
			letter.text = label
			letter.size = badge.size
			letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
			letter.add_theme_font_size_override("font_size",10)
			badge.add_child(letter)
		cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cap.add_theme_color_override("font_color",IV)
		cap.add_theme_color_override("font_shadow_color",BG)
		cap.add_theme_constant_override("shadow_offset_y",1)
		cap.add_theme_font_size_override("font_size",11)
		strip.add_child(cap)
		prompt_ids.append(entry[0])

func _process(dt: float) -> void:
	if not g or not is_visible_in_tree(): return
	position = ((get_viewport_rect().size-Vector2(640,360))/2).round()
	if not prefs.values[4]: clock += dt
	if not g.boss: boss_name = ""
	var title: bool = g.mode in ["title","confirm","credits"] or (g.mode=="settings" and g.previous=="title") or return_to=="title"
	if prefs.song.is_inside_tree() and not g.sound.library.available("score.menu"):
		if title and not prefs.song.playing: prefs.song.play()
		if not title and prefs.song.playing: prefs.song.stop()
	var page_id: String = g.mode+str(g.page)
	if page_id!=stage:
		stage = page_id
		hover = ""
		dragging = false
		fade = .12 if g.mode=="book" and not prefs.values[4] else 0.0
		book.visible = g.mode=="book"
		if not book.visible: book.preview.set_process(false)
	if book.visible:
		fade = maxf(0,fade-dt)
		book.modulate.a = 1-fade*2.5
		book.animate(dt)
	overlay.visible = modal!="" or (g.mode=="book" and g.notice_time>1.1 and g.notice!="" and g.notice!="Explore west for the Foundry Key")
	if overlay.visible: overlay.queue_redraw()
	prompts()
	var p = g.hero
	smooth_hp = move_toward(smooth_hp,float(p.health)/p.max_hp,dt*.52)
	smooth_sp = move_toward(smooth_sp,p.stamina/p.max_sp,dt*1.25)
	if g.boss:
		if boss_name!=g.boss.kind:
			boss_name = g.boss.kind
			boss_hp = 1.0
		boss_hp = move_toward(boss_hp,float(g.boss.hp)/g.boss.maximum,dt*.39)
	queue_redraw()

func _draw() -> void:
	hits.clear()
	if not g: return
	if g.mode=="book": return
	if g.mode in ["title","confirm","credits"] or (g.mode=="settings" and g.previous=="title"):
		title_art()
	if g.mode in ["play","travel","dead"]:
		vitals()
		if g.mode=="dead":
			box(-700,-480,2048,1280,Color("110511b0"))
			panel(135,126,370,106,1)
			heading("The flame gutters",320,169,25,IV)
			rule(320,183,267)
			text_at("Returning to "+District.ROOMS[g.bound].name,320,207,12,GOLD)
		elif g.mode=="travel":
			box(-700,-480,2048,1280,Color(0,0,.04,.46))
			heading("Passage to "+District.ROOMS[g.destination].name,320,181,19)
		elif g.fade>0: box(-700,-480,2048,1280,Color(0,0,.05,g.fade*4))
		return
	if g.mode!="title": box(-700,-480,2048,1280,Color("02030cb5"))
	match g.mode:
		"title":
			for i in TITLE.size():
				choice("choice"+str(i),TITLE[i],161,151+i*26,190,g.cursor==i,i==0 and g.resume_data.is_empty(),26)
		"pause":
			panel(181,33,278,283)
			heading("Pilgrimage paused",320,69,20)
			rule(320,81,217)
			for i in PAUSE.size():
				choice("choice"+str(i),PAUSE[i],320,103+i*27,216,g.cursor==i)
		"confirm":
			panel(117,104,406,149,1)
			heading("Replace saved journey?",320,141,20)
			text_at("A new pilgrimage will replace the current slot.",320,165,12,FAINT)
			for i in 2: choice("choice"+str(i),["Keep my save","Begin anew"][i],320,193+i*29,208,g.cursor==i)
		"settings": settings()
		"credits":
			panel(126,69,388,218)
			heading("Project Cathedral",320,118,26)
			rule(320,133,253)
			text_at("T H E   H E L D   S E A",320,160,12,GOLD)
			text_at("An original journey through the drowned district",320,187,12,IV)
			text_at("Built with Godot 4.8 and Aseprite",320,209,12,FAINT)
			choice("back","Return",320,254,176,true)
		"victory":
			panel(93,66,454,222)
			var pell: bool = g.cleared=="pell"
			item("shears" if pell else "tine",320,108,2)
			text_at("DEMO COMPLETE" if pell else "SECRET VANQUISHED",320,151,13,GOLD)
			heading("Pell, Keeper of Wicks" if pell else "The Antler Below",320,181,23)
			rule(320,195,302)
			text_at("Received   ·   "+("Wick Shears" if pell else "Mirror Tine"),320,221,14,TEAL)
			choice("apply","Continue exploring",320,255,222,true)

func title_art() -> void:
	box(-700,-480,2048,1280,BG)
	draw_texture(CITY,Vector2.ZERO)
	var shift := roundf(sin(clock*.37)*2)
	# Brass window reflections move only below the waterline.
	for i in 17:
		var ref_y := 251+i*4
		var drift := roundf(3.0*sin(i*1.65+clock*1.15))
		part(CITY,302+drift,ref_y,302,ref_y,254,2)
	for i in 37:
		var x := 254+fmod(i*97.2+clock*(4+i%5),369)
		var y := 220+i%9*5+sin(clock*.44+i)*3
		box(x,y,12+i%6*7,1,Color("bfdfed19"))
	for i in 64:
		var x := 40+fmod(i*67+clock*3.4,600)
		var y := fposmod(317+i*47-clock*(4+i%4),341)
		box(x,y,1,1,Color(1,.76,.39,.33+.24*sin(i+clock*1.4)))
	for side in [-1,1]:
		var edge := 4 if side<0 else 631
		box(edge,0,5,360,BG)
		box(edge,0,1,360,LINE)
		for i in 5: draw_arc(Vector2(edge+side*35,131),122+i*3,-PI,0,70,Color("1a1822"))
		for i in 4:
			var x: float = edge-side*(14+i*13)+shift
			var y := 294+(i*19)%26
			box(x-3,y+29,12,57,BG)
			part(ART,x-5,y,202,57,12,36)
			halo(Vector2(x+1,y),24+sin(clock*3+i)*3,Color("ff712f46"))
			jewel(x+1,y-2,3,Color("ffc558"))
			box(x,y-6+sin(i+clock*8),2,6,IV)
	for i in 40:
		var x := 246+i*8+shift
		var y := 6+pow(float(i)/39,1.25)*21
		draw_line(Vector2(x,y),Vector2(x+9,y+.6),Color("111527"),2)
	box(558+shift,25,2,30,Color("151522"))
	draw_set_transform(Vector2(559+shift,53),sin(clock*.78)*.074)
	part(ART,-20,-4,190,0,40,32,Color("ac998e"))
	draw_set_transform(Vector2.ZERO)
	if g.mode!="title": return
	halo(Vector2(161,67),103,Color("bf854b17"))
	rule(161,30,196)
	text_at("P  R  O  J  E  C  T",161,54,12,GOLD)
	heading("CATHEDRAL",162,92,39,Color("653a26"),284)
	heading("CATHEDRAL",161,90,39,IV,284)
	rule(161,104,246)
	text_at("T H E    H E L D    S E A",161,124,11,TEAL)
	if g.save_path.is_empty(): text_at("Trial   ·   no saves",515,346,11,FAINT)

func settings() -> void:
	panel(116,8,408,311)
	heading("Sound & world" if mixer else "Settings",320,36,18)
	text_at("Q   /   "+("General" if mixer else "Mixer"),500,33,11,GOLD,1)
	hit("details",412,12,95,32)
	if mixer:
		rule(320,45,335)
		for i in prefs.advanced.size():
			var x := 131+194*int(i/9)
			var y: int = 68+25*(i%9)
			var label: String = prefs.advanced.keys()[i]
			var amount: int = prefs.advanced[label]
			if i==mix_row: panel(x-4,y-14,188,27,3)
			text_at(label,x+13,y+4,11,IV,-1,114)
			text_at(("On" if amount else "Off") if i in [12,13,14] else "%d%%"%(amount*10),x+164,y+4,11,TEAL,1)
			hit("mix"+str(i),x,y-10,180,21)
		text_at("Up / Down   Select      Left / Right   Adjust      Esc   General",320,298,11,GOLD)
		return
	rule(320,45,315)
	for i in prefs.ROWS.size():
		var id := "choice"+str(i)
		var y: int = 62+21*i
		if i==11:
			choice(id,"Back",320,y,212,g.cursor==i)
			continue
		if g.cursor==i or hover==id: panel(139,y-14,362,28,3 if g.cursor==i else 4)
		text_at(prefs.ROWS[i],163,y+4,12,IV,-1)
		text_at(prefs.describe(i),411,y+4,12,TEAL)
		hit(id,155,y-10,330,20)
		if g.cursor==i:
			text_at("‹",346,y+5,16,GOLD)
			text_at("›",478,y+5,16,GOLD)
			hit("less",337,y-10,20,20)
			hit("more",467,y-10,20,20)

func draw_question() -> void:
	overlay.hits.clear()
	if modal=="":
		overlay.panel(108,319,424,35,4)
		overlay.text_at(g.notice,320,341,12,IV,0,379)
		return
	overlay.box(-700,-480,2048,1280,Color("00010cc1"))
	overlay.panel(113,114,414,131,1)
	overlay.heading(question,320,158,18,IV,365)
	overlay.rule(320,175,298)
	overlay.hover = hover
	overlay.choice("no","Cancel",236,209,138,answer==0)
	overlay.choice("yes","Confirm",404,209,138,answer==1)

func bar(x,y,w,h,ratio,trail,bright,shade) -> void:
	var n := clampi(roundi(w*ratio),0,w)
	box(x,y,w,h,BG)
	box(x,y,w*trail,h,Color("c29866"))
	box(x,y,n,h,shade)
	box(x,y,n,h-2,bright)
	box(x,y,n,1,bright.lightened(.3))

func vitals() -> void:
	var p = g.hero
	box(5,4,186,80 if prefs.values[5] else 61,Color("04060de8" if prefs.values[5] else "04060d63"))
	part(ART,6,7,0,0,181,32)
	text_at(g.level(),25,27,12,IV,0,22,true)
	bar(46,14,127,6,float(p.health)/p.max_hp,smooth_hp,Color("c13743"),Color("712236"))
	var low: bool = p.exhausted or p.low_stamina>0
	bar(46,27,107,6,p.stamina/p.max_sp,smooth_sp,ROSE if low else Color("45a997"),Color("225054"))
	item("flask",25,53)
	text_at(p.flasks,44,57,13,IV)
	item("brass",70,53)
	text_at(g.brass,86,57,12,GOLD,-1)
	if low:
		icon(1,167,52)
		text_at("Low",149,56,11,ROSE,1)
	if p.healing>0: icon(5,137,52)
	if p.charge>0: icon(2,137,52)
	if g.playing() and p.critical_target()!=null: text_at(key_hint("Q","R3")+"   Critical",320,69,13,GOLD)
	text_at(District.ROOMS[g.current].name,620,24,14,IV,1,173,true)
	if g.settings[2]: text_at(key_hint("Tab","View")+"   Journal",620,40,11,FAINT,1)
	if prefs.values[5]:
		text_at("%d / %d HP     %d / %d SP" % [p.health,p.max_hp,p.stamina,p.max_sp],15,78,11,IV,-1)
	if g.notice_time>0 and not g.boss:
		panel(189,9,262,37,4)
		if g.found!="": item(g.found,222,27)
		text_at(g.notice,330 if g.found!="" else 320,31,11,IV,0,184 if g.found!="" else 222)
	if g.save_failed: text_at("Could not save",320,62,12,ROSE)
	if g.intro>0 and not g.boss:
		var title: String = District.ROOMS[g.current].name
		heading(title,320,104,21,IV)
		rule(320,114,174)
	if g.mode!="play": return
	if g.boss:
		var b = g.boss
		var title: String = b.TITLES[b.kind]
		if b.state=="intro":
			panel(143,73,354,54,1)
			heading(title,320,105,23)
			rule(320,115,205)
		text_at(title+"    ·    "+("II" if b.phase==2 else "I"),320,318,14,IV,0,310,true)
		part(ART,192,323,0,32,256,19)
		bar(210,330,220,6,float(b.hp)/b.maximum,boss_hp,Color("bc3341"),Color("77242a"))
	else:
		var near: String = g.room.near(p.position)
		if near!="":
			var verb: String = g.prompt(near)
			if near=="font" and g.save_path.is_empty(): verb = "Rest and level up"
			panel(167,307,306,39,4)
			text_at(key_hint("E","Y")+"     "+verb,320,331,12,IV,0,263)
