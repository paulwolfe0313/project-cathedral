extends RefCounted
# Match the installed actions, including an InputMap edited before starting a game.
const TABLE := {
	"step":[0,"Alt","L3"],"stride":[1,"Shift","LB"],"roll":[1,"Ctrl","B"],
	"attack":[4,"Left click","X or RB"],"power":[5,"Right click or R","RT"],
	"critical":[6,"Q","R3"],"drink":[7,"F","LT"],"use":[7,"E","Y"],
	"pages":[8,"Tab",""],"quit_game":[8,"Esc","Menu"],"cancel":[9,"Esc","B"],
	"pack":[10,"I","View"],"stats":[10,"C",""],"rose":[10,"T",""],"atlas":[10,"M",""]
}
const KEYS := ["A","B","X","Y","View","Guide","Menu","L3","R3","LB","RB","Up","Down","Left","Right"]
static func describe(action: String,pad: bool) -> String:
	var options := PackedStringArray()
	for e in InputMap.action_get_events(action):
		var label := ""
		if pad:
			if e is InputEventJoypadButton:
				label = KEYS[e.button_index] if e.button_index>=0 and e.button_index<KEYS.size() else "Button "+str(e.button_index)
			elif e is InputEventJoypadMotion and e.axis in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:
				label = "LT" if e.axis==JOY_AXIS_TRIGGER_LEFT else "RT"
		elif e is InputEventMouseButton:
			label = {1:"Left click",2:"Right click"}.get(e.button_index,"Mouse "+str(e.button_index))
		elif e is InputEventKey:
			label = OS.get_keycode_string(e.physical_keycode if e.physical_keycode else e.keycode)
			if label=="Escape": label = "Esc"
		if label!="" and label not in options: options.append(label)
	var all := " or ".join(options)
	if all.length()>21 and not options.is_empty(): return options[0]
	return all
