extends RefCounted

# Seconds, stamina, damage factor, posture factor, forward travel in pixels,
# bonus reach and minimum recovery on a miss. Percentages refer to the master.
const DATA := {
	"cross":[.276,13,1.0,1.0,0,0,.035],
	"return":[.282,16,1.14,1.05,0,0,.05],
	"thrust":[.408,22,1.56,1.7,4,0,.105],
	"heavy":[.51,25,1.65,2.8,1,14,.12],
	"rake":[.422,22,1.48,2.1,4,4,.09],
	"judgement":[.685,34,2.35,4.5,6,13,.18],
	"reprise":[.304,15,1.2,1.28,2,0,.06],
	"sundering":[.724,37,2.46,4.9,8,15,.22],
	"running_cut":[.358,19,1.24,1.4,20,6,.075],
	"pierce":[.594,32,2.04,3.45,44,18,.205],
	"counter":[.32,16,1.32,1.48,9,0,.08],
	"rise":[.34,17,1.16,1.45,0,0,.055],
	"plunge":[.455,25,1.95,3.2,0,0,.16],
	"air_cut":[.302,16,1.23,1.2,0,0,.04],
	"mercy":[.765,25,3.15,3.5,0,0,.16]
}
const EXTRA := ["rake","judgement","reprise","sundering","running_cut","pierce","counter","mercy"]
const FOLLOW := {
	"cross":{"light":"return","heavy":"rake"},
	"return":{"light":"thrust","heavy":"judgement"},
	"heavy":{"light":"reprise","heavy":"sundering"}
}
const STABILITY := {"knife":.61,"blade":1.0,"great":1.85,"shears":1.46,"tine":1.18,"":.48}
const SPRINT_PER_SECOND := 21.0
const CHARGE_COST := 11.0
const RECOVERY := .58
const EXHAUSTION := 24.0

static func phase(t: float) -> String:
	if t<.14: return "startup"
	if t<.30: return "commit"
	if t<.63: return "active"
	if t<.76: return "follow"
	if t<.94: return "recovery"
	return "neutral"
