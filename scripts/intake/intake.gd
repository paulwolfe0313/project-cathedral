extends Node2D
# One room, one fixed clock. Only completed transactions enter Chronicle.
const Watch = preload("watchman.gd")
const Words = preload("voices.gd")
const Wing = preload("wing.gd")
const PLACES := {
	"wages":Vector2(99,920),"ring":Vector2(967,302),"keys":Vector2(969,302),"mara":Vector2(811,302),"tally":Vector2(709,302),
	"trough":Vector2(277,920),"cudgel":Vector2(395,920),"vial":Vector2(500,920),
	"post":Vector2(620,920),"witness":Vector2(855,920),"shutter":Vector2(1000,920),
	"grille":Vector2(1150,920),"relief":Vector2(1496,920),"desk":Vector2(1792,920),"east":Vector2(1940,920),
	"gate":Vector2(1500,302),"winch":Vector2(1325,302),"locker":Vector2(1540,302),
	"nave":Vector2(1590,302),"arch":Vector2(1395,302),"socket":Vector2(995,302)
}
const CUES := {
	"lock":["lock",1.04,1],"tally":["wood",1.19,-3],"watch_step":["iron",.91,-4],
	"watch_alert":["sentinel_warn",.92,0],"watch_swing":["mace",1.16,0],
	"watch_miss":["wood",.77,0],"watch_fall":["sentinel_death",.94,-1],
	"knock":["wood",.79,6],"answer":["wood",.75,5],"rim":["ring",1.29,-2],
	"palm":["leather",.74,2],"bead":["metal",1.34,-4],"vent":["shutter",.82,-2],"counterweight":["crash",.71,-4]
}
var last
var game
var p
var watch
var wing
var grating := Node2D.new()
var words = Words.new()
var clock := 0.0
var count := 0.0
var shift := 0.
var slack := 0.
var pull := 0.
var door := 0.0
var gate := 0.0
var shutter := 0.0
var bridge := 0.0
var water := 0.0
var binding := 0.0
var glow := 0.0
var cloth := 0.0
var post := 0.0
var knock := 0.0
var tally := false
var effects := true
var pass_pos := Vector2(1460,920)
var mara_pos := Vector2(811,302)
var mara_face := 1
var mara_walk := false
var waypoints: Array[Vector2] = []
var barriers := {}
var action := ""
var phase := 0.0
var phase_total := 0.0
var impact := false
var step_time := 0.0
var origin := Vector2.ZERO
var aim := Vector2.ZERO
var sound_phase := -1.0
var message_timer := 0.0
var old_sector := 0

func has(id: String) -> bool:
	return game.flags.has("intake."+id)

func remember(id: String) -> void:
	game.flags["intake."+id] = true

func mount(g) -> void:
	game = g
	p = g.hero
	if game.flags.has("last.revision"):
		last = preload("res://scripts/last/collection.gd").new()
		add_child(last)
	words.install(self)
	if game.second.has("drawer") or (not last and has("keys")):
		shift = 1
		slack = 1
		pull = 1
	door = float(has("keys"))
	shutter = float(has("mara"))
	gate = float(has("gate"))
	bridge = float(has("bridge"))
	# A rescue resumes with Mara already safe, even if the walk was interrupted.
	if has("mara"):
		mara_pos = Vector2(982,920)
		mara_face = -1
		remember("shutter")
	if not last and not has("keys"):
		block("back",861,302)
		block("bolt",975,302)
	if not has("bridge"):
		block("socket",1002,302)
		block("edge",1298,302)
	else: deck()
	if not has("gate"): block("gate",1500,302)
	if not has("pass"): block("east",1940,920)
	if last: last.mount(self)
	if not has("dead") and (not last or has("service")): add_watch()
	wing = Wing.new()
	add_child(wing)
	wing.mount(self)
	add_child(grating)
	grating.z_index = 2
	grating.draw.connect(draw_drain)
	old_sector = int(game.survey.get("intake",0))

func add_watch() -> void:
	if watch or has("dead"): return
	watch = Watch.new()
	game.room.add_child(watch)
	watch.setup(game)
	game.foes.append(watch)

func block(id: String,x: int,y: int) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(8,210)
	shape.shape = rect
	body.add_child(shape)
	body.collision_layer = 32
	body.collision_mask = 0
	body.position = Vector2(x,y-103)
	body.set_meta("surface","metal")
	add_child(body)
	barriers[id] = body

func release(id: String) -> void:
	if barriers.has(id):
		barriers[id].queue_free()
		barriers.erase(id)

func deck() -> void:
	game.room._stone(Rect2(1000,302,300,52))
	release("edge")
	release("socket")

func frame(target: Vector2) -> Vector2:
	# On the landings, look past the player to the matching keystone.
	if last and p.position.x<1020 and p.position.y<390:
		var lock := smoothstep(699,802,p.position.x)
		target.x = lerpf(target.x,858.0,lock)
		target.y += lock*18
		return target
	if p.position.y<360:
		var amount := smoothstep(742,918,p.position.x)*(1.0-smoothstep(1410,1590,p.position.x))
		var across := 1108.0
		if not has("keys") and watch:
			across += 62*smoothstep(1360,1460,watch.position.x)
		target.x = lerpf(target.x,across,amount)
		target.y += 29*amount
	elif p.position.y>820 and p.position.x>845 and p.position.x<1220 and shutter>0:
		target.x += 54*shutter
	return target

func location() -> String:
	var at: Vector2 = p.position
	if at.y<400: return "Lot 47  ·  West cells" if at.x<1100 else "XLVII  ·  East landing"
	if at.y<835: return "The service stair"
	return "Linen Hall" if at.x<1080 else "Counting gallery"

func cue(key: String,at: Vector2) -> void:
	var row: Array = CUES.get(key,[key,1.0,0])
	var shift := at - Vector2(p.position)
	var remote := shift.length()>350
	# Keep iron audible across the well without positioning it off the audio stage.
	var pos := Vector2(p.position)+shift.limit_length(275)
	game.sound.one(row[0],pos,float(row[2])-(5 if remote else 0),float(row[1]),.04)
	if key=="lock": words.caption("Two turns of a lock",1.3)
	if key=="watch_alert": words.caption("Keys stop rattling",.95)

func defeated() -> void:
	if has("dead"): return
	pass_pos = Vector2(clampf(watch.position.x,1155,1882),920)
	remember("dead")
	game.brass += 38
	game.save_now()
	game.say("The watchman’s pass   ·   +38 brass")
	words.dismiss()
	sound_phase = 0.0

func returned() -> void:
	glow = 1.0
	p.facing = 1
	p.play_intake("palm")
	game.say("Returned to the Witness Seal")
	cue("rim",p.position)

func danger() -> bool:
	return watch!=null and watch.hp>0 and watch.danger and p.position.x>1092 and p.position.y>805

func busy() -> bool:
	return action!="" or step_time>0 or p.intake_left>0

func near(at: Vector2) -> String:
	if busy(): return ""
	if has("dead") and not has("pass") and at.distance_to(pass_pos)<45: return "pass"
	var c = game.second
	if last and at.y<345 and at.x<1040:
		var focus: String = last.near(at)
		if focus!="normal": return focus
	if not last and not has("keys") and at.y<345:
		if at.x<906: return ""
		if c.has("keyring"): return "unlock"
		return "keys" if c.has("drawer") else "drawer"
	if last and at.y<344 and at.x<779 and not has("service"): return ""
	if at.y<344 and at.x<867 and at.x>779 and not has("mara") and c.has("proof") and not c.has("told"): return "confide"
	if at.y<335 and at.x>873 and at.x<918 and has("keys"):
		if has("bridge") and (c.has("tally") or c.has("hatch") or c.has("seen_hatch")): return "archive"
		return "patch"
	if not last and at.y<340 and at.x>=918 and at.x<951 and has("keys"): return "slip"
	if at.y<340 and absf(at.x-1446)<31 and has("bridge"): return "office"
	if at.y>902 and has("bridge"):
		if absf(at.x-1150)<39: return "cistern"
		if absf(at.x-751)<31 and c.has("stair"): return "ropewalk"
	if at.y>902 and absf(at.x-209)<31: return "shelf"
	var best := 40.0
	var choice := ""
	for key in PLACES:
		if last and key in ["keys","cudgel"]: continue
		var d := at.distance_to(PLACES[key])
		if key=="keys" and not has("keys"): d -= 23
		if key=="gate" and not has("gate") and d<=35: d -= 32
		if d>=best: continue
		match key:
			"keys":
				if has("keys"): continue
			"mara","socket":
				if not has("keys") or (key=="mara" and has("mara")): continue
			"vial","cudgel","gate":
				if has(key): continue
			"east":
				if has("pass"): continue
			"winch":
				if has("bridge"): continue
			"locker":
				if has("clothes"): continue
			"ring":
				if not has("keys") or (at.x>956 and not has("bridge")): continue
			"wages":
				if not has("ledger") or has("wages"): continue
			"grille","desk","relief":
				if danger(): continue
		best = d
		choice = key
	return choice

func prompt(id: String) -> String:
	match id:
		"search": return "Take baton and keys"
		"service": return "Turn the service key"
		"fragment": return "Free the wedged drawer"
		"drawer": return "Pull the ration drawer"
		"unlock": return "Turn the key in the bolt"
		"keys": return "Take Edrin’s keys"
		"patch": return "Examine the mismatched bricks"
		"slip": return "Unfold the corner of the slip"
		"confide": return "Show Mara the dawn print"
		"archive": return "Enter the Count Room" if game.second.has("hatch") else "Fit XLVII to the hatch" if game.second.has("tally") else "Inspection hatch   ·   XLVII"
		"office": return "Ascend to the Receiving Office"
		"cistern": return "Down to the Bell Foundry"
		"ropewalk": return "Service stair   ·   To the Weigh Yard"
		"shelf":
			if not game.second.has("sluice"): return "Look through the dust screen"
			if not game.second.has("stash"): return "Unwrap the dry shelf purse"
			return "Crawl down to the foundry" if game.second.has("shortcut") else "Unlatch the maintenance grille"
		"witness": return "Rest at the Witness Seal" if has("bound") else "Leave your mark"
		"nave": return "Service passage   ·   Hollow Nave" if has("bridge") else "Service passage   ·   Bridge raised"
		"shutter": return "Speak to Mara" if has("shutter") else "Look through the slats"
		"wages": return "Lift the loose iron cover"
		"ring": return "Look at Edrin’s hand"
		"relief": return "Trace the work gangs’ marks"
		"socket": return "Inspect the bridge" if has("bridge") else "Examine the empty socket"
		"east": return "East stair   ·   Watchman’s pass"
	return {"keys":"Reach for Edrin’s keys","mara":"Unlock Mara’s cell","tally":"Read the relief",
		"trough":"Close the dust vent" if has("drawn") else "Open the dust vent","cudgel":"Take the Warden’s Cudgel","vial":"Take the Amber Vial",
		"post":"Practice   ·   Short & heavy blows","grille":"Listen at the grille","desk":"Read the count",
		"pass":"Take the watchman’s pass","gate":"Unlock the east gate","winch":"Lower the return bridge",
		"locker":"Open the effects locker","arch":"Examine XLVII"}.get(id,"")

func handle() -> bool:
	if busy(): return true
	return words.handle()

func begin(id: String,duration: float,pose: String="",target:=0.0) -> void:
	words.dismiss()
	action = id
	phase_total = duration
	phase = 0
	p.clear_intent()
	if pose!="":
		p.facing = -1 if id in ["mara","gate"] else 1 if id in ["witness","rest"] or p.position.x<=target else -1
		p.play_intake(pose)

func use(id: String) -> void:
	if busy() or not p.is_on_floor() or danger(): return
	if last:
		if id in ["drawer","unlock","keys","cudgel"]: return
		if id in ["search","service","fragment"]:
			last.use(id)
			return
		if not has("keys"): return
	match id:
		"drawer":
			if has("keys") or game.second.has("drawer"): return
			begin("drawer",1.2,"pull",970)
		"keys":
			if not game.second.has("drawer") or game.second.has("keyring"): return
			begin("keys",.81,"keys",969)
		"unlock":
			if not game.second.has("keyring") or has("keys"): return
			begin("unlock",.65,"unlock",970)
		"slip":
			var known: bool = game.second.has("rubbing") or game.second.has("noticed") or game.second.has("proof")
			game.second.remember("slip")
			game.second.sound("paper")
			words.read("slip_back" if known else "slip")
			game.save_now()
		"patch","archive":
			if game.second.has("hatch"): game.second.go("archive")
			elif game.second.has("tally"): game.second.earn("hatch","lock","The inspection hatch opens")
			else:
				game.second.remember("seen_hatch")
				words.read("patch")
				game.save_now()
		"confide","shutter":
			if game.second.has("proof") and not game.second.has("told"):
				game.second.remember("told")
				words.read("confide")
				game.save_now()
			else: words.read("shutter")
		"office","ropewalk","cistern":
			if has("bridge") and (id!="ropewalk" or game.second.has("stair")): game.second.go(id)
		"shelf":
			if not game.second.has("sluice"): words.read("shelf")
			elif not game.second.has("stash"):
				game.brass += 16
				game.second.earn("stash","coin","Linen shelf   ·   16 brass")
			elif not game.second.has("shortcut"): game.second.earn("shortcut","lock","Maintenance grille unlatched")
			else: game.second.go("cistern","shortcut")
		"mara","gate":
			if has(id): return
			if id=="gate" and not has("pass"): return
			begin(id,.67,"unlock",PLACES[id].x)
		"cudgel","vial","locker","pass","wages":
			if id=="pass" and (not has("dead") or has("pass")): return
			begin(id,.53,"take",pass_pos.x if id=="pass" else PLACES[id].x)
		"witness":
			if has("bound"):
				game.mode = "pause"
				game.hud.arm("witness","Rest? Refill health, stamina and owned draughts.")
			else: begin(id,1.05,"palm",855)
		"winch":
			if has("gate") and not has("bridge"):
				begin(id,2.7,"unlock",1325)
				cue("chain",p.position)
		"east": game.say("Take the watchman’s pass")
		_:
			if id=="trough":
				if has("drawn"): game.flags.erase("intake.drawn")
				else: remember("drawn")
				cue("vent",p.position)
				game.save_now()
			if id=="desk" and not has("ledger"):
				remember("ledger")
				game.save_now()
			words.read(id)

func rest() -> void:
	game.mode = "play"
	begin("rest",.59,"take",855)

func finish() -> void:
	var id := action
	action = ""
	if last: last.commit(id)
	match id:
		"drawer":
			game.second.remember("drawer")
			words.read("first")
		"keys":
			game.second.remember("keyring")
		"unlock":
			cue("chain",p.position)
			release("back")
			release("bolt")
			remember("keys")
			words.caption("The bolt slides free   ·   West stair to the left",3)
			if watch: watch.noise(Vector2(975,302))
		"mara":
			remember("mara")
			words.read("late" if has("bridge") else "freed")
			waypoints.append(Vector2(679,302))
			for n in range(1,13): waypoints.append(Vector2(681-45*n,roundi(302+51.5*n)))
			waypoints.append(Vector2(982,920))
		"gate":
			cue("lock",p.position)
			remember("gate")
			release("gate")
		"cudgel":
			remember("cudgel")
			game.award("cudgel")
			game.gear.weapon = "cudgel"
			game.Gear.apply_build(game)
		"vial":
			remember("vial")
			p.flask_capacity = 2
			p.flasks = 2
			game.say("Amber Vial   ·   Two draughts")
			cue("cork",p.position)
		"locker":
			remember("clothes")
			game.award("blade")
			game.say("Travel clothes worn   ·   Blade packed")
		"wages":
			if not has("wages") and has("ledger"):
				remember("wages")
				game.brass += 7
				cue("coin",p.position)
				game.say("Seven brass   ·   Under the iron cover")
				words.read("wages")
		"pass":
			remember("pass")
			release("east")
			game.say("Pass taken   ·   East stair open")
			cue("lock",p.position)
		"winch":
			remember("bridge")
			deck()
			game.approach.plan(game)
			words.caption("The bridge seats   ·   Hollow Nave to the east",3.8)
		"witness","rest":
			remember("bound")
			game.bound = "witness"
			game.fallen.clear()
			p.rest()
			glow = 1
			binding = 0
			game.say("Witness Seal bound   ·   Return here on death" if id=="witness" else "Rested at the Witness Seal")
			message_timer = 5.2
			if id=="rest": game.book(1,true)
	game.save_now()

func animate(dt: float) -> void:
	var before := phase
	phase += dt
	var t := minf(1,phase/phase_total)
	if last: last.animate(action,t,before)
	match action:
		"drawer":
			p.position.x = move_toward(p.position.x,939,166*dt)
			pull = smoothstep(.31,.83,t)
			if before<.38 and phase>=.38: game.second.sound("drawer",p.position)
			if before<.63 and phase>=.63: game.second.sound("cord",p.position)
			if before<1.0 and phase>=1.0: game.second.sound("keys",p.position)
		"keys":
			p.position.x = move_toward(p.position.x,929,125*dt)
			if before<.45 and phase>=.45: cue("chain",p.position)
		"unlock":
			p.position.x = move_toward(p.position.x,939,125*dt)
			door = .57+.43*t
			if before<.13 and phase>=.13: game.sound.one("metal",p.position,-7,1.26)
			if before<.29 and phase>=.29: cue("lock",p.position)
		"cudgel","vial","locker","wages":
			var x: float = PLACES[action].x-21*p.facing
			if action=="locker": x = maxf(1513,x)
			p.position.x = move_toward(p.position.x,x,126*dt)
		"gate","mara":
			if action=="gate": gate = t
			p.position.x = move_toward(p.position.x,1526 if action=="gate" else 837,218*dt)
			if before<.32 and phase>=.32: cue("gate",p.position)
		"witness","rest":
			binding = t
			p.position.x = move_toward(p.position.x,830,159*dt)
			if before<.24 and phase>=.24: cue("palm",p.position)
			if before<.46 and phase>=.46: cue("rim",p.position)
			if before<.74 and phase>=.74: game.sound.one("bell",p.position,-9,.64)
		"winch":
			bridge = t
			if before<.48 and phase>=.48: cue("gear",p.position)
			if before<1.43 and phase>=1.43: cue("chain",p.position)
			if before<2.43 and phase>=2.43: cue("counterweight",p.position)
	if t>=1: finish()

# The service stair is a flight of one-way landings. North/south traverses one
# tread at a time. Jump and ordinary movement still work on every landing.
func stair(dir: float,jump: bool,dt: float) -> bool:
	if step_time<=0:
		if absf(dir)<.55 or jump or not p.is_on_floor() or busy(): return false
		var at: Vector2 = p.position
		var n := roundi((at.y-302)/51.5)
		var next := n+int(signf(dir))
		if next<0 or next>12: return false
		var east := at.x>1120
		var tread := 1587+45*n if east else 682-45*n
		if absf(at.x-tread)>(55 if n in [0,12] else 35) or absf(at.y-302-n*51.5)>2: return false
		if n==12 and east and not has("pass"): return false
		origin = at
		aim = Vector2(1587+45*next if east else 682-45*next,roundi(302+51.5*next)-.2)
		step_time = .34
		p.facing = 1 if aim.x>at.x else -1
		p.clear_intent()
	step_time = maxf(0,step_time-dt)
	var t := 1.0-step_time/.34
	p.position = origin.lerp(aim,t)-Vector2(0,3*sin(PI*t))
	p.velocity = Vector2.ZERO
	if step_time==0: p.move_and_collide(Vector2(0,.3))
	return true

func on_floor_beat() -> void:
	if p.position.y>835 and p.position.x>980 and watch and not has("dead") and absf(p.velocity.x)>100:
		watch.noise(p.position)

func draw_drain() -> void:
	# An iron cover beyond the last stair. The seam catches brass after the clue.
	grating.draw_rect(Rect2(78,916,42,6),Color("10121c"))
	for x in range(81,118,4):
		grating.draw_rect(Rect2(x,917,2,4),Color("53505a"))
	if has("ledger") and not has("wages"):
		var pulse := .45+.42*sin(clock*3.1)
		grating.draw_rect(Rect2(97,917,4,2),Color(1,.7,.24,pulse))
		grating.draw_rect(Rect2(99,915,1,5),Color(1,.9,.55,pulse))

func practice(dt: float) -> void:
	post = move_toward(post,0,dt*2.4)
	cloth = move_toward(cloth,0,dt*1.6)
	if not p.active_contact(): impact = false
	if absf(p.position.y-920)>85: return
	if not impact and p.active_contact() and p.blade_touches(Rect2(611,871,18,49),p.blade()):
		post = 1 if p.heavy else .53
		impact = true
		cue("wood",Vector2(620,897))
		game.freeze = .06 if p.heavy else .025
		words.learn("heavy" if p.heavy else "light")
	if absf(p.position.x-690)<25 and p.rolling>0:
		if cloth<=.01: cue("canvas",p.position)
		cloth = 1
		words.learn("roll")

func _physics_process(dt: float) -> void:
	if not game.playing(): return
	clock += dt
	if last: last.refresh()
	if not last and shift<1.0 and (clock>6.4 or p.position.x>933 or action=="drawer" or shift>0):
		if shift==0: cue("gear",Vector2(973,207))
		shift = minf(1.,shift+dt*(3.6 if action=="drawer" else 1.15))
		if shift==1:
			game.second.sound("slack",p.position)
			words.caption("The chain catches",1.15)
	if not last and shift>.45 and slack<1:
		slack = minf(1.,slack+dt*(5.5 if action=="drawer" else 2.))
		if slack==1 and not busy() and not has("keys"): words.read("now")
	if has("bridge") and not game.second.has("knocks") and p.position.y<330 and p.position.x<1170:
		sound_phase = .01
		game.second.remember("knocks")
		game.save_now()
	effects = not game.clean_view
	glow = move_toward(glow,0,dt*.65)
	message_timer = maxf(0,message_timer-dt)
	if action!="": animate(dt)
	if has("ledger"): grating.queue_redraw()
	practice(dt)
	var prev := count
	count = fposmod(clock,30)
	if prev<.8 and count>=.8 and (not last or has("service")): game.sound.one("bell",null,-8,.82)
	if prev<3 and count>=3 and (not last or has("service")):
		game.sound.one("gear",Vector2(673,880),-8,.79)
		words.caption("The press turns under the floor",1.8)
	if prev<5.5 and count>=5.5: cue("canvas",Vector2(674,850))
	var surge := smoothstep(3,7,count)*(1-smoothstep(14,21,count))
	water = move_toward(water,surge*(.48 if has("drawn") else 1.0),dt*.54)
	if watch: tally = watch.tally
	if floori(clock/4.7)!=floori((clock-dt)/4.7): game.sound.one("chain",null,-11,.88)
	if not waypoints.is_empty() and (not last or has("service") or mara_pos.x>774):
		mara_walk = true
		var dest: Vector2 = waypoints.front()
		mara_face = 1 if dest.x>mara_pos.x else -1
		mara_pos = mara_pos.move_toward(dest,dt*119)
		if mara_pos==dest:
			waypoints.pop_front()
			if waypoints.is_empty():
				mara_face = -1
				mara_walk = false
				remember("shutter")
				game.save_now()
				cue("shutter",mara_pos)
	elif has("shutter"): shutter = move_toward(shutter,1,dt*.9)
	knock = move_toward(knock,0,dt*3.4)
	if sound_phase>0:
		for beat in [.24,.55,1.86,2.17]:
			if sound_phase<beat and sound_phase+dt>=beat:
				knock = 1
				cue("knock" if beat<1 else "answer",Vector2(1326 if beat<1 else 1002,302))
				words.caption("Two knocks from the wing" if beat<1 else "Two more behind the sealed grille",1.3)
		sound_phase += dt
		if sound_phase>3: sound_phase = -1
	words.update(dt)
	var survey := int(game.survey.get("intake",0))
	if survey!=old_sector and not danger() and not busy():
		old_sector = survey
		game.save_now()
