extends Button

@export var action_name: String = ""
var listening := false

func _ready() -> void:
	add_to_group("key_binding_buttons")
	if not InputMap.has_action(action_name):
		disabled = true
		return
	var file := ConfigFile.new()
	if file.load("user://menu_settings.cfg") == OK:
		var saved_code := int(file.get_value("keys", action_name, 0))
		if action_name in ["dash","pulse"]:
			var dash_key := saved_code if saved_code != 0 else (KEY_X if action_name=="dash" else KEY_F)
			var occupied := _other_movement_keys(file)
			if dash_key in occupied:
				for key in [KEY_X, KEY_F, KEY_V, KEY_B, KEY_C, KEY_R, KEY_G, KEY_Z, KEY_TAB]:
					if key not in occupied:
						saved_code = key
						break
		if saved_code != 0:
			_set_key(saved_code)
	_update_text()
	pressed.connect(_start_listening)
	visibility_changed.connect(_on_visibility_changed)

func _start_listening() -> void:
	for button in get_tree().get_nodes_in_group("key_binding_buttons"):
		button.listening = false
		button.call("_update_text")
	text = "..."
	release_focus()
	await get_tree().process_frame
	listening = is_visible_in_tree()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		listening = false
		return
	if not listening:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		listening = false
		if event.keycode == KEY_ESCAPE:
			_update_text()
			return
		if _key_in_use(event):
			auto_translate_mode = Node.AUTO_TRANSLATE_MODE_INHERIT
			text = "In use"
			return
		_set_key(event.keycode)
		var file := ConfigFile.new()
		file.load("user://menu_settings.cfg")
		file.set_value("keys", action_name, int(event.keycode))
		file.save("user://menu_settings.cfg")
		_update_text()

func _key_in_use(candidate: InputEventKey) -> bool:
	for button in get_tree().get_nodes_in_group("key_binding_buttons"):
		var other_action: String = button.action_name
		if other_action == action_name:
			continue
		for event in InputMap.action_get_events(other_action):
			if not event is InputEventKey:
				continue
			if event.keycode == candidate.keycode or (event.physical_keycode != 0 and event.physical_keycode == candidate.physical_keycode):
				return true
	return false

func _other_movement_keys(file: ConfigFile) -> Array[int]:
	var occupied: Array[int] = []
	for action in ["run", "move_left", "move_right", "move_up", "move_down", "jump", "interact", "charge", "pulse", "dash"]:
		if action==action_name: continue
		if action=="pulse" and action_name=="dash" and not file.has_section_key("keys","pulse"): continue
		var stored := int(file.get_value("keys", action, 0))
		if stored != 0:
			occupied.append(stored)
			continue
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				occupied.append(event.keycode if event.keycode != KEY_NONE else event.physical_keycode)
	return occupied

func _set_key(keycode: Key) -> void:
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			InputMap.action_erase_event(action_name, event)
	var new_event := InputEventKey.new()
	new_event.keycode = keycode
	InputMap.action_add_event(action_name, new_event)

func _update_text() -> void:
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			var key_event: InputEventKey = event
			var code: Key = key_event.keycode
			if code == KEY_NONE:
				code = key_event.physical_keycode
			text = OS.get_keycode_string(code).to_upper()
			return
	text = "---"

func _on_visibility_changed() -> void:
	listening = false
	if InputMap.has_action(action_name):
		_update_text()
