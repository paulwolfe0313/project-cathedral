extends Node
# Isolated sessions keep settings in memory. Tests may inject a private path.
const FILE := "user://vesper.cfg"
const ROWS := ["Camera shake","Damage numbers","Journal prompts","Combat effects","Reduced motion","High contrast","Master volume","Music volume","Effects volume","Window mode","Window size","Back"]
const SIZES := [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]
var values := [1,1,1,1,0,0,7,4,6,0,0]
var g
var path := ""
var note := AudioStreamPlayer.new()
var song := AudioStreamPlayer.new()
var limit := 0
var advanced := {"Ambience":10,"Environmental Effects":10,"Weather":10,"Player":10,"Player vocals":10,
	"Equipment":10,"Weapons":10,"Impacts":10,"Enemies":10,"Enemy vocals":10,"Bosses":10,"Interface":10,
	"Reduced lightning":0,"Reflections":1,"Dynamic shadows":1,"Particle density":10,"Lighting":10,"Weather detail":10}

func adjust_advanced(index: int, direction: int) -> void:
	var label: String = advanced.keys()[index]
	var toggle := label in ["Reduced lightning","Reflections","Dynamic shadows"]
	advanced[label] = posmod(advanced[label]+direction,2 if toggle else 11)
	apply()
	save_options()

func apply_region(world) -> void:
	if not world: return
	world.calm = bool(advanced["Reduced lightning"])
	world.reflections = bool(advanced.Reflections)
	world.shadows = bool(advanced["Dynamic shadows"])
	world.density = advanced["Particle density"]*.1
	world.light = advanced.Lighting*.1
	world.rain_scale = advanced["Weather detail"]*.1

func bind(session) -> void:
	g = session
	path = FILE if g.save_path==g.Chronicle.SAVE else ""
	var live := DisplayServer.get_name()!="headless"
	if live:
		var desk := DisplayServer.screen_get_size()
		for i in SIZES.size():
			if desk.x>=SIZES[i].x and desk.y>=SIZES[i].y: limit = i
		note.bus = "Interface"
		song.bus = "Music"
		add_child(note)
		add_child(song)
		tone()
	load_options()
	apply(live and not path.is_empty() and FileAccess.file_exists(path))

func tone() -> void:
	# A quiet open fifth with a passing third. Whole cycles across the loop.
	var rate := 11025
	for j in 2:
		var a := AudioStreamWAV.new()
		a.mix_rate = rate
		a.format = AudioStreamWAV.FORMAT_16_BITS
		var count := rate*4 if j else 1050
		var pcm := PackedByteArray()
		pcm.resize(count*2)
		for i in count:
			var t := float(i)/rate
			var f := TAU*t
			var wave := (sin(660*f)+.34*sin(1320*f))*exp(-48*t)*minf(1,t*400)
			if j:
				wave = (.65*sin(f*110)+.38*sin(f*165)+.21*sin(f*261.5)*cos(f*.25)+.14*sin(f*329.5))*sin(f*.125)**2
			pcm.encode_s16(i*2,roundi(wave*3600))
		a.data = pcm
		if j:
			a.loop_end = count
			a.loop_mode = AudioStreamWAV.LOOP_FORWARD
			song.stream = a
		else: note.stream = a

func load_options() -> void:
	if path.is_empty() or not FileAccess.file_exists(path): return
	var cfg := ConfigFile.new()
	if cfg.load(path)!=OK: return
	for i in values.size():
		var v = cfg.get_value("vesper",ROWS[i],values[i])
		if v is int: values[i] = clampi(v,0,maximum(i))

	for label in advanced:
		var v = cfg.get_value("soundscape",label,advanced[label])
		if v is int: advanced[label] = clampi(v,0,1 if label in ["Reduced lightning","Reflections","Dynamic shadows"] else 10)

func save_options() -> void:
	if path.is_empty() or (path==FILE and g.Chronicle.review_run()): return
	var cfg := ConfigFile.new()
	for i in values.size(): cfg.set_value("vesper",ROWS[i],values[i])
	for label in advanced: cfg.set_value("soundscape",label,advanced[label])
	if cfg.save(path)!=OK: g.say("Could not store display preferences")

func maximum(i: int) -> int:
	return 10 if i in [6,7,8] else limit if i==10 else 1

func describe(i: int) -> String:
	if i==11: return ""
	var n: int = values[i]
	match i:
		6,7,8: return str(n*10)+"%"
		9: return "Fullscreen" if n else "Windowed"
		10: return "Desktop" if values[9] else "%d × %d" % [SIZES[n].x,SIZES[n].y]
	return "On" if n else "Off"

func adjust(i: int,d: int) -> void:
	if i==11: return
	if i==10 and values[9]: return
	values[i] = posmod(values[i]+d,maximum(i)+1)
	apply(i in [9,10])
	save_options()

func apply(display:=false) -> void:
	for i in 3: g.settings[i] = bool(values[i])
	g.clean_view = not values[3]
	for bus in g.sound.BUSES:
		if advanced.has(bus): g.sound.trims[bus] = advanced[bus]*.1
	if g.room: apply_region(g.room.world)
	g.sound.mix_levels(values[6]*.1,values[7]*.1,values[8]*.1)
	if display:
		var w := get_window()
		w.mode = Window.MODE_FULLSCREEN if values[9] else Window.MODE_WINDOWED
		if not values[9]:
			w.size = SIZES[values[10]]
			w.move_to_center()

func sound(high:=false) -> void:
	if note.is_inside_tree() and values[8]*values[6]>0:
		note.pitch_scale = 1.25 if high else .84
		note.play()

func _exit_tree() -> void:
	for player in [song,note]:
		if not player.is_inside_tree() and not player.get_parent(): player.free()
