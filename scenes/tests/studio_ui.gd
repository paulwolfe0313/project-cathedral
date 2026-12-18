extends "res://assets/paint.gd"
const GOLD := Color("e8bc78")
const SILVER := Color("a6b5c3")
const PALE := Color("fff0d3")
const TEAL := Color("8bd0c5")
const INK := Color("10111e")
const LINE := Color("6e533b")
const RED := Color("65323b")
@onready var s := get_parent().get_parent()

func txt(t: String,x: float,y: float,n:=11,c:=PALE,center:=true) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
	var p := Vector2(x-width/2 if center else x,y).round()
	draw_string(font,p+Vector2(1,1),t,0,-1,n,Color("090a12"))
	draw_string(font,p,t,0,-1,n,c)

func star(x: int,y: int,k: int,c: Color) -> void:
	poly([x,y-k,x+k,y,x,y+k,x-k,y],c)

func _draw() -> void:
	if not s.is_node_ready() or not s.actor:
		return
	if name=="Backdrop":
		_ground()
		return
	if s.testing:
		if s.game.mode=="play":
			box(151,2,338,18,Color("10111ee0"))
			txt("STUDIO     %s    %02d    %3d%%      G   Guides     K   FX     P   Return" % [s.actor.art.clip,s.actor.art.pose-s.actor.art.first_pose+1,int(s.actor.art.phase*100)],320,15,10,TEAL)
		return
	box(-500,-300,1640,338,INK)
	box(0,37,640,1,LINE)
	for d in [-1,1]:
		star(22+d*6,17,5,GOLD)
	star(22,17,9,GOLD)
	star(22,17,6,RED)
	txt("Character Studio",42,23,15,PALE,false)
	for i in 4:
		var x := 244+i*110
		if s.mode==i:
			box(x-44,35,88,2,GOLD)
			star(x,35,4,GOLD)
		txt(["Lineup","Fitting","Scale","Mixes"][i],x,22,12,GOLD if s.mode==i else SILVER)
	var h: int = s.HEIGHTS[s.scale_index]
	if s.mode!=1:
		if s.background>=2:
			box(0,39,640,23,Color("0f101fde"))
		var scale_text := "Native scale" if s.mode==2 else ("%d px   /   %dx" % [h,s.lineup_scale() if s.mode==0 else 1])
		txt(s.ROOMS[s.background].to_upper()+"      /      "+scale_text,17,57,10,TEAL,false)
		_readout(477,57)
	if s.mode==0:
		for i in 3:
			var y := 299 if s.background>=2 else 283
			txt(s.kit.TIERS[i],106+i*214,y,13,GOLD)
			if s.background<2:
				txt(["Linen and hide","Riveted iron","Blackened steel"][i],106+i*214,301,10,SILVER)
	elif s.mode==2:
		for i in 4:
			var x := 78+i*154
			txt(["Phase 2","48 px","56 px","64 px"][i],x,301,12,GOLD if i==2 else PALE)
	elif s.mode==3:
		for i in 5:
			txt(s.kit.MIXES[i],64+i*127,299 if s.background>=2 else 259,11,PALE)
			if s.background<2:
				txt("0"+str(i+1),64+i*127,141,14,GOLD)
	else:
		_fitting()
	if (s.debug or s.pins) and s.mode==1:
		var legend := 68 if s.scale_index==2 and s.ZOOM[s.zoom]==4 else 300
		box(0,legend-10,436,22,Color("10111edd"))
		for i in 5:
			var x := 13+85*i
			star(x,legend,3,[Color("43ff85"),Color("ff4851"),Color("ff931b"),Color("47aaff"),Color("ffe04e")][i])
			txt(["Physical","Damage","Live edge","Origin","Joints"][i],x+8,legend+4,10,SILVER,false)
	box(-500,312,1640,550,INK)
	box(0,312,640,1,LINE)
	txt(", / .   Motion      T   Slow      L   Pause      N   Step      F   Flip      G   Guides      P   Play      F1   Help",320,331,11,PALE)
	if s.mode==1:
		txt("W / S   Slot       A / D   Change       Space   Toggle       X   Isolate       Arrows   Pan       P   Play",320,350,11,GOLD)
	else:
		var sets := "1–3   Outfit    4/5   Lot 47" if s.kit.production else "1–3   Outfit"
		txt("Tab   Views    "+sets+"    M   Mix    B   Backdrop    Z   Zoom    V   Contact    [ ]   Height",320,350,11,SILVER)
	if s.help:
		_help()

func _ground() -> void:
	if s.background>=2:
		return
	var neutral: bool = s.background==1
	var c := Color("555763") if neutral else Color("141525")
	box(-640,-360,1920,1080,c)
	var end := 434 if s.mode==1 else 640
	var base := (269 if s.scale_index==2 else 254) if s.mode==0 else (229 if s.mode==3 else 280)
	if s.mode in [0,1]:
		base = roundi(s.subjects[0].position.y)
	if s.mode in [0,3]:
		var total := 3 if s.mode==0 else 5
		var w := floori(640.0/total)
		for i in total:
			var x := w*i+w*0.5
			glow(Vector2(x,178),w*0.68,174,Color("859bab61") if not neutral else Color("b5ada544"))
			if not neutral:
				for side in [-1,1]:
					var r := w*0.445
					var pts := PackedVector2Array()
					for k in 19:
						var t := k/18.0
						pts.append(Vector2(x+side*r*t*(2-t),66+92*t))
					draw_polyline(pts,Color("3d3945"),1)
					line(Vector2(x+side*r,158),Vector2(x+side*r,base),Color("3d3945"))
				star(roundi(x),66,3,LINE)
	else:
		glow(Vector2(end*0.5,167),315,219,Color("819aaa60"))
	if base>39 and base<309:
		box(0,base,end,313-base,c.darkened(0.24))
		box(0,base,end,1,Color("aaa28a66"))
		for x in range(0,end,8):
			box(x,base+2,1,5 if x%32==0 else 2,Color("ada89077"))
	if s.mode==2:
		for i in 4:
			var x := 78+i*154
			var height: int = [47,48,56,64][i]
			box(x-61,280-height,122,1,Color("95836f70"))
			box(x-61,280-height,1,height,Color("95836f70"))
			txt("%d" % height,x-48,272-height,10,SILVER)
			for k in range(0,height,8):
				box(x-61,280-k,4,1,Color("baad9480"))

func _readout(x: int,y: int) -> void:
	var node = s.subjects[0]
	var speed := "II" if s.frozen else ("¼×" if s.slow else "1×")
	var label := "%s    %02d / %02d    %3d%%    %s" % [node.clip.to_upper(),node.pose-node.first_pose+1,node.last_pose-node.first_pose+1,roundi(node.phase*100),speed]
	if node.live_edge:
		label += "    LIVE"
	txt(label,x,y,11,GOLD if node.live_edge else TEAL)

func _fitting() -> void:
	var subject = s.subjects[0]
	var size: int = s.HEIGHTS[s.scale_index]
	box(0,38,131,22,Color("111321bc"))
	box(148,38,288,22,Color("111321bc"))
	txt("%d px   /   %dx    •    %s" % [size,s.ZOOM[s.zoom],s.ROOMS[s.background]],12,54,11,TEAL,false)
	_readout(292,54)
	box(436,38,204,274,INK)
	box(436,38,1,274,LINE)
	txt("E Q U I P M E N T",451,57,10,GOLD,false)
	for i in 10:
		var y := 79+i*20
		if s.cursor==i:
			box(442,y-14,193,19,RED)
			star(449,y-5,3,GOLD)
		txt(s.kit.LABELS[i],456,y,10,SILVER if i!=s.cursor else PALE,false)
		txt(s.kit.choice(i),524,y,10,PALE if i!=s.cursor else GOLD,false)
	box(447,266,180,1,LINE)
	if s.cursor>=7:
		if s.kit.selected[s.cursor]:
			for part in subject.rig.data.frames[0].parts:
				if part.slot=="icon" and int(part.id)==s.kit.selected[s.cursor]:
					var rect: Rect2 = subject.rig.rect(part.box)
					draw_texture_rect_region(subject.rig.texture,Rect2(Vector2(451,274),rect.size*3),rect)
		txt(s.kit.modifier(s.cursor),555,291,11,TEAL)
	else:
		txt("F   Flip      [ ]   Height",538,284,10,SILVER)
		txt("V   Strike      J   Joints",538,301,10,SILVER)
	if s.isolated and s.cursor in [7,8]:
		for part in subject.rig.data.frames[0].parts:
			if part.slot=="icon" and int(part.id)==s.kit.selected[s.cursor]:
				var rect: Rect2 = subject.rig.rect(part.box)
				draw_texture_rect_region(subject.rig.texture,Rect2(Vector2(174,120),rect.size*8),rect)

func _help() -> void:
	box(0,0,640,360,Color("090a14e8"))
	box(60,19,520,320,GOLD)
	box(61,20,518,318,INK)
	txt("Character Studio    /    Keyboard",320,48,16,GOLD)
	var rows := [
		["Tab","Lineup, fitting, scale comparison and mixed outfits"],
		["1   2   3     /     M","Apply a tier or cycle the five mixed outfits"],
		["W S    /    A D","Select a slot and cycle compatible pieces"],
		["Space   /   X","Remove or restore a piece, or isolate the slot"],
		["B   /   F   /   [ ]","Background, facing and native height"],
		["Z   /   Arrows   /   Home","Zoom 1, 2, 4 or 8 times, pan and recenter"],
		["G   /   J   /   V","Geometry, sockets and strike pose"],
		[",   .    /    T","Previous or next clip at 56 px, quarter speed"],
		["L   /   N   /   Shift N","Pause, advance or reverse one frame"],
		["P","Enter a 56 px test run or return"],
		["Play mode","G and J guides, 1–3 outfit, K combat FX. No saves."]]
	if s.kit.production:
		rows[1] = ["1–3   /   M   /   4   5","Tier, mix, Lot 47 unarmed or with a cudgel"]
	for i in rows.size():
		txt(rows[i][0],78,76+22*i,11,TEAL,false)
		txt(rows[i][1],224,76+22*i,11,PALE,false)
	txt("F1 or Esc    /    Close this guide",320,323,11,GOLD)
