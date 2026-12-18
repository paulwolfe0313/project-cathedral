extends RefCounted
# The walk and city share a 24 second clock. All positions snap to the native grid.
const CITY := preload("res://assets/environment/veyr/ring.png")
const RETURN := preload("res://assets/environment/veyr/lookout.png")
const WORK := preload("res://assets/environment/veyr/livery.png")
const HELP := ["", "Begin at the Ninth Intake", "Sound, display and access", "View current bindings", "Production credits", "Close the game"]
const INK := Color("141321")
const BRASS := Color("dfa45e")
const HOT := Color("ffde86")

static func location(h) -> String:
	var mark: String = h.g.resume_data.get("bound","")
	if mark=="lot47": return "Lot 47   ·   West cells"
	if mark=="witness": return "Lot 47   ·   Witness Seal"
	return "Lot 47   ·   "+str(h.District.ROOMS.get(mark,{}).get("name","Last checkpoint"))

static func paint(h) -> void:
	h.box(-700,-480,2048,1280,h.BG)
	h.draw_texture(CITY,Vector2.ZERO)
	var t := 0.0 if h.prefs.values[4] else fposmod(h.clock,24.0)
	var phase := t*TAU/24.0
	# Watch, shutter, slung stone, then the courier descends into the lit court.
	var shut := roundi(8*smoothstep(.08,.55,sin(phase-1.9)))
	h.box(511,41,10,10,Color("cd502c"))
	h.box(513,42,5,8,HOT)
	h.box(511,41,10,shut,INK)
	h.box(511,41+shut,10,1,BRASS)
	h.halo(Vector2(512,6),8,Color("ff281f62"))
	h.box(511,5,3,3,Color("ff322a"))
	h.box(512,5,1,1,HOT)
	if t>11 and t<16:
		var q := int((t-11)*18)
		h.box(515,56+q,3,4,HOT)
		h.box(516,58+q,2,1,Color("b12429"))
	var lift := roundi(41.0*smoothstep(-.65,.7,sin(phase-.5)))
	h.box(516,154,1,44-lift,INK)
	h.part(WORK,508,198-lift,32,25,16,14)
	for i in 2:
		var x := roundi(543+43*sin(phase-i*.13))
		var y := roundi(178+97*sqrt(1-pow((x-422)/197.0,2)))
		if x%5!=0 and x%5!=1:
			h.box(x,y-2,1,3,HOT)
			h.halo(Vector2(x,y),6,Color("ff80495f"))
	for i in 11:
		var x := 238+roundi(60*fposmod(1.0-t/12.0+i*.19,1.0))
		var y := 124+roundi(5*sin(i+2*phase))+i*2
		h.box(x,y,12+i,2,Color("3820372b"))
	h.halo(Vector2(306,160),16+roundi(6*sin(phase*4)),Color("ff68195b"))
	h.box(306,155,2,6,HOT)
	for i in 20:
		var d := roundi(1.5*sin(i*.33-phase*4)*i/19)
		h.box(449+i,210+d,1,13,Color("902930"))
		h.box(449+i,210+d,1,1,BRASS)
		var v := (i-9)*(i-9)
		for j in 11:
			if absi(v+(j-5)*(j-5)-16)<=4: h.box(449+i,211+d+j,1,1,HOT)
	h.box(448,207,1,29,INK)
	# A living carrier takes one break. The other is moved by a taut cuff.
	var wrist := fposmod(t,3.0)
	var pull := int(wrist<.84)
	var chest := int(wrist>=.22 and wrist<1.1)
	var rest := int((t>2 and t<5.5) or (t>14 and t<18))
	var heel := roundi(2*sin(2*phase))
	h.part(WORK,289,282+rest,rest*21,39,21,25)
	h.part(WORK,323,284-chest,(2+pull)*21,39,21,25)
	h.line(Vector2(288,290+rest),Vector2(345,291-3*pull),INK)
	h.line(Vector2(288,289+rest),Vector2(345,290-3*pull),BRASS)
	h.line(Vector2(288,288+rest),Vector2(345,289-3*pull),Color("512e28"))
	h.line(Vector2(336,291-pull),Vector2(345,268),Color("d79555b0") if pull else Color("37243c68"))
	h.part(WORK,593,281,87+34*int(t>12 and t<19),30,34,34)
	for x in [276,358,465,591]:
		h.halo(Vector2(x,273),20+heel,Color("ff802248"))
	h.draw_texture(RETURN,Vector2.ZERO)
	if h.g.mode!="title" or h.g.has_meta("veyr_unlettered"): return
	h.text_at("P   R   O   J   E   C   T",103,78,11,h.GOLD)
	h.heading("CATHEDRAL",104,107,25,Color("8a4d2f"),181)
	h.heading("CATHEDRAL",103,105,25,h.IV,181)
	for i in h.TITLE.size():
		var y: int = 140+i*27
		var off: bool = (i==0 and h.g.resume_data.is_empty()) or (i==1 and h.g.protected_slot)
		var active: bool = h.g.cursor==i and not off
		if not off: h.hit("choice"+str(i),16,y-12,174,25)
		if active:
			h.part(WORK,11,y-12,0,0,184,24)
			h.part(WORK,27 if h.press_flash<=0 else 32,y-6,0,27,27,13)
			h.jewel(168,y,3,h.GOLD)
		if off:
			h.box(43,y-3,9,7,Color("7b7071"))
			h.box(45,y-7,5,4,Color("7b7071"))
			h.box(46,y-6,3,3,h.BG)
			h.box(47,y-1,1,3,h.BG)
		h.heading(h.TITLE[i],103,y+5,15 if active else 14,Color("94888c") if off else h.IV if active else Color("e5cdb2"))
	h.text_at(location(h) if h.g.cursor==0 else HELP[h.g.cursor],103,318,11,h.GOLD,0,173)
	if h.g.save_path.is_empty(): h.text_at("Trial   ·   no saves",103,340,11,h.FAINT)
	elif h.g.protected_slot: h.text_at("Unreadable slot protected",103,340,11,h.ROSE)
	elif h.g.recovered: h.text_at("Recovered from backup",103,340,11,h.GOLD)
	elif h.g.save_path.begins_with("res://"): h.text_at("Local test slot",103,340,11,h.TEAL)
