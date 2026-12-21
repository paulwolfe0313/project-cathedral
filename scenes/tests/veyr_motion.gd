extends CanvasLayer
# Character Studio's 56 px rehearsal table. No session, pickups or combat simulation.
const Art := preload("res://scripts/player/soldier/soldier_art.gd")
const Sound := preload("res://scripts/audio/sound_stage.gd")
const KIT := preload("res://assets/veyr/motion/fitting.json")
const FX := preload("res://assets/veyr/motion/rites.json")
const BENCH := preload("res://assets/veyr/motion/bench.png")
const NAMES := [
	"Locksmith’s half mask", "Ropewalk shoulder wrap", "Riveter’s apron", "Foundry leg wraps",
	"Shackle knuckles", "Surveyor’s spike", "Latch-hook axe", "Bell-metal buckler",
	"Toll Below", "Borrowed Palm", "Quarry Needle", "Ash Step",
	"Chain of Office", "Ink Sentence", "Votive Ember", "Glass Refrain"
]
const READ := [
	"Look for the hinge below the eye", "Check the weight over the brow", "Watch the split as the knee tucks",
	"Follow the seam to the ankle", "Check the chain on the return", "Straight thrust   ·   no damage test",
	"Weighted arc   ·   no damage test", "Check rim against knee",
	"Leave the shrinking ring", "Wait for the ward to shed", "Drop beneath the chalk line",
	"Follow the prints past the smoke", "Step beyond the loose coil", "Clear the stroke before it fills",
	"Pass under the rising spark", "Move behind the open fan"
]
const SFX := [
	[4,"lock",14,"cloth"],[5,"rope",14,"heavy"],[4,"leather",11,"roll"],[4,"cloth",13,"ash"],
	[4,"mail",14,"chain"],[4,"draw_sword",14,"thrust"],[4,"gear",14,"heavy"],[4,"ring",12,"block"],
	[2,"bell",10,"stonefall"],[4,"magic",13,"ring"],[5,"stonefall",11,"pierce"],[5,"ash",12,"cloth"],
	[6,"chain",11,"gear"],[5,"tear",11,"slash"],[5,"spell",15,"small"],[6,"ring",14,"magic"]
]
const CASTS := [
	[0,243,244,245,246,246,247,248,250,251,252,253,254,255,256,257,249,1,2,3],
	[0,250,251,252,253,254,255,256,256,256,255,254,253,252,251,250,249,1,2,3],
	[0,90,91,92,92,93,94,95,96,97,98,99,100,101,250,249,1,2,3,4],
	[0,220,221,222,46,48,49,50,51,52,53,54,55,56,220,221,222,1,2,3],
	[0,90,91,92,93,94,95,96,97,97,98,99,100,101,250,249,0,1,2,3],
	[0,66,67,68,69,70,71,72,73,74,75,76,77,250,249,0,1,2,3,4],
	[0,123,124,125,126,127,127,126,125,124,123,250,251,252,253,254,257,249,1,2],
	[0,123,124,125,126,127,128,129,130,131,132,133,251,252,253,254,257,249,1,2]
]
const TRAVEL := [0,0,0,0,2,5,12,23,36,51,62,70,75,78,80,80,80,80,80,80]
const STAGE := [0,2,4,220,221,222,8,10,14,16]
const MOTION := [90,109,193,46,66,90,109,302]
const LIMIT := [101,122,206,65,77,101,122,310]
const SLOTS := [0,1,1,3,2,5,5,6]
const GOLD := Color("e7b770")
const PARCHMENT := Color("e9ddca")
const ASH := Color("a7b4c2")
var subject := Art.new()
var sound
var host
var mat := Node2D.new()
var rack := Node2D.new()
var bench := Sprite2D.new()
var piece := Sprite2D.new()
var top := Node2D.new()
var selection := 0
var backdrop := 1
var facing := 1
var size := 2
var cel := 0
var elapsed := 0.
var speed := 1.
var playing := true
var ornaments := true
var muted := false
var mix := -1
var kit: Array = []
var durations := PackedInt32Array()
var auditioned: Array = []

func _ready() -> void:
	offset = ((get_viewport().get_visible_rect().size - Vector2(640,360))*.5).floor()
	set_meta(&"intake_campaign",true)
	if host:
		sound = host.game.sound
		kit = host.kit.selected.duplicate()
	else:
		sound = Sound.new()
		add_child(sound)
		kit = Art.Kit.LOOKS[0].duplicate()
	add_child(mat)
	mat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mat.draw.connect(_paper)
	mat.add_child(rack)
	rack.add_child(bench)
	bench.centered = false
	bench.texture = BENCH
	bench.hframes = 3
	rack.add_child(subject)
	subject.playing = false
	rack.add_child(piece)
	piece.centered = false
	mat.add_child(top)
	top.draw.connect(_legend)
	select(0)
	get_window().title = "Project Cathedral   /   Character Studio   /   Rehearsals"

func select(index: int) -> void:
	selection = posmod(index,16)
	var spell := selection >= 8
	var meta: Dictionary = FX.data if spell else KIT.data
	var tag: Dictionary = meta.meta.frameTags[selection % 8]
	durations.clear()
	for f in range(int(tag.from), int(tag.to)+1):
		durations.append(int(meta.frames[f].duration))
	piece.texture = load("res://assets/veyr/motion/"+str(meta.meta.image))
	piece.hframes = 10 if spell else 12
	piece.vframes = 16
	elapsed = 0.
	show_cel(0)

func show_cel(index: int, audible:=false) -> void:
	cel = posmod(index,durations.size())
	var spell := selection >= 8
	var hand := facing
	if not spell and cel>=5: hand = -hand
	bench.frame = backdrop
	rack.scale = Vector2(size*hand,size)
	rack.position = Vector2(320 - hand*144*size,156-56*size)
	piece.frame = selection % 8 * durations.size() + cel
	subject.kit.selected = kit.duplicate()
	if mix >= 0:
		if mix == 8: subject.kit.prisoner()
		else: subject.kit.dress(mix)
	var n := 0
	if spell:
		n = CASTS[selection-8][cel]
		subject.kit.selected[5] = 0
		subject.kit.selected[6] = 0
		subject.position = Vector2(66 + (TRAVEL[cel] if selection==11 else 0),100)
		piece.position = Vector2(32,0)
	else:
		n = STAGE[cel] if cel < 10 else mini(LIMIT[selection], MOTION[selection]+cel-10)
		if selection in [0,4,5,6,7]: subject.kit.selected[SLOTS[selection]] = 0
		if selection == 4: subject.kit.selected[5] = 0
		if selection in [4,5,6]: subject.kit.selected[6] = 0
		subject.position = Vector2(144,100)
		piece.position = Vector2(48,0)
	for tag in subject.rig.data.tags:
		if n >= tag[1] and n <= tag[2]:
			if subject.clip != tag[0]: subject.select_clip(tag[0])
			subject.seek(subject.phase_at(n))
			break
	if audible and not muted:
		var cues: Array = SFX[selection]
		for pos in [0,2]:
			if cel == cues[pos]:
				var voice = sound.one(cues[pos+1],null,-6.,1.0)
				if auditioned.size() >= 128: auditioned.pop_front()
				auditioned.append([selection,cel,cues[pos+1],is_instance_valid(voice)])
	top.queue_redraw()
	mat.queue_redraw()

func _process(dt: float) -> void:
	if not playing: return
	elapsed += dt*1000*speed
	while elapsed >= durations[cel]:
		elapsed -= durations[cel]
		show_cel(cel+1,true)

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	get_viewport().set_input_as_handled()
	match event.keycode:
		KEY_ESCAPE, KEY_F8:
			if host:
				host.set_process(true)
				host.set_process_input(true)
				get_window().title = "Project Cathedral  |  Character Studio"
				queue_free()
			else: Sound.close_session(get_tree())
			return
		KEY_RIGHT: select(selection+1)
		KEY_LEFT: select(selection-1)
		KEY_TAB: select(selection+8)
		KEY_SPACE: playing = not playing
		KEY_Q, KEY_E:
			playing = false
			elapsed = 0.
			show_cel(cel + (-1 if event.keycode==KEY_Q else 1))
		KEY_R:
			select(selection)
			playing = true
		KEY_B: backdrop = (backdrop+1)%3
		KEY_F: facing *= -1
		KEY_X: mix = (mix+2)%10 - 1
		KEY_Z: size = 3-size
		KEY_V: ornaments = not ornaments
		KEY_M: muted = not muted
		KEY_S: speed = .25 if speed == 1 else 1.
	show_cel(cel)

func _paper() -> void:
	mat.draw_rect(Rect2(-256,-256,1152,872),Color("090b12"))
	mat.draw_rect(Rect2(29,41,582,230),Color("372531"))
	mat.draw_rect(Rect2(30,42,580,228),Color("121622"))
	mat.draw_rect(Rect2(31,43,578,226),Color("735341"),false)
	var bounds := Rect2(320-size*144,156-size*56,288*size,112*size)
	mat.draw_rect(bounds.grow(1),Color("977451"),false)
	for corner in [bounds.position,bounds.end,Vector2(bounds.end.x,bounds.position.y),Vector2(bounds.position.x,bounds.end.y)]:
		mat.draw_line(corner-Vector2(4,0),corner+Vector2(4,0),GOLD)
		mat.draw_line(corner-Vector2(0,4),corner+Vector2(0,4),GOLD)

func _text(x:int, y:int, msg:String, px:=11, ink:=ASH, right:=false) -> void:
	var font := ThemeDB.fallback_font
	if right: x -= ceili(font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
	top.draw_string(font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)

func _legend() -> void:
	if ornaments:
		for j in 13:
			var p := Vector2((j*97+cel)%284,95-(j*17+cel*2)%89)
			var shade := Color(1,.63,.29,.45) if backdrop == 2 else Color(.94,.88,.78,.19)
			top.draw_rect(Rect2(rack.position+p*rack.scale,Vector2(size,size)),shade)
	var looks := ["Wanderer","Vigil","Warden"] + Art.Kit.MIXES + ["Prisoner"]
	var look: String = looks[mix] if mix>=0 else ("Studio" if host else "Wanderer")
	var label := "MAG" if selection>=8 else "EQP"
	_text(31,27,"%s  %02d"%[label,9+selection%8],12,GOLD)
	_text(102,28,NAMES[selection],17,PARCHMENT)
	_text(610,25,"VISUAL STUDY    /    "+look.to_upper()+"    /    "+str(size)+"×",10,ASH,true)
	for j in durations.size():
		var w := 578./durations.size()
		top.draw_rect(Rect2(31+floorf(j*w),276,floorf(w)-2,4),GOLD if j==cel else Color("424957"))
	var state := "Still" if not playing else ("¼×" if speed<1 else "Live")
	_text(31,298,READ[selection],12,PARCHMENT)
	var tags := "%s  ·  %s  ·  %02d/%02d"%[state,subject.clip,cel+1,durations.size()]
	_text(609,298,tags,11,GOLD,true)
	_text(31,320,"← →  Browse     Tab  Gear / spells     Space  Pause     Q E  Step     R  Replay     S  Speed",11)
	_text(31,340,"X  Outfit     F  Face     B  Wall     Z  Scale     V  Dust     M  Sound     F8  "+("Return" if host else "Close"),11)
	_text(609,340,("MUTED" if muted else "SOUND") + ("  ·  CLEAN" if not ornaments else ""),10,GOLD,true)
