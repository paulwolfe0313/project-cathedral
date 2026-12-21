extends "res://tests/demo_harness.gd"
# No movement or inputs once the collection is dismissed.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var opts := OS.get_cmdline_user_args()
	if not ("--trial" in opts and "--intake" in opts):
		quit(2)
		return
	g = DEMO.instantiate()
	g.save_path = ""
	root.add_child(g)
	p = g.hero
	await wait_ticks(9)
	check(g.save_path=="" and g.hud.prefs.path=="","no-save")
	await tap("accept")
	await wait_ticks(12)
	check(g.mode=="collection","collect")
	await tap("hush")
	await wait_ticks(3)
	check(g.mode=="play" and g.intake.last!=null and not g.intake.has("keys"),"play")
	var loss := 0
	var hp: int = p.health
	var cue := -1
	var events := 0
	var first := -1
	var when := -1
	for t in 1250:
		var actor = g.intake.last.guard
		if actor.state=="tell" and actor.age==0: cue=t
		if p.health<hp:
			if first<0: first=t
			check(cue>=0 and t-cue in range(27,34) and t-when>51,"one hit per visible attack outside protection")
			print("IDLE hit ",t," from cue ",t-cue," at ",absf(p.position.x-actor.position.x)," hp ",p.health)
			hp=p.health
			when=t
			events+=1
		if g.mode=="dead":
			loss=t
			break
		await physics_frame
	check(first>180 and events==6 and loss>0,"time to read, six mistakes, real loss")
	await wait_ticks(78)
	check(g.mode=="play" and p.health==100 and g.intake.last.guard.hp==40 and g.intake.has("wicket") and not g.intake.has("keys"),"retry without grants")
	await finish()
