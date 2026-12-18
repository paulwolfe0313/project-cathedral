extends RefCounted

# Bind the demo's actions without mutating the prototype's project settings.
static func install() -> void:
	for row in [
		["north", KEY_W, JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.0],
		["south", KEY_S, JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.0],
		["stride", KEY_SHIFT, JOY_BUTTON_LEFT_SHOULDER],
		["step", KEY_ALT, JOY_BUTTON_LEFT_STICK],
		["grip", KEY_V, -1],
		["recall", KEY_G, JOY_BUTTON_DPAD_RIGHT],
		["hush", KEY_X, JOY_BUTTON_DPAD_LEFT],
		["use", KEY_E, JOY_BUTTON_Y],
		["critical", KEY_Q, JOY_BUTTON_RIGHT_STICK],
		["power", KEY_R, -1, JOY_AXIS_TRIGGER_RIGHT, 1.0],
		["drink", KEY_F, -1, JOY_AXIS_TRIGGER_LEFT, 1.0],
		["center_view",KEY_HOME,JOY_BUTTON_RIGHT_STICK], ["filter_items",KEY_F,JOY_BUTTON_Y],
		["pack", KEY_I, JOY_BUTTON_BACK], ["atlas", KEY_M, -1],
		["stats", KEY_C, -1], ["rose", KEY_T, -1],
		["next_tab",KEY_Q,JOY_BUTTON_RIGHT_SHOULDER], ["prev_tab",KEY_Z,JOY_BUTTON_LEFT_SHOULDER],
		["pages", KEY_TAB, -1], ["accept", KEY_ENTER, JOY_BUTTON_A],
		["cancel", KEY_ESCAPE, JOY_BUTTON_B], ["reset_tree", KEY_X, JOY_BUTTON_X]
	]:
		var action: String = row[0]
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action,0.38)
		var key := InputEventKey.new()
		key.physical_keycode = row[1]
		InputMap.action_add_event(action,key)
		if row[2] >= 0:
			var button := InputEventJoypadButton.new()
			button.button_index = row[2]
			InputMap.action_add_event(action,button)
		if row.size() > 3:
			var axis := InputEventJoypadMotion.new()
			axis.axis = row[3]
			axis.axis_value = row[4]
			InputMap.action_add_event(action,axis)
		if action == "power":
			var mouse := InputEventMouseButton.new()
			mouse.button_index = MOUSE_BUTTON_RIGHT
			InputMap.action_add_event(action,mouse)
