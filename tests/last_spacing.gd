extends "res://tests/last_route.gd"
# Independent rehearsals at the open wicket. Never inject a hit.
func exercise(id: String,timing: int,kind: String,edge_tick: int,mirror:=false,gap:=33.0) -> void:
	release()
	g.enter("intake","lot47")
	g.fx.geometry = id in ["regions","bounds"]
	p.art.debug = g.fx.geometry
	p.rest()
	dir = g.intake.last
	foe = dir.guard
	var sign_x := -1 if mirror else 1
	foe.play_at(857,sign_x,"wait",0.0)
	p.place(Vector2(857+sign_x*gap,301.85))
	p.invulnerable = 0
	p.facing = -sign_x
	g._track(0,true)
	await wait_ticks(5)
	foe.release_age = timing
	foe.begin_state("tell")
	foe.play_at(857,sign_x,"strike",0)
	var hurt := -1
	var cancel_tick := -1
	var landed := -1
	var press := -1
	var block := -1
	var dodge := false
	var last_hp: int = p.health
	var accepted := -1
	var consume := 0
	var strike := false
	for tick in range(1,110):
		var fire := tick==edge_tick
		if fire: press = tick
		set_button("attack",fire and kind=="punch")
		set_button("roll",fire and kind=="roll")
		set_button("power",fire and kind=="charge" or kind=="charge" and tick>edge_tick and tick<60)
		if kind=="roll" and tick>=edge_tick+22 and tick<edge_tick+54:
			var dx: float = foe.position.x-p.position.x
			set_button("move_left",dx<0 and absf(dx)>26)
			set_button("move_right",dx>0 and absf(dx)>26)
			set_button("stride",absf(dx)>43)
			if absf(dx)<53 and accepted<0:
				accepted = tick
				set_button("attack",true)
		await physics_frame
		if p.swing_time>0: strike=true
		if p.crossed: dodge=true
		if foe.state=="consider" and block<0: block=tick
		if foe.resolution=="interrupted" and cancel_tick<0: cancel_tick=tick
		if tick==12: slate(id+"_elbow")
		if tick==21: slate(id+"_release")
		if tick==29: slate(id+"_danger")
		if p.health<last_hp and hurt<0:
			hurt = tick
			slate(id+"_hit")
		if p.health<last_hp: consume+=1
		last_hp=p.health
		if foe.hp<40 and landed<0:
			landed=tick
			slate(id+"_land")
		if landed>=0 and tick==landed+7: slate(id+"_settle")
		if tick>=75: break
		if kind=="punch" and edge_tick==12 and tick==timing+18: break
	release()
	print("WINDOW ",id," cue 0 release ",timing," active [",timing+6,",",timing+13,") pressed ",press," touch ",hurt," dealt ",landed," first_choice ",block," through ",dodge," counter_edge ",accepted," hp ",p.health,"/",foe.hp," guard ",foe.state," stamina ",p.stamina)
	if kind=="punch" and edge_tick==12:
		check(landed>12 and landed<timing+6 and hurt<0 and cancel_tick==landed,"early clean interruption "+id)
	elif kind=="roll":
		check(hurt<0 and dodge and landed>0 and landed<=timing+43 and p.form=="counter","cross, turn and counter "+id)
	elif kind=="charge":
		check(hurt>0 and p.charge==0 and not strike and p.queued=="" and foe.hp==40,"no released or queued attack after interruption")
	elif kind=="miss":
		check(hurt<0 and landed<0 and p.health==100 and block==timing+43,"miss without hit stop")
	else:
		check(hurt>=timing+6 and hurt<timing+13 and consume==1 and p.health==82 and foe.hp==40,"one accepted hit and no stale strike "+id)
	await wait_ticks(4)

func run() -> void:
	flags = OS.get_cmdline_user_args()
	assert("--trial" in flags and "--intake" in flags)
	film = "--film" in flags
	if film: RenderingServer.frame_post_draw.connect(expose)
	for key in flags:
		if key.begins_with("--prefix="): stream = key.get_slice("=",1)
	await new_campaign()
	await follow_intro(16)
	g.settings[0]=false
	g.settings[1]=false
	g.sound.muted.Master=true
	await exercise("early",21,"punch",12)
	await exercise("late",21,"punch",28)
	await exercise("paid",21,"punch",24)
	await exercise("roll",21,"roll",20)
	await exercise("charge",21,"charge",14)
	await exercise("short",21,"miss",0,false,64)
	await exercise("other_side",21,"punch",12,true)
	for offset in [17,21,25]:
		await exercise("stationary"+str(offset),offset,"wait",0)
		await exercise("dodge"+str(offset),offset,"roll",offset-1,true)
	g.fx.geometry=true
	p.art.debug=true
	await exercise("regions",21,"punch",12)
	await exercise("bounds",21,"wait",0)
	await finish()
