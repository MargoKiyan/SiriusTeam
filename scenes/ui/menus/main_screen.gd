extends Control

const UI = preload("res://scenes/ui/shared/menu_layout.gd")
const SETTINGS = preload("res://scenes/ui/settings/settings.tscn")
var credits: Control
var options: Control
var levels: Control
var content: VBoxContainer
var play_button: Button
var continue_button: Button
var continue_message: Label

func _ready() -> void:
	content = UI.screen(self, false, true)
	content.add_theme_constant_override("separation", 7)
	UI.label(content, "S I R I U S    T E A M", 19).modulate = Color("e7a05f")
	UI.heading(content, "PROSTHESIS", "", 66)
	UI.label(content, "Technology.   Power.   Control.", 22).modulate = Color("e8c699")
	play_button = UI.button(content, "New game", _on_new_game_pressed)
	continue_button = UI.button(content, "Continue", func(): get_tree().current_scene.continue_game())
	continue_message = UI.label(content, "", 18)
	continue_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	continue_message.custom_minimum_size.x = 342
	SaveManager.progress_saved.connect(_refresh_continue)
	visibility_changed.connect(_refresh_continue)
	_refresh_continue()
	UI.button(content, "Level select", _on_levsel_pressed)
	UI.button(content, "Settings & controls", _on_options_pressed)
	UI.button(content, "Credits", _open_credits)
	UI.button(content, "Quit game", _on_exit_pressed)
	UI.label(content, "ARROWS / ENTER   Navigate & select", 18)
	credits = Control.new()
	credits.name = "Credits"
	add_child(credits)
	var roll := UI.screen(credits)
	UI.heading(roll, "SIRIUS TEAM", "res://assets/interface/limb.png")
	for entry in [["Game design & production", "Maksym Stetyi"], ["Creative direction", "Vladyslav Kolchanov"], ["Art direction & story", "Artemii Vyhovskyi"], ["Sound, pixel art & macOS testing", "Marharyta Kyian"]]:
		UI.label(roll, entry[0], 19).modulate = Color("e7a05f")
		UI.label(roll, entry[1], 28)
	UI.focus_when_shown(credits, UI.button(roll, "Back", close_windows))
	credits.hide()
	levels = Control.new()
	levels.name = "LevelSelect"
	add_child(levels)
	var box := UI.screen(levels)
	UI.heading(box, "Level select")
	var campaign = preload("res://scenes/game/campaign.gd")
	var level_button: Button
	for index in campaign.TITLES.size():
		var button := UI.button(box, "%02d  %s" % [index + 1, campaign.TITLES[index]], _practice.bind(index + 1))
		if index == 0:
			level_button = button
	UI.label(box, "Chapter practice keeps your campaign save.", 19)
	UI.button(box, "Back", close_windows)
	UI.focus_when_shown(levels, level_button)
	levels.hide()
	options = SETTINGS.instantiate()
	add_child(options)
	options.closed.connect(close_windows)
	options.hide()
	UI.focus_when_shown(self, play_button)
	play_button.grab_focus.call_deferred()

func _open_credits() -> void:
	content.hide()
	credits.show()

func _on_new_game_pressed() -> void:
	get_tree().current_scene.call("start_new_game")

func _practice(chapter: int) -> void:
	get_tree().current_scene.call("start_practice", chapter)

func _on_levsel_pressed() -> void:
	content.hide()
	levels.show()

func _on_options_pressed() -> void:
	content.hide()
	options.show()

func _on_exit_pressed() -> void:
	Global.exit_game()

func close_windows() -> void:
	credits.hide()
	levels.hide()
	options.hide()
	content.show()
	if is_visible_in_tree():
		play_button.grab_focus.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		close_windows()
		get_viewport().set_input_as_handled()

func _refresh_continue() -> void:
	if continue_button == null: return
	var data := SaveManager.read_progress()
	var reason := SaveManager.continue_status(data)
	continue_button.disabled = not reason.is_empty()
	continue_button.tooltip_text = reason
	continue_message.text = reason if not data.is_empty() or not SaveManager.last_error.is_empty() else ""
	continue_message.visible = not continue_message.text.is_empty()

func show_continue_message(message: String) -> void:
	continue_message.text = message
	continue_message.show()
