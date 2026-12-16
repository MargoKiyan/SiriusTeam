extends Control

const MECHANISMS = preload("res://assets/trials/mechanisms.png")
const INK = Color("e6dfc6")
const MUTED = Color("a7b0a3")
const READY = Color("afd0ac")
const CHAPTER_INK := [Color("e1bd93"), Color("9bcec2"), Color("bad4df"), Color("e4ae7a"), Color("dbcaa8")]
var energy_label: Label
var gem_row: HBoxContainer
var objective_label: Label
var level_label: Label
var dash_label: Label
var dash_bar: ProgressBar
var tether_label: Label
var movement_label: Label
var controls_label: Label
var gems: Array[TextureRect] = []
var player: PlatformerHeroController
var pause_button: Button
var last_chapter := -1
var hint_elapsed = 1.0
var level_hud_enabled := true
var component_tweens: Array[Tween] = []

func _language_changed() -> void:
	last_chapter = -1
	_update_energy(Global.energy_cells)
	_refresh_hints()

func _ready() -> void:
	Global.language_changed.connect(_language_changed)
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	Global.energy_cells_changed.connect(_update_energy)
	_update_energy(Global.energy_cells)
	_refresh_hints()
	visible = false

func _panel(parent_node: Node, node_name: String) -> PanelContainer:
	var panel = PanelContainer.new()
	panel.name = node_name
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_node.add_child(panel)
	var style := panel.get_theme_stylebox("panel").duplicate() as StyleBox
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, 12.0)
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _column(parent_node: Node) -> VBoxContainer:
	var column = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 4)
	parent_node.add_child(column)
	return column

func _row(parent_node: Node) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	parent_node.add_child(row)
	return row

func _label(parent_node: Node, value: String, font_size: int = 24, color: Color = INK) -> Label:
	var label = Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent_node.add_child(label)
	return label

func _icon(parent_node: Node, texture: Texture2D, size_px: int = 24) -> TextureRect:
	var icon = TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(size_px, size_px)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_node.add_child(icon)
	return icon

func _build() -> void:
	var top = _row(self)
	top.name = "TopBar"
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 20
	top.offset_right = -20
	top.offset_top = 20
	var objective = _column(_panel(top, "Objective"))
	var count_row = _row(objective)
	var cell_texture := AtlasTexture.new()
	cell_texture.atlas = MECHANISMS
	cell_texture.region = Rect2(105, 0, 16, 16)
	_icon(count_row, cell_texture, 28)
	energy_label = _label(count_row, "ENERGY  0 / 4", 30)
	energy_label.name = "EnergyCount"
	gem_row = _row(objective)
	for i in Global.REQUIRED_ENERGY_CELLS:
		gems.append(_icon(gem_row, cell_texture))
	objective_label = _label(objective, "Collect cells to open the exit", 20, MUTED)
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	var right = _column(_panel(top, "Level"))
	right.get_parent().size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	level_label = _label(right, "LEVEL 01", 30)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_button = Button.new()
	pause_button.name = "PauseButton"
	pause_button.text = "PAUSE  [ESC]"
	pause_button.custom_minimum_size = Vector2(160, 40)
	pause_button.add_theme_font_size_override("font_size", 22)
	pause_button.pressed.connect(func():
		Global.set_pause(true)
		pause_button.release_focus())
	right.add_child(pause_button)

	var bottom = _row(self)
	bottom.name = "BottomBar"
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom.offset_left = 20
	bottom.offset_right = -20
	bottom.offset_top = -126
	bottom.offset_bottom = -20
	var dash_panel = _panel(bottom, "Dash")
	dash_panel.custom_minimum_size.x = 250
	var dash_column = _column(dash_panel)
	dash_label = _label(dash_column, "DASH READY", 24, READY)
	dash_bar = ProgressBar.new()
	dash_bar.name = "DashMeter"
	dash_bar.custom_minimum_size = Vector2(210, 18)
	dash_bar.show_percentage = false
	dash_bar.max_value = 1.0
	dash_bar.step = 0.001
	dash_bar.value = 1.0
	dash_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dash_column.add_child(dash_bar)
	tether_label = _label(dash_column, "", 17, MUTED)
	tether_label.hide()
	movement_label = _label(dash_column, "", 19, MUTED)
	var help_panel = _panel(bottom, "Controls")
	help_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var help_column = _column(help_panel)
	_label(help_column, "CONTROLS", 20, MUTED)
	controls_label = _label(help_column, "", 21)
	controls_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _key(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
	return "?"

func _refresh_hints() -> void:
	controls_label.text = tr("%s / %s  Move    %s  Jump    %s  Climb up\n%s  Climb down    LMB  Punch    %s  Run") % [
		_key("move_left"), _key("move_right"), _key("jump"), _key("move_up"), _key("move_down"), _key("run")]

func _update_energy(count: int) -> void:
	energy_label.text = tr("ENERGY  %d / %d") % [count, Global.REQUIRED_ENERGY_CELLS]
	objective_label.text = "Exit unlocked - find the doorway" if count >= Global.REQUIRED_ENERGY_CELLS else "Collect cells to open the exit"
	objective_label.add_theme_color_override("font_color", READY if count >= Global.REQUIRED_ENERGY_CELLS else MUTED)
	for i in gems.size():
		gems[i].modulate = Color.WHITE if i < count else Color(0.42, 0.47, 0.45)

func _process(delta: float) -> void:
	visible = level_hud_enabled and Global.is_game_started and not Global.is_paused
	if not visible:
		return
	if not is_instance_valid(player) or player.is_queued_for_deletion() or not player.is_inside_tree():
		player = get_tree().get_first_node_in_group("main_player") as PlatformerHeroController
	if last_chapter != Global.current_level:
		last_chapter = Global.current_level
		var current := get_tree().current_scene
		var caption: String = current.chapter_title() if current != null and current.has_method("chapter_title") else "Level"
		level_label.text = "%02d   /   %s" % [Global.current_level, tr(caption).to_upper()]
		level_label.add_theme_color_override("font_color", CHAPTER_INK[clampi(Global.current_level - 1, 0, CHAPTER_INK.size() - 1)])
	if not is_instance_valid(player):
		return
	if player.is_dashing:
		dash_label.text = "DASH STRIKE"
		dash_bar.value = player.dash_timer / player.dash_duration
	elif player.can_dash:
		dash_label.text = tr("DASH  [%s]") % _key("dash")
		dash_bar.value = 1.0
	else:
		dash_label.text = "LAND TO RECHARGE"
		dash_bar.value = 0.0
	dash_label.add_theme_color_override("font_color", READY if player.can_dash else MUTED)
	movement_label.text = tr("%s / %s - climb up / down") % [_key("move_up"), _key("move_down")] if player.wall_attached else tr("[%s] Dash") % _key("dash")
	var attached := is_instance_valid(player.grapple.anchor)
	var target := is_instance_valid(player.grapple.candidate)
	tether_label.visible = player.tether_enabled and (attached or target or player.tether_borrowed)
	if tether_label.visible:
		tether_label.text = tr("RELEASE [%s]") % _key("charge") if attached else (tr("LOAN REEL  [%s]") if player.tether_borrowed else tr("ANCHOR  [%s]")) % _key("charge")
		tether_label.add_theme_color_override("font_color", READY)
	hint_elapsed += delta
	if hint_elapsed >= 0.25:
		hint_elapsed = 0.0
		_refresh_hints()

func configure_for_level(enabled: bool, components: Array = ["Objective", "Level", "Dash", "Controls"]) -> void:
	level_hud_enabled = enabled
	_set_compact(false)
	for tween in component_tweens:
		if tween.is_valid(): tween.kill()
	component_tweens.clear()
	visible = enabled and Global.is_game_started and not Global.is_paused
	for section in ["Objective", "Level", "Dash", "Controls"]:
		var panel := find_child(section, true, false) as Control
		panel.visible = section in components
		panel.modulate.a = 1.0

func configure_trial(has_prototype: bool, needs_cells := true) -> void:
	var components := ["Level"]
	if needs_cells:
		components.append("Objective")
	if has_prototype:
		components.append("Dash")
	configure_for_level(true, components)
	_set_compact(true)

func _set_compact(enabled: bool) -> void:
	gem_row.get_parent().get_parent().size_flags_vertical = Control.SIZE_SHRINK_BEGIN if enabled else Control.SIZE_FILL
	gem_row.visible = not enabled
	objective_label.visible = not enabled
	movement_label.visible = not enabled
	energy_label.add_theme_font_size_override("font_size", 25 if enabled else 30)
	level_label.add_theme_font_size_override("font_size", 20 if enabled else 30)
	pause_button.custom_minimum_size = Vector2(112, 31) if enabled else Vector2(160, 40)
	var bottom := get_node("BottomBar") as HBoxContainer
	bottom.offset_top = -80 if enabled else -126
	var dash := bottom.get_node("Dash") as PanelContainer
	dash.custom_minimum_size.x = 194 if enabled else 250
	dash_bar.custom_minimum_size = Vector2(145, 12) if enabled else Vector2(210, 18)

func reveal_component(section: String) -> void:
	var panel := find_child(section, true, false) as Control
	if panel == null: return
	panel.show()
	panel.modulate.a = 0
	var tween := create_tween()
	component_tweens.append(tween)
	tween.tween_property(panel, "modulate:a", 1.0, 0.8)
