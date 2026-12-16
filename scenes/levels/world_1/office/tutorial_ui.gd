extends CanvasLayer
var controller: Node
var panel: PanelContainer
var rows: Array[Label] = []
var dialogue: Label
var prompt: Label
var fade: ColorRect
var dialogue_tween: Tween
var appearance: Tween
var elapsed := 0.0

func _ready() -> void:
	layer = 6
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	panel = PanelContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -300
	panel.offset_right = -20
	panel.offset_top = 24
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.08, 0.12, 0.89)
	style.border_color = Color("45616d")
	style.set_border_width_all(1)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var header := Label.new()
	header.text = "PERSONAL LAB  /  ORIENTATION"
	header.add_theme_font_size_override("font_size", 19)
	header.modulate = Color("89c7ca")
	box.add_child(header)
	for i in 3:
		var row := Label.new()
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_theme_font_size_override("font_size", 22)
		row.custom_minimum_size.x = 248
		box.add_child(row)
		rows.append(row)
	var pause_hint := Label.new()
	pause_hint.text = "ESC  Pause"
	pause_hint.add_theme_font_size_override("font_size", 18)
	pause_hint.modulate = Color("718b9a")
	box.add_child(pause_hint)
	dialogue = Label.new()
	root.add_child(dialogue)
	dialogue.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue.offset_left = 100
	dialogue.offset_right = -100
	dialogue.offset_top = -100
	dialogue.offset_bottom = -44
	dialogue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_font_size_override("font_size", 28)
	dialogue.add_theme_color_override("font_shadow_color", Color.BLACK)
	dialogue.add_theme_constant_override("shadow_offset_x", 2)
	dialogue.add_theme_constant_override("shadow_offset_y", 2)
	dialogue.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt = Label.new()
	root.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	prompt.offset_left = 32
	prompt.offset_right = -32
	# Reserve a separate strip below multi-line dialogue.
	prompt.offset_top = -39
	prompt.offset_bottom = -5
	prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.add_theme_font_size_override("font_size", 23)
	prompt.add_theme_constant_override("outline_size", 4)
	prompt.add_theme_color_override("font_outline_color", Color("131927"))
	prompt.modulate = Color("e1c998")
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade = ColorRect.new()
	root.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color.BLACK
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.modulate.a = 0
	Global.pause_state_changed.connect(func(paused: bool): visible = not paused)

func bind_tutorial(value: Node) -> void:
	controller = value
	Global.language_changed.connect(refresh)
	controller.tasks_changed.connect(refresh)
	controller.task_completed.connect(func(_id: String):
		if appearance and appearance.is_valid(): appearance.kill()
		panel.modulate.a = 0.83
		appearance = create_tween()
		appearance.tween_property(panel, "modulate:a", 1.0, 0.24))
	refresh()

func key(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
	return "?"

func refresh() -> void:
	if controller == null: return
	var active: String = controller.active_task()
	var index: int = controller.TASKS.find(active)
	var start := maxi(0, index - 1)
	start = mini(start, 4)
	for i in 3:
		var id: String = controller.TASKS[start + i]
		var done: bool = id in controller.completed
		rows[i].text = ("✓  " if done else "›  " if id == active else "·  ") + task_label(id)
		rows[i].modulate = Color("84c4ae") if done else Color("edf4e8") if id == active else Color("758a98")

func task_label(id: String) -> String:
	match id:
		"left": return tr("Walk left  [%s]") % key("move_left")
		"right": return tr("Walk right  [%s]") % key("move_right")
		"jump": return tr("Make a small jump  [%s]") % key("jump")
		"obstacle": return tr("Cross the marked equipment case")
		"desk": return tr("Read the notes on the desk  [%s]") % key("interact")
		"blueprint": return tr("Study the prosthesis blueprint  [%s]") % key("interact")
		_: return tr("Leave through the laboratory door")

func say(text: String, duration: float = 4.0) -> void:
	if dialogue_tween and dialogue_tween.is_valid(): dialogue_tween.kill()
	dialogue.text = text
	dialogue.modulate.a = 0
	dialogue_tween = create_tween()
	dialogue_tween.tween_property(dialogue, "modulate:a", 1.0, 0.35)
	dialogue_tween.tween_interval(duration)
	dialogue_tween.tween_property(dialogue, "modulate:a", 0.0, 0.65)

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed > 0.3:
		elapsed = 0
		refresh()
