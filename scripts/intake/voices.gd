extends RefCounted
const Records = preload("res://scripts/count/records.gd")

# Short conversations never suspend combat. The speaker pointer follows a world anchor.
const LINES := {
	"collect0":["Masked Man","How many are left on my list?"],
	"collect1":["Guard","One, sir. Forty-seven."],
	"collect2":["Masked Man","Bring me the last prisoner."],
	"collect3":["Masked Man","I need him alive for the experiment."],
	"collect4":["Guard","Forty-seven. On your feet."],
	"collect5":["Guard","Come out. Hands where I can see them."],
	"fragment":["Torn transfer","XLVII. Lowered at first bell in a cage sealed by Rusk.","Then who was in the cage? I’m still here."],
	"visitor":["The checkpoint desk","The only tag left is stamped XLVII.","The landing is open. The ward still sees a number."],
	"wait":["Mara","Wait for the slack."],
	"now":["Mara","Now. Pull."],
	"late":["Mara","You came the long way for one lock.","Meet me by the linen shutter."],
	"confide":["Mara","I heard a man in that cage.","He kept asking them to call him by his name."],
	"patch":["Lot 47","A hatch behind the patch. Three grooves. XLVII.","Someone knocked from here."],
	"slip":["Torn transfer","XLVII   ·   Lowered at first bell.","First bell? I was asleep right here."],
	"slip_back":["Torn transfer","XLVII   ·   Lowered at first bell.","The missing corner. The ink matches."],
	"shelf":["Lot 47","A strip of linen. Behind the screen.","The lifting chain runs down to the foundry."],
	"first":["Mara","Take his keys. Leave him his ring."],
	"freed":["Mara","Wait for the second clack. He tries each lock twice.","I’ll take the service stair. Watch the shutter."],
	"mark":["Mara","Palm down. Let it remember you."],
	"tally":["The mason’s lintel","On the lintel, in gold   /   His wall kept us alive.",
		"Below it, each gang cut its days in the bearing stones.","A thumb has worn the last stroke smooth."],
	"trough":["Lot 47","The ink goes right through my cuff.","Forty-seven. They left just enough of me to work."],
	"shutter":["Mara","He starts beneath the cracked arch. Count two turns.","When the light goes under his arm, mind your head.","My brother laid those stones. We slept safe behind them."],
	"slats":["Through the slats","A patch of lantern light moves across the worn stone.","Two turns. A pause. Two more."],
	"grille":["Sealed grille","A draught, and the smell of hot iron.","Below   /   Bell Foundry. The bridge chain runs down here."],
	"ring":["Lot 47","His fourth finger is pale beneath the band.","He tied it twice. The same knot as his belt.","Mara was watching me the whole time."],
	"relief":["The wall of Veyr","Odran holds his cloak over the people of the city.","My father used to point out where he sheltered.","Here, below the hem, the strokes run in fives.","The fifth goes deep. I can fit a whole nail in it."],
	"desk":["The count","I know every hand on this page. Not one of our names.","Under the charges for thread, a line in a different ink.","‘Seven brass for the west gang. Under the iron cover.’","‘Past the last press step. They never look there.’"],
	"wages":["Lot 47","Seven coins wrapped in a piece of shirt.","A print in chalk on the inside fold. Small as a child’s."],
	"socket":["Lot 47","The stone is bright where a bridge used to bite.","The winding handle is across the shaft."],
	"arch":["XLVII","The crack runs through the number, straight into the chain bed.","Above   /   Weigh Yard. Follow the drum above the office."],
	"post":["Worn oak","Old wrist marks run low across the post.","The cloth hangs just high enough to roll beneath it."]
}
var i
var g
var p
var speech := ""
var sequence := 1
var left := 0.0
var last := ""
var source := Vector2.ZERO
var note := ""
var note_time := 0.0
var changed := false
var hint := ""
var elapsed := 0.0
var advanced := false

func install(place) -> void:
	i = place
	g = i.game
	p = g.hero
	# Local recall never invents a conversation from checkpoint or rescue flags.
	for flag in g.flags:
		if str(flag).begins_with("count.heard."):
			var id := str(flag).get_slice(".",2)
			if LINES.has(id): last = id

func read(id: String) -> void:
	if id=="shutter" and not i.has("shutter"): id = "slats"
	if not LINES.has(id) or i.danger(): return
	speech = id
	g.second.remember("heard."+id+".1")
	source = p.position
	last = id
	sequence = 1
	left = 8.0 if g.second.slow else 5.7
	g.sound.duck = .32

func caption(s: String,duration: float) -> void:
	note = s
	note_time = duration

func dismiss() -> void:
	speech = ""
	left = 0

func handle() -> bool:
	if i.danger(): return false
	# A live direction can be sampled a physics tick before just_pressed.
	# Reserve it immediately, then turn the caption page on the edge below.
	if i.last and g.use_pad:
		if speech!="" and Input.is_action_pressed("hush") and Input.is_action_pressed("move_left"):
			p.caption_press = "hush"
		elif last!="" and Input.is_action_pressed("recall") and Input.is_action_pressed("move_right"):
			p.caption_press = "recall"
	if Input.is_action_just_pressed("hush"):
		dismiss()
		return true
	if Input.is_action_just_pressed("recall") and last!="":
		if i.last and last.begins_with("collect"):
			var n := last.right(1).to_int()
			if speech.begins_with("collect"):
				n -= 1
				if n<0: n = i.last.order
			if n>=0 and g.second.has("heard.collect"+str(n)+".1"): read("collect"+str(n))
		else: read(last)
		return true
	if speech!="" and (Input.is_action_just_pressed("accept") or (Input.is_action_just_pressed("use") and i.near(p.position)=="")):
		p.block_input_tick()
		next()
		return true
	return false

func next() -> void:
	sequence += 1
	if sequence>=LINES[speech].size(): dismiss()
	else:
		left = 8.0 if g.second.slow else 5.7
		g.second.remember("heard."+speech+"."+str(sequence))

func learn(key: String) -> void:
	if not i.has("seen."+key):
		i.remember("seen."+key)
		changed = true

func known(key: String) -> bool:
	return i.has("seen."+key)

func device(key: String,pad: String) -> String:
	return pad if g.use_pad else key

func update(dt: float) -> void:
	note_time = maxf(0,note_time-dt)
	elapsed += dt
	if speech!="":
		left -= dt
		if i.danger() or p.position.distance_to(source)>165: dismiss()
		elif left<=0: next()
	if not i.last and i.shift==0 and elapsed>1.25 and not known("wait") and not i.busy():
		read("wait")
		learn("wait")
	if i.has("shutter") and not i.has("bound") and not known("mark") and p.position.distance_to(Vector2(855,920))<134 and not i.busy():
		read("mark")
		learn("mark")
	if absf(p.velocity.x)>25 and not i.has("keys"): learn("moved")
	if p.healing>0 and p.consumed: learn("drink")
	if p.crossed: learn("through")
	if p.rolling>0: learn("roll")
	if p.form=="counter" and not p.struck.is_empty(): learn("counter")
	if p.health<p.max_hp: learn("hurt")
	if changed and not i.danger() and not i.busy():
		changed = false
		g.save_now()
	hint = advice() if g.settings[2] else ""

func advice() -> String:
	var x: float = p.position.x
	var y: float = p.position.y
	if i.busy() or p.hurt>0: return ""
	if i.last and y<360 and x<1003:
		if not i.has("subdued"): return ""
		if not i.has("keys"): return "Find the keys on his belt."
		if not i.has("service"): return "West stair   ‹   The brass lock"
	if not i.has("keys") and y<360: return device("A / D","Left stick")+"   Move to the bars"
	if i.danger():
		if p.body_stop!="" and not known("through"): return device("Ctrl","B")+"   Roll past him when there’s room."
		if i.watch.state=="recover" and not known("counter"):
			return device("Left click","RB")+"   Turn and answer the miss."
		if i.watch.state=="tell" and not known("through"):
			return "Elbow in   ·   Quick check" if i.watch.move=="check" else "Boot planted   ·   Wait for the overhead"
		return ""
	if p.health<p.max_hp and p.flasks>0 and not known("drink"): return device("F","LT")+"   Drink in cover. Leave time to swallow."
	if y<348 and x>1480 and i.has("pass") and not i.has("gate"): return "The pass fits the gate to the left."
	if (y<900 and (x<700 or x>1570)) or (y>900 and (x<200 or x>2040)):
		return device("Hold W / S","Hold ↑ / ↓")+"   Take the service steps"
	if y<345 and x>860 and x<1000 and not i.has("bridge"): return "Service stair   ‹   past Mara’s door"
	if y<847: return ""
	if x>530 and x<705 and not known("heavy"): return device("Left / right click","RB / RT")+"   Try a short strike and a heavy blow."
	if x>=675 and x<800 and not known("roll"): return device("Ctrl","B")+"   Roll under the cloth."
	if x>1050 and x<1910 and i.has("dead") and not i.has("pass"): return "The pass glints in the counting gallery."
	if x>1080 and not i.has("dead") and not known("through"): return device("Ctrl","B")+"   Roll through only with room to land."
	return ""

func draw(h) -> void:
	var id: String = i.near(p.position)
	var prompt := ""
	if id!="" and not i.danger():
		prompt = Records.title(g,"use")+"     "+str(i.prompt(id))
		if id=="post": prompt = device("Left / right click","RB / RT")+"   Strike the post   ·   "+device("E","Y")+"   Inspect"

	var guidance := prompt if prompt!="" else hint
	if i.last and preload("res://scripts/last/letter.gd").duel(h,i.last):
		if speech!="": bubble(h)
		return
	if not i.last and not i.has("keys") and i.clock<4.0 and not i.busy() and p.position.y<360:
		h.heading("The Ninth Intake",320,85,18,h.IV)
		h.rule(320,93,156)
		h.text_at("VEYR   ·   YEAR 19 AFTER THE HOMECOMING",320,108,10,h.GOLD)
	if i.watch and i.watch.hp>0 and i.danger():
		h.box(237,301,166,5,h.BG)
		h.box(238,302,roundi(164.0*i.watch.hp/i.watch.maximum),3,Color("a4433e"))
		h.text_at("Royal watchman",320,297,11,h.IV)
	if speech!="" and not i.danger() and not i.busy():
		bubble(h)
	elif note_time>0 and not i.danger():
		h.text_at(note,320,302,11,h.GOLD)
	if i.message_timer>0 and not g.save_failed and p.position.distance_to(Vector2(855,920))<90:
		guidance = "Bound for this session   ·   Trial" if g.save_path.is_empty() else "Progress saved"
	if speech!="" or i.busy() or note_time>0 and id=="" or (not i.last and not i.has("keys") and i.clock<.78): return
	if guidance!="":
		h.panel(129,309,382,38,4)
		h.text_at(guidance,320,333,12,h.IV if prompt!="" else h.TEAL,0,353)
	elif speech=="" and last!="" and not i.danger() and g.settings[2] and not i.busy():
		h.text_at(Records.title(g,"recall")+"   Recall",618,338,10,h.FAINT,1)

func bubble(h) -> void:
	var row: Array = LINES[speech]
	var anchor: Vector2 = i.mara_pos if row[0]=="Mara" else source
	Records.bubble(h,row[0],row[sequence],anchor-Vector2(0,48),row[0]=="Mara" and not i.has("mara"))
