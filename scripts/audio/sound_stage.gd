extends Node
# One stage per running session. A single world submix hosts the room acoustics.
const Library := preload("library.gd")
const BUSES := ["Master","Music","Ambience","Environmental Effects","Weather","Player",
	"Weapons","Impacts","Enemies","Bosses","Interface","Player vocals","Equipment","Enemy vocals"]
const WORLD := "Cathedral"
const MAX_DISTANCE := 760.0
signal started(event: String, player: Node)

var library := Library.new()
var voices := []
var beds := []
var serial := 0
var current_bed := ""
var fade_time := .7
var trims := {}
var levels := Vector3.ONE
var roof_filter: AudioEffectLowPassFilter
var reverb: AudioEffectReverb
var low_pass: AudioEffectLowPassFilter
var pool_size := 18
var duck := 0.0
var cooldowns := {}
var muted := {}
var solo := ""
var review_focus := false
var quiet := false

static func close_session(tree: SceneTree, code:=0) -> void:
	# Keep the last frame visible while the mixer retires its stream references.
	if tree.has_meta("closing_audio"): return
	tree.set_meta("closing_audio",true)
	tree.paused = true
	for type in ["AudioStreamPlayer","AudioStreamPlayer2D"]:
		for player in tree.root.find_children("*",type,true,false):
			player.stop()
	for i in 8:
		await tree.process_frame
		if DisplayServer.get_name()=="headless": OS.delay_msec(12)
	tree.quit(code)

func _ready() -> void:
	if DisplayServer.get_name()!="headless" and "--script" not in OS.get_cmdline_args():
		get_tree().auto_accept_quit = false
		get_window().close_requested.connect(func(): close_session(get_tree()))
	review_focus = "--trial" in OS.get_cmdline_user_args() and "--script" not in OS.get_cmdline_args() and DisplayServer.get_name()!="headless"
	if review_focus:
		get_window().focus_entered.connect(_focus.bind(false))
		get_window().focus_exited.connect(_focus.bind(true))
		quiet = not get_window().has_focus()
	_bus(WORLD,"Master")
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(WORLD),5.0)
	for label in BUSES:
		if label!="Master": _bus(label,"Master" if label in ["Interface","Music"] else WORLD)
	var weather := AudioServer.get_bus_index("Weather")
	if AudioServer.get_bus_effect_count(weather)==0:
		AudioServer.add_bus_effect(weather,AudioEffectLowPassFilter.new())
	roof_filter = AudioServer.get_bus_effect(weather,0)
	roof_filter.cutoff_hz = 19000
	var world := AudioServer.get_bus_index(WORLD)
	for i in AudioServer.get_bus_effect_count(world):
		var fx := AudioServer.get_bus_effect(world,i)
		if fx is AudioEffectReverb: reverb = fx
		if fx is AudioEffectLowPassFilter: low_pass = fx
	if not reverb:
		reverb = AudioEffectReverb.new()
		reverb.room_size = .92
		reverb.damping = .48
		reverb.dry = 1.0
		AudioServer.add_bus_effect(world,reverb)
	if not low_pass:
		low_pass = AudioEffectLowPassFilter.new()
		low_pass.resonance = .25
		AudioServer.add_bus_effect(world,low_pass)
	acoustics(.11,false)
	if AudioServer.get_bus_effect_count(0)==0:
		var limiter := AudioEffectLimiter.new()
		limiter.ceiling_db = -1.5
		limiter.threshold_db = -1.5
		AudioServer.add_bus_effect(0,limiter)
	mix_levels(1,1,1)
	resize_pool(pool_size)
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = "Ambience"
		add_child(player)
		beds.append({"player":player, "key":"", "weight":0.0, "gain":0.0})

func _focus(background: bool) -> void:
	quiet = background
	mix_levels(levels.x,levels.y,levels.z)

func _bus(label: String, send: String) -> void:
	if AudioServer.get_bus_index(label)>=0: return
	var index := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(index,label)
	AudioServer.set_bus_send(index,send)

func acoustics(wet: float, muffled: bool) -> void:
	reverb.wet = clampf(wet,0,.8)
	low_pass.cutoff_hz = 1250
	var world := AudioServer.get_bus_index(WORLD)
	for i in AudioServer.get_bus_effect_count(world):
		var fx := AudioServer.get_bus_effect(world,i)
		if fx==low_pass: AudioServer.set_bus_effect_enabled(world,i,muffled)
		if fx==reverb: AudioServer.set_bus_effect_enabled(world,i,wet>0)

func mix_levels(master: float, music: float, effects: float) -> void:
	levels = Vector3(master,music,effects).clamp(Vector3.ZERO,Vector3.ONE)
	for label in BUSES:
		var factor := levels.x if label=="Master" else levels.y if label=="Music" else levels.z
		var index := AudioServer.get_bus_index(label)
		var gain := factor*float(trims.get(label,1.0))
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(.00001,gain)))
		var silence: bool = solo!="" and label!=solo and label!="Master"
		AudioServer.set_bus_mute(index,gain<=0 or muted.get(label,false) or silence or (label=="Master" and quiet))

func set_trim(label: String, amount: float) -> void:
	if label not in BUSES: return
	trims[label] = clampf(amount,0,1)
	mix_levels(levels.x,levels.y,levels.z)

func resize_pool(count: int) -> void:
	pool_size = clampi(count,1,64)
	while voices.size()>pool_size:
		var v: Dictionary = voices.pop_back()
		for player in [v.flat,v.spatial]:
			player.stop()
			player.queue_free()
	while voices.size()<pool_size:
		var flat := AudioStreamPlayer.new()
		var spatial := AudioStreamPlayer2D.new()
		spatial.max_distance = MAX_DISTANCE
		spatial.attenuation = 1.2
		spatial.panning_strength = 1.0
		add_child(flat)
		add_child(spatial)
		voices.append({"flat":flat,"spatial":spatial,"order":0,"priority":0})

func _allocate(priority: int) -> Dictionary:
	var candidate := {}
	for v in voices:
		if not v.flat.playing and not v.spatial.playing: return v
		if v.priority>priority: continue
		if candidate.is_empty() or v.priority<candidate.priority or (v.priority==candidate.priority and v.order<candidate.order):
			candidate = v
	return candidate

func play_cue(event: String, at: Variant=null, options: Dictionary={}) -> Node:
	var row: Dictionary = library.entries.get(event,{})
	if row.is_empty() or not library.available(event): return null
	var priority: int = options.get("priority",row.get("priority",1))
	var slot := _allocate(priority)
	if slot.is_empty(): return null
	var clip: AudioStream = options.clip if options.has("clip") else library.select(event)
	if not clip: return null
	if row.bus in ["Bosses","Impacts"] or priority>=5: duck = .35
	slot.flat.stop()
	slot.spatial.stop()
	var player = slot.spatial if at is Vector2 else slot.flat
	serial += 1
	slot.order = serial
	slot.priority = priority
	player.bus = options.get("bus",row.bus)
	player.stream = Library.with_loop(clip,options.get("loop",row.get("loop",false)))
	player.volume_db = row.get("gain",0.0)+float(options.get("db",0.0))
	player.pitch_scale = clampf(options.get("pitch",1.0),.25,3.0)
	if at is Vector2: player.global_position = at
	player.play(options.get("offset",row.get("offset",0.0)))
	started.emit(event,player)
	return player

func one(event: String, at: Variant=null, db:=0.0, pitch:=1.0, interval:=.0, route: String="") -> Node:
	if not library.available(event): return null
	var bus: String = library.entries[event].bus
	var gate := bus if bus in ["Enemy vocals","Player vocals"] else event
	if cooldowns.get(gate,0.0)>0: return null
	var random := library.rng
	var voice := play_cue(event,at,{"bus":bus if route.is_empty() else route,"pitch":pitch*random.randf_range(.969,1.032),
		"db":db+random.randf_range(-1.2,.2),"loop":false,"priority":5 if event.ends_with("_warn") else library.entries[event].priority})
	if voice: cooldowns[gate] = maxf(interval,.38 if gate!=event else .025)
	return voice

func stop_spots() -> void:
	if roof_filter: roof_filter.cutoff_hz = 19000
	cooldowns.clear()
	for v in voices:
		v.flat.stop()
		v.spatial.stop()

func stop_all() -> void:
	stop_spots()
	current_bed = ""
	for b in beds:
		b.player.stop()
		b.key = ""
		b.weight = 0.0

func ambience(event: String, seconds:=.7, pitch:=1.0,trim_db:=0.0) -> void:
	# Reversing a fade resumes the same decoder, including a rapid return through a door.
	var key := "" if event.is_empty() else event+"@"+str(pitch)
	if trim_db!=0.0 and not key.is_empty(): key += "@"+str(trim_db)
	if key==current_bed: return
	fade_time = maxf(.01,seconds)
	current_bed = key
	if key.is_empty(): return
	for b in beds:
		if b.key==key and b.player.playing: return
	var clip := library.select(event)
	if not clip: return
	var next: Dictionary = beds[0] if beds[0].weight<=beds[1].weight else beds[1]
	var row: Dictionary = library.entries[event]
	next.key = key
	next.weight = 0.0
	next.gain = row.get("gain",0.0)+trim_db
	next.player.stream = Library.with_loop(clip,true)
	next.player.bus = row.bus
	next.player.pitch_scale = clampf(pitch,.25,3.0)
	next.player.volume_db = -80
	next.player.play()
	started.emit(event,next.player)

func _process(dt: float) -> void:
	duck = maxf(0,duck-dt)
	for key in cooldowns.keys():
		cooldowns[key] -= dt
		if cooldowns[key]<=0: cooldowns.erase(key)
	for b in beds:
		if b.key=="": continue
		var target := 1.0 if b.key==current_bed else 0.0
		b.weight = move_toward(b.weight,target,dt/fade_time)
		if b.weight==0 and target==0:
			b.player.stop()
			b.key = ""
		else:
			b.player.volume_db = b.gain-duck*12+linear_to_db(maxf(.0001,sin(b.weight*PI*.5)))
