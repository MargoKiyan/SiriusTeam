extends Control

const UI = preload("res://scenes/ui/shared/menu_layout.gd")
const SETTINGS = preload("res://scenes/ui/settings/settings.tscn")
var options: Control
var content: VBoxContainer
var level_info: Label
var resume_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	content = UI.screen(self, true)
	UI.heading(content, "Paused")
	level_info = UI.label(content, "", 22)
	resume_button = UI.button(content, "Resume", _on_resume_button_pressed)
	UI.button(content, "Settings", _on_options_button_pressed)
	UI.button(content, "Restart level", _on_restart_button_pressed)
	UI.button(content, "Main menu", _on_exit_button_pressed)
	UI.label(content, "ESC   Return to the game", 18)
	options = SETTINGS.instantiate()
	add_child(options)
	options.closed.connect(close_options)
	options.hide()
	hide()
	Global.pause_state_changed.connect(toggle_visibility)

func toggle_visibility(visible_state: bool) -> void:
	visible = visible_state
	options.hide()
	content.show()
	if visible_state:
		level_info.text = get_tree().current_scene.chapter_title()
		resume_button.grab_focus.call_deferred()

func close_options() -> bool:
	if options.visible:
		options.hide()
		content.show()
		resume_button.grab_focus.call_deferred()
		return true
	return false

func _on_resume_button_pressed() -> void:
	Global.set_pause(false)

func _on_options_button_pressed() -> void:
	content.hide()
	options.show()

func _on_exit_button_pressed() -> void:
	get_tree().current_scene.call("show_menu")

func _on_restart_button_pressed() -> void:
	get_tree().current_scene.call("restart_level")
