extends "res://tests/demo_harness.gd"
# Run in real time with --audio-driver Dummy. Capture the actual master after DSP.
const Studio := preload("res://scenes/tests/audio_studio.tscn")
const Library := preload("res://scripts/audio/library.gd")
var capture := AudioEffectCapture.new()
var editor

func _initialize() -> void:
	test.call_deferred()

func level(offset: Vector2) -> Vector2:
	editor.command("stop")
	await create_timer(.10).timeout
	capture.clear_buffer()
	editor.offset = offset
	editor.positional = true
	editor.choose(Library.SWING,true)
	await create_timer(.52).timeout
	var pcm := capture.get_buffer(capture.get_frames_available())
	var power := Vector2.ZERO
	for v in pcm: power += v*v
	print(offset," stereo energy ",power)
	return power

func test() -> void:
	editor = Studio.instantiate()
	root.add_child(editor)
	var index := AudioServer.get_bus_effect_count(0)
	capture.buffer_length = 1.0
	AudioServer.add_bus_effect(0,capture)
	var left := await level(Vector2(-244,0))
	var right := await level(Vector2(244,0))
	var mid := await level(Vector2.ZERO)
	var far := await level(Vector2(0,570))
	check(left.x>left.y*1.2 and right.y>right.x*1.2,"rendered stereo follows emitter position")
	check(far.length()>0 and far.length()<mid.length()*.25,"real attenuation by depth")
	editor.command("mute")
	var mute := await level(Vector2.ZERO)
	check(mute.length()<mid.length()*.001,"muted weapon bus produces silence")
	editor.command("mute")
	editor.command("stop")
	editor.choose("score.pell")
	editor.command("phase")
	await create_timer(.8).timeout
	for d in editor.music.decks:
		if d.key=="score.pell#1": d.player.seek(101.3)
	await create_timer(.96).timeout
	var playing: Array = editor.music.decks.filter(func(d): return d.player.playing)
	check(playing.size()==1 and playing[0].player.get_playback_position()>=6 and playing[0].player.get_playback_position()<8,"first phase repeats past intro")
	editor.command("phase")
	await create_timer(.96).timeout
	playing = editor.music.decks.filter(func(d): return d.player.playing)
	check(playing.size()==1 and playing[0].player.get_playback_position()>=102,"second phase enters at 102 s with one active deck")
	for d in playing: d.player.seek(197.3)
	await create_timer(.96).timeout
	playing = editor.music.decks.filter(func(d): return d.player.playing)
	check(playing.size()==1 and playing[0].player.get_playback_position()>=102 and playing[0].player.get_playback_position()<104,"second phase repeats without restarting intro")
	editor.command("stop")
	editor.set_bed(1)
	await create_timer(1.9).timeout
	for b in editor.sound.beds:
		if b.player.playing: b.player.seek(5.78)
	await create_timer(.55).timeout
	check(editor.sound.beds.any(func(b): return b.player.playing and b.player.get_playback_position()<1),"ambient decoder wraps across end")
	AudioServer.remove_bus_effect(0,index)
	finish()
