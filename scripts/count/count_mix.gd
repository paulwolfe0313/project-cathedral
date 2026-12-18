extends RefCounted
# Local spot substitutions until protected masters are available. Never synthesize speech.
const SPOTS := {
	"fall_gasp":["breath",1.12,-5],"fall_air":["cloth",.69,-1],"fall_cry":["agony",1.07,6],
	"fall_hard":["land",.72,5],"fall_crunch":["crash",.87,6],"fall_breath":["tired",.96,-3],
	"fall_gear":["mail",.87,-5],"slide":["gravel",.68,3],"heel":["iron",.67,4],
	"breath":["guardian_idle",1.,0],"grip":["rope",1.1,1],"ratchet":["lock",.86,4],
	"chain_drop":["chain",1.34,2],"weight_hit":["crash",.74,6],"strain":["guardian_pain",.77,0],
	"rewind":["gear",1.2,-3],"brass_throw":["flight",.66,4],"hoist":["rope",.75,3],
	"whistle":["archer_warn",1.25,0],"brake":["gate",1.3,2],"ledger":["wood",.91,4],
	"rusk_hurt":["sentinel_pain",.7,0],"rusk_death":["guardian_death",.83,2],
	"stamp":["metal",1.3,3],"rusk_step":["iron",.72,0],"check":["mace",1.1,1],
	"drive":["heavy",.73,2],"drain_rake":["blade_rock",.62,1],"drain_warn":["penitent_warn",.9,0],
	"drain_step":["ash",.82,0],"drain_hook":["pierce",.68,2],"lift_latch":["lock",.78,3],
	"rope_drop":["debris",.96,1],"sluice_flow":["gate",.84,-3],"drawer":["shutter",.83,3],
	"cord":["rope",1.42,-1],"keys":["ring",1.24,0],"slack":["chain",.92,0],
	"paper":["leaf",.84,2],"pipe":["wood",1.24,4],"reply":["wood",.76,3]
}
static func play(d,key: String,pos: Variant) -> void:
	var row: Array = SPOTS.get(key,[key,1.,0])
	var event: String = key if d.g.sound.library.available(key) else row[0]
	var critical := key in ["fall_cry","fall_crunch","ratchet","hoist","heel","brass_throw"]
	var voice = d.g.sound.play_cue(event,pos,{"pitch":row[1],"db":row[2],"priority":6 if critical else 3,"loop":false})
	if d.cue_log.size()>=150: d.cue_log.pop_front()
	d.cue_log.append([key,Engine.get_physics_frames(),event,voice!=null])
	if key=="fall_cry" and voice:
		d.cry = voice
		d.cry_clip = voice.stream
	if key.begins_with("fall_") and key in ["fall_cry","fall_crunch","fall_hard"]:
		var note := "A frightened cry" if key=="fall_cry" else "A violent impact" if key=="fall_crunch" else "Heavy landing"
		if d.g.intake: d.g.intake.words.caption(note,.8)
		else: d.speech.caption(note,.8)
