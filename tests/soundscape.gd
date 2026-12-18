extends "res://tests/demo_harness.gd"
const Library := preload("res://scripts/audio/library.gd")
const RoomStudio := preload("res://scenes/tests/environment_studio.tscn")
var events := {}
var step_errors := 0
var heal_tick := 0
var start_tick := 0

func _initialize() -> void:
	run.call_deferred()

func hear(event: String, _voice: Node) -> void:
	events[event] = events.get(event,0)+1
	if event=="heal": heal_tick = Engine.get_physics_frames()-start_tick
	if event in ["wood","wet","stone","water"] and not p.is_on_floor() and p.art.clip in ["walk","step","run"]:
		step_errors += 1

func media() -> void:
	var count := 0
	var missing := []
	var largest := 0.0
	for key in g.sound.library.entries:
		var data: Dictionary = g.sound.library.entries[key]
		for file in data.files:
			var target: String = "res://assets/audio/"+file
			count += 1
			if not ResourceLoader.exists(target):
				missing.append(target)
				continue
			var stream := load(target) as AudioStreamMP3
			if not stream:
				missing.append(target)
				continue
			var player := stream.instantiate_playback()
			player.start()
			var total := 0
			var peak := 0.0
			var frames := ceili(stream.get_length()*AudioServer.get_mix_rate())
			while total<frames:
				var chunk := player.mix_audio(1.0,mini(32768,frames-total))
				if chunk.is_empty(): break
				total += chunk.size()
				for j in range(0,chunk.size(),32):
					peak = maxf(peak,absf(chunk[j].x))
			player.stop()
			largest = maxf(peak,largest)
			# Compare decoded PCM with the request. Encoder priming and tail padding are per file.
			var seconds: float = total/AudioServer.get_mix_rate()
			if peak<.0005 or frames-total>AudioServer.get_mix_rate()*.065 or absf(seconds-float(data.get("seconds",stream.get_length())))>.065:
				missing.append([target,peak,total,frames])
	print("MEDIA ",count," invalid ",missing," max sampled raw ",largest)
	check(count==334 and missing.is_empty(),"all 334 MP3s imported, decode non-silent and match expected length")
	check(g.sound.library.select("missing")==null,"missing private audio does not break runtime")

func isolate(id: String,x: int) -> void:
	g.enter(id,g.District.ROOMS[id].marks.keys()[0])
	for f in g.foes:
		f.set_physics_process(false)
		f.queue_free()
	g.foes.clear()
	p.inspect_safe = true
	p.place(Vector2(x,g.room.ground-.25))
	p.rest()
	g._track(0,true)

func environment() -> void:
	isolate("market",482)
	var w = g.room.world
	await wait_ticks(32)
	check(w.shelter>.95 and w.sheltered(Vector2(460,477)) and not w.sheltered(Vector2(371,477)),"rain shelter and transition")
	var under: float = w.layers.rain.volume_db
	p.place(Vector2(345,479.75))
	await wait_ticks(51)
	check(w.shelter<.01 and w.layers.rain.volume_db>under+8,"open rain louder than under roof")
	check(w.material(Vector2(512,354))=="wood" and w.material(Vector2(741,480))=="water" and w.material(Vector2(405,480))=="wet","surface selection")
	var prev: float = w.clock
	w.set_profile("Clear")
	await wait_ticks(16)
	check(w.rain>0 and w.rain<.88 and w.clock>prev and not w.lamps.is_empty(),"animated lamps and gradual weather change")
	w.set_profile("Storm")
	w.calm = true
	w.next_storm = .01
	await wait_ticks(3)
	check(w.flash==0 and w.thunder>0,"reduced lightning retains distance delay")
	await key_frames("move_right",34)
	check(g.foley.steps>=2 and step_errors==0,"grounded foot contacts")
	check(not g.sound.voices.is_empty() and w.drops.size()==158,"bounded rain and voice pool")
	isolate("sump",1018)
	await wait_ticks(6)
	var deep: float = g.room.world.tide
	g.high = false
	await wait_ticks(64)
	check(g.room.world.tide<deep and g.room.world.planes.size()==1,"visual tide follows bell")
	for i in 34: g.room.world.ripple(p.position,1.5)
	check(g.room.world.waves.size()==18,"cap ripples")
	await wait_ticks(43)
	check(g.room.world.waves.is_empty(),"ripple lifetime")
	isolate("court",711)
	await wait_ticks(4)
	Input.action_press("grip")
	await wait_ticks(4)
	check(g.room.world.rope.held,"optional grip")
	Input.action_release("grip")
	await wait_ticks(7)
	check(not g.room.world.rope.held,"release rope")
	isolate("nave",659)
	await wait_ticks(5)
	p.health -= 30
	p.healing = p.drink_duration
	p.consumed = false
	start_tick = Engine.get_physics_frames()
	await wait_ticks(47)
	check(heal_tick>=41 and heal_tick<=43 and events.has("drink") and events.has("heal"),"healing cue at 700 ms")
	p._cancel()
	p.health -= 10
	p.healing = p.drink_duration
	p.consumed = false
	await wait_ticks(5)
	p._cancel()
	await wait_ticks(50)
	check(events.heal==1,"interrupt suppresses future vial beats")
	var path := "res://.godot/audio-review/prefs_test.cfg"
	var prefs = g.hud.prefs
	prefs.path = path
	prefs.adjust_advanced(2,-1)
	prefs.advanced.Weather = 0
	prefs.load_options()
	check(prefs.advanced.Weather==9,"independent bus level survives config round trip")
	prefs.path = ""
	var old: WeakRef = weakref(g.room.world)
	for i in 14:
		isolate("market" if i%2 else "nave",440)
		await wait_ticks(2)
	check(not old.get_ref() and g.sound.beds.size()==2 and g.sound.voices.size()==18,"room cleanup and bounded players")

func key_frames(action: String,n: int) -> void:
	Input.action_press(action)
	await wait_ticks(n)
	Input.action_release(action)

func contacts() -> void:
	isolate("market",469)
	await wait_ticks(8)
	var source: Vector2 = p.regions()[0].get_center()-Vector2(32,0)
	var kit: String = g.gear.armor
	g.gear.armor = "plate"
	p.inspect_safe = false
	p.invulnerable = 0
	g.sound.stop_spots()
	events.clear()
	var bolt := [source,Vector2(488,0),19,"arrow",1.0,false]
	var health: int = p.health
	g.fx.advance(bolt,.135)
	g.fx.advance(bolt,.135)
	check(p.health<health and events.get("ring",0)==1 and not events.has("pierce"),"single armored arrow contact through swept actor hit")
	g.sound.stop_spots()
	events.clear()
	g.fx.advance([source,Vector2(488,0),19,"arrow",1.0,false],.135)
	check(not events.has("ring") and not events.has("hurt"),"immunity suppresses false injury and impact")
	g.gear.armor = kit
	p.inspect_safe = true
	p.rest()
	for item in [["great","plate","ring","plate"],["knife","leather","tear","leather"],
			["blade","cloth","tear"],["blade","mail","ring"],["arrow","wood","stick"],
			["guardian","stone","blade_rock","small"],["hound","plate","ring","claw"],
			["hound","flesh","flesh"],["needle","plate","magic"]]:
		events.clear()
		g.sound.stop_spots()
		g.foley.impact(item[0],item[1],p.global_position,35,380.0,item[0]=="great")
		var ok := true
		for key in item.slice(2):
			if events.get(key,0)!=1: ok = false
		check(ok,"contact layers "+item[0]+" against "+item[1])
	g.sound.stop_spots()
	events.clear()

func music() -> void:
	for pair in [["kiln","pell"],["weir","antler"]]:
		g.enter(pair[0],g.District.ROOMS[pair[0]].marks.keys()[0])
		var foe = g.foes[0]
		foe._engage()
		await wait_ticks(86)
		check(g.orchestra.target=="score."+pair[1]+"#1" and events.has(pair[1]+"_warn"),"boss intro and warning "+pair[1])
		foe.receive(ceili(foe.maximum*.59),.1)
		await wait_ticks(134)
		check(g.orchestra.target=="score."+pair[1]+"#2" and g.room.world.phase==2,"live half-health phase "+pair[1])
		var ok := false
		for deck in g.orchestra.decks:
			if deck.key==g.orchestra.target:
				ok = deck.start==102 and deck.end==198 and deck.player.playing
		check(ok,"bounded phase two loop "+pair[1])
		foe.receive(99999,1)
		await wait_ticks(10)
		check(g.orchestra.target=="score.victory","defeat cue "+pair[1])
		g.mode = "play"
		g.victory_delay = 0
		g.orchestra.cue_left = 0
		await wait_ticks(3)
		check(g.orchestra.target=="score."+pair[0],"resume exploration "+pair[0])

func run() -> void:
	await start()
	g.sound.started.connect(hear)
	media()
	await environment()
	await contacts()
	await music()
	g.queue_free()
	await wait_ticks(2)
	var studio := RoomStudio.instantiate()
	root.add_child(studio)
	for i in 8:
		studio.visit(i)
		await wait_ticks(2)
		check(studio.world.id==studio.ROOMS[i] and studio.game.save_path=="","no-save studio "+str(i+1))
	finish()
