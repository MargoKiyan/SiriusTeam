extends Node2D

const MAIN_PATH := "res://main_game.tscn"
const LOCKED_COLOR := Color("e6a16d")
const READY_COLOR := Color("9cead2")
const CELL_SOUND := preload("res://assets/trials/cell.tres")
const CHECKPOINT_SOUND := preload("res://assets/trials/checkpoint.tres")
const COIL_SOUND := preload("res://assets/trials/coil.tres")
const TRIP_SOUND := preload("res://assets/trials/trip.tres")
const FIT_SOUND := preload("res://assets/trials/fit.tres")
const CARRIER_LATCH := preload("res://assets/campaign/architecture/carrier_latch.wav")
const IMPACT := preload("res://scenes/objects/trials/impact.gd")

@export var chapter := 2
@export var room_width := 1024
@export var arrival_hint := ""

@onready var player: PlatformerHeroController = $Player
@onready var door: Area2D = $ExitDoor
@onready var bench: Area2D = get_node_or_null("Workbench")
@onready var status: Label = $ExitDoor/Status
@onready var hint: Label = $RoomUI/Bottom/Hint
@onready var camera: PlatformerFollowCamera = $Player/Camera2D
@onready var respawn_point: Vector2 = $PlayerSpawn.global_position
var hud: Control
var active_checkpoint: Area2D
var message := ""
var message_action := ""
var message_timer := 0.0
var respawn_pending := false
var respawn_tween: Tween
var finishing := false
var last_energy := 0
var recovered_cells: Array[String] = []
var drone_defeated := false
var reel_calibrated := false
var resume_write_pending := false
@onready var sound := AudioStreamPlayer.new()

func _ready() -> void:
	if scene_file_path == preload("res://scenes/game/campaign.gd").WORKSHOP:
		add_child(preload("res://scenes/levels/campaign/atelier.gd").new())
	add_child(sound)
	sound.bus = "SFX"
	sound.volume_db = -6.0
	var main := get_tree().current_scene
	hud = main.get_node_or_null("UILayer/HUD") if main else null
	if hud == null:
		Global.reset_level_data()
	$RoomUI/FallbackHUD.visible = hud == null
	camera.zoom = Vector2(2.8, 2.8)
	camera.limit_left = 0
	camera.limit_right = room_width
	camera.limit_top = -160
	camera.limit_bottom = 258
	camera.track(Vector2(38, -22), Vector2(34, 124))
	Global.energy_cells_changed.connect(_refresh_door)
	Global.pause_state_changed.connect(_show_room_ui)
	for checkpoint in $Checkpoints.get_children():
		checkpoint.body_entered.connect(_reached_checkpoint.bind(checkpoint))
	for plate in $PulsePlates.get_children():
		plate.shocked.connect(_request_respawn.bind("Electric shock"))
	var transfer := get_node_or_null("RailLift")
	if transfer:
		transfer.docked.connect(func():
			if transfer.position.distance_to(player.position) < 130.0:
				_play_cue(CARRIER_LATCH))
	$LiftCoil.sprung.connect(func():
		_play_cue(COIL_SOUND)
		IMPACT.burst(self, $LiftCoil.global_position + Vector2(0, -5), READY_COLOR, 1.2))
	var drone := get_node_or_null("TestDrone")
	if drone != null:
		drone.hit_player.connect(_request_respawn.bind("Drone hit"))
		drone.defeated.connect(func():
			drone_defeated = true
			IMPACT.burst(self, drone.global_position - Vector2(0, 5), LOCKED_COLOR, 1.4)
			_show_message("Drone disabled. Energy cell recovered.", 2.1)
			_queue_resume_write())
	var pit := get_node_or_null("PitHazard") as Area2D
	if pit != null:
		pit.body_entered.connect(_request_respawn.bind("Fell into the shaft"))
	_refresh_door(Global.energy_cells)
	if hud != null:
		hud.configure_trial(not player.story_limited)
	if player.tether_borrowed:
		player.grapple.swing_released.connect(_calibrate_reel)
	_show_room_ui(Global.is_paused)
	_show_message(arrival_hint, 4.0)
	if bench == null:
		add_child(preload("res://scenes/levels/campaign/city_detail.gd").new())

func _calibrate_reel() -> void:
	if reel_calibrated or finishing or respawn_pending:
		return
	reel_calibrated = true
	player.tether_borrowed = false
	_play_cue(FIT_SOUND)
	player.get_node("Camera2D").impact()
	Global.audio.cue("ratchet",-8,1.2)
	IMPACT.burst(self, player.global_position, READY_COLOR)
	_show_message("Morgan: I have the tension setting. My reel is online.", 2.8)
	_queue_resume_write()

func _physics_process(_delta: float) -> void:
	if player.position.y > 251.0:
		_request_respawn(player, "Fell off the walkway")

func _process(delta: float) -> void:
	message_timer = maxf(message_timer - delta, 0.0)
	hint.text = _current_hint()
	$RoomUI/Bottom.visible = not hint.text.is_empty()

func _current_hint() -> String:
	if respawn_pending:
		return message
	if bench != null and player.story_limited and bench.overlaps_body(player):
		return tr("[%s]  Fit the prototype") % _key_hint("interact")
	if door.overlaps_body(player):
		if finishing:
			return ""
		if message_timer > 0.0 and message.begins_with("Save failed"):
			return _display_message()
		if _exit_ready():
			return tr("[%s]  Open the next room") % _key_hint("interact")
		return _missing_cell_hint()
	for zone in $Hints.get_children():
		if zone.overlaps_body(player):
			return tr(str(zone.get_meta("hint"))).format({
				"jump": _key_hint("jump"),
				"dash": _key_hint("dash"), "charge": _key_hint("charge"),
				"run": _key_hint("run"),
				"up": _key_hint("move_up"), "down": _key_hint("move_down"),
			})
	if message_timer <= 0.0: return ""
	return _display_message()

func _display_message() -> String:
	if not message_action.is_empty():
		return tr(message) % _key_hint(message_action)
	return tr(message).format({"charge": _key_hint("charge"), "dash": _key_hint("dash")})

func _missing_cell_hint() -> String:
	for cell in $Cells.get_children():
		if not cell.is_queued_for_deletion():
			return str(cell.get_meta("recovery_hint", "Recover the remaining energy cells."))
	return "Backtrack to the drone in the test bay." if has_node("TestDrone") else "Recover the remaining energy cells."

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed("interact") or finishing or respawn_pending:
		return
	if bench != null and player.story_limited and bench.overlaps_body(player):
		get_viewport().set_input_as_handled()
		_fit_prototype()
	elif door.overlaps_body(player) and _exit_ready():
		get_viewport().set_input_as_handled()
		_complete_room.call_deferred()

func _fit_prototype(animate := true) -> void:
	player.story_limited = false
	$Workbench/Status.text = "PROTOTYPE FITTED"
	$Workbench/Status.modulate = READY_COLOR
	$Workbench/Panel.modulate = READY_COLOR
	var barrier: AnimatableBody2D = $AccessBarrier
	if animate:
		var retract := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		retract.tween_property(barrier, "position:y", barrier.position.y - 110.0, 0.35).set_trans(Tween.TRANS_SINE)
		retract.tween_callback(_hide_barrier.bind(barrier))
	else:
		_hide_barrier(barrier)
	_refresh_door(Global.energy_cells)
	if hud != null:
		hud.reveal_component("Dash")
	if animate:
		_play_cue(FIT_SOUND)
		_show_message("Company trial live   /   [%s] Dash   /   LMB Strike", 2.2, "dash")
		_queue_resume_write()

func _hide_barrier(barrier: AnimatableBody2D) -> void:
	barrier.get_node("CollisionShape2D").set_deferred("disabled", true)
	barrier.hide()

func _refresh_door(count: int) -> void:
	var unlocked := _exit_ready()
	status.text = "EXIT OPEN" if unlocked else tr("EXIT  %d / %d") % [count, Global.REQUIRED_ENERGY_CELLS]
	status.modulate = READY_COLOR if unlocked else LOCKED_COLOR
	$ExitDoor/Visual.modulate = READY_COLOR if unlocked else Color.WHITE
	$RoomUI/FallbackHUD.text = tr("ENERGY  %d / %d") % [count, Global.REQUIRED_ENERGY_CELLS]
	if count > last_energy:
		for cell in $Cells.get_children():
			var id := String(cell.name)
			if cell.collected and id not in recovered_cells:
				recovered_cells.append(id)
		_play_cue(CELL_SOUND)
		_queue_resume_write()
	last_energy = count

func _exit_ready() -> bool:
	return not player.story_limited and Global.energy_cells >= Global.REQUIRED_ENERGY_CELLS

func _key_hint(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
	return "?"

func _reached_checkpoint(body: Node2D, point: Area2D) -> void:
	if body != player or active_checkpoint == point or respawn_pending:
		return
	_set_checkpoint(point)
	_play_cue(CHECKPOINT_SOUND)
	IMPACT.burst(self, point.global_position + Vector2(0, -22), READY_COLOR, 0.75)
	_show_message("Checkpoint active", 1.7)
	_queue_resume_write()

func _set_checkpoint(point: Area2D) -> void:
	if is_instance_valid(active_checkpoint):
		active_checkpoint.set_active(false)
	active_checkpoint = point
	respawn_point = point.get_node("ReturnPoint").global_position
	point.set_active(true)

func _queue_resume_write() -> void:
	if not resume_write_pending:
		resume_write_pending = true
		_write_resume.call_deferred()

func _write_resume() -> void:
	resume_write_pending = false
	if not is_inside_tree():
		return
	var game := get_tree().current_scene
	if game != null and game.has_method("save_trial_resume"):
		var state := {
			"checkpoint": String(active_checkpoint.name) if is_instance_valid(active_checkpoint) else "",
			"fitted": not player.story_limited,
			"cells": recovered_cells.duplicate(),
			"drone": drone_defeated,
			"reel_calibrated": reel_calibrated,
		}
		if not game.save_trial_resume(self, state):
			_show_message("Checkpoint set for this attempt. The save slot could not be updated.", 3.0)

func restore_trial_resume(state: Dictionary) -> void:
	if bench != null:
		if state.get("fitted", false) != true:
			player.reset_at(respawn_point)
			return
		_fit_prototype(false)
	if player.tether_borrowed and state.get("reel_calibrated", false) == true:
		reel_calibrated = true
		player.tether_borrowed = false
	var saved_cells = state.get("cells", [])
	if saved_cells is Array:
		for cell in $Cells.get_children():
			if String(cell.name) in saved_cells:
				recovered_cells.append(String(cell.name))
				cell.queue_free()
	var drone := get_node_or_null("TestDrone")
	drone_defeated = drone != null and state.get("drone", false) == true
	if drone_defeated:
		drone.queue_free()
	for checkpoint in $Checkpoints.get_children():
		if String(checkpoint.name) == state.get("checkpoint", ""):
			_set_checkpoint(checkpoint)
			break
	last_energy = recovered_cells.size() + int(drone_defeated)
	Global.set_energy_cells(last_energy)
	player.reset_at(respawn_point)
	_show_message("Returned to the checkpoint" if active_checkpoint else "Back at the entrance", 1.4)

func _request_respawn(body: Node2D, reason: String) -> void:
	if body != player or respawn_pending or finishing:
		return
	respawn_pending = true
	player.cinematic_locked = true
	player.velocity = Vector2.ZERO
	player.grapple.release(false)
	IMPACT.burst(self, player.global_position - Vector2(0, 7), LOCKED_COLOR)
	_play_cue(TRIP_SOUND)
	_show_message(reason, 0.25)
	var flash: ColorRect = $RoomUI/Flash
	flash.color = Color.TRANSPARENT if Global.reduced_flash else Color(0.20, 0.067, 0.063, 0.30)
	if respawn_tween:
		respawn_tween.kill()
	respawn_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	respawn_tween.tween_property(flash, "color", Color(0.035, 0.059, 0.071, 1.0), 0.16)
	respawn_tween.tween_callback(_return_to_checkpoint)
	respawn_tween.tween_property(flash, "color:a", 0.0, 0.15)

func _return_to_checkpoint() -> void:
	player.reset_at(respawn_point)
	player.cinematic_locked = false
	_show_message("Back at the checkpoint" if active_checkpoint else "Back at the entrance", 1.5)
	respawn_pending = false

func _complete_room() -> void:
	if finishing or respawn_pending or not _exit_ready() or not door.overlaps_body(player):
		return
	finishing = true
	var main := get_tree().current_scene
	if main != null and main.has_method("advance_room"):
		if not main.advance_room({"prototype_planned": true, "prosthesis_built": true}):
			finishing = false
			_show_message("Save failed. Press [%s] to retry.", 4.0, "interact")
	else:
		get_tree().change_scene_to_file(SaveManager.SHAFT_PATH if chapter == 2 else MAIN_PATH)

func _show_room_ui(paused: bool) -> void:
	$RoomUI.visible = not paused

func _show_message(text: String, duration: float, action := "") -> void:
	message_action = action
	message = text
	message_timer = duration

func _exit_tree() -> void:
	if is_instance_valid(sound):
		sound.stop()
		sound.stream = null

func _play_cue(stream: AudioStream) -> void:
	if DisplayServer.get_name() == "headless":
		return
	sound.stream = stream
	sound.play()
