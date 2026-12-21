extends "res://ui/vesper.gd"

const Stage := preload("res://scripts/audio/sound_stage.gd")
const Library := preload("res://scripts/audio/library.gd")
const CENTER := Vector2(320,180)
const KEYS := {
	KEY_PAGEUP:"page-", KEY_PAGEDOWN:"page+", KEY_V:"take", KEY_M:"mute", KEY_I:"solo", KEY_T:"phase", KEY_SPACE:"play", KEY_ENTER:"play", KEY_S:"stop", KEY_L:"loop",
	KEY_P:"2d", KEY_R:"reverb", KEY_F:"filter", KEY_A:"bed", KEY_X:"fade",
	KEY_MINUS:"gain-", KEY_EQUAL:"gain+", KEY_BRACKETLEFT:"pitch-", KEY_BRACKETRIGHT:"pitch+",
	KEY_LEFT:"pan-", KEY_RIGHT:"pan+", KEY_UP:"depth-", KEY_DOWN:"depth+",
	KEY_TAB:"cat+", KEY_HOME:"reset", KEY_B:"bus-", KEY_N:"bus+"
}
var sound := Stage.new()
var catalog: Array = []
var page := 0
var variation := 0
var chooser := []
var music := preload("res://scripts/audio/orchestra.gd").new()
var phase := 0
var groups := ["All sounds"]
var group_index := 0
var selected := ""
var clip: AudioStream
var voice
var wave := PackedFloat32Array()
var elapsed := 0.0
var duration := 0.0
var gain := -3.0
var pitch := 1.0
var offset := Vector2.ZERO
var positional := false
var repeat := false
var space_fx := false
var damp := false
var bed := 0
var meter := Vector2.ZERO
var loaded := 0
var status := "Ready"

func _ready() -> void:
	super()
	get_window().title = "Project Cathedral  |  Audio Studio"
	add_child(sound)
	var listener := AudioListener2D.new()
	listener.position = CENTER
	add_child(listener)
	listener.make_current()
	sound.acoustics(0,false)
	sound.mix_levels(.75,1,1)
	add_child(music)
	music.bind(null,sound)
	catalog = Library.CUES.keys()+Library.PRODUCTION.data.keys()
	for key in catalog:
		var group: String = sound.library.entries[key].category
		if group not in groups: groups.append(group)
		if sound.library.available(key): loaded += 1
	browse(0)

func browse(step: int) -> void:
	chooser.clear()
	for event in catalog:
		if not group_index or sound.library.entries[event].category==groups[group_index]:
			chooser.append(event)
	page = posmod(page+step,ceili(chooser.size()/4.0))
	choose(chooser[page*4])

func hush_score() -> void:
	music.target = ""
	phase = 0
	for d in music.decks:
		d.player.stop()
		d.player.stream = null
		d.key = ""
		d.weight = 0.0

func choose(key: String, audition:=false) -> void:
	sound.stop_spots()
	voice = null
	hush_score()
	if selected!=key: variation = 0
	selected = key
	repeat = sound.library.entries[key].get("loop",false)
	clip = sound.library.select(key,false)
	if clip and variation>0: clip = sound.library.entries[key].clips[variation]
	status = "Ready" if clip else "Offline"
	elapsed = 0
	duration = 0
	wave.clear()
	if not clip: return
	var playback := clip.instantiate_playback()
	playback.start()
	var rate := AudioServer.get_mix_rate()
	var total := ceili(clip.get_length()*rate)
	var cursor := 0
	wave.resize(170)
	var peak := .00001
	while cursor<total:
		var frames := playback.mix_audio(1.0,mini(16384,total-cursor))
		if frames.is_empty(): break
		for i in range(0,frames.size(),maxi(1,int(total/85000))):
			var index := mini(169,floori((cursor+i)*170.0/total))
			var amplitude := maxf(absf(frames[i].x),absf(frames[i].y))
			wave[index] = maxf(wave[index],amplitude)
			peak = maxf(peak,amplitude)
		cursor += frames.size()
	playback.stop()
	duration = cursor/rate
	for i in wave.size(): wave[i] = sqrt(wave[i]/peak)
	if audition: play()

func play(from:=0.0) -> void:
	hush_score()
	if not clip: return
	sound.stop_spots()
	if selected==Library.NAVE and bed!=0:
		sound.ambience("",.2)
		bed = 0
	voice = sound.play_cue(selected,CENTER+offset if positional else null,
		{"clip":clip,"loop":repeat, "db":gain, "pitch":pitch, "offset":from})
	elapsed = from
	status = "Playing" if voice else "Offline"

func set_bed(next: int) -> void:
	if selected==Library.NAVE and voice:
		voice.stop()
		voice = null
		status = "Ready"
	bed = next if sound.library.select(Library.NAVE,false) else 0
	sound.ambience(Library.NAVE if bed else "",1.35,.72 if bed==2 else 1.0)

func command(action: String) -> void:
	if action.is_empty(): return
	if action.begins_with("sample"):
		var slot := page*4+int(action.right(1))
		if slot<chooser.size(): choose(chooser[slot],true)
		return
	var live: bool = voice!=null and voice.playing
	var direction := -1 if action.ends_with("-") else 1
	var bus: String = sound.library.entries[selected].bus
	match action:
		"cat+","cat-":
			group_index = posmod(group_index+direction,groups.size())
			page = 0
			browse(0)
		"page-","page+": browse(direction)
		"take":
			var row: Dictionary = sound.library.entries[selected]
			if row.has("clips") and row.clips.size()>1: variation = posmod(variation+1,row.clips.size())
			choose(selected,true)
		"mute","solo":
			if action=="solo": sound.solo = "" if sound.solo==bus else bus
			else: sound.muted[bus] = not sound.muted.get(bus,false)
			sound.mix_levels(.75,1,1)
		"phase":
			if selected in ["score.pell","score.antler"]:
				sound.stop_spots()
				voice = null
				phase = 2 if phase==1 else 1
				music.switch(selected+"#"+str(phase),.65)
				status = "Phase "+str(phase)
		"play": play()
		"stop":
			hush_score()
			sound.stop_all()
			voice = null
			bed = 0
			elapsed = 0
			status = "Stopped"
		"bed": set_bed(0 if bed else 1)
		"fade": set_bed(2 if bed==1 else 1)
		"loop":
			repeat = not repeat
			if live: play(elapsed)
		"2d":
			positional = not positional
			if live: play(elapsed)
		"gain-","gain+": gain = clampf(gain+direction,-36,0)
		"pitch-","pitch+": pitch = clampf(snappedf(pitch+.05*direction,.05),.5,1.5)
		"bus-","bus+": sound.set_trim(bus,float(sound.trims.get(bus,1.0))+.1*direction)
		"pan-","pan+","depth-","depth+":
			if action.begins_with("pan"): offset.x = clampf(offset.x+direction*40,-320,320)
			else: offset.y = clampf(offset.y+direction*80,0,720)
			if not positional:
				positional = true
				if live: play(elapsed)
		"filter": damp = not damp
		"reverb": space_fx = not space_fx
		"reset":
			sound.solo = ""
			sound.muted.clear()
			for label in sound.BUSES: sound.set_trim(label,1)
			positional = false
			offset = Vector2.ZERO
			pitch = 1
			gain = -3
			space_fx = false
			damp = false
			repeat = sound.library.entries[selected].get("loop",false)
			if live: play()
	if voice and voice.playing:
		voice.volume_db = sound.library.entries[selected].gain+gain
		voice.pitch_scale = pitch
		if voice is AudioStreamPlayer2D: voice.global_position = CENTER+offset
	sound.acoustics(.42 if space_fx else 0.0,damp)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hover = pick(get_local_mouse_position())
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		command(pick(get_local_mouse_position()))
	elif event is InputEventKey and event.pressed:
		var code: int = event.keycode
		if event.echo and code not in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_BRACKETLEFT,KEY_BRACKETRIGHT,KEY_MINUS,KEY_EQUAL,KEY_B,KEY_N]: return
		if code==KEY_ESCAPE: Stage.close_session(get_tree())
		elif code>=KEY_1 and code<KEY_1+4:
			command("sample"+str(code-KEY_1))
		elif code==KEY_TAB and event.shift_pressed: command("cat-")
		else: command(KEYS.get(code,""))

func _process(dt: float) -> void:
	clock += dt
	if phase:
		for d in music.decks:
			if d.key==music.target: elapsed = d.player.get_playback_position()
	elif voice and voice.playing:
		elapsed = clampf(voice.get_playback_position(),0,duration)
	elif status=="Playing":
		status = "Finished"
		elapsed = duration
	for channel in 2:
		var db := AudioServer.get_bus_peak_volume_left_db(0,0) if channel==0 else AudioServer.get_bus_peak_volume_right_db(0,0)
		meter[channel] = maxf(meter[channel]-dt*1.9,clampf((db+60)/60,0,1))
	queue_redraw()

func button(id: String, label: String, x: int, y: int, w: int, active:=false, h:=21) -> void:
	hit(id,x,y,w,h)
	var over := hover==id
	box(x,y,w,h,GOLD if over else Color("509991") if active else LINE)
	box(x+1,y+1,w-2,h-2,Color("342524") if over else Color("123239") if active else Color("151824"))
	text_at(label,x+w*.5,y+h*.5+4,11,IV if over else TEAL if active else IV,0,w-4)

func adjuster(id: String, label: String, value: String, x: int, y: int, w: int) -> void:
	button(id+"-","−",x,y,21)
	button(id+"+","+",x+w-21,y,21)
	text_at(label,x+27,y+14,11,FAINT,-1)
	text_at(value,x+w-27,y+14,11,IV,1)

func _draw_list() -> void:
	panel(10,49,193,278)
	button("cat-","‹",22,62,22)
	button("cat+","›",169,62,22)
	heading(groups[group_index],106,77,13)
	var slot := 0
	for i in mini(4,chooser.size()-page*4):
		var key: String = chooser[page*4+i]
		var row: Dictionary = sound.library.entries[key]
		var y := 88+slot*27
		var id := "sample"+str(i)
		hit(id,21,y,172,26)
		if selected==key or hover==id:
			panel(20,y-1,173,29,3 if key==selected else 4)
		box(28,y+6,17,17,Color("090c18"))
		text_at(i+1,36,y+19,11,GOLD)
		var short_name: String = row.title if row.title.length()<20 else row.title.left(17)+"…"
		text_at(short_name,52,y+18,12,IV if key==selected else FAINT,-1,125,true)
		if sound.library.available(key): jewel(181,y+15,2,TEAL if selected==key else GOLD)
		slot += 1
	button("page-","‹",22,201,22)
	button("page+","›",169,201,22)
	text_at("Page %d / %d"%[page+1,ceili(chooser.size()/4.0)],106,215,11,FAINT)
	rule(106,228,155)
	text_at("NAVE  /  AMBIENT LAYER",106,245,10,GOLD)
	button("bed","A   "+("Fade out" if bed else "Fade in"),22,253,80,bed>0)
	button("fade","X   Crossfade",107,253,84,bed==2)
	var label: String = ["Silent","Near   /   1.00×","Distant   /   0.72×"][bed]
	text_at(label,106,293,11,TEAL if bed else FAINT)
	for i in 2:
		var x := 25+i*83
		box(x,303,78,3,LINE)
		box(x,303,roundi(78*sound.beds[i].weight),3,TEAL)

func _draw_wave() -> void:
	box(223,95,390,76,Color("080b13"))
	for i in 9: box(230+i*42,99,1,68,Color("18222c"))
	box(230,133,340,1,Color("3c474c"))
	if not wave.is_empty():
		var progress := elapsed/maxf(duration,.0001)
		for i in wave.size():
			var h := maxi(1,roundi(31*wave[i]))
			box(230+i*2,133-h,1,1+h*2,TEAL if i<progress*wave.size() else GOLD)
		box(230+roundi(progress*339),99,1,67,IV)
	else:
		text_at("Private sample missing   /   Restore the local audio library",399,137,11,FAINT)
	for channel in 2:
		var x := 584+channel*13
		for j in 17:
			var tint := TEAL if j<13 else GOLD if j<16 else ROSE
			box(x,148-j*3,8,2,tint if j<meter[channel]*17 else Color("27303b"))
		text_at("L" if not channel else "R",x+4,165,10,FAINT)
	var row: Dictionary = sound.library.entries[selected]
	var current_file: String = row.files[variation].get_file()
	text_at(current_file if current_file.length()<32 else current_file.left(30)+"…",225,185,11,FAINT,-1,223)
	hit("take",223,173,211,16)
	text_at("%s    %.2f / %.2f s" % [status,elapsed,duration],610,185,11,TEAL if status=="Playing" else GOLD,1)

func _draw() -> void:
	hits.clear()
	box(0,0,640,360,BG)
	draw_texture_rect(preload("res://assets/environment/veyr/ring.png"),Rect2(0,0,640,360),false,Color(.46,.53,.64,.7))
	box(0,0,640,360,Color("09091669"))
	heading("Audio Studio",320,31,22)
	rule(186,24,91)
	rule(454,24,91)
	text_at("C A T H E D R A L",23,29,11,GOLD,-1)
	jewel(505,25,2,TEAL if loaded==catalog.size() else ROSE)
	text_at("%d / %d   LOCAL" % [loaded,catalog.size()],613,29,11,FAINT,1)
	_draw_list()
	panel(209,49,419,278)
	var row: Dictionary = sound.library.entries[selected]
	text_at(row.title,225,79,17,IV,-1,212,true)
	var fmt := "No import"
	if clip is AudioStreamMP3: fmt = "MP3   /   48 kHz   /   192 kbps" if row.bus=="Music" else "MP3   /   44.1 kHz   /   192 kbps"
	elif clip is AudioStreamWAV: fmt = "WAV   /   %d Hz" % clip.mix_rate
	text_at(fmt,610,78,11,GOLD,1)
	_draw_wave()
	button("play","Space   Replay" if elapsed>0 else "Space   Play",223,196,104,true)
	button("stop","S   Stop",332,196,62)
	button("loop","L   Loop",399,196,62,repeat)
	button("2d","P   2D",466,196,57,positional)
	button("reset","Home   Reset",528,196,85)
	adjuster("gain","Gain","%d dB"%gain,223,227,187)
	adjuster("pitch","Pitch","%.2f×"%pitch,424,227,189)
	adjuster("pan","Pan","%+d px"%offset.x,223,256,187)
	adjuster("depth","Depth","%d px"%offset.y,424,256,189)
	adjuster("bus",row.bus+" bus","%d%%"%roundi(sound.trims.get(row.bus,1.0)*100),223,285,187)
	button("reverb","R   Cathedral",424,285,92,space_fx)
	button("filter","F   Low-pass",521,285,92,damp)
	var solo_bus: String = sound.solo
	var info := "I  Solo" if solo_bus=="" else "Solo · "+solo_bus
	var muted: String = "M  Unmute" if sound.muted.get(row.bus,false) else "M  Mute"
	var extra := "T  Boss phases" if selected in ["score.pell","score.antler"] else "V  Take %d/%d"%[variation+1,row.files.size()]
	text_at("1–4  Play    Tab  Category    PgUp/Dn  Page    "+extra+"    "+muted+"    "+info+"    Arrows  Position    Esc  Exit",320,346,11,IV,0,618)
