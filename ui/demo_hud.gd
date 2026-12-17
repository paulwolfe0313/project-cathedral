extends "res://assets/paint.gd"

const Gear = preload("res://scripts/demo/arsenal.gd")
const District = preload("res://scripts/demo/district.gd")
const PAPER := Color("fff0d0")
const OCHRE := Color("edc27c")
const COOL := Color("8ed6d2")
const DIM := Color("a5a8bd")
const TRIM := Color("926744")
const BACK := Color("0c0d19fa")
const RED := Color("842e3c")
const TABS := ["Inventory","Character","Rose Window","Map","Controls"]
@onready var game := get_parent().get_parent()
var clock := 0.0
var displayed_health := 0.0

func _process(delta: float) -> void:
	clock += delta
	var hero = game.hero
	if hero.amber>0 and displayed_health<hero.health:
		displayed_health = move_toward(displayed_health,hero.health,delta*hero.max_hp*2.8)
	else:
		displayed_health = hero.health
	position = ((get_viewport_rect().size-Vector2(640,360))*0.5).floor()
	queue_redraw()

func label(s: String, x: float, y: float, size:=11, color:=PAPER, center:=true) -> void:
	var font := ThemeDB.fallback_font
	var at := Vector2(x-(font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5 if center else 0),y).round()
	draw_string(font,at+Vector2(1,1),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color.BLACK)
	draw_string(font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func gem(x: float,y: float,r: float,c: Color) -> void:
	poly([x,y-r,x+r,y,x,y+r,x-r,y],c)

func rule(x: int,y: int,r: int) -> void:
	box(x-r,y,2*r,1,TRIM)
	for i in [-1,1]:
		gem(x+i*r,y,3,OCHRE)
	gem(x,y,6,BACK)
	gem(x,y,3,OCHRE)

func panel(x: int,y: int,w: int,h: int) -> void:
	box(x-1,y-1,w+2,h+2,Color("05050d"))
	box(x,y,w,h,TRIM)
	box(x+1,y+1,w-2,h-2,BACK)
	for a in [x,x+w-1]:
		for b in [y,y+h-1]:
			gem(a,b,4,OCHRE)
			gem(a,b,2,RED)

func prompt(k: String,p: String) -> String:
	return p if game.use_pad else k

func _draw() -> void:
	if not game.room:
		return
	if game.mode in ["play","dead","travel"]:
		_play()
		if game.mode=="dead":
			box(-600,-300,1840,960,Color("130213c6"))
			label("THE SEA CLAIMS YOU",320,177,22,Color("f38b76"))
			rule(320,191,103)
			label("Returning to "+District.ROOMS[game.bound].name,320,214)
		elif game.fade>0:
			box(-600,-300,1840,960,Color(0.018,0.018,0.045,game.fade/0.16))
		elif game.mode=="travel":
			box(-600,-300,1840,960,Color(0.018,0.018,0.045,clampf(1-game.transition*4.5,0,1)))
	elif game.mode=="book":
		_book()
	else:
		_overlay()
	if game.save_failed:
		label("Save failed   /   Check the user data folder",320,355,10,Color("ff7062"))

func _bar(x: int,y: int,w: int,h: int,ratio: float,c: Color) -> void:
	box(x-2,y-2,w+4,h+4,Color("05040b"))
	box(x-1,y-1,w+2,h+2,TRIM.darkened(0.3))
	box(x,y,w,h,Color("2c1421"))
	var fill := roundi(w*clampf(ratio,0,1))
	if fill>0:
		box(x,y,fill,h,c)
		box(x,y,fill,1,c.lightened(0.48))
		box(x,y+h-1,fill,1,c.darkened(0.32))
	for k in [x-2,x+w+2]:
		gem(k,y+h*0.5,3,OCHRE)

func _play() -> void:
	var p = game.hero
	_bar(37,14,129,8,displayed_health/p.max_hp,Color("cc3446").lerp(OCHRE,p.amber))
	_bar(37,27,110,5,p.stamina/p.max_sp,Color("36af8f"))
	gem(23,23,15,BACK)
	gem(23,23,13,OCHRE)
	gem(23,23,11,RED)
	label(str(game.level()),23,27,10)
	for i in 3:
		var c := OCHRE if i<p.flasks else DIM.darkened(0.55)
		var x := 18+i*13
		gem(x,47,6,Color("130d19"))
		gem(x,47,4,c)
		box(x-2,40,4,3,c)
		box(x-1,45,2,2,PAPER if i<p.flasks else TRIM)
	label("%d  BRASS" % game.brass,59,50,10,OCHRE,false)
	if game.intro<=0:
		label(game.room.spec.name.to_upper(),537,23,11,PAPER)
	if p.charge>0:
		_bar(271,281,98,4,p.charge/0.77,OCHRE)
	if game.boss:
		var b = game.boss
		label(b.TITLES[b.kind]+"     "+("II" if b.phase==2 else "I"),320,307,13,PAPER)
		_bar(152,314,336,7,float(b.hp)/b.maximum,Color("db4543"))
	elif game.settings[2] and game.intro<=0:
		label(prompt("Tab   /   Journal","View   /   Journal"),537,38,10,DIM)
	var key: String = game.room.near(p.position)
	if key != "" and game.mode=="play":
		var tip: String = prompt("[E]   ","[Y]   ")+game.prompt(key)
		var half := ceili(ThemeDB.fallback_font.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x/2)+13
		panel(320-half,328,half*2,21)
		label(tip,320,343)
	if game.intro>0 and game.mode=="play":
		glow(Vector2(320,66),175,40,Color("07081cda"))
		label(game.room.spec.name,320,70,19)
		rule(320,82,78)
	if game.notice_time>0 and game.mode=="play":
		var half := ceili(ThemeDB.fallback_font.get_string_size(game.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x*0.5)+9
		box(320-half,88,2*half,21,Color("0a0a1cca"))
		label(game.notice,320,103,12,OCHRE)

func _overlay() -> void:
	box(-600,-300,1840,960,Color("060519a6"))
	glow(Vector2(320,196),235,228,Color("060515e4"))
	var choices: Array
	var y := 119
	var heading := ""
	match game.mode:
		"title":
			_logo()
			y = 194
			choices = ["New Game","Continue","Settings","Quit"]
		"pause":
			heading = "Pilgrimage paused"
			choices = ["Resume","Inventory","Character","Rose Window","Map","Settings","Return to title"]
		"confirm":
			heading = "Replace saved journey?"
			choices = ["Keep my save","Begin anew"]
			y = 179
		"settings":
			heading = "Settings"
			choices = ["Camera shake","Damage numbers","Journal hint","Back"]
			for i in 3:
				choices[i] += "    /    "+("On" if game.settings[i] else "Off")
			y = 159
		"victory":
			var pell = game.cleared=="pell"
			glow(Vector2(320,180),320,205,BACK)
			label("THE HELD SEA     /     "+("DEMO COMPLETE" if pell else "SECRET VANQUISHED"),320,98,12,OCHRE)
			var foe := "Pell, Keeper of Wicks" if pell else "The Antler Below"
			label(foe,320,142,25)
			rule(320,160,142)
			label("DEFEATED",320,185,13,COOL)
			label("Received   /   "+("Wick Shears" if pell else "Mirror Tine"),320,214,14)
			label(prompt("Enter","A")+"   /   Continue exploring",320,272,12,OCHRE)
			return
	if heading!="":
		label(heading,320,y-49,19)
		rule(320,y-33,92)
	for i in choices.size():
		var selected = game.cursor==i
		if selected:
			panel(220,y-16,200,22)
			for side in [-1,1]:
				gem(320+side*(81+2*sin(clock*4)),y-5,4,OCHRE)
		var disabled = game.mode=="title" and i==1 and game.resume_data.is_empty()
		label(choices[i],320,y,13,Color("696477") if disabled else (OCHRE if selected else PAPER))
		y += 26
	label(prompt("W / S   Select      Enter   Confirm","D-pad   Select      A   Confirm"),320,329,11,DIM)

# Eleven-row carved capitals, drawn at a fixed three pixels per cell.
func _logo() -> void:
	const GLYPHS := {
		"C":[30,51,97,96,96,96,96,96,97,51,30],
		"A":[8,28,54,54,99,99,127,99,99,99,119],
		"T":[127,107,73,8,8,8,8,8,8,8,28],
		"H":[119,99,99,99,99,127,99,99,99,99,119],
		"E":[127,99,97,96,100,124,100,96,97,99,127],
		"D":[124,102,99,99,99,99,99,99,99,102,124],
		"R":[126,99,99,99,102,124,108,102,99,99,115],
		"L":[112,96,96,96,96,96,96,96,97,99,127]}
	var c := Vector2(320,48)
	for i in 8:
		var a := Vector2.from_angle(TAU*i/8)
		draw_arc(c+a*9,9,0,TAU,24,TRIM)
		gem(c.x+a.x*21,c.y+a.y*21,2,OCHRE)
	draw_arc(c,24,0,TAU,48,TRIM)
	gem(320,48,8,OCHRE)
	gem(320,48,5,RED)
	label("P  R  O  J  E  C  T",320,92,11,OCHRE)
	for i in 9:
		var glyph: Array = GLYPHS["CATHEDRAL"[i]]
		for row in 11:
			for col in 7:
				if glyph[row] & (64>>col):
					var x := 185+i*31+col*3
					var y := 103+row*3
					box(x+1,y+2,3,3,TRIM.darkened(0.48))
					box(x,y,3,3,PAPER.lerp(OCHRE,row/12.0))
	for i in [-1,1]:
		box(320+i*99-33,154,66,1,TRIM)
		gem(320+i*132,154,3,OCHRE)
	label("T H E   H E L D   S E A",320,158,10,COOL)

func _book() -> void:
	box(-600,-300,1840,960,Color("030310c8"))
	panel(13,12,614,333)
	for i in TABS.size():
		var x := 84+118*i
		if game.page==i:
			box(x-54,19,108,23,RED.darkened(0.43))
			gem(x-48,31,3,OCHRE)
		label(TABS[i],x,35,12,PAPER if i==game.page else DIM)
	rule(320,48,291)
	match game.page:
		0: _inventory()
		1: _build()
		2: _glass()
		3: _map()
		4: _guide()
	if game.notice_time>0:
		box(26,288,588,21,Color("301624"))
		label(game.notice,320,303,12,OCHRE)
	rule(320,314,291)
	label(prompt("Z / Tab   Pages         E / Enter   Confirm         Esc   Close","LB / RB   Pages         A / Y   Confirm         B   Close"),320,334,11,DIM)

func _row(x: int,y: int,w: int,s: String,on: bool,tag: String="") -> void:
	if on:
		box(x,y-15,w,21,Color("562432"))
		gem(x+9,y-4,4,OCHRE)
	label(s,x+20,y,11,PAPER if on else DIM,false)
	if tag!="":
		label(tag,x+w-20,y,10,COOL)

func _wrap(s: String,x: int,y: int,w: int) -> void:
	draw_multiline_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,w,12,4,DIM,TextServer.BREAK_WORD_BOUND|TextServer.BREAK_MANDATORY)

func _inventory() -> void:
	var id: String = game.items[game.cursor]
	var data: Array = Gear.ITEMS[id]
	var place: String = data[0]
	var worn: String = game.gear.get(place,"")
	var first := clampi(game.cursor-4,0,maxi(0,game.items.size()-9))
	label("PACK    /    %d of %d" % [game.cursor+1,game.items.size()],38,73,12,OCHRE,false)
	for i in range(first,mini(first+9,game.items.size())):
		var k: String = game.items[i]
		_row(33,98+22*(i-first),232,Gear.ITEMS[k][1],i==game.cursor,"ON" if game.gear.values().has(k) else "")
	box(277,65,1,215,TRIM)
	label(place.to_upper(),300,73,11,OCHRE,false)
	label(data[1],300,99,17,PAPER,false)
	_wrap(data[2],300,123,298)
	if place in ["weapon","armor"]:
		var old: Array = Gear.ITEMS.get(worn,["","","",8 if place=="weapon" else 0,1.14,32])
		var desc := "Damage   %d     /     Speed   %.2fx     /     Reach   %d" % [data[3],data[4],data[5]] if place=="weapon" else "Defense   %d" % data[3]
		label(desc,300,171,11,COOL,false)
		var delta := "Change   %+d damage    %+.2f speed    %+d reach" % [data[3]-old[3],data[4]-old[4],data[5]-old[5]] if place=="weapon" else "Change   %+d defense" % (data[3]-old[3])
		if id!=worn:
			label(delta,300,189,11,DIM,false)
	var action := "Unequip" if id==worn else "Equip"
	if place=="use":
		action = "Consume"
	elif place=="key":
		action = "Carried"
	label(action,300,211,12,OCHRE,false)
	for i in 3:
		var slot: String = ["weapon","armor","relic"][i]
		label(slot.capitalize(),300,236+i*18,11,DIM,false)
		label(Gear.ITEMS.get(game.gear[slot],["","—"])[1],402,236+i*18,11,PAPER,false)

func _build() -> void:
	var p = game.hero
	label("Level %d       %d brass       %d to level" % [game.level(),game.brass,game.price()],44,80,14,OCHRE,false)
	label("Rose points     %d" % game.points(),459,80,12,COOL,false)
	for i in 6:
		_row(40,115+i*24,230,Gear.ATTRIBUTES[i],game.cursor==i,str(int(game.attributes[i])))
	label(Gear.PERKS[game.cursor],51,261,12,COOL,false)
	var values := [["HP",p.max_hp],["Stamina",int(p.max_sp)],["Defense",p.defense],["Damage",p.power_base],["Speed","%.2fx" % p.speed_factor],["Flask",p.flask_value]]
	for i in values.size():
		label(values[i][0],349,115+i*24,12,DIM,false)
		label(str(values[i][1]),552,115+i*24,12,PAPER)
	label("Confirm to level up" if game.from_font else "Rest at a font to level up",449,261,12,OCHRE)

func _glass() -> void:
	var origin: Vector2 = Vector2(218,180)+game.pan+Vector2(0,30)*game.zoom
	var span := Rect2(36,65,364,212)
	var colors := {"B":Color("ef8772"),"E":Color("fcd97f"),"P":Color("65dacb")}
	var positions := {}
	glow(Vector2(218,170),200,137,Color("22405692"))
	for i in 12:
		var c := Vector2(218,170)+Vector2.from_angle(i*PI/6)*54
		draw_arc(c,50,0,TAU,48,Color("45405a"))
	draw_arc(Vector2(218,170),105,0,TAU,96,TRIM)
	for key in Gear.NODES:
		positions[key] = (origin+Gear.NODES[key][2]*game.zoom).round()
	for key in positions:
		var xy: Vector2 = positions[key]
		if not span.has_point(xy):
			continue
		for neighbor in ([""] if Gear.ROOTS.has(key) else [])+Gear.NODES[key][3]:
			var pt: Vector2 = positions.get(neighbor,origin)
			if span.has_point(pt):
				line(xy,pt,OCHRE if (game.skills.has(neighbor) or game.skills.has(key) or neighbor=="") else Color("545067"),2)
	if span.has_point(origin):
		gem(origin.x,origin.y,10,OCHRE)
		gem(origin.x,origin.y,6,PAPER)
	for key in positions:
		var xy: Vector2 = positions[key]
		if not span.has_point(xy):
			continue
		var color: Color = colors[key[0]] if key[1].is_valid_int() else Color("d2aeff")
		var lit: bool = game.skills.has(key)
		var live := Gear.eligible(key,game.skills)
		var r := 11 if Gear.cost(key)==2 else 9
		if lit or key==game.selected:
			glow(xy,22,22,Color(color,0.45))
		if key==game.selected:
			draw_arc(xy,r+4+sin(clock*4),0,TAU,32,PAPER,1.5)
		gem(xy.x,xy.y,r+1,Color("070719"))
		gem(xy.x,xy.y,r,color if lit or live else color.darkened(0.6))
		gem(xy.x,xy.y,r-2,color if lit else BACK)
		gem(xy.x,xy.y,3,PAPER if lit else color.darkened(0.26 if live else 0.7))
	var id: String = game.selected
	var data: Array = Gear.NODES[id]
	label("BASTION   /   EDGE   /   PASSAGE",509,73,10,OCHRE)
	label("1 point left" if game.points()==1 else "%d points left" % game.points(),509,97,13,COOL)
	label(data[0],509,133,15,PAPER)
	_wrap(data[1],422,156,174)
	var info := "Illuminated" if game.skills.has(id) else ("Cost   %d" % Gear.cost(id) if Gear.eligible(id,game.skills) else "Locked")
	label(info,509,203,12,OCHRE)
	label("One pinnacle only",509,222,10,DIM)
	label(prompt("Shift + WASD   Pan","Right stick   Pan"),509,247,11,DIM)
	label(prompt("- / =   Zoom","LT / RT   Zoom"),509,263,11,DIM)
	label("X   Refund at a font",509,279,11,DIM)
	if game.notice_time<=0:
		label("Solid   Lit       Bright rim   Available       Dim rim   Locked",221,302,10,DIM)

func _map() -> void:
	const POS := {"nave":Vector2(304,170),"loft":Vector2(304,94),"cell":Vector2(137,94),
		"market":Vector2(137,170),"court":Vector2(432,170),"kiln":Vector2(551,170),
		"weir":Vector2(137,244),"sump":Vector2(304,244)}
	for a in POS:
		if not game.seen.has(a):
			continue
		for b in District.ROOMS[a].marks:
			if not POS.has(b):
				continue
			var lock := District.rule(a,b)
			if lock=="seal" and not game.flags.has("seal"):
				continue
			var open: bool = lock=="" or game.flags.has(lock) or (lock=="high" and game.high) or (lock=="low" and not game.high)
			var c := TRIM if open else RED
			var end: Vector2 = POS[b] if game.seen.has(b) else POS[a].lerp(POS[b],0.5)
			line(POS[a],end,c,2)
			gem(end.x,end.y,4,c)
	for id in POS:
		if game.seen.has(id):
			var pt: Vector2 = POS[id]
			panel(int(pt.x)-55,int(pt.y)-13,110,26)
			label(District.ROOMS[id].name,pt.x,pt.y+4,11,COOL if id==game.current else PAPER)
			if id==game.current:
				gem(pt.x,pt.y-15,5,COOL)
			if id==game.bound:
				gem(pt.x,pt.y+14,4,OCHRE)
	label("Tide   "+("HIGH" if game.high else "LOW")+"       /       Cyan   You       /       Gold   Font       /       Red   Blocked",320,297,11,DIM)

func _guide() -> void:
	var rows := [
		["Run   /   Walk","A D   /   Alt","Left stick   /   L3"],
		["Sprint   /   Roll","Shift   /   Ctrl","LB   /   B"],
		["Jump   /   Drop","Space   /   S + Space","A   /   Down + A"],
		["Climb   /   Aim","W S","Up / Down"],
		["Light   /   Chain","Left click   x3","X or RB   x3"],
		["Heavy   /   Charge","Right click or R   /   Hold","RT   /   Hold"],
		["Heal   /   Interact","F   /   E","LT   /   Y"],
		["Journal   /   Pause","Tab   /   Esc","View   /   Menu"],
		["Pack   Stats   Rose   Map","I    C    T    M","View   then   RB"]]
	for i in rows.size():
		if i%2==0:
			box(29,64+i*24,582,22,Color("232336"))
		for j in 3:
			label(rows[i][j],43+194*j,79+i*24,11,[OCHRE,PAPER,COOL][j],false)
