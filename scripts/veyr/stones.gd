extends RefCounted
# All cuts are native. Portals register on the foot plane, not at the top of their arch.
const WORKS = preload("res://assets/environment/veyr/carving.png")
const DETAILS = preload("res://assets/environment/veyr/traces.png")
const GATES = preload("res://assets/environment/veyr/passages.png")
const CITY = preload("res://assets/environment/veyr/ring.png")
const STREET = preload("res://scripts/veyr/street.gd")
const CREW = preload("res://assets/environment/count/crew.png")
const HEIGHT := [0,92,92,94,41,91,91,33,66,81,86,88,88,88,83,88,85]
const HALF := [0,16,17,23,21,17,17,20,17,21,24,23,24,27,44,25,22]
const COURSE := {"STN":0,"ARC":1,"IRN":2,"TIM":3,"RIG":4,"ASH":5,"DEP":6}
const DARK := Color("788090")
const SMOKE := Color("9ba0ab")
const WARM := Color("ffe2bf")

static func place(n: CanvasItem,kit: String,id: int,x: int,y: int,tint:=Color.WHITE) -> void:
	var lip := 44 if kit=="ARC" and id>=10 else 60
	n.draw_texture_rect_region(WORKS,Rect2(x-32,y-lip,64,64),Rect2((id-1)*64,COURSE[kit]*64,64,64),tint)

static func fit(n: CanvasItem,id: int,x: int,y: int,tint:=Color.WHITE) -> void:
	n.draw_texture_rect_region(GATES,Rect2(x-24,y-17,48,40),Rect2((id-1)*48,1280,48,40),tint)

static func opening(n: CanvasItem,id:int,x:int,y:int,reverse:=false,tint:=Color.WHITE) -> void:
	var w := -1 if reverse else 1
	n.draw_set_transform(Vector2(x,y),0,Vector2(w,1))
	n.draw_texture_rect_region(GATES,Rect2(-48,-124,96,128),Rect2(((id-1)%8)*96,128*((id-1)>>3),96,128),tint)
	n.draw_set_transform(Vector2.ZERO)

static func panel(n: CanvasItem,id:int,x:int,y:int,amount:float,reverse:=false,tint:=Color.WHITE) -> void:
	var progress := clampf(amount,0,1)
	var hinge := id in [1,2,4,8,9,10,15,16]
	var width: int = HALF[id]
	var height: int = HEIGHT[id]
	var run := roundi(progress*height)
	var cel := 1
	var top := 0
	if hinge:
		cel = 1 if progress<.08 else 2 if progress<.48 else 3 if progress<.85 else 4
		run = 0
	else:
		if run==height: return
		top = maxi(0,124-height+run-1)
	var side := -1 if reverse else 1
	var source := Rect2(((id-1)%8)*96,128*(cel*2+((id-1)>>3))+top,96,128-top)
	n.draw_set_transform(Vector2(x,y),0,Vector2(side,1))
	if progress>0.0 and id!=14:
		# Dark contact arc shortens while the slice of far light expands.
		var lip := roundi(width*progress)
		for j in 5:
			n.draw_rect(Rect2(-width+5-j,-5+j,maxi(0,lip*2+j-5),1),Color(.87,.68,.41,.12))
	if hinge:
		n.draw_rect(Rect2(width-roundi(2*width*(1.-.9*progress)),-2,roundi(2*width*(1.-.9*progress)),2),Color("0607119f"))
	n.draw_texture_rect_region(GATES,Rect2(-48,top-124-run,96,128-top),source,tint)
	n.draw_set_transform(Vector2.ZERO)

static func door(n: CanvasItem,id:int,x:int,y:int,amount:float,reverse:=false,tint:=Color.WHITE) -> void:
	opening(n,id,x,y,reverse,tint)
	panel(n,id,x,y,amount,reverse,tint)

static func grit(n: CanvasItem,x:int,y:int,t:float) -> void:
	if t<=0 or t>=1: return
	for j in 10:
		var tick := clampf(t*1.4-j%5*.1,0,1)
		var pos := Vector2(x+j*5%13-6+tick*(j-5)*1.3,y+tick*tick*(47+j%4*13))
		n.draw_rect(Rect2(pos.round(),Vector2(1+j%2,1)),Color(.87,.72,.51,1.-tick))

static func vista(n,origin:Vector2,tint:Color,quiet:bool) -> void:
	n.draw_texture(CITY,origin,tint)
	STREET.vista(n,origin,tint,quiet)

static func worker(n: Node2D,x:int,y:int,idx:int,phase:float) -> void:
	var frame := posmod(floori(phase),8)
	n.draw_texture_rect_region(CREW,Rect2(x-32,y-55,64,64),Rect2(frame*192+idx*64,0,64,64),Color("ccbcc5"))

static func rear(n,intake:bool,quiet:bool) -> void:
	var v: Vector2 = n.view
	var bounds := Rect2(v,n.get_viewport_rect().size).grow(65)
	n.draw_rect(Rect2(-120,-200,2500,1300),Color("24283b"))
	# Anchor every visible tower in world space. Damp the shafts behind combat.
	if intake and v.y<444:
		if bounds.position.x<752: vista(n,Vector2(9,40),Color("78748f"),quiet)
		if bounds.end.x>710 and bounds.position.x<1420:
			# The inner opening reads along the adjoining run of the outer wall.
			# Keep the sun in the service arch. A pier closes the return joint
			# between the left reach of roofs and the high court.
			var haze := Color("786f83")
			vista(n,Vector2(730,60),haze,quiet)
			n.draw_texture_rect_region(CITY,Rect2(960,60,145,290),Rect2(142,0,145,290),haze)
			for y in range(59,371,56):
				place(n,"STN",10,1106,y,Color("514656"))
			place(n,"ARC",8,1106,113,Color("6c6174"))
			place(n,"DEP",10,1106,185,Color("806f70"))
			place(n,"DEP",4,1061,236,DARK)
			place(n,"DEP",4,1005,236,DARK)
		if bounds.end.x>1500:
			# Only one sun. Frame the Rose, the tower and the crane together as the
			# service arch clears, then drift into the high wall at the last stair.
			var pale := Color("ba9896")
			var at := Vector2(1268,54)
			n.draw_texture_rect_region(CITY,Rect2(1468,54,440,360),Rect2(200,0,440,360),pale)
			STREET.vista(n,at,pale,quiet)
			n.draw_texture_rect_region(CITY,Rect2(1908,54,260,360),Rect2(0,0,260,360),Color("6c6077"))
	elif not intake and v.y<382:
		if bounds.position.x<208: vista(n,Vector2(-378,-55),Color("7b7d93"),quiet)
		if bounds.end.x>230: vista(n,Vector2(148,-18),Color("796c80"),quiet)
	if not intake and bounds.end.x>766:
		for x in range(816,1360,56):
			for y in [114,170,226,282,338]:
				place(n,"DEP",3,x,y,DARK)
	var y0 := 376 if intake else 310
	if bounds.end.y>y0:
		var low := clampi(int(v.x/56.)-1,-1,39)
		var high := clampi(int(bounds.end.x/56.)+1,0,40)
		for y in range(y0,947,56):
			if y<bounds.position.y or y>bounds.end.y: continue
			for j in range(low,high+1):
				place(n,"DEP",3 if j%4 else 5,j*56+28,y+56,DARK)
				if (j+int(y/56.))%2==0: place(n,"DEP",4,j*56+28,y+70,DARK)
		for x in range(0,2130,112):
			if x<bounds.position.x or x>bounds.end.x: continue
			for y in range(y0+56,946,56):
				if y<bounds.position.y or y>bounds.end.y: continue
				place(n,"STN",10,x+24,y,Color("626679"))
	if intake and bounds.intersects(Rect2(953,120,430,485)):
		for j in 5:
			place(n,"DEP",1,1038+j*56,367,Color("585778"))
		for x in [1043,1198,1247]:
			n._chain(x,0,214+(x%48),false,0,DARK)
			place(n,"DEP",8,x,257+(x%48),SMOKE)
		if not quiet:
			var lantern := Vector2(roundf(1184+112*sin(n.t*.39)),332)
			n._fire(lantern,66,.31)
			place(n,"DEP",10,int(lantern.x),345,SMOKE)

static func prop(n: CanvasItem,room: int,id: int,x: int,y: int,tint:=Color.WHITE) -> void:
	n.draw_texture_rect_region(DETAILS,Rect2(x-48,y-60,96,64),Rect2((room-1)*96,(id-1)*64,96,64),tint)

# Called by each wing's view. These spring, shoe and leaf travels are cosmetic.
# The existing interaction runner still owns the key, collision and saved flags.
var progress: Dictionary = {}
var denied := 0.
var denied_at := Vector2.ZERO

func update(g,dt: float) -> void:
	denied = maxf(denied-dt,0)
	if Input.is_action_just_pressed("use") and g.playing() and g.hero:
		denied_at = g.hero.position
		denied = .19
	for id in ["bolt","hatch","freight","shortcut"]:
		var target := float(g.second.has(id))
		if not progress.has(id): progress[id] = target
		progress[id] = move_toward(progress[id],target,dt*4.5)

func state(id:String,persisted: bool) -> float:
	return progress.get(id,float(persisted))

func stop(n: CanvasItem,x:int,y:int,part:=2) -> void:
	var near := denied>0.0 and denied_at.distance_to(Vector2(x,y))<57
	var offset := roundi(2.5*sin(denied*44)) if near else 0
	fit(n,part,x,y+offset)

static func nave(n: Node2D) -> void:
	# Through the existing high western light, beyond the first ladder.
	# Only reveal the receding return. The district's Rose keeps its own sun.
	for j in 16:
		var top := absi(j-8)*3
		var extent := Vector2(4,89-top)
		n.draw_texture_rect_region(CITY,Rect2(Vector2(277+4*j,276+top),extent),
			Rect2(Vector2(241+4*j,63+top),extent),Color("8d8999"))
	for x in [277,298,319,339]:
		var top := 276+roundi(absf(x-309)*.75)
		n.draw_rect(Rect2(x,top,2,366-top),Color("161624"))
		n.draw_line(Vector2(x,top),Vector2(x,365),Color("62535a"))
	for y in [320,356,364]: n.draw_rect(Rect2(276,y,66,2),Color("151621"))
	door(n,16,550,500,1,true,Color("e5d8cf"))
	prop(n,5,1,550,435,SMOKE)
	prop(n,1,3,541,501,SMOKE)
	place(n,"ARC",10,550,500)
