extends RefCounted

# Times are ticks on the shared 60 Hz physics clock. Anticipation / release /
# recovery are separate pose ranges. A choice can never shorten its predecessor.
const MOVES := {
	"check":{"near":0,"far":73,"height":62,"warning":29,"lock":14,"active":13,"recover":39,"hit":26,"cool":101,"damage":15,"phase":1},
	"drive":{"near":76,"far":357,"height":65,"warning":49,"lock":19,"active":30,"recover":76,"hit":62,"cool":151,"damage":26,"phase":1},
	"hoist":{"near":0,"far":71,"height":80,"warning":47,"lock":19,"active":51,"recover":54,"hit":42,"cool":194,"damage":19,"phase":1},
	"throw":{"near":144,"far":620,"height":92,"warning":19,"lock":8,"active":12,"recover":57,"hit":52,"cool":174,"damage":17,"phase":1},
	"whistle":{"near":36,"far":425,"height":42,"warning":82,"lock":60,"active":1,"recover":0,"hit":0,"cool":999999,"damage":0,"phase":2}
}
var history: Array[String] = []
var cooldown := {}
var rejected := {}
var weights := {}
var rng := RandomNumberGenerator.new()
var last := ""

func record(id: String,now: int) -> void:
	history.append(id)
	if id!="whistle": last = id
	cooldown[id] = now+MOVES[id].cool

func refusal(id: String,r: Dictionary) -> String:
	var spec: Dictionary = MOVES[id]
	if not r.free: return "busy"
	if r.phase<spec.phase: return "phase"
	if r.gap<spec.near or r.gap>spec.far: return "range"
	if r.rise>spec.height: return "height"
	if not r.sees: return "cover"
	if not r.front: return "turn"
	if r.tick<cooldown.get(id,0): return "cooldown"
	if id==last: return "repeat"
	if id=="whistle" and not r.call: return "gate"
	if id=="drive" and not r.runway: return "runway"
	if id in ["drive","check"] and r.corner: return "corner"
	if id=="hoist" and not r.hang: return "ceiling"
	return ""

func choose(r: Dictionary) -> String:
	weights.clear()
	rejected.clear()
	var best := ""
	var best_score := 0.0
	for id in MOVES:
		var reason := refusal(id,r)
		if reason!="":
			rejected[id] = reason
			continue
		var score := 1.0
		match id:
			"check": score = 2.8
			"hoist": score = 5 if r.corner else (3.2 if r.pressure else 1.45)
			"drive": score = 3.4 if r.gap<292 else 2.6
			"throw": score = 12 if r.bait else (3.9 if r.retreat else 1.45)
			"whistle": score = 13.0
		if history.size()>=2 and history[-2]==id: score *= .62
		score *= rng.randf_range(.76,1.24)
		weights[id] = snappedf(score,.01)
		if score>best_score:
			best_score = score
			best = id
	return best
