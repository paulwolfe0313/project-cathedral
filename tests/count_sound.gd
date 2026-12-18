extends "res://tests/demo_harness.gd"
# Timed rehearsal on the normal decks. No remote calls or generated audio.
func _initialize() -> void:
	run.call_deferred()

func decks() -> int:
	var n := 0
	for d in g.orchestra.decks:
		if d.player.playing: n += 1
	return n

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--trial" in args and "--intake" in args and "--count=yard" in args)
	await start()
	var c = g.second
	var bus = g.sound
	var lib = bus.library
	for id in c.Cues.SPOTS:
		var key: String = id if lib.available(id) else c.Cues.SPOTS[id][0]
		var clip: AudioStream = lib.select(key)
		check(clip!=null and clip.get_length()>0,id+" via "+key)
	var zero: int = c.logs[0][1]
	var at := {}
	while c.intro and Engine.get_physics_frames()<zero+1100: await physics_frame
	for row in c.cue_log:
		print("SOUND ",row[0]," frame ",row[1]-zero," as ",row[2]," started ",row[3])
		if row[3] and not at.has(row[0]): at[row[0]] = row[1]-zero
	check(at.has("ratchet") and at.has("weight_hit") and absi(at.get("weight_hit",0)-at.get("ratchet",0)-54)<=1,"test shoe from latch to impact")
	check(at.has("keys") and at.has("ledger") and at.has("brake"),"ceremony sounds started")
	check(p.health==p.max_hp and g.playing() and c.has("introduced"),"no hazard during demonstration")
	await wait_ticks(7)
	check(g.orchestra.target.ends_with("#1") and decks()==1,"one first-phase deck")
	await wait_ticks(82)
	var cast := false
	for row in c.cue_log:
		if row[0]=="brass_throw" and row[3]: cast = true
	check(cast and p.health<p.max_hp,"audible throw and stationary hit")
	c.rusk.receive(176,.1)
	await wait_ticks(195)
	check(c.rusk.phase==2 and g.orchestra.target.ends_with("#2") and decks()==1,"single second-phase deck after fade")
	c.rusk.receive(500,.1)
	await wait_ticks(169)
	print("At rest ",g.orchestra.target," decks ",decks()," reply ",c.has("final_knocks"))
	check(g.orchestra.target=="" and decks()==0 and c.has("final_knocks"),"quiet after the stamp")
	check(g.save_path=="" and g.hud.prefs.path=="","isolated audio rehearsal")
	await finish()
