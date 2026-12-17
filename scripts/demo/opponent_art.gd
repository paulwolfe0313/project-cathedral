extends RefCounted

# Retain the original Sentinel for the archived Phase 3B plates.
const Sentinel := preload("res://assets/characters/enemies/fallen_sentinel_frames.tres")

static func sample(id: String,progress: float) -> Texture2D:
	var count := Sentinel.get_frame_count(id)
	var total := 0.0
	for i in count:
		total += Sentinel.get_frame_duration(id,i)
	var t := progress*total
	for i in count:
		t -= Sentinel.get_frame_duration(id,i)
		if t<0:
			return Sentinel.get_frame_texture(id,i)
	return Sentinel.get_frame_texture(id,count-1)
