extends "res://ui/vesper.gd"

# Rectangles define the atlas layout. Topology, props and floor plans come
# from District. Each visited horizontal sixth is surveyed independently.
const ROOMS := {
	"cell":Rect2(24,38,88,32),"loft":Rect2(148,20,118,65),
	"market":Rect2(9,109,109,51),"nave":Rect2(145,110,112,49),
	"court":Rect2(281,110,136,49),"kiln":Rect2(323,37,90,33),
	"intake":Rect2(338,262,123,70),"office":Rect2(486,211,97,36),
	"archive":Rect2(325,192,88,34),"ropewalk":Rect2(606,165,128,77),
	"yard":Rect2(762,188,91,46),"cistern":Rect2(487,355,131,60),
	"lift":Rect2(718,307,100,82),"weir":Rect2(54,202,80,34),"sump":Rect2(158,187,136,58)}
const ENGRAVINGS := preload("res://assets/ui/map_vignettes.png")
const PANES := ["cell","loft","market","nave","kiln","court","weir","sump"]
const ORIGIN := Vector2(215,134)
var scale_to := 1.0
var offset := Vector2.ZERO
var flash := 0.0
var lit := ""
var source := Vector2.ZERO

func update(dt: float,now: float,reduced: bool) -> void:
	clock = now
	flash = maxf(0,flash-dt)
	offset = offset.lerp(g.pan,1.0 if reduced else 1-exp(-17*dt))
	scale_to = lerpf(scale_to,g.zoom,1.0 if reduced else 1-exp(-17*dt))
	queue_redraw()

func to_view(pt: Vector2) -> Vector2:
	return (ORIGIN+offset+(pt-ORIGIN)*scale_to).round()

func local_mark() -> Vector2:
	return ORIGIN-g.pan/g.zoom

func room_at(uv: Vector2) -> String:
	for id in ROOMS:
		if g.seen.has(id) and ROOMS[id].has_point(uv): return id
	return ""

func hero_mark() -> Vector2:
	var r: Rect2 = ROOMS[g.current]
	return r.position+r.size*(g.hero.position/g.room.dim)

func focus() -> void:
	g.pan = (ORIGIN-hero_mark())*g.zoom if g.page==3 else -Gear.NODES[g.selected][2]*g.zoom

func mark() -> void:
	var pt := local_mark()
	var key := room_at(pt)
	if key=="": return
	var r: Rect2 = ROOMS[key]
	if g.pins.has(key): g.pins.erase(key)
	else:
		var v := (pt-r.position)/r.size
		g.pins[key] = [v.x,v.y]
	g.save_now()

func gate(a: String,b: String) -> int:
	if District.WING.has(a) or District.WING.has(b):
		var endpoints := [a,b]
		var pair: String = a+"/"+b if a<b else b+"/"+a
		var requirement: String = {"archive/intake":"hatch","archive/office":"bolt","lift/yard":"freight",
			"cistern/lift":"sluice","intake/ropewalk":"stair"}.get(pair,"")
		if pair=="archive/intake" and not (g.second.has("seen_hatch") or g.second.has("hatch")): return -1
		if pair=="archive/office" and not g.seen.has("archive") and not g.second.has("bolt"): return -1
		if pair=="intake/ropewalk" and not g.second.has("stair") and not g.seen.has("ropewalk"): return -1
		if "intake" in endpoints and not g.flags.has("intake.bridge"): return -1
		if requirement!="" and not g.second.has(requirement): return 18
		return 23 if g.seen.has(a) and g.seen.has(b) else 27
	var lock := District.rule(a,b)
	if lock=="intake.bridge" and not g.flags.has(lock): return -1
	if lock=="seal" and not g.flags.has("seal"): return -1
	if lock=="": return 27
	var open: bool = g.flags.has(lock) or (lock=="high" and g.high) or (lock=="low" and not g.high)
	if not open: return 18
	return 22 if lock=="lift" else 23

func _draw() -> void:
	hits.clear()
	if not g: return
	if g.page==2: rose()
	elif g.page==3: chart()

func chart() -> void:
	draw_texture(PARCHMENT,Vector2.ZERO)
	# Route under the rooms. Show a stub without a destination for a public
	# exit into unexplored territory. Never disclose the concealed cell.
	for id in ROOMS:
		if not g.seen.has(id): continue
		var r: Rect2 = ROOMS[id]
		for dest in District.ROOMS[id].marks:
			if not ROOMS.has(dest) or gate(id,dest)<0: continue
			if g.seen.has(dest) and dest<id: continue
			var a := to_view(r.get_center())
			var b := to_view(ROOMS[dest].get_center())
			var corner := Vector2(b.x,a.y)
			if id=="loft" or dest in ["loft","kiln"] or id=="kiln": corner = Vector2(a.x,b.y)
			if id=="court" and dest=="sump": corner = Vector2(a.x,b.y)
			if id=="sump" and dest=="court": corner = Vector2(b.x,a.y)
			if id=="loft" and dest=="court":
				b.x -= 57*scale_to
				corner = Vector2(b.x,a.y)
			if id=="court" and dest=="loft":
				a.x -= 57*scale_to
				corner = Vector2(a.x,b.y)
			if (id=="market" and dest=="loft") or (dest=="market" and id=="loft"):
				corner = Vector2(minf(a.x,b.x),minf(a.y,b.y))
			if not g.seen.has(dest):
				var direction := (corner-a).normalized() if a!=corner else (b-a).normalized()
				b = a+direction*(absf(direction.x)*r.size.x*.5+absf(direction.y)*r.size.y*.5+10)*scale_to
				corner = b
			var ink := Color("985344") if gate(id,dest)==18 else GOLD
			for pair in [[a,corner],[corner,b]]:
				if pair[0]==pair[1]: continue
				draw_line(pair[0],pair[1],BG,4)
				draw_line(pair[0],pair[1],ink,1.5)
			if not g.seen.has(dest): jewel(b.x,b.y,2,IV)
	for id in ROOMS:
		if not g.seen.has(id): continue
		var room: Dictionary = District.ROOMS[id]
		var r: Rect2 = ROOMS[id]
		var a := to_view(r.position)
		var span := (r.size*scale_to).round()
		var tile := Rect2(a,span)
		if not Rect2(Vector2.ZERO,size).intersects(tile.grow(12)): continue
		var unit: Vector2 = span/room.size
		draw_rect(tile,Color("191926"))
		if id=="intake":
			for side in [0,1]:
				for n in 12:
					var stair := a+Vector2(682-45*n if side==0 else 1587+45*n,302+51.5*n)*unit
					line(stair,stair+Vector2(4,0),GOLD)
			line(a+Vector2(130,920)*unit,a+Vector2(2120,920)*unit,TEAL)
			if g.flags.has("intake.bridge"): line(a+Vector2(1000,302)*unit,a+Vector2(1300,302)*unit,GOLD)
		elif District.WING.has(id):
			var ground: float = 300 if id=="yard" else room.size.y-80
			line(a+Vector2(0,ground*unit.y),a+Vector2(span.x,ground*unit.y),TEAL)
			if id=="yard" and (g.second.has("introduced") or g.second.has("dead")): icon(21 if g.second.has("dead") else 20,tile.get_center().x,tile.get_center().y)
			if id=="lift": icon(22,tile.get_center().x,tile.get_center().y)
			if id=="cistern" and g.second.has("shortcut"): icon(23,a.x+14,a.y+span.y-9)
			if id=="cistern" and not g.second.has("sluice"): line(a+Vector2(0,span.y-5),a+Vector2(span.x,span.y-5),Color("ce965b"))
		else:
			draw_texture_rect_region(ENGRAVINGS,tile,Rect2(0,PANES.find(id)*56,128,56),Color("a598a2"))
		var mask := int(g.survey.get(id,0))
		for col in 6:
			if mask&(1<<col):
				box(a.x+span.x*col/6,a.y,ceilf(span.x/6),span.y,Color("1d616a72") if id==g.current else Color("99543a37"))
		draw_rect(tile,TEAL if id==g.current else GOLD,false,1)
		for side in [a,a+span,a+Vector2(0,span.y),a+Vector2(span.x,0)]: jewel(side.x,side.y,1,GOLD)
		for l in room.ledges:
			var p := a+Vector2(l[0],l[1])*unit
			line(p,p+Vector2(l[2]*unit.x,0),Color("958570"))
		for l in room.ladders:
			var pos := a+Vector2(l[0],l[1])*unit
			var end := a+Vector2(l[0],l[2])*unit
			for dx in [-1,1]: line(pos+Vector2(dx,0),end+Vector2(dx,0),GOLD)
			for y in range(roundi(pos.y),roundi(end.y),3): box(pos.x-1,y,3,1,IV)
		for k in room.marks:
			var i := -1
			if k in ROOMS: i = gate(id,k)
			if k in ["font","witness"]: i = 17
			if k=="key" and g.flags.has("loot.key"): i = 19
			if k=="bell": i = 24
			if k=="shelf" and g.second.has("sluice"): i = 23 if g.second.has("shortcut") else 18
			if i<0: continue
			var at: Vector2 = a+room.marks[k]*unit
			if k=="key" or k=="bell": at.y -= 9
			if i==17 and (g.bound==id or g.bound==k): draw_arc(at,9,0,TAU,24,TEAL)
			if i==27 and not g.seen.has(k): draw_circle(at,6,BG)
			if k=="witness": stamp(0,at.x,at.y)
			else: icon(i,at.x,at.y)
		if id in ["yard","cistern","ropewalk"]:
			stamp({"yard":1,"cistern":3,"ropewalk":2}[id],tile.get_center().x,tile.get_center().y-4)
		if id in ["weir","kiln"]:
			var won: bool = g.flags.has("boss."+id+(".antler" if id=="weir" else ".pell"))
			icon(21 if won else 20,tile.get_center().x,tile.get_center().y+4)
		if g.pins.has(id):
			var pin: Vector2 = a+span*Vector2(g.pins[id][0],g.pins[id][1])
			icon(25,pin.x,pin.y)
		if a.y>=13 and a.y<size.y and tile.get_center().x>=38 and tile.get_center().x<size.x-38:
			text_at(room.name,tile.get_center().x,a.y-3,11,TEAL if id==g.current else IV,0,int(span.x)+10)
	var spot := to_view(hero_mark())-Vector2(0,8)
	halo(spot,12,Color("65f9fe90"))
	icon(16,spot.x,spot.y)
	for step in 4: box(spot.x+(7+step)*g.hero.facing,spot.y-3+step,1,7-step*2,IV)
	var center := room_at(local_mark())
	for s in [-1,1]:
		for d in [Vector2.UP,Vector2.RIGHT]: line(ORIGIN+d*s*5,ORIGIN+d*s*9,IV if center else GOLD)

func node(id: String) -> Vector2:
	return to_view(ORIGIN+Gear.NODES[id][2])

func acquire(id: String) -> void:
	source = ORIGIN+offset
	for n in Gear.NODES[id][3]:
		if n in g.skills:
			source = node(n)
			break
	lit = id
	flash = .92

func lead(a: Vector2,b: Vector2,light: bool) -> void:
	var mid := a.lerp(b,.5)+(b-a).orthogonal()*.17
	var last := a
	for i in range(1,11):
		var t := float(i)/10
		var point := a.bezier_interpolate(mid,mid,b,t).round()
		draw_line(last,point,BG,4)
		draw_line(last,point,GOLD if light else Color("84614a"),2)
		if i==5: jewel(point.x,point.y,2,IV if light else LINE)
		last = point

func rose() -> void:
	box(0,0,size.x,size.y,Color("090c17"))
	var hub := to_view(ORIGIN)
	var r := 130.0*scale_to
	for d in [-1,1]:
		for j in range(7):
			var x: float = hub.x+d*(r*.72+j*13)
			box(x,0,1,268,Color("272332"))
		for j in range(3): draw_arc(hub,r+12+12*j,0,TAU,144,Color("493437"))
	# One texture, dimmed as a whole. Reveal actual panes through radial masks.
	var dest := Rect2(hub-Vector2.ONE*144*scale_to,Vector2.ONE*288*scale_to)
	draw_texture_rect(WINDOW,dest,false,Color("918b9a"))
	for k in Gear.NODES:
		if k not in g.skills: continue
		var v: Vector2 = Gear.NODES[k][2]
		var t := v.angle()
		var vs := PackedVector2Array([hub])
		var uv := PackedVector2Array([Vector2(.5,.5)])
		for step in range(-4,5):
			var far := Vector2.from_angle(t+step*PI/48)*minf(121,v.length()+22)
			vs.append(hub+far*scale_to)
			uv.append(Vector2(.5,.5)+far/288)
		draw_colored_polygon(vs,Color.WHITE,uv,WINDOW)
	for i in 3:
		var a := clock*.37+i*TAU/3
		var beam := hub+Vector2.from_angle(a)*r*.63
		halo(beam,r*.42,Color("f8d79617"))
	for id in Gear.NODES:
		if id in Gear.ROOTS: lead(hub,node(id),id in g.skills)
		for other in Gear.NODES[id][3]:
			if id<other: lead(node(id),node(other),id in g.skills and other in g.skills)
	for id in Gear.NODES:
		var a := node(id)
		var owned: bool = id in g.skills
		var stage := 0
		if Gear.eligible(id,g.skills): stage = 1
		if owned: stage = {"E":2,"P":3,"B":4}[id.left(1)] if id.substr(1).is_valid_int() else 5
		var tier := 2 if id.ends_with("4") else 1 if id.ends_with("2") or not id.substr(1).is_valid_int() else 0
		var focus: bool = id==g.selected or hover==id
		if focus or owned: halo(a,19,Color("ffbf654b" if focus else "ffb45a27"))
		part(GLASS,a.x-16,a.y-16,32*stage,32*tier,32,32)
		if focus:
			part(GLASS,a.x-16,a.y-16,192,32*tier,32,32)
			for d in [-1,1]:
				jewel(a.x+d*(14+2*tier+roundi(sin(clock*4))),a.y,2,IV)
		hit(id,a.x-11,a.y-11,23,23)
	if flash>0 and lit!="" and not get_parent().reduced:
		var a := node(lit)
		var mid := source.lerp(a,.5)+(a-source).orthogonal()*.17
		var at := source.bezier_interpolate(mid,mid,a,minf(1,(.92-flash)*2))
		halo(at,46,Color(1,.74,.27,flash*.84))
		jewel(at.x,at.y,3,IV)
