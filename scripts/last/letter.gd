extends RefCounted
const Letter = preload("res://scripts/count/records.gd")

static func binding(g,key: String) -> String:
	var labels := PackedStringArray()
	for input in InputMap.action_get_events(key):
		if g.use_pad:
			if input is InputEventJoypadButton:
				labels.append(Letter.PAD.get(input.button_index,"Pad "+str(input.button_index)))
			elif input is InputEventJoypadMotion and input.axis==JOY_AXIS_TRIGGER_RIGHT: labels.append("RT")
		else:
			if input is InputEventKey:
				labels.append(OS.get_keycode_string(input.physical_keycode if input.physical_keycode else input.keycode))
			elif input is InputEventMouseButton:
				labels.insert(0,"Left mouse" if input.button_index==1 else "Right mouse" if input.button_index==2 else "Mouse "+str(input.button_index))
	return " / ".join(labels) if labels.size() else Letter.title(g,key)

static func cinema(h,d) -> void:
	var g = d.g
	if d.paused:
		h.panel(195,123,250,97)
		h.heading("The Last Prisoner",320,157,18)
		h.rule(320,169,138)
		h.text_at(binding(g,"quit_game")+"    Resume",320,196,13,h.IV)
		return
	h.text_at("THE NINTH INTAKE",320,32,16,h.IV,0,340,true)
	h.rule(320,41,167)
	h.text_at("VEYR    ·    YEAR 19 AFTER THE HOMECOMING",320,59,10,h.GOLD)
	if d.spoken>=0:
		var line: Array = d.i.words.LINES["collect"+str(d.spoken)]
		var pt := Vector2(d.masked_x if line[0]=="Masked Man" else d.guard.position.x,254)
		Letter.bubble(h,line[0],line[1],pt,false,true)
	else:
		h.text_at(binding(g,"hush")+"    Skip",598,330,11,h.FAINT,1,185)

static func row(h,y: int,action: String,verb: String,what: String,accepted: bool) -> void:
	var type := 14 if h.g.second.large else 12
	h.text_at(binding(h.g,action),222,y,type,h.TEAL if accepted else h.GOLD,1,153,true)
	h.text_at(verb,239,y,type,h.IV,-1,126)
	h.text_at(what,372,y,type,h.IV,-1,209)
	if accepted: h.jewel(230,y-4,2,h.TEAL)

static func duel(h,d) -> bool:
	var g = d.g
	var i = d.i
	if i.has("subdued") or not g.settings[2]: return false
	var f = d.guard
	var size := 14 if g.second.large else 12
	h.panel(81,279,478,76,4)
	row(h,300,"attack","Light attack","Quick punch",i.has("hit_light"))
	row(h,321,"power","Heavy attack","Hold, then release",i.has("hit_heavy"))
	row(h,342,"roll","Dodge","As he swings",i.has("seen.through"))
	h.box(246,53,148,6,h.BG)
	h.box(248,55,roundi(144.0*f.hp/f.maximum),2,Color("d05245"))
	h.text_at("Collection Guard",320,46,size,h.IV,0,186,true)
	return true
