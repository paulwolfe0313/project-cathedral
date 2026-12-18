extends RefCounted
# All cuts are native. Portals register on the foot plane, not at the top of their arch.
const WORKS = preload("res://assets/environment/veyr/carving.png")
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
	n.draw_texture_rect_region(CREW,Rect2(x-32,y-55,64,64),Rect2(frame*192+idx*64,0,64,64),Color("898699"))

static func rear(n,intake:bool,quiet:bool) -> void:
	var v: Vector2 = n.view
	var bounds := Rect2(v,n.get_viewport_rect().size).grow(65)
	n.draw_rect(Rect2(-120,-200,2500,1300),Color("24283b"))
	# Anchor every visible tower in world space. Damp the shafts behind combat.
	if intake and v.y<444:
		if bounds.position.x<752: vista(n,Vector2(9,40),Color("78748f"),quiet)
		if bounds.end.x>710 and bounds.position.x<1420: vista(n,Vector2(730,60),Color("676783"),quiet)
		if bounds.end.x>1500: vista(n,Vector2(1478,49),Color("bf9c9b"),quiet)
	elif not intake and v.y<382:
		if bounds.position.x<208: vista(n,Vector2(-378,-55),Color("7b7d93"),quiet)
		if bounds.end.x>230: vista(n,Vector2(148,-18),Color("948789"),quiet)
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
		for j in 3:
			place(n,"DEP",1,1040+j*108,357,DARK)
			place(n,"DEP",2,1120+j*78,347,DARK)
		for x in [1043,1198,1247]:
			place(n,"DEP",8,x,257+(x%48),SMOKE)
		if not quiet:
			var lantern := Vector2(roundf(1184+112*sin(n.t*.39)),332)
			n._fire(lantern,66,.31)
			place(n,"DEP",10,int(lantern.x),345,SMOKE)
