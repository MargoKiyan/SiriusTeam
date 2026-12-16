extends Node

signal energy_cells_changed(energy_cells: int)
signal pause_state_changed(is_paused: bool)

const REQUIRED_ENERGY_CELLS: int = 4

var energy_cells: int = 0
var current_level: int = 1
var is_game_started: bool = false:
	set(value):
		is_game_started = value
		_update_cursor()
var reduced_shake := false
var reduced_flash := false
var is_paused: bool = false

var able_charge: bool = false
var charge_point: Node2D = null

var audio := preload("res://scenes/game/soundscape.gd").new()

signal language_changed

func _update_cursor() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if is_game_started and not is_paused else Input.MOUSE_MODE_VISIBLE

func set_language(code: String, persist := true) -> void:
	if code not in ["en", "uk"]: code = "en"
	TranslationServer.set_locale(code)
	language_changed.emit()
	if persist:
		var config := ConfigFile.new()
		var result := config.load("user://menu_settings.cfg")
		if result != OK and result != ERR_FILE_NOT_FOUND: return
		config.set_value("interface", "language", code)
		if config.save("user://menu_settings.cfg") != OK:
			push_warning("Could not save language preference.")

func _ready() -> void:
	var uk := Translation.new()
	uk.locale = "uk"
	var messages := preload("res://autoload/uk.gd").MESSAGES
	for source in messages:
		uk.add_message(source, messages[source])
	TranslationServer.add_translation(uk)
	var config := ConfigFile.new()
	config.load("user://menu_settings.cfg")
	set_language(config.get_value("interface", "language", "en"), false)
	_update_cursor()
	add_child(audio)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	if is_game_started and event.is_action_pressed("ui_cancel") and not event.is_echo():
		var pause_menu = get_node_or_null("/root/MainGame/UILayer/Pause")
		if is_paused and pause_menu != null and pause_menu.call("close_options"):
			return
		get_viewport().set_input_as_handled()
		toggle_pause()

func reset_level_data() -> void:
	energy_cells = 0
	able_charge = false
	charge_point = null
	energy_cells_changed.emit(energy_cells)

func add_energy_cell() -> void:
	set_energy_cells(energy_cells + 1)

func set_energy_cells(count: int) -> void:
	energy_cells = count
	energy_cells_changed.emit(energy_cells)

func set_pause(value: bool) -> void:
	if is_paused == value:
		return

	is_paused = value
	_update_cursor()
	get_tree().paused = value
	pause_state_changed.emit(value)

func toggle_pause() -> void:
	set_pause(!is_paused)

var closing := false

func exit_game() -> void:
	if closing:
		return
	closing = true
	await audio.shutdown()
	get_tree().quit()
