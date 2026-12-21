extends "res://ui/vesper.gd"
const Soldier := preload("res://scripts/player/soldier/soldier_art.gd")
const Forms := preload("res://scripts/player/forms.gd")
const TABS := ["Inventory","Character","Rose Window","World map","Controls"]
const CATEGORY := ["All items","Weapons","Armor","Rings & amulets","Consumables","Materials","Keys","Relics"]
const SORT := ["Found","Name","Type"]
const STATS := {"max_hp":"Max health","max_sp":"Max stamina","power_base":"Attack","defense":"Defense","speed_factor":"Attack speed","stagger_power":"Poise damage","critical":"Critical hit","flask_value":"Healing","heavy_bonus":"Heavy force","stamina_rate":"Stamina / s","reach":"Reach"}
var category := 0
var order := 0
var top := 0
var list := []
var preview := Soldier.new()
var chart
var nav
var worn := ""
var reduced := false
var recording := false
var sheet := 0

func setup(session,owner_hud) -> void:
	g = session
	nav = owner_hud
	chart = $Chart
	chart.g = session
	add_child(preview)
	preview.visible = false

func turn() -> void:
	recording = false
	if g.page==3 and (g.current=="intake" or District.WING.has(g.current)): chart.focus()
	category = 0
	top = 0
	chart.scale_to = 1.0
	chart.offset = g.pan
	chart.flash = 0
	chart.hover = ""
	hover = ""
	rebuild()

func group(key: String) -> int:
	if key=="band": return 3
	return {"weapon":1,"armor":2,"use":4,"key":6,"relic":7}[Gear.ITEMS[key][0]]

func rebuild() -> void:
	list = g.items.filter(func(k): return not category or group(k)==category)
	if order==1: list.sort_custom(func(a,b): return Gear.ITEMS[a][1]<Gear.ITEMS[b][1])
	if order==2: list.sort_custom(func(a,b): return group(a)<group(b))
	if g.page==0: g.cursor = clampi(g.cursor,0,maxi(0,list.size()-1))

func selected() -> String:
	return "" if list.is_empty() else list[clampi(g.cursor,0,list.size()-1)]

func status(key: String) -> String:
	if key in ["shears","tine"]: return "Unique"
	if key in ["plate","band","lens","great"]: return "Rare"
	if key=="key": return "Quest"
	return "Common"

func preview_item(key: String) -> Dictionary:
	var gear: Dictionary = g.gear.duplicate()
	var slot: String = Gear.ITEMS[key][0]
	if slot in gear: gear[slot] = "" if gear[slot]==key else key
	return Gear.forecast(gear,g.attributes,g.skills)

func preview_level(index: int) -> Dictionary:
	var values: Array = g.attributes.duplicate()
	values[index] += 1
	return Gear.forecast(g.gear,values,g.skills)

func animate(dt: float) -> void:
	clock = nav.clock
	reduced = nav.prefs.values[4]!=0
	chart.visible = g.page in [2,3] and not recording
	if chart.visible: chart.update(dt,clock,reduced)
	preview.visible = g.page in [0,1]
	preview.set_process(preview.visible and not reduced)
	if preview.visible:
		var set_id: String = g.gear.weapon+"."+g.gear.armor+("/lot" if g.hero.barefoot() else "")
		if set_id!=worn:
			worn = set_id
			preview.kit.outfit(g.gear.armor,g.hero.weapon_index(g.gear.weapon),g.hero.barefoot())
			preview.queue_redraw()
		var length: int = {"knife":12,"blade":24,"great":39,"tine":39,"shears":32,"cudgel":14}.get(g.gear.weapon,0)
		preview.position = Vector2(323-length,230) if g.page==1 else Vector2(318-length,224)
		preview.scale = Vector2(2,2)
	queue_redraw()

func _draw() -> void:
	if not g or g.mode!="book": return
	hits.clear()
	box(-640,-360,1920,1080,Color("02020cee"))
	panel(4,4,632,352)
	for i in 5:
		var x := 16+i*121
		var on: bool = i==g.page
		var id := "tab"+str(i)
		hit(id,x,10,120,31)
		if nav.return_to!="":
			if i==4: heading("Controls",320,31,17)
			hits.clear()
			continue
		if on or hover==id:
			box(x+1,13,116,24,Color("491d28" if on else "173146"))
			box(x+1,37,116,1,GOLD)
			for edge in [x+1,x+116]: jewel(edge,37,2,GOLD)
		icon(i+8,x+14,25)
		text_at(TABS[i],x+69,29,12,IV if on else FAINT,0,91,true)
	rule(320,42,602)
	rule(320,318,602)
	match g.page:
		0: inventory()
		1: character()
		2: skills()
		3: map_key()
		4: guide()

func shrine(x,y,w,h) -> void:
	var cx: int = x+w/2
	box(x,y,w,h,Color("0b0d1a"))
	var r := 82 if g.page==1 else 65
	draw_texture_rect(WINDOW,Rect2(cx-r,y+6,r*2,r*2),false,Color("78708190"))
	halo(Vector2(cx,y+h*.54),r*.9,Color("98c4dd39"))
	for side in [-1,1]:
		var a: int = x+3 if side<0 else x+w-11
		for i in 8: box(a+i,y,1,h,Color("343141") if i in [1,4] else Color("161825"))
		for b in [y+12,y+h-17]:
			box(a-3,b,14,5,LINE)
			box(a-3,b,14,1,GOLD)
		for i in 4:
			draw_line(Vector2(a+4,y+61+i),Vector2(cx,y+i),Color("574032"),1)
		var light := Vector2(cx+side*(w/2-24),y+h-43)
		part(ART,light.x-6,light.y,202,57,12,36)
		halo(light,22,Color(1,.5,.13,.24+.05*sin(clock*7)))
		jewel(light.x,light.y-2,2,IV)
	box(x+6,y+h-8,w-12,8,Color("20202b"))
	box(x+5,y+h-8,w-10,1,GOLD)
	rule(cx,y+h+2,w-16)

func value_for(p,key: String) -> float:
	if key=="critical": return roundf(p.power_base*Forms.DATA.mercy[2])
	return p[key]

func row(key: String,values: Dictionary,x,y,w) -> void:
	var now := value_for(g.hero,key)
	var after := value_for(values,key)
	var diff := after-now
	var fmt := "%.2f" if key in ["heavy_bonus","speed_factor","stagger_power"] else "%d"
	var change := ""
	if not is_zero_approx(diff):
		change = ("↑ +" if diff>0 else "↓ -")+(fmt%absf(diff))
		box(x-3,y-11,w+6,15,Color("1b3034" if diff>0 else "3e2026"))
	text_at(STATS[key],x,y,11,FAINT if change=="" else IV,-1,85)
	text_at(fmt%now,x+w-49,y,11,IV,1)
	text_at(change,x+w,y,11,TEAL if diff>0 else ROSE,1,48)

func inventory() -> void:
	panel(14,48,212,264)
	choice("filter",CATEGORY[category],120,70,190,false,false,22)
	for i in 8:
		var x := 33+i*25
		var active: bool = category==i
		if active or hover=="cat"+str(i): box(x-10,87,21,21,Color("513039"))
		var sample: String = ["","blade","plate","band","tonic","","key","lens"][i]
		if i==1 and g.hero.barefoot(): sample = "cudgel"
		if sample=="": icon(8 if i==0 else 13,x,97)
		else: item(sample,x,97)
		if active: box(x-9,110,19,1,GOLD)
		hit("cat"+str(i),x-11,85,23,27)
	var n: int = list.size()
	if n==0:
		text_at("No items collected" if g.items.is_empty() else "No matches",120,186,12,FAINT)
		top = 0
	else:
		var row_index := floori(g.cursor/4.0)
		top = clampi(top,maxi(0,row_index-2),row_index)
	for i in (12 if n else 0):
		var index := i+4*top
		var x := 48+i%4*48
		var y := 137+floori(i/4.0)*45
		var id := "item"+str(index)
		var focus: bool = index==g.cursor and n>0
		part(SLOTS,x-16,y-16,32*(1 if focus else 2 if hover==id else 0),0,32,32)
		if index>=n: continue
		var k: String = list[index]
		item(k,x,y)
		hit(id,x-20,y-21,42,43)
		var rar := status(k)
		jewel(x,y+17,2,TEAL if rar=="Rare" else GOLD if rar=="Unique" else FAINT)
		if k in g.gear.values(): stamp(6,x+13,y-12)
		if focus:
			jewel(x-19,y,2,IV)
			jewel(x+19,y,2,IV)
	rule(120,254,168)
	choice("sort","Sort   ·   "+SORT[order],120,271,178,false,false,22)
	text_at("%d carried    /    %s" % [n,key_hint("F  Filter","Y  Filter")],120,298,11,FAINT)
	shrine(233,48,167,184)
	text_at("E Q U I P P E D",316,251,10,GOLD)
	for i in 3:
		var x := 265+51*i
		var k: String = g.gear[["weapon","armor","relic"][i]]
		part(SLOTS,x-16,260,32*(2 if k!="" else 0),0,32,32)
		if k!="":
			item(k,x,276)
			hit("worn"+k,x-17,259,34,36)
		else: icon([2,9,10][i],x,276,Color("887d89"))
		text_at(["Weapon","Armor","Relic"][i],x,305,10,FAINT)
	panel(407,48,219,264)
	var key := selected()
	if key=="":
		heading("Empty satchel" if g.items.is_empty() else "Empty category",516,163)
		text_at("Nothing to equip yet." if g.items.is_empty() else "Change the category to browse.",516,186,11,FAINT)
		return
	var data: Array = Gear.ITEMS[key]
	var slot: String = data[0]
	var equipped: bool = key in g.gear.values()
	var other: String = g.gear.get(slot,"")
	item(key,439,81,2)
	text_at(data[1],468,76,14,IV,-1,144,true)
	text_at("%s   ·   %s   ×1" % [status(key),slot.capitalize()],468,94,11,GOLD,-1,143)
	prose(data[2],421,121,190)
	rule(516,147,183)
	if slot in g.gear:
		var comp := preview_item(key)
		var old_name: String = Gear.ITEMS[other][1] if other else "Empty slot"
		text_at("Equipped   ·   if removed" if equipped else "vs   "+old_name,516,165,11,TEAL,0,192)
		var keys: Array = {"weapon":["power_base","speed_factor","stagger_power","reach","heavy_bonus"],"armor":["defense"],"relic":["max_sp","stamina_rate","power_base"]}[slot]
		for i in keys.size(): row(keys[i],comp,421,184+i*17,190)
		text_at("No attribute requirement",516,271,11,FAINT)
	else:
		icon(3 if slot=="key" else 5,516,197)
		text_at("Used at the east gate" if slot=="key" else "Consumed on use",516,226,12,FAINT)
	if slot!="key": choice("apply","Remove" if equipped else "Use" if slot=="use" else "Equip",516,291,182,true, false,22)

func character() -> void:
	panel(14,48,202,264)
	heading("Attributes",115,74)
	rule(115,83,160)
	for i in 6:
		var y := 102+i*23
		var id := "att"+str(i)
		if g.cursor==i or hover==id: panel(23,y-14,184,28,3 if g.cursor==i else 4)
		icon(i,50,y)
		text_at(Gear.ATTRIBUTES[i],65,y+4,12,IV,-1)
		text_at(g.attributes[i],180,y+4,12,GOLD,1)
		hit(id,25,y-11,180,22)
	rule(115,233,158)
	text_at(Gear.PERKS[g.cursor],115,252,11,TEAL,0,178)
	text_at("%d brass to level" % g.price(),115,271,11,GOLD)
	if g.from_font:
		choice("apply","Level up",115,292,170,true,false,22)
	else: text_at("Rest to gain a level",115,295,11,FAINT)
	shrine(223,48,194,191)
	heading("Lot 47" if g.hero.barefoot() else "The Wanderer",320,258,15)
	text_at("Level %d     ·     %d brass" % [g.level(),g.brass],320,277,12,GOLD)
	text_at("%d Rose points" % g.points(),320,294,12,TEAL)
	text_at("Checkpoint bound" if g.from_font else "One attribute per level",320,309,10,FAINT)
	panel(424,48,202,264)
	heading("Combat",525,74)
	rule(525,83,160)
	var next := preview_level(g.cursor)
	for i in STATS.size(): row(STATS.keys()[i],next,435,102+i*18,178)
	text_at("Next level preview",525,301,11,GOLD)

func skills() -> void:
	var id: String = g.selected
	var data: Array = Gear.NODES[id]
	var owned: bool = id in g.skills
	var ready := Gear.eligible(id,g.skills)
	var branch: String = {"B":"Bastion","E":"Edge","P":"Passage"}[id[0]] if id[1].is_valid_int() else "Confluence"
	panel(447,48,179,264)
	text_at("%s   ·   %d points" % [branch,g.points()],536,70,12,GOLD)
	rule(536,80,140)
	heading(data[0],536,103,16,IV,155)
	prose(data[1],461,123,151,11,TEAL)
	text_at(("Lit" if owned else "Available" if ready else "Locked")+"   /   Cost %d" % Gear.cost(id),536,164,11,IV)
	var names := []
	if id not in Gear.ROOTS:
		for n in data[3]:
			if n.ends_with("4") or (id.ends_with("2") and n.ends_with("3")): continue
			names.append(Gear.NODES[n][0])
	prose("Opens from the heart." if names.is_empty() else "Linked to "+" or ".join(names),460,183,153,11,FAINT)
	if id.ends_with("4"): text_at("One pinnacle only",536,222,10,ROSE)
	if not owned: choice("apply","Light pane" if ready else "Unlit path",536,239,152,true,not ready,22)
	else: text_at("Pane restored",536,243,12,TEAL)
	if g.from_font: choice("refund",key_hint("X","X")+"   Return points",536,266,152,false,false,22)
	else: text_at("Refunds at rest",536,270,11,FAINT)
	lens()

func map_key() -> void:
	if recording:
		draw_records()
		return
	panel(447,48,179,264)
	heading("Veyr",536,72,16,GOLD)
	var id: String = chart.room_at(chart.local_mark())
	if id=="": id = g.current
	text_at(District.ROOMS[id].name,536,92,13,IV)
	var n := 0
	for i in 6:
		if int(g.survey.get(id,0)) & (1<<i): n += 1
	var tide := "High" if g.high else "Low"
	var status := tide+" tide" if id!="intake" else ("Vent open" if g.flags.has("intake.drawn") else "Vent shut")
	if id in ["yard","office","archive","ropewalk","lift"]: status = "Intake"
	if id=="cistern": status = "Raised" if g.second.has("sluice") else "Screen"
	text_at("%d / 6 surveyed   ·   %s" % [n,status],536,108,10,TEAL)
	rule(536,117,141)
	if g.physical:
		choice("record",preload("res://scripts/count/records.gd").title(g,"recall")+"   Field notes",536,235,144,false,false,19)
	var names := ["You","Rest","Locked","Key","Boss","Slain","Lift","Shortcut","Bell","Marker","Ladder","Exit"]
	for i in 12:
		var x := 465+76*(i%2)
		var y := 129+17*floori(i/2.0)
		icon(i+16,x,y)
		text_at(names[i],x+11,y+4,11,IV,-1)
	var target: String = chart.room_at(chart.local_mark())
	choice("apply","Clear marker" if g.pins.has(target) else "Mark crosshair",536,261,153,true,target=="",22)
	lens()

func lens() -> void:
	for i in 3:
		var x := 481+i*56
		var id: String = ["minus","center","plus"][i]
		hit(id,x-26,279,52,26)
		text_at(["−","Focus","+"][i],x,295,13,TEAL if hover==id else IV)

func draw_records() -> void:
	var c = g.second
	var records := preload("res://scripts/count/records.gd")
	heading("Intake   ·   XLVII",148,74,17,GOLD)
	rule(148,83,218)
	var facts: Array[String] = []
	if g.flags.has("last.revision") and g.flags.has("intake.keys"): facts.append("Intake Keys   ·   Service grille")
	if c.has("drawer") and not c.has("legacy"): facts.append("Two turns, like Edrin’s belt.")
	if c.has("slip"): facts.append("First bell   ·   XLVII lowered.")
	if c.has("rubbing"): facts.append("Rusk signed the page.")
	if c.has("heard.rusk1"): facts.append("He sealed the cage at dawn.")
	if c.has("proof"): facts.append("Two entries. Different prints.")
	if c.has("heard.edrin.2"): facts.append("Edrin came back for me.")
	if c.has("reply"): facts.append("Three taps from below the lift.")
	if c.has("tally"): facts.append("One tally. Two matching seals.")
	if facts.is_empty(): facts.append("No papers recovered.")
	for n in facts.size(): text_at(facts[n],34,105+n*18,12,IV,-1,224)
	var question := "Who went down in my place?" if c.has("proof") or c.has("noticed") or c.has("slip") or c.has("rubbing") else "Why did Edrin come back?"
	text_at(question,147,274,13,GOLD,0,239,true)
	if c.has("tally"): part(records.PAGE,227,54,293,79,24,26)
	panel(269,52,337,254,4)
	heading("Words remembered",436,77,15,GOLD)
	var lines: Array = []
	for flag in g.flags:
		if not str(flag).begins_with("count.heard."): continue
		var id: String = str(flag).get_slice(".",2)
		if id.begins_with("rusk"):
			lines.append(["Rusk   ·   Weigh Yard",records.SCRIPT[id.right(1).to_int()]])
		else:
			var row: Array = c.speech.LINES.get(id,preload("res://scripts/intake/voices.gd").LINES.get(id,[]))
			var n := str(flag).get_slice(".",3).to_int()
			if n>0 and n<row.size():
				var room := "West cells" if id.begins_with("collect") or id=="fragment" else ""
				if id in ["shelf","mark","shutter","slats","trough","post","confide","wages"]: room = "Linen Hall"
				elif id in ["patch","first","wait","now","freed","late","slip","slip_back","ring"]: room = "West cells"
				elif id in ["aligned","manifest","edrin"]: room = "Count Room"
				elif id in ["flood","latch","sluice"]: room = "Bell Foundry"
				elif id in ["desk","relief","grille"]: room = "Counting gallery"
				elif id in ["seal","strips"]: room = "Freight line"
				elif id=="rubbing": room = "Receiving Office"
				lines.append([str(row[0])+("   ·   "+room if room!="" else ""),row[n]])
	var pages := maxi(1,ceili(lines.size()/3.))
	sheet = mini(sheet,pages-1)
	for j in 3:
		var index := lines.size()-1-(sheet*3+j)
		if index<0: break
		var row: Array = lines[index]
		text_at(row[0],288,104+57*j,11,TEAL,-1,297)
		prose(row[1],288,120+57*j,297,11,IV)
	text_at("↑ ↓    "+str(sheet+1)+" / "+str(pages),438,291,11,FAINT)
	choice("record",records.title(g,"recall")+"   Return to map",148,297,171,true,false,21)

func guide() -> void:
	var rows := [
		["Move   /   walk","A D   /   Alt","Left stick   /   L3"],
		["Sprint   /   dodge","Shift   /   Ctrl","LB   /   B"],
		["Jump   /   drop","Space   /   S + Space","A   /   Down + A"],
		["Climb   /   aim","W S","Up / Down"],
		["Light   /   chain","Left click   ×3","X or RB   ×3"],
		["Heavy   /   charge","Right click or R   /   hold","RT   /   hold"],
		["Critical   /   backstab","Q near an opening","R3 near an opening"],
		["Heal   /   interact","F   /   E","LT   /   Y"],
		["Journal   /   pause","Tab   /   Esc","View   /   Menu"],
		["Turn page   /   close","Z Q   /   Esc","LB RB   /   B"],
		["Pack   Stats   Rose   Map","I   C   T   M","View then RB"],
		["Pan   /   zoom   /   center","Shift + WASD   /   R F   /   Home","Right stick   /   RT LT   /   R3"]]
	var inputs = preload("res://ui/veyr_input.gd")
	for action in inputs.TABLE:
		var bind: Array = inputs.TABLE[action]
		for k in [1,2]:
			var phrase := inputs.describe(action,k==2)
			if phrase!="" and bind[k]!="": rows[bind[0]][k] = str(rows[bind[0]][k]).replace(bind[k],phrase)
	for j in 3: text_at(["Action","Keyboard and mouse","Xbox"][j],40+j*198,67,14,GOLD,-1,185,true)
	for i in rows.size():
		var y := 86+i*19
		if i%2==0: box(29,y-13,582,18,Color("1a1d2a"))
		for j in 3: text_at(rows[i][j],40+198*j,y,11,[GOLD,IV,TEAL][j],-1,182)
