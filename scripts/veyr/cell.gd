extends "res://scripts/veyr/stones.gd"

func cells(n,i) -> void:
	if n.view.x>1056: return
	var quiet: bool = i.game.hud.prefs.values[4] or not i.effects
	var swing := 1.0 if i.last else smoothstep(.79,.986,i.door)
	var bolt := smoothstep(.71,.79,i.door)
	var c = i.game.second
	var raise := state("hatch",c.has("hatch"))
	var rescue := float(i.has("mara"))
	if i.action=="mara": rescue = smoothstep(.34,.66,i.phase)
	# Occupied recesses and mechanism at the far, rear and contact planes.
	place(n,"STN",14,730,205,DARK)
	place(n,"STN",13,846,246,SMOKE)
	place(n,"STN",7,891,259,DARK)
	place(n,"DEP",6,891,259,SMOKE)
	place(n,"STN",3,891,302,SMOKE)
	place(n,"IRN",9,748,258)
	place(n,"IRN",1,723,291,DARK)
	place(n,"IRN",2,723,306,SMOKE)
	place(n,"DEP",9,922,225,DARK)
	place(n,"DEP",16,923,261,SMOKE)
	place(n,"DEP",10,688,226,SMOKE)
	place(n,"RIG",5,847,186,DARK)
	place(n,"RIG",6,925,199,DARK)
	place(n,"RIG",7,865,193)
	place(n,"RIG",2,895,202)
	place(n,"RIG",13,777,249)
	place(n,"IRN",14,850,290,SMOKE)
	place(n,"TIM",3,744,296,DARK)
	place(n,"IRN",5,705,302,DARK)
	prop(n,1,1,909,302,SMOKE)
	prop(n,1,2,901,249,SMOKE)
	prop(n,1,3,939,303)
	prop(n,2,1,777,265)
	prop(n,2,2,765,260)
	prop(n,2,3,789,302,SMOKE)
	prop(n,2,4,821,293,SMOKE)
	opening(n,2,811,302,true)
	panel(n,2,811,302,rescue,true,SMOKE)
	if not i.has("mara") and not n.actor_free:
		# Her face and the mending hand come forward through the inspection
		# opening, with only the outer stiles over her silhouette.
		n._mara()
		if rescue<.08:
			n._cut(794,225,448,18,3,77,SMOKE)
			n._cut(824,225,448,18,3,77,SMOKE)
			fit(n,1,806,239,DARK)
	if rescue<.08: stop(n,824,275)
	if rescue>=1: prop(n,2,3,800,302,SMOKE)
	if rescue<.1: fit(n,15,796,246,SMOKE)
	# Hatch is visually quiet until the marked tally has come back.
	door(n,7,893,302,raise,false,SMOKE if c.has("tally") else Color("51596c"))
	if raise<.54:
		fit(n,14,867,285-roundi(raise*12),DARK)
		if c.has("tally"):
			fit(n,8,893,273-roundi(raise*33))
			if i.knock>0: n._spark(891,276,Color("c4a278"),2)
	# Bar geometry behind the drawer. Keep the wedding ring still at his fingertips.
	opening(n,1,975,302)
	if not i.last: place(n,"IRN",1,853,259,DARK)
	panel(n,1,975,302,swing)
	fit(n,10,990,294,SMOKE)
	if swing<.08:
		place(n,"IRN",7,965+roundi(16*bolt),303,SMOKE)
		if not c.has("keyring"): stop(n,959,274,3)
		else: fit(n,3,965,274)
		if i.action=="unlock" and i.phase<.43: n._spark(966,274,n.HONEY,1)
	if not quiet: grit(n,989,212,swing)
	n._cut(953,262,0,150,68,40)
	n._detail(963,303,536,17,43,14)
	if i.pull<.2: prop(n,1,4,982,289)
	if not quiet and n.patrol:
		# A cut of moving lamplight crosses grille and floor at different depths.
		var sweep := clampf((1432-n.lamp.x)/90.,0,1)
		var spread := maxf(0,1.-absf(sweep-.5)*2.)
		n._fire(Vector2(1011-roundi(sweep*118),266),104,.55*spread)
		n._fire(Vector2(991-roundi(sweep*204),303),69,.37*spread)
		for x in [801,818,851,865,909,965,978]:
			var amount := maxf(0.,1.-absf(x-1002+sweep*233)/27.)
			n._box(x,244,1,36,Color(1,.72,.34,.42*amount))


func east(n,i) -> void:
	if n.view.x+n.get_viewport_rect().size.x<1260: return
	place(n,"STN",4,1465,180,DARK)
	place(n,"STN",1,1465,124,DARK)
	place(n,"STN",1,1465,68,DARK)
	place(n,"STN",6,1529,209,DARK)
	place(n,"ARC",6,1465,143,SMOKE)
	place(n,"ARC",7,1558,202)
	place(n,"ARC",8,1558,146)
	place(n,"IRN",11,1476,226)
	place(n,"IRN",11,1521,226)
	place(n,"TIM",15,1404,265,SMOKE)
	place(n,"TIM",1,1404,281,SMOKE)
	place(n,"RIG",9,1496,201)
	place(n,"RIG",11,1329,297)
	prop(n,5,3,1326,305)
	prop(n,5,4,1450,186)
	place(n,"DEP",11,1387,273)
	place(n,"DEP",15,1384,311)
	place(n,"DEP",14,1384,317)
	place(n,"ARC",11,1384,302,SMOKE)
	# The office is beyond this landing. No portal until the bridge has seated.
	if i.bridge>.86:
		door(n,9,1445,302,smoothstep(.86,.995,i.bridge))
		fit(n,12,1467,268,SMOKE)
	else:
		place(n,"STN",8,1445,302,DARK)
		place(n,"IRN",4,1444,299,DARK)
	var travel := smoothstep(.42,.99,i.gate)
	n._chain(1499,94,117,true,roundi(95*travel))
	door(n,6,1500,302,travel,true)
	if travel<.02: stop(n,1511,274,7)
	if i.has("pass") and i.gate==0: n._spark(1511,273,n.GOLD,1)
	fit(n,11,1520,216-roundi(4*travel))
	if i.effects and not i.game.hud.prefs.values[4]: grit(n,1510,208,travel)
	# The clothes and retained blade are one existing transaction.
	var dressed := float(i.has("clothes"))
	if i.action=="locker": dressed = smoothstep(.02,.3,i.phase)
	opening(n,8,1541,302,false,SMOKE)
	prop(n,12,2,1541,296)
	if not i.has("clothes"): prop(n,12,1,1540,302)
	panel(n,8,1541,302,dressed)
	if dressed==0: prop(n,12,3,1540,286,SMOKE)
	var ready := smoothstep(.82,.998,i.bridge)
	door(n,16,1587,302,ready)
	if i.has("bridge"):
		n._fire(Vector2(1581,256),70,.47)
		place(n,"DEP",15,1581,319)
		prop(n,12,4,1596,299)
		prop(n,1,3,1575,302,SMOKE)
	else:
		fit(n,16,1589,270,DARK)
	place(n,"ARC",10,1585,302,WARM)

func hall(n,i) -> void:
	if n.view.x>1135: return
	var c = i.game.second
	if n.view.x<574:
		place(n,"TIM",1,592,757)
		place(n,"TIM",2,562,785,DARK)
		place(n,"TIM",2,621,785,DARK)
		place(n,"TIM",1,612,757)
		place(n,"TIM",16,576,827,DARK)
		place(n,"TIM",16,630,827,DARK)
		place(n,"TIM",5,608,822)
		place(n,"TIM",15,558,799)
		place(n,"STN",15,269,857,DARK)
		place(n,"STN",11,102,867,DARK)
		place(n,"IRN",9,98,929,DARK)
		place(n,"DEP",10,329,853)
		if i.has("ledger") and not i.has("wages"):
			n._fire(Vector2(96,901),36,.35)
			n._spark(102,901,n.GOLD,1)
		prop(n,3,3,288,920,SMOKE)
		door(n,4,391,920,float(i.has("cudgel")),true,SMOKE)
		prop(n,3,1,393,922)
		prop(n,3,2,500,923)
		place(n,"TIM",4,635,887,DARK)
		place(n,"IRN",14,617,928,SMOKE)
		place(n,"TIM",2,616,847,DARK)
		# One catch, two states. Leave the frayed strip visible under the bars.
		var unlocked := state("shortcut",c.has("shortcut"))
		door(n,7,208,920,unlocked,true,DARK)
		if unlocked<1:
			prop(n,3,4,208,920,SMOKE)
		if not c.has("stash"): n._cut(196,902,489,105,11,15)
		if not c.has("sluice"):
			place(n,"ASH",11,208,926)
			fit(n,15,194,910)
		else:
			fit(n,15,194,892)
			place(n,"ASH",12,208,884,DARK)
			if not c.has("stash"): n._fire(Vector2(205,905),28,.55)
		n._chain(208,737,137,true)
		place(n,"RIG",4,208,894,SMOKE)
		place(n,"RIG",3,234,831)
		place(n,"RIG",3,234,887)
	if n.view.x<940:
		place(n,"ARC",1,781,790,DARK)
		place(n,"ARC",1,929,790,DARK)
		place(n,"ARC",3,855,739,SMOKE)
		place(n,"ARC",4,990,838,SMOKE)
		place(n,"ARC",2,977,837,DARK)
		place(n,"ARC",7,964,875,SMOKE)
		place(n,"ARC",7,1025,875,SMOKE)
		place(n,"ARC",5,749,909,DARK)
		place(n,"ARC",8,776,777,DARK)
		place(n,"ARC",8,933,777,DARK)
		place(n,"IRN",4,995,913)
		place(n,"IRN",6,966,899,DARK)
		door(n,3,995,920,i.shutter)
		fit(n,2,1018,892-roundi(67*i.shutter))
		fit(n,9,1026,841)
		n._chain(1026,802,86+roundi(24*i.shutter),true,roundi(-24*i.shutter))
		place(n,"RIG",14,1020,904+roundi(17*i.shutter))
		if i.shutter>.87 and n.patrol:
			n._fire(Vector2(994,876),37,.38)
			place(n,"DEP",10,990,903,WARM)
	if n.view.x+n.get_viewport_rect().size.x>1090:
		door(n,13,1150,920,i.bridge,true,SMOKE)
		place(n,"RIG",5,1148,816,SMOKE)
		n._chain(1148,701,112,true,int(i.bridge*23))

func checkpoint(n,i) -> void:
	if n.view.x+n.get_viewport_rect().size.x<1165: return
	for x in [1253,1785]:
		place(n,"STN",9,x+67,920,DARK)
		place(n,"IRN",15,x-66,923,DARK)
		place(n,"IRN",14,x+47,922)
		prop(n,1,3,x-41,923,SMOKE)
		prop(n,4,4,x+7,878,SMOKE)
	place(n,"STN",16,1732,860,DARK)
	prop(n,4,2,1692,872,SMOKE)
	prop(n,4,3,1771,824,SMOKE)
	place(n,"IRN",8,1287,921)
	place(n,"IRN",8,1846,921)
	door(n,5,1940,920,float(i.has("pass")))
	if not i.has("pass"):
		stop(n,1931,892,7)
		if i.has("dead") and not (i.action=="pass" and i.phase>=i.phase_total*.54):
			n._fire(i.pass_pos-Vector2(0,10),30,.48)
			n._cut(i.pass_pos.x-5,900,509,105,11,16)
			n._spark(i.pass_pos.x,904,n.HONEY,2 if sin(n.t*4)>.81 else 1)
