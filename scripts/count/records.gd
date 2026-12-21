extends RefCounted
const PAGE = preload("res://assets/ui/count/records.png")
const SCRIPT := ["Forty-seven.","I sealed your cage at dawn.","If you're here … who did I send below?","On the scale."]
const PAD := {0:"A",1:"B",2:"X",3:"Y",6:"Menu",13:"←",14:"→",11:"↑",12:"↓",10:"RB",9:"LB"}

static func title(g,action: String) -> String:
	for button in InputMap.action_get_events(action):
		if g.use_pad and button is InputEventJoypadButton:
			return PAD.get(button.button_index,"Button "+str(button.button_index))
		if not g.use_pad and button is InputEventKey:
			return OS.get_keycode_string(button.physical_keycode if button.physical_keycode else button.keycode)
		if not g.use_pad and button is InputEventMouseButton: return "Mouse "+str(button.button_index)
	return action.capitalize()

static func cut(node: Node2D,x,y,u,v,w,h,tint:=Color.WHITE) -> void:
	node.draw_texture_rect_region(PAGE,Rect2(roundf(x),roundf(y),w,h),Rect2(u,v,w,h),tint)

static func fittings(node: Node2D,i) -> void:
	var c = i.game.second
	var bar = 219-roundi(31*smoothstep(.06,.79,i.shift))
	for x in [758,902]: cut(node,x,bar,0,129,145,11)
	# Moving links, carriage and counter-drawer. The key moves only with its cord.
	for k in 7:
		cut(node,934,bar-6-5*k,147,147,6,6)
		cut(node,847,138+k*6+18*i.shift,147,147,6,6)
	cut(node,841,174+20*i.shift,5,129,24,11)
	cut(node,825-12*smoothstep(0,.62,i.shift),273,0,147,37,17,Color("a0a5bd"))
	var lip = roundi(969-4*i.slack-15*i.pull)
	var bow = Vector2(988,298).lerp(Vector2(960,288),smoothstep(.24,.93,i.pull))
	if i.action=="keys": bow = bow.lerp(Vector2(954,285),smoothstep(.21,.46,i.phase))
	if i.action=="unlock": bow = Vector2(961,274).lerp(Vector2(965,274),smoothstep(.15,.24,i.phase))
	cut(node,937,298,104,150,37,4)
	cut(node,lip,276,0,147,37,17)
	cut(node,969,284-roundi(i.slack*3),43,149,8,6)
	cut(node,981,271,89,148,9,9)
	cut(node,lip+26,278,89,148,9,9)
	if not c.has("slip"): cut(node,lip+7,278,73,148,10,8)
	for j in 8:
		var a = Vector2(lip+32,281).lerp(bow,j/7.)
		var slack = 5.*(1-i.pull)+float(c.has("keyring"))*5
		a.y += sin(j*PI/7)*slack
		if c.has("keyring"): a.x = lip+32-j*2
		node._box(roundf(a.x),roundf(a.y),3,1,Color("ba8456"))
	if not i.last and not c.has("keyring") and (i.action!="keys" or i.phase<=.54) or i.action=="unlock" and i.phase<.43:
		cut(node,bow.x-4,bow.y-3,58,148,9,12)

static func laundry(node: Node2D,i) -> void:
	var c = i.game.second
	if c.has("stair"):
		cut(node,722,873,225,66,57,53)
		cut(node,770,841,225,66,57,53)
	else:
		cut(node,727,791,225,66,57,53,Color("7f8a9a"))

static func bubble(h,speaker: String,phrase: String,point: Vector2,distant:=false,cutscene:=false) -> void:
	var g = h.g
	var at = (g.get_canvas_transform()*point).round()
	var away = at.x<9 or at.x>631 or at.y<78 or at.y>344
	var left = clampi(int(at.x)-168,9,295)
	var top = clampi(int(at.y)-87,76,205)
	if speaker in ["Edrin’s hand","Dawn count","The edges fit"]: left = mini(left,124)
	if away:
		left = 152
		top = 91
	if cutscene: top = 77
	if speaker=="Mara" and g.intake and g.intake.clock<4 and not g.intake.has("keys"): top = 114
	var ink = h.IV if not g.hud.prefs.values[5] else Color.WHITE
	var accent = h.TEAL if distant else h.GOLD
	h.part(PAGE,left,top,0,0,336,68,Color("cee8ff") if distant else Color.WHITE)
	if not away and at.y>top+71: h.part(PAGE,clampi(int(at.x)-9,left+10,left+306),top+66,363 if distant else 341,1,19,10)
	if distant:
		h.part(h.SIGNET,left+12,top+19,3,17,32,6)
		h.jewel(left+13,top+13,2,accent)
	elif speaker in ["Dawn count","The edges fit","The rubbed impression","The count","Torn transfer"]:
		h.stamp(4,left+16,top+14)
	var heading := speaker
	if speaker=="Mara" and g.intake and not g.intake.has("mara") and not g.second.has("heard.first.1"):
		heading = "Next cell"
	if away: heading = ("‹  " if at.x<320 else "  ›  ")+heading
	h.text_at(heading,left+27,top+16,12,accent,-1,132,true)
	var guide = title(g,"accept")+"  Next    "+title(g,"hush")+"  Skip"
	if not cutscene: guide += "    "+title(g,"recall")+"  Recall"
	if font_width(h,guide)>162: guide = title(g,"accept")+"  Next    "+title(g,"hush")+"  Skip"
	if font_width(h,guide)>162:
		guide = title(g,"accept")+"  Next" if fmod(h.clock,5.0)<2.5 or h.prefs.values[4] else title(g,"hush")+"  Skip"
	h.text_at(guide,left+320,top+16,10,h.FAINT,1,162)
	var font: Font = h.theme.default_font
	var type = 14 if g.second.large else 12
	var rows = [""]
	for word in phrase.split(" "):
		var test = (str(rows[-1])+" "+word).strip_edges()
		if font.get_string_size(test,HORIZONTAL_ALIGNMENT_LEFT,-1,type).x>303:
			rows.append(word)
		else: rows[-1] = test
	for j in rows.size():
		h.text_at(rows[j],left+168,top+(49 if rows.size()==1 else 39+j*16),type,ink,0,306)

static func font_width(h,text: String) -> float:
	return h.theme.default_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x

static func ceremony(h,d) -> void:
	if d.paused:
		h.panel(122,99,396,151)
		h.heading("The count is suspended",320,132,18,h.GOLD)
		h.text_at("Enter / Menu   Resume       L   Type       P   Pace",320,165,12,h.IV)
		h.text_at("Captions   ·   "+("Large" if d.large else "Standard")+"   /   "+("Slow" if d.slow else "Normal"),320,193,12,h.TEAL)
		h.text_at("Esc   Return to the yard",320,223,11,h.FAINT)
		return
	if d.line>=0:
		bubble(h,"Rusk",SCRIPT[d.line],d.rusk.head_pos(),false,true)
	if not d.replay and d.elapsed>15.06:
		h.rule(320,101,249)
		h.heading("Rusk, the Weighmaster",320,89,22,h.IV)
	elif d.line<0 and not d.replay:
		h.text_at(title(h.g,"hush")+"   Skip",612,335,11,h.GOLD,1)

static func wing_hud(h,d) -> void:
	var g = h.g
	var s = d.speech
	if g.current=="yard" and d.rusk and d.rusk.hp>0:
		var b = d.rusk
		h.text_at("Rusk, the Weighmaster     ·     "+("II" if b.phase==2 else "I"),320,321,13,h.IV,0,316,true)
		h.part(h.ART,192,323,0,32,256,19)
		h.bar(210,330,220,6,float(b.hp)/b.maximum,float(b.hp)/b.maximum,Color("bc3341"),Color("77242a"))
		if b.opener and b.tick<58 and g.settings[2]: h.text_at(title(g,"roll")+"   Dodge the brass",96,328,11,h.TEAL)
		return
	var key: String = g.room.near(g.hero.position)
	if s.speech!="":
		var row: Array = s.LINES[s.speech]
		bubble(h,row[0],row[s.sequence],s.source-Vector2(0,49),false)
		if s.speech in ["manifest","aligned","edrin"]:
			h.part(PAGE,470,188,335,74,77,94)
			h.part(PAGE,550,188,417,74,77,94)
			if s.speech=="edrin": h.part(PAGE,476,215,335,182,70,35)
		return
	elif s.note_time>0:
		h.text_at(s.note,320,295,11,h.TEAL)
	if key!="":
		h.panel(117,311,406,35,4)
		h.text_at(title(g,"use")+"    "+d.prompt(key),320,333,12,h.IV,0,375)
	elif g.current=="ropewalk" and g.hero.position.x<273 and g.hero.position.y<353:
		h.text_at("Sheared rail   ·   The shaft drops to the pit",320,327,12,h.GOLD)
	elif g.current=="ropewalk" and g.hero.position.x>1150 and not d.has("dead"):
		h.text_at("Beyond the brass seam   ·   The Weigh Yard",320,328,12,h.GOLD)
