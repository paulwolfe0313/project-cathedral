extends RefCounted
# Private campaign assembly proof. Read the same sheets and draw calls as the
# live rooms. No generated variants and no effect on saves or progression.
const Kit = preload("res://scripts/veyr/stones.gd")
const NAMES := ["Cell wicket","Mara's leaf","Linen Hall shutter","Store niche","Counting post","East gate",
	"Inspection hatch","Effects locker","Office","Ropewalk","Weigh Yard","Freight seal",
	"Foundry screen","Lift cage","Inside bolt","Nave passage"]
var selected := 1
var opened := false
var approach := false
var motion := 0.
var restore := Node.PROCESS_MODE_INHERIT

func key(code: int) -> void:
	match code:
		KEY_A, KEY_LEFT: selected = posmod(selected-2,NAMES.size())+1
		KEY_D, KEY_RIGHT: selected = posmod(selected,NAMES.size())+1
		KEY_SPACE: opened = not opened
		KEY_R: approach = not approach

func tick(dt: float) -> void:
	motion = move_toward(motion,float(opened),dt*1.35)

func draw(ui) -> void:
	ui.box(0,0,640,360,Color("0a0c16"))
	ui.text_at("ENVIRONMENT    /    VEYR    /    %02d"%selected,22,25,11,ui.GOLD,-1)
	ui.text_at(NAMES[selected-1],22,49,19,ui.IV,-1)
	ui.text_at("Return" if approach else "Front",615,45,13,ui.FAINT,1)
	var f := smoothstep(.08,.98,motion)
	var y := roundi(f*83)
	for j in 12:
		var x := 12+j*56
		for level in [119,175,231,287,343]:
			Kit.place(ui,"STN",1 if (j*3+level)%7 else 2,x,level)
		Kit.place(ui,"DEP",6,x,114,Kit.DARK)
	for idx in 4:
		Kit.place(ui,"STN",4,357,119+56*idx)
		Kit.place(ui,"STN",6,285,119+56*idx)
		Kit.place(ui,"STN",5,575,119+56*idx)
		Kit.place(ui,"ARC",7,16,119+56*idx)
	Kit.place(ui,"STN",11,262,172,Kit.SMOKE)
	Kit.place(ui,"STN",14,262,228,Kit.DARK)
	Kit.place(ui,"STN",3,199,284,Kit.DARK)
	Kit.place(ui,"ARC",3,126,162)
	Kit.place(ui,"ARC",2,79,180,Kit.SMOKE)
	Kit.place(ui,"ARC",8,53,177)
	Kit.place(ui,"ARC",8,199,177)
	for j in 2:
		Kit.place(ui,"ARC",7,53,230+j*56)
		Kit.place(ui,"ARC",7,199,230+j*56)
	Kit.place(ui,"DEP",10,75,218,Kit.WARM)
	Kit.place(ui,"DEP",11,225,230)
	for j in 6:
		Kit.place(ui,"ARC",11,12+j*56,286)
		Kit.place(ui,"ARC",10,12+j*56,286)
	for j in 4:
		Kit.place(ui,"ARC",13,336+j*25,267-j*20)
		Kit.place(ui,"TIM",4,337+j*25,321-j*20,Kit.SMOKE)
	for j in 4:
		Kit.place(ui,"ARC",11,466+56*j,207)
		Kit.place(ui,"ARC",10,466+56*j,207)
		Kit.place(ui,"ARC",12,466+56*j,213,Kit.SMOKE)
		Kit.place(ui,"TIM",7,466+56*j,254,Kit.DARK)
	Kit.place(ui,"TIM",1,504,123)
	Kit.place(ui,"IRN",3,504,124)
	Kit.place(ui,"RIG",1,510,127)
	Kit.place(ui,"RIG",1,510,179)
	Kit.place(ui,"RIG",1,510,228)
	Kit.place(ui,"RIG",1,581,185)
	Kit.place(ui,"RIG",1,581,236)
	Kit.place(ui,"RIG",1,581,287)
	Kit.place(ui,"RIG",12,581,207+y)
	Kit.place(ui,"RIG",15,510,247-y)
	Kit.place(ui,"RIG",4,510,128)
	Kit.place(ui,"RIG",8,581,128)
	Kit.place(ui,"RIG",11,613,184)
	Kit.place(ui,"ASH",12,546,130)
	Kit.door(ui,selected,126,286,f,approach)
	Kit.panel(ui,13,510,260,f,false,Kit.SMOKE)
	Kit.grit(ui,474,182,motion)
	var tint: Color = ui.FAINT
	ui.box(232,230,1,56,tint)
	for height in [230,285]: ui.box(230,height,6,1,tint)
	ui.text_at("56",241,260,11,tint,-1)
	ui.box(0,310,640,50,Color("0a0c16"))
	ui.text_at("A / D    Assembly      Space    Release / restore      R    Approach      J    Back",320,331,12,ui.IV)
	ui.text_at("Studio test only    ·    motion here is independent of campaign locks",320,349,10,ui.FAINT)
