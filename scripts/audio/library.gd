extends RefCounted
# Only local resources belong here. Missing private imports are silent on a clean checkout.
const SWING := "weapon.sword.light.swing"
const PLATE := "weapon.sword.impact.metal"
const STONE := "projectile.arrow.impact.stone"
const NAVE := "ambience.hollow_nave"
const CUES := {
	SWING: {"title":"Light sword swing", "category":"Weapons", "bus":"Weapons",
		"files":["weapons/swords/sword_light_swing_01.mp3"], "gain":-5.0, "priority":2, "offset":.045},
	PLATE: {"title":"Sword on plate", "category":"Impacts", "bus":"Impacts",
		"files":["impacts/metal/sword_impact_plate_01.mp3"], "gain":-4.0, "priority":4, "offset":.005},
	STONE: {"title":"Arrow on stone", "category":"Impacts", "bus":"Impacts",
		"files":["impacts/stone/arrow_impact_stone_01.mp3"], "gain":-3.0, "priority":3, "offset":.075},
	NAVE: {"title":"Hollow Nave", "category":"Ambience", "bus":"Ambience",
		"files":["ambience/hollow_nave_ambience_01.mp3"], "gain":6.0, "priority":1, "loop":true}
}
const PRODUCTION := preload("res://scripts/audio/catalog.json")
var entries := {}
var last_pick := {}
var rng := RandomNumberGenerator.new()

func _init() -> void:
	for event in PRODUCTION.data:
		entries[event] = PRODUCTION.data[event].duplicate()
	for event in CUES:
		var clips: Array[AudioStream] = []
		for file in CUES[event].files:
			var path: String = "res://assets/audio/"+file
			if ResourceLoader.exists(path):
				var clip := ResourceLoader.load(path) as AudioStream
				if clip: clips.append(clip)
		register(event,CUES[event],clips)

func register(event: String, description: Dictionary, clips: Array[AudioStream]) -> void:
	var row := description.duplicate(true)
	row.clips = clips
	entries[event] = row
	last_pick.erase(event)

func available(event: String) -> bool:
	if not entries.has(event): return false
	var row: Dictionary = entries[event]
	if row.has("clips"): return not row.clips.is_empty()
	return ResourceLoader.exists("res://assets/audio/"+row.files[0])

func select(event: String, randomize_clip := true) -> AudioStream:
	if not entries.has(event): return null
	if not entries[event].has("clips"):
		var assets: Array[AudioStream] = []
		for file in entries[event].files:
			var path: String = "res://assets/audio/"+file
			if ResourceLoader.exists(path):
				var loaded := load(path) as AudioStream
				if loaded: assets.append(loaded)
		# Long scores are streamed by the music players. Do not pin all tracks.
		if entries[event].bus=="Music":
			return assets.front() if not assets.is_empty() else null
		entries[event].clips = assets
	var clips: Array = entries[event].clips
	if clips.is_empty(): return null
	var index := 0
	if randomize_clip and clips.size()>1:
		var previous: int = last_pick.get(event,-1)
		index = rng.randi_range(0,clips.size()-1-int(previous>=0))
		if previous>=0 and index>=previous: index += 1
		last_pick[event] = index
	return clips[index]

static func with_loop(clip: AudioStream, enabled: bool) -> AudioStream:
	# Never toggle the imported resource. Studio, a pooled voice and both beds may share it.
	if clip is AudioStreamWAV:
		var wav := clip.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if enabled else AudioStreamWAV.LOOP_DISABLED
		if enabled: wav.loop_end = roundi(wav.get_length()*wav.mix_rate)
		return wav
	if clip is AudioStreamMP3 or clip is AudioStreamOggVorbis:
		if clip.loop == enabled: return clip
		var copy := clip.duplicate() as AudioStream
		copy.set("loop",enabled)
		return copy
	return clip
