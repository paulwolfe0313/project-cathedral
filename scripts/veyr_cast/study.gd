extends "res://ui/vesper.gd"

# Companion to Enemy Studio. No campaign session, world AI, collision,
# damage, SaveData or persistent settings are instantiated in this room.
const Sound = preload("res://scripts/audio/sound_stage.gd")
const Portrait = preload("res://scripts/player/soldier/soldier_art.gd")
const PEOPLE = preload("res://scripts/veyr_cast/roster.json")
const BASE := "res://assets/characters/enemies/veyr_cast/"
const SIZE := Vector2(336,176)
const PIN := Vector2(100,160)
const HOUSES := ["Royal soldiers","Royal archers","Controlled dead","Ghosts of Veyr","Vermin","Hounds"]
var sound := Sound.new()
var hero := Portrait.new()
var display := 0
var row: Dictionary
var chart: Dictionary
var stage: Texture2D
var pose: Texture2D
var workmate: Texture2D
var companion: Texture2D
var dates: Array[int] = []
var duration := 0
var moment := 0.0
var frame := 0
var still := false
var slow := false
var close := false
var show_scale := true
var quiet := false
var clean := false
var showing := true
var work_only := false
var alone := false
var facing := 1
var matte := false
var heard: Array[String] = []

func _ready() -> void:
	super._ready()
	add_child(sound)
	# Dry comparisons. A wet bus can ring into the following chapter even
	# after the voices themselves are stopped.
	sound.acoustics(0.,false)
	hero.kit.dress(0)
	hero.kit.selected[5] = 0
	hero.playing = false
	hero.z_index = 1
	add_child(hero)
	get_window().title = "Project Cathedral  |  Enemy Studio  ·  Veyr"
	stage = load(BASE+"courts.png")
	var index := 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--study="): index = arg.get_slice("=",1).to_int()-1
	choose(index)

func choose(index: int) -> void:
	sound.stop_spots()
	display = posmod(index,PEOPLE.data.size())
	row = PEOPLE.data[display]
	chart = load(BASE+row.stem+".json").data
	pose = load(BASE+row.stem+".png")
	# Two living tableaux, active only when the matching gallery is open.
	companion = load(BASE+"parapet.png") if row.stem=="granary" else null
	workmate = load(BASE+"mender.png") if row.stem=="bearer" else null
	duration = 0
	dates.clear()
	for cel in chart.frames:
		dates.append(duration)
		duration += int(cel.duration)
	heard.clear()
	frame = 0
	moment = 0.0
	showing = true
	work_only = false
	still = false
	_position()
	queue_redraw()

func _play(index: int) -> void:
	if quiet or not showing: return
	var dedicated := sound.library.available(row.audio_id)
	for beat in row.cues:
		if int(beat[0])!=index+1: continue
		if dedicated and beat!=row.cues.front(): continue
		var cue: String = row.audio_id if dedicated else beat[1]
		var pitch: float = 1.0 if dedicated else beat[2]
		var trims := {"fire":9,"plate":3,"mail":4,"draw":3,"stone":0,"breath":0,"rat":-7,"hound_warn":-6}
		var options := {"pitch":pitch,"db":trims.get(cue,-3),"loop":false}
		if cue=="fire": options.offset = .38
		var player = sound.play_cue(cue,null,options)
		if player and heard.size()<row.cues.size(): heard.append(cue)

func seek(ms: float,fire:=false) -> void:
	var next := 0
	moment = fposmod(ms,duration)
	while next+1<dates.size() and dates[next+1]<=moment: next += 1
	if fire and next!=frame:
		for j in posmod(next-frame,dates.size()): _play((frame+1+j)%dates.size())
	# Leave the last held cel clear of long sounds before the loop cut.
	if fire and frame!=31 and next==31: sound.stop_spots()
	frame = next
	_position()
	queue_redraw()

func _process(delta: float) -> void:
	if still: return
	var following := moment+delta*(250.0 if slow else 1000.0)
	if work_only and following>=dates[8]:
		sound.stop_spots()
		frame = 0
		following -= dates[8]
	seek(following,true)

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	match e.keycode:
		KEY_ESCAPE:
			Sound.close_session(get_tree())
			return
		KEY_LEFT,KEY_RIGHT: choose(display+(1 if e.keycode==KEY_RIGHT else -1))
		KEY_UP,KEY_DOWN: choose(display+(4 if e.keycode==KEY_DOWN else -4))
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6: choose((e.keycode-KEY_1)*4)
		KEY_SPACE:
			still = not still
			if still: sound.stop_spots()
		KEY_N:
			still = true
			work_only = false
			sound.stop_spots()
			seek(dates[posmod(frame+(-1 if e.shift_pressed else 1),dates.size())])
		KEY_T: slow = not slow
		KEY_F: facing *= -1
		KEY_Z: close = not close
		KEY_C: show_scale = not show_scale
		KEY_R: choose(display)
		KEY_W:
			work_only = not work_only
			still = false
			sound.stop_spots()
			seek(0)
		KEY_B:
			alone = not alone
			matte = false
		KEY_G:
			matte = not matte
			alone = matte
		KEY_M:
			quiet = not quiet
			sound.stop_spots()
		KEY_V: clean = not clean
		_: return
	_position()
	queue_redraw()

func _ground() -> float:
	if not close: return 233.
	return 308. if display in [0,4,7,18] else 266.

func _position() -> void:
	hero.visible = showing and show_scale
	if not hero.visible: return
	# All distances measured from the artist's planted foot, in native pixels.
	# This is a pre-timed reaction by the existing studio mannequin.
	var start := [95,53,83,79,132,124,120,148,62,67,112,64,84,85,97,104,65,79,77,71,96,99,84,116]
	var goal := [129,84,35,111,211,213,220,202,-34,104,67,46,111,137,52,178,91,124,123,-32,62,166,120,104]
	var reacting := 2800. if display in [4,5,6,7] else 2490.
	var t := smoothstep(reacting,3020.,moment)
	var offset := lerpf(start[display],goal[display],t)-88.
	var jump := 0.
	var motion := "idle"
	var phase := moment/4000.
	if moment>=reacting and moment<3020:
		motion = "walk"
		phase = fposmod((moment-reacting)/690.,1.)
	if display in [10,14,20] and moment>2530 and moment<3420:
		motion = "jump"
		phase = (moment-2530)/890.
		jump = -57*sin(PI*phase)
	if display in [8,19,23] and moment>=2530 and moment<3140:
		motion = "roll"
		phase = (moment-2530)/610.
	hero.sample(motion,phase)
	hero.scale = Vector2((facing if offset<-88 else -facing),1)*(2 if close else 1)
	hero.position = Vector2(320+facing*offset*(2 if close else 1),_ground()+jump*(2 if close else 1)).round()

func cel(sheet: Texture2D,index: int,where: Vector2,shade:=Color.WHITE) -> void:
	var uv := SIZE*Vector2(index%8,index/8)
	draw_texture_rect_region(sheet,Rect2(where-PIN,SIZE),Rect2(uv,SIZE),shade)

# One family at a time for the private, native-size contact print.
var print_family := -1
var plates: Array[Texture2D] = []

func proof(index: int) -> void:
	hero.visible = false
	plates.clear()
	print_family = index
	for j in 4:
		plates.append(load(BASE+PEOPLE.data[index*4+j].stem+".png"))
	queue_redraw()

func _proof() -> void:
	box(0,0,640,360,BG)
	for j in 4:
		var member: Dictionary = PEOPLE.data[print_family*4+j]
		var x := j%2*320
		var y := j/2*180
		box(x+3,y+2,314,175,Color("353848"))
		box(x+3,y+119,314,29,Color("393c4b"))
		box(x+3,y+149,314,28,Color("121524"))
		box(x+3,y+148,314,1,Color("95745b"))
		var page := [0,1,4,8, 12,16,10,14, 13,8,14,16, 9,13,14,12, 8,11,14,9, 9,10,12,13]
		var id := print_family*4+j
		cel(plates[j],page[id],Vector2(x+(64 if id==18 else 102),y+148))
		# Crop a second, contrasting pose at integer scale. The native
		# silhouette remains below, including its actual stopping object.
		var alt := [21,22,22,18,18,21,17,20,21,18,12,18,3,8,18,17,22,20,8,12,20,9,9,21]
		var focus := [16,19,13,-7,7,10,14,16,16,2,12,16,7,1,13,21,42,26,77,0,49,16,24,84]
		var rise := [38,40,46,55,108,40,34,53,44,58,40,40,46,49,61,38,14,14,100,15,31,24,21,58]
		var uv := SIZE*Vector2(alt[id]%8,alt[id]/8)+PIN+Vector2(focus[id]-25,-rise[id]-21)
		box(x+183,y+7,104,88,Color("282937"))
		draw_texture_rect_region(plates[j],Rect2(x+185,y+9,100,84),Rect2(uv,Vector2(50,42)))
		text_at("2×",x+302,y+20,10,GOLD)
		text_at("%02d"%[alt[id]+1],x+302,y+35,10,FAINT)
		text_at(member.id,x+16,y+168,11,TEAL,-1)
		text_at(member.name,x+80,y+168,14,IV,-1,223,true)

func _draw() -> void:
	if print_family>=0:
		_proof()
		return
	if row.is_empty(): return
	var zoom := 2 if close else 1
	var base := Vector2(320,_ground())
	draw_set_transform(base,0,Vector2(facing*zoom,zoom))
	var id := int(row.stage)
	if alone:
		box(-320,-256,640,440,Color("afb4b9" if matte else "242737"))
		box(-320,0,640,1,Color("575666"))
	else:
		draw_texture_rect_region(stage,Rect2(-320,-233,640,360),Rect2(id%4*640,id/4*360,640,360))
		if companion:
			# Only the upper ledge crop belongs here. The archer's own
			# study includes a separate wooden stop in the lower lane.
			var spot := Vector2(106,-19)
			var crop := Vector2(156,111)
			draw_texture_rect_region(companion,Rect2(spot-PIN,crop),Rect2((frame%8)*336,0,crop.x,crop.y),Color("cddaf1"))
		if workmate: cel(workmate,(frame+2)%8,Vector2(-161,0))
	# Matte uses only RGB modulation, preserving the original alpha.
	cel(pose,frame,Vector2(-88,0),Color.BLACK if matte else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	if clean: return
	if close:
		panel(6,324,628,32)
		text_at(row.name,20,344,13,IV,-1,245,true)
		text_at("%02d    /    32     ·     2×      C   Scale    G   Ink    V   Hide    Z   Return"%[frame+1],618,344,11,GOLD,1,357)
		return
	panel(6,5,628,48)
	var caption := "%02d  /  24      %s   ·   %s"%[display+1,row.id,HOUSES[display/4]]
	text_at(caption,20,21,10,TEAL,-1,260)
	text_at(row.name,20,41,17,IV,-1,283,true)
	text_at("VEYR     ·     PROPOSED ENCOUNTER",617,21,10,FAINT,1,272)
	text_at(row.site,617,40,14,GOLD,1,288,true)
	panel(6,271,628,84)
	text_at(row.tell,21,291,13,IV,-1,340,true)
	var action := ""
	for tag in chart.meta.frameTags:
		if frame>=int(tag.from) and frame<=int(tag.to): action = str(tag.name).to_upper()
	text_at(action+"    /    %02d     ·     %s    %d×"%[frame+1,"Hold" if still else "¼" if slow else "Play",zoom],616,291,11,GOLD,1)
	for i in dates.size():
		box(21+i*18.7,300,16,3,IV if i==frame else GOLD if i<frame else LINE)
	text_at("← →   Cast       ↑ ↓   Family       Space   Pause       N / Shift N   Step       T   Speed       Z   Size",320,322,11,IV)
	text_at("R   Replay    W   "+("Full" if work_only else "Work")+"    C   56 px    F   Face    B   Backdrop    G   Ink    M   "+("Hear" if quiet else "Mute")+"    V   Hide    Esc   Exit",320,340,11,FAINT)
