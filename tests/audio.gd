extends "res://tests/demo_harness.gd"
const Studio := preload("res://scenes/tests/audio_studio.tscn")
const Booth := preload("res://scenes/tests/enemy_studio.tscn")
const Lib := preload("res://scripts/audio/library.gd")
var starts := {}
var contact_time := -1.0
var s

func _initialize() -> void:
	run.call_deferred()

func heard(event: String, _voice: Node) -> void:
	starts[event] = starts.get(event,0)+1
	if event==Lib.SWING: contact_time = 1.0-p.swing_time/p.swing_total

func run() -> void:
	var studio := Studio.instantiate()
	root.add_child(studio)
	var mix = studio.sound
	for event in Lib.CUES:
		studio.choose(event,true)
		check(studio.clip!=null and studio.voice.playing and Array(studio.wave).max()>0 and studio.duration>.8,"decode "+event)
		if not studio.clip:
			finish()
			return
		check(studio.voice.bus==Lib.CUES[event].bus,"route "+event)
		studio.command("stop")
	for label in mix.BUSES: check(AudioServer.get_bus_index(label)>=0,"bus "+label)
	studio.choose(Lib.SWING,true)
	for cmd in ["pan-","depth+","pitch+","loop","gain-","reverb","filter","bus-"]: studio.command(cmd)
	check(studio.voice is AudioStreamPlayer2D and studio.voice.global_position==Vector2(280,260) and studio.voice.attenuation>0,"spatial and distance controls")
	check(studio.voice.pitch_scale>1 and studio.voice.stream.loop and not studio.clip.loop,"per-player loop and pitch")
	check(mix.reverb.wet>.4 and AudioServer.is_bus_effect_enabled(AudioServer.get_bus_index("Cathedral"),1),"room processing")
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Weapons"))<0,"independent trim")
	studio.command("bed")
	mix._process(.9)
	studio.command("fade")
	mix._process(.4)
	check(mix.beds.all(func(b): return b.weight>0 and b.player.playing and b.player.stream.loop),"two decoders crossfade")
	mix._process(1.5)
	check(mix.beds.filter(func(b): return b.player.playing).size()==1,"release fading decoder")
	studio.command("stop")
	mix.resize_pool(1)
	var first = mix.play_cue(Lib.STONE)
	check(first!=null and mix.play_cue(Lib.SWING)==null and mix.play_cue(Lib.PLATE)==first,"priority and pool reuse")
	var clips: Array[AudioStream] = [mix.library.select(Lib.STONE),mix.library.select(Lib.PLATE)]
	mix.library.register("test",{"bus":"Impacts"},clips)
	check(mix.library.select("test")!=mix.library.select("test") and not mix.play_cue("absent"),"no adjacent repeats or missing clip errors")
	studio.free()
	s = Booth.instantiate()
	root.add_child(s)
	g = s.game
	p = g.hero
	g.sound.started.connect(heard)
	s.encounter("sentinel","nave",650,699)
	await wait_ticks(6)
	check(g.save_path=="" and starts.get(Lib.NAVE,0)==1,"one continuous no-save Nave layer")
	await tap("attack")
	await wait_ticks(26)
	check(contact_time>=.16 and contact_time<.30,"swing synced to commit")
	check(s.foe.hp<s.foe.maximum and starts.get(Lib.PLATE,0)==1 and starts.get(Lib.SWING,0)==1,"single plate contact through hit-stop")
	s.encounter("sentinel","market",365,610)
	await wait_ticks(5)
	await tap("attack")
	await wait_ticks(50)
	check(starts.get(Lib.PLATE,0)==1 and starts.get(Lib.SWING,0)==2,"miss has no plate impact")
	check(g.sound.beds.all(func(b): return b.key=="" or not b.key.begins_with(Lib.NAVE)),"Nave clears on exit")
	s.encounter("archer","market",365,414)
	await wait_ticks(5)
	await tap("attack")
	await wait_ticks(22)
	check(starts.get(Lib.PLATE,0)==1,"no armor sound on soft target")
	var shot := [Vector2(500,317),Vector2(0,12000),10,"arrow",1.0,false]
	g.fx.advance(shot,.016)
	g.fx.advance(shot,.016)
	g.fx.advance([Vector2(500,317),Vector2(0,12000),10,"needle",1.0,false],.016)
	check(shot[0].y==354 and starts.get(Lib.STONE,0)==1,"one real swept arrow impact, no replay or magic")
	g.enter("court","nave")
	check(g.sound.voices.all(func(v): return not v.flat.playing and not v.spatial.playing),"room change clears one-shots")
	finish()
