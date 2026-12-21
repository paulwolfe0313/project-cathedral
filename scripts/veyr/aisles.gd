extends "res://scripts/veyr/stones.gd"

const LOADER := preload("res://assets/veyr/motion/sky_load.png")

# Two independent knee brakes. The physical teeth, block height, impact and
# pin remain in scales.gd and rusk_art.gd. This only dresses their power train.
func yard(n) -> void:
	var b = n.second.rusk
	var quiet: bool = n.reduced or not n.effects
	var live := -1
	if is_instance_valid(b): live = b.scales.index
	if is_instance_valid(b) and b.state in ["ledger","listen","recognize","order"]:
		prop(n,8,4,490,277,SMOKE)
		n._glow(479,238,41,.38)
	for j in 2:
		var x := 146 if j==0 else 494
		var exit_sign := -1 if j==0 else 1
		var metal := SMOKE if live!=j else WARM
		var age: int = b.scales.age if live==j else 0
		var pull := smoothstep(0,14,age) if not quiet else 0.
		# Follow the narrow route outside both attacks, under the feet, then up
		# the frame. Only the trip belonging to the active plate takes light.
		var cable := x+53*exit_sign
		var hue := Color("765145") if live!=j else Color("f5aa55")
		n.draw_line(Vector2(x,307),Vector2(cable,307),hue)
		n.draw_line(Vector2(cable,307),Vector2(cable,26),hue)
		n.draw_line(Vector2(cable,26),Vector2(x,26),hue)
		for h in [119,172,217]:
			place(n,"RIG",1,cable,h,Color("65687b"))
		n._chain(cable,29,270,live==j,roundi(-22*pull))
		place(n,"RIG",8,cable,54,metal)
		place(n,"RIG",10,cable,334,metal)
		place(n,"RIG",9,x+33*exit_sign,66+roundi(7*pull),SMOKE)
		place(n,"RIG",7,x,55,metal)
		place(n,"RIG",11,cable,161+roundi(5*pull),metal if j==0 or live==1 else DARK)
		place(n,"RIG",13,cable,267,DARK)
		place(n,"RIG",16,cable,98,SMOKE)
		place(n,"STN",9,x,360,DARK)
		place(n,"ARC",12,x,301,SMOKE)
		place(n,"ARC",16,x-24*exit_sign,314,DARK)
		prop(n,8,1,x,307)
		if not is_instance_valid(b): continue
		if b.scales.ready_at(j):
			prop(n,8,2,x,305)
		if live==j:
			var ratio := smoothstep(0,52,b.scales.age)
			n.draw_rect(Rect2(x-roundi(36*ratio),296,roundi(72*ratio),4),Color(0,0,0,.54))
			prop(n,8,3,x,299,Color(1,1,1,ratio))
			if not quiet: grit(n,cable,91,smoothstep(0,38,b.scales.age))
	if n.second.has("dead"): prop(n,5,4,590,181)
	for x in [246,300,354,408]:
		place(n,"TIM",13,x,187,DARK)
		place(n,"TIM",7,x,213,DARK)
	for x in [196,255,314,373,432]:
		place(n,"IRN",3,x,38,DARK)
		place(n,"RIG",7,x,38,DARK)
	if n.released>=1.75: prop(n,4,4,387,183,SMOKE)
	# Stop at the existing state. A helper's temporary clearance is independent.
	var entry := smoothstep(6.,6.5,n.crew_time)
	if n.second.replay or (n.second.has("introduced") and not n.second.intro): entry = 1.
	if n.second.has("dead"): entry = 0.
	door(n,11,39,300,1.-entry,true,SMOKE)
	var travel := state("freight",n.second.has("freight"))
	if b: travel = maxf(travel,b.gate)
	door(n,12,597,300,travel,false,SMOKE)
	if travel<.08:
		stop(n,597,271,8)
		fit(n,4,597,256,SMOKE)
		if n.second.has("tally"): n._glow(597,269,48,.5)
	if not quiet: grit(n,599,215,travel)

func office(n) -> void:
	var lost: bool = n.second.has("rubbing")
	var bolt := state("bolt",n.second.has("bolt"))
	STREET.labor(n,"office",n.reduced or not n.effects)
	door(n,9,66,300,1,true,SMOKE)
	fit(n,2,49,274)
	fit(n,12,52,246)
	place(n,"IRN",4,114,169,SMOKE)
	place(n,"TIM",12,674,275,SMOKE)
	place(n,"TIM",14,727,314,SMOKE)
	place(n,"DEP",15,322,312,WARM)
	if n.view.x<260:
		worker(n,204,225,0,0 if n.reduced else n.t*4.7)
		place(n,"TIM",1,204,253,SMOKE)
		place(n,"TIM",4,202,279,DARK)
	prop(n,6,1,320,300,SMOKE)
	prop(n,6,2,389,255,SMOKE)
	prop(n,6,4,632,263,SMOKE)
	prop(n,4,4,243,295,DARK)
	if lost: prop(n,6,3,311,277)
	else: fit(n,16,301,257)
	door(n,15,501,300,bolt,true)
	if bolt<.1:
		stop(n,516,272,5)
		fit(n,16,500,234,SMOKE)
	door(n,10,824,300,1,false,SMOKE)
	fit(n,11,850,268)
	if n.effects and not n.reduced:
		for j in 9:
			var f := fposmod(.18*n.t+j*.37,1)
			n.draw_rect(Rect2(roundf(231+f*67+j*4),roundf(120+f*121),1,1),Color(.96,.78,.52,.49))

func walk(n) -> void:
	var p = n.p
	var x := roundi(p.deck_point.x)
	place(n,"RIG",6,857,169,SMOKE)
	if n.view.y<353:
		door(n,10,300,218,1,true)
		place(n,"IRN",16,209,220)
		prop(n,7,4,188,170)
		place(n,"TIM",9,266,220,DARK)
		place(n,"TIM",11,337,223,SMOKE)
		place(n,"TIM",10,337,273,SMOKE)
		place(n,"TIM",2,369,282,DARK)
		place(n,"TIM",6,370,233,SMOKE)
		place(n,"IRN",15,375,222,DARK)
		place(n,"RIG",16,397,254,SMOKE)
		for u in [x-27,x+27]: place(n,"TIM",7,u,261,SMOKE)
		place(n,"TIM",5,x,245,SMOKE)
		place(n,"RIG",4,663,86)
		place(n,"RIG",10,733,223)
		place(n,"RIG",14,588,115,DARK)
		place(n,"RIG",16,691,254,SMOKE)
		place(n,"DEP",2,691,246,DARK)
		place(n,"TIM",8,735,232,SMOKE)
		place(n,"TIM",13,823,218)
		place(n,"TIM",15,857,204,SMOKE)
		prop(n,7,1,820,175)
		for u in [796,842]: n._chain(u,25,99,true)
		prop(n,7,2,244,221)
		prop(n,1,3,836,220)
		place(n,"DEP",5,447,181,Color("73677f"))
		place(n,"DEP",5,503,181,Color("73677f"))
		place(n,"DEP",7,417,175,DARK)
		place(n,"DEP",7,473,175,DARK)
		place(n,"DEP",7,529,175,DARK)
		place(n,"DEP",4,447,188,SMOKE)
		place(n,"DEP",4,503,188,SMOKE)
		worker(n,447,171,1,0 if n.reduced else n.t*4.3+2)
		if n.view.x<565 and n.view.y<188:
			# The rear hoist shares the eight-second work rhythm only.
			# The foot-level carrying platform remains owned by places.gd.
			var cel := 16 if n.reduced or not n.effects else posmod(floori(p.clock*4),32)
			var region := Rect2(cel%8*96,floori(cel/8.)*108,96,108)
			n.draw_texture_rect_region(LOADER,Rect2(468,80,96,108),region,Color("eddfdc"))
		if n.view.x>184:
			door(n,11,1300,218,1)
			fit(n,4,1324,181,SMOKE)
			place(n,"RIG",15,1120,119,DARK)
			n._chain(1120,0,83)
			place(n,"TIM",12,1124,134+roundi(p.stair*83),DARK)
			place(n,"IRN",13,1138,193+roundi(p.stair*8),SMOKE)
	for level in [344,466,592,714]:
		if level<n.view.y-86 or level>n.view.y+392: continue
		place(n,"TIM",8,248,level+12)
		place(n,"TIM",4,244,level+56,SMOKE)
		place(n,"TIM",13,304,level+1,SMOKE)
		place(n,"TIM",13,360,level+1,SMOKE)
		place(n,"DEP",8,159,level-4,SMOKE)
		place(n,"TIM",1,311,level+26)
		place(n,"ARC",12,264,level)
	if p.pebble>=0:
		var t := maxf(0,p.pebble-.15)
		var drop := minf(820,216+t*t*422.)
		if p.stone_landed:
			drop -= sin(PI*clampf((p.pebble-1.35)*10,0,1))*6.
		prop(n,7,3,roundi(203-67*minf(p.pebble,1.45)),roundi(drop))

func foundry(n) -> void:
	var p = n.p
	var f := smoothstep(.0,1.,p.sluice)
	var quiet: bool = n.reduced or not n.effects
	var shutter := roundi(88*f)
	# The bell is the old casting, retouched on a new layered copy with an
	# empty loop. Hearth tint and release of scale follow the live wheel.
	n._glow(570,279,192,.68)
	n._glow(660,265,83,.47)
	n._glow(497,265,70,.37)
	place(n,"RIG",15,575,144,SMOKE)
	fit(n,13,576,287,SMOKE)
	for x in [266,441,791,1141]:
		if x<n.view.x-70 or x>n.view.x+720: continue
		var warm := .58 if quiet else .6+.08*sin(n.t*3+.013*x)
		place(n,"ASH",14,x,265)
		place(n,"ASH",9,x,306)
		place(n,"ASH",1,x,329)
		place(n,"ASH",6,x,324,Color("aea098"))
		n._glow(x,304,86,warm)
		if not quiet:
			for j in 7:
				var g := fposmod(n.t*.31+j*.23,1)
				n.draw_rect(Rect2(roundf(x-18+j*6+5*sin(g*4+j)),roundf(318-g*43),1,2),Color(1,.51,.16,1-g))
	place(n,"ASH",2,141,129)
	place(n,"ASH",3,233,346)
	place(n,"ASH",4,249,321)
	place(n,"ASH",5,348,343)
	place(n,"ASH",7,396,346)
	place(n,"ASH",8,357,316)
	place(n,"ASH",10,838,346)
	place(n,"ASH",15,1003,345)
	place(n,"ASH",16,1012,293)
	place(n,"IRN",15,1020,344,SMOKE)
	place(n,"IRN",10,999,329,DARK)
	place(n,"ASH",12,1178,386)
	place(n,"TIM",1,1178,402,DARK)
	n._chain(1194,0,365)
	place(n,"ASH",13,1222,466)
	place(n,"RIG",8,945,173)
	place(n,"TIM",1,945,195,SMOKE)
	place(n,"RIG",3,963,231)
	place(n,"RIG",3,963,287)
	place(n,"RIG",12,965,232+shutter)
	prop(n,9,4,900,344)
	n._glow(894,273,86,.56)
	n._chain(1166,283,96,true,-shutter)
	n._chain(932,138,151,true,shutter)
	n.draw_set_transform(Vector2(900,307),roundf(f*64)*TAU/32)
	n._cut(-38,-39,637,71,77,79)
	n.draw_set_transform(Vector2.ZERO)
	fit(n,6,930,299-roundi(6*f))
	for x in [161,957,1224]:
		n._cut(x-7,(448 if x==1224 else 304)-shutter,874,190,15,12)
	door(n,13,66,344,1,true)
	fit(n,15,40,304)
	place(n,"TIM",8,91,356)
	place(n,"ARC",13,1133,492,DARK)
	place(n,"IRN",11,1151,460)
	opening(n,13,1184,492)
	prop(n,9,3,1184,486,SMOKE)
	panel(n,13,1184,492,f)
	n._glow(1189,445,56,.48*f)
	if not quiet:
		grit(n,1176,394,smoothstep(.08,.5,f))
		grit(n,1191,400,smoothstep(.34,.8,f))
		grit(n,543,268,smoothstep(.01,.32,f))
		grit(n,619,270,smoothstep(.1,.38,f))
	var latch := state("shortcut",n.second.has("shortcut"))
	door(n,7,190,492,latch,false,SMOKE)
	if latch<.1: stop(n,190,469,5)
	else:
		fit(n,15,173,474)
		n._glow(190,474,40,.55)
	for j in 5:
		prop(n,9,1,400+j*82,495,Color("a2a3a3"))
		prop(n,9,2,400+j*82,488,DARK)
	if p.worker and p.worker.hp>0 and p.worker.state=="idle":
		var grip: Vector2 = p.worker.world_at(p.worker.motion.tip)
		n._detail(grip.x-19,482,0,342,46,10,Color("cec0a8"))
	n._sign(130,242,0)

func lift(n) -> void:
	var y := roundi(n.p.deck_point.y)
	# A cage panel stays in its guides behind the travel plane. No new barrier.
	var travel := clampf(minf(absf(y-300.),absf(y-599.))/31.,0,1)
	for x in [466,522]:
		for h in [202,258,314,370,426,482,538,594]:
			place(n,"DEP",3,x,h,DARK)
	for x in [441,552]:
		place(n,"RIG",7,x,y-70,SMOKE)
		place(n,"RIG",1,x,y-94,DARK)
	place(n,"RIG",15,497,y-82,SMOKE)
	door(n,14,497,y,1.-travel,false,DARK)
	place(n,"TIM",6,475,y+12,SMOKE)
	place(n,"TIM",6,528,y+12,SMOKE)
	fit(n,11,446,y-9-roundi(travel*6),SMOKE)
	prop(n,10,1,572,268,SMOKE)
	n._chain(571,0,216)
	prop(n,10,2,188,244)
	prop(n,10,3,159,300)
	prop(n,10,4,78,196,SMOKE)
	place(n,"IRN",13,402,309)
	place(n,"IRN",12,401,311,SMOKE)
	place(n,"IRN",15,344,602)
	place(n,"TIM",12,181,605,SMOKE)
	place(n,"TIM",12,209,577,SMOKE)
	place(n,"TIM",11,226,446)
	place(n,"ARC",10,388,300)
	place(n,"ARC",10,394,600)
	place(n,"ARC",12,391,445)
	n._chain(395,105,150,true)
	n._chain(515,275,280,true)
	place(n,"RIG",13,535,569)
	prop(n,1,3,271,303,SMOKE)
	door(n,12,65,300,state("freight",n.second.has("freight")),true)
	if not n.second.has("freight"): stop(n,65,272,8)
	door(n,13,746,600,float(n.second.has("sluice")),true)
	place(n,"TIM",8,730,614)
	place(n,"DEP",15,735,621)
	if n.effects and not n.reduced:
		for j in 8:
			var phase := fposmod(n.t*.27+.17*j,1)
			var x := 575+roundi(13*sin(8*phase+j))+(j*13)%29
			var h := y+48-roundi(phase*238)
			n.draw_rect(Rect2(x,h,3,2),Color(.87,.72,.54,.42*sin(phase*PI)))

func archive(n) -> void:
	STREET.labor(n,"archive",n.reduced or not n.effects)
	var progress_ := state("bolt",n.second.has("bolt"))
	place(n,"STN",5,66,298)
	place(n,"DEP",12,39,259,DARK)
	place(n,"STN",1,66,242,DARK)
	place(n,"ARC",9,54,276)
	place(n,"ARC",5,67,267)
	door(n,7,65,300,1,true,SMOKE)
	prop(n,11,1,293,300)
	prop(n,11,2,364,248,SMOKE)
	prop(n,11,4,340,284,SMOKE)
	prop(n,11,3,450,281)
	prop(n,1,1,141,224,DARK)
	place(n,"IRN",4,178,230,SMOKE)
	n._cut(194,186,314,44,3,39)
	place(n,"IRN",2,195,235,DARK)
	fit(n,3,206,216,SMOKE)
	place(n,"IRN",14,205,262)
	door(n,15,660,300,progress_)
	if progress_<.15: fit(n,5,640+roundi(progress_*86),271)
