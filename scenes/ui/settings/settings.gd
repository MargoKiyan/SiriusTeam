extends Control

signal closed
const UI = preload("res://scenes/ui/shared/menu_layout.gd")
const BIND = preload("res://scenes/ui/settings/bind_button.gd")
var categories: Array[Control] = []
var tabs: Array[Button] = []
var volume: HSlider
var percent: Label
var channels := {}
var fullscreen_button: Button
var language_button: Button
var comfort := {}
var bindings: Array[Button] = []
static var window_preference_loaded := false

func _ready() -> void:
	var box := UI.screen(self)
	UI.heading(box, "Settings", "", 40)
	language_button = UI.button(box, "", _switch_language)
	Global.language_changed.connect(_refresh_language)
	_refresh_language()
	var row := HBoxContainer.new()
	box.add_child(row)
	for title in ["Audio", "Controls", "Display"]:
		var index := tabs.size()
		tabs.append(UI.button(row, title, _show_category.bind(index)))
		var page := VBoxContainer.new()
		page.custom_minimum_size.y = 260
		page.add_theme_constant_override("separation", 8)
		categories.append(page)
		box.add_child(page)
	UI.label(categories[0], "MASTER VOLUME", 28)
	
	volume = HSlider.new()
	volume.min_value = 0
	volume.max_value = 1
	volume.step = 0.01
	volume.custom_minimum_size = Vector2(0, 44)
	categories[0].add_child(volume)
	percent = UI.label(categories[0], "")
	volume.value_changed.connect(_set_volume)
	for channel in Global.audio.MIX:
		var strip := HBoxContainer.new()
		categories[0].add_child(strip)
		UI.label(strip, channel, 22).custom_minimum_size.x = 106
		var slider := HSlider.new()
		slider.max_value = 1.0
		slider.step = 0.01
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.custom_minimum_size.y = 30
		strip.add_child(slider)
		var value := UI.label(strip, "", 20)
		value.custom_minimum_size.x = 56
		channels[channel] = [slider, value]
		slider.value_changed.connect(_mix.bind(channel))
	UI.label(categories[0], "Changes are saved automatically.", 20)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	categories[1].add_child(grid)
	for item in [["Left", "move_left"], ["Right", "move_right"], ["Climb up", "move_up"], ["Climb down", "move_down"], ["Jump", "jump"], ["Run", "run"], ["Dash", "dash"], ["Grapple (hold)", "charge"], ["Interact", "interact"], ["Pulse", "pulse"]]:
		UI.label(grid, item[0], 22)
		var key := Button.new()
		key.set_script(BIND)
		key.set("action_name", item[1])
		key.custom_minimum_size = Vector2(78, 38)
		key.add_theme_font_size_override("font_size", 20)
		grid.add_child(key)
		bindings.append(key)
	UI.label(categories[1], "Click a key, then press its replacement.", 20)
	UI.label(categories[1], "LMB  Attack    /    ESC  Pause or cancel", 20)
	UI.label(categories[2], "WINDOW MODE", 28)
	for option in ["reduced_shake", "reduced_flash"]:
		var toggle := CheckButton.new()
		toggle.text = "Disable camera shake" if option == "reduced_shake" else "Reduce flashes"
		toggle.add_theme_font_size_override("font_size", 22)
		toggle.toggled.connect(_comfort.bind(option))
		comfort[option] = toggle
		categories[2].add_child(toggle)
	fullscreen_button = UI.button(categories[2], "", _toggle_fullscreen)
	UI.label(categories[2], "Pixel art uses crisp nearest filtering.", 20)
	UI.button(box, "Back", func(): closed.emit())
	visibility_changed.connect(_refresh)
	_show_category(0)
	if not window_preference_loaded:
		window_preference_loaded = true
		var config := ConfigFile.new()
		if config.load("user://menu_settings.cfg") == OK and config.has_section_key("display", "fullscreen"):
			_set_window_mode(config.get_value("display", "fullscreen"))
	_refresh()

func _show_category(index: int) -> void:
	for i in categories.size():
		categories[i].visible = i == index
		tabs[i].modulate = Color.WHITE if i == index else Color("a99585")

func _refresh() -> void:
	var config := ConfigFile.new()
	config.load("user://menu_settings.cfg")
	for option in comfort:
		var enabled := bool(config.get_value("display", option, false))
		Global.set(option, enabled)
		comfort[option].set_pressed_no_signal(enabled)
	var amount := float(config.get_value("sound", "volume", 0.6))
	volume.set_value_no_signal(amount)
	_apply_volume(amount)
	for channel in channels:
		var gain := AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(channel))
		channels[channel][0].set_value_no_signal(gain)
		channels[channel][1].text = "%d%%" % roundi(gain * 100)
	_update_window_text()
	for key in bindings:
		key.call("_update_text")
	if is_visible_in_tree():
		_focus_audio_tab.call_deferred()

func _focus_audio_tab() -> void:
	if is_visible_in_tree():
		tabs[0].grab_focus()

func _apply_volume(amount: float) -> void:
	AudioServer.set_bus_volume_linear(0, amount)
	percent.text = "%d%%" % roundi(amount * 100)

func _mix(amount: float, channel: String) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(channel), amount)
	channels[channel][1].text = "%d%%" % roundi(amount * 100)
	var config := ConfigFile.new()
	config.load("user://menu_settings.cfg")
	config.set_value("sound", channel, amount)
	config.save("user://menu_settings.cfg")

func _set_volume(amount: float) -> void:
	_apply_volume(amount)
	var config := ConfigFile.new()
	config.load("user://menu_settings.cfg")
	config.set_value("sound", "volume", amount)
	config.save("user://menu_settings.cfg")

func _toggle_fullscreen() -> void:
	var fullscreen := DisplayServer.window_get_mode() not in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	_set_window_mode(fullscreen)
	var config := ConfigFile.new()
	config.load("user://menu_settings.cfg")
	config.set_value("display", "fullscreen", fullscreen)
	config.save("user://menu_settings.cfg")
	_update_window_text()

func _set_window_mode(fullscreen: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func _update_window_text() -> void:
	var fullscreen := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	fullscreen_button.text = "Fullscreen  /  switch to windowed" if fullscreen else "Windowed  /  switch to fullscreen"

func _comfort(enabled: bool, option: String) -> void:
	Global.set(option, enabled)
	var config := ConfigFile.new()
	config.load("user://menu_settings.cfg")
	config.set_value("display", option, enabled)
	config.save("user://menu_settings.cfg")

func _switch_language() -> void:
	Global.set_language("en" if TranslationServer.get_locale() == "uk" else "uk")

func _refresh_language() -> void:
	language_button.text = "Мова    Українська   ›   English" if TranslationServer.get_locale() == "uk" else "Language    English   ›   Українська"
