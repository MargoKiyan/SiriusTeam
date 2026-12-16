extends RefCounted

const KIT = "res://assets/game_assets/ui/gothic-manor-pixel-ui-kit-ravenhollow-lite-v1.0/1x/"
const DUSK = preload("res://assets/campaign/city_dusk.png")

static func label(parent: Node, text: String, size: int = 24) -> Label:
	var item := Label.new()
	item.text = text
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size", size)
	parent.add_child(item)
	return item

static func icon(parent: Node, file: String, size: int = 48) -> TextureRect:
	var item := TextureRect.new()
	item.texture = load(file if file.begins_with("res://") else KIT + "icons/" + file + ".png")
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	item.custom_minimum_size = Vector2(size, size)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

static func button(parent: Node, text: String, callback: Callable) -> Button:
	var item := Button.new()
	item.text = text
	item.custom_minimum_size.y = 48
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(item)
	item.pressed.connect(func(): Global.audio.cue("switch", -9.0))
	item.pressed.connect(callback)
	return item

static func screen(root: Control, translucent: bool = false, title_screen := false) -> VBoxContainer:
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not translucent:
		var wall := TextureRect.new()
		wall.texture = DUSK
		wall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wall.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(wall)
		wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.035, 0.085, 0.097, 0.78 if translucent else (0.13 if title_screen else 0.45))
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	root.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.follow_focus = true
	scroll.offset_left = 24
	scroll.offset_right = -24
	scroll.offset_top = 24
	scroll.offset_bottom = -24
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 440
	center.add_child(panel)
	if title_screen:
		center.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		scroll.offset_left = 64
		panel.custom_minimum_size.x = 390
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("0b1722ed")
		frame.border_color = Color("a07b68")
		frame.set_border_width_all(1)
		frame.set_content_margin_all(24)
		panel.add_theme_stylebox_override("panel", frame)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	return box

static func heading(box: VBoxContainer, title: String, emblem: String = "", font_size := 44) -> void:
	if not emblem.is_empty():
		icon(box, emblem, 64)
	label(box, title, font_size).modulate = Color("e3e0c9")
	var line := HSeparator.new()
	box.add_child(line)

static func focus_when_shown(root: Control, first: Control) -> void:
	root.visibility_changed.connect(func():
		if first.is_visible_in_tree():
			first.grab_focus()
	, CONNECT_DEFERRED)
