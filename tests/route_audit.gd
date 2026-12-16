extends SceneTree

const CAMPAIGN = preload("res://scenes/game/campaign.gd")
const PROFILES := [
	Vector4i(16, 1, 0, 0), Vector4i(24, 1, 1, 0), Vector4i(29, 8, 1, 4),
	Vector4i(35, 14, 1, 8), Vector4i(43, 27, 1, 2), Vector4i(52, 34, 1, 11),
	Vector4i(37, 23, 0, 2), Vector4i(48, 12, 0, 14), Vector4i(61, 30, 1, 21),
]
const REST_ROOM := "watch_room.tscn"

class Attempt:
	var farthest := 0.0
	var exit_reached := false
	var recoveries := 0
	var longest_return := 0
	var recovery_ok := true

var game: Node
var global: Node

func _initialize() -> void:
	call_deferred("audit")

func audit() -> void:
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	global = root.get_node("Global")
	global.is_game_started = true
	game.practice_run = true
	game.main_menu.hide()
	var enforce := OS.get_environment("PROSTHESIS_ENFORCE_ROUTES") == "1"
	var failures := PackedStringArray()
	var bypassed := 0
	var count := 0
	var total_recoveries := 0
	var longest_return := 0
	var bad_returns := PackedStringArray()
	for chapter in CAMPAIGN.CHAPTERS:
		for path: String in chapter:
			if not path.begins_with(CAMPAIGN.ROUTES):
				continue
			count += 1
			var room := path.get_file()
			var farthest := 0.0
			var successes := PackedInt32Array()
			var recoveries := 0
			for i in PROFILES.size():
				var result := await try_room(path, PROFILES[i])
				farthest = maxf(farthest, result.farthest)
				recoveries += result.recoveries
				longest_return = maxi(longest_return, result.longest_return)
				if not result.recovery_ok:
					bad_returns.append("%s profile %d" % [room, i + 1])
				if result.exit_reached:
					successes.append(i + 1)
			if not successes.is_empty():
				bypassed += 1
				if room != REST_ROOM:
					failures.append(room)
			total_recoveries += recoveries
			print("%s  farthest=%.0f  exits=%s  recoveries=%d" % [room, farthest, successes, recoveries])
	print("Route audit: %d/%d reachable with movement, run and periodic jumps." % [bypassed, count])
	print("Recovery audit: %d respawns, longest return %d physics ticks." % [total_recoveries, longest_return])
	if not bad_returns.is_empty():
		push_error("Return lamp did not restore position and control within 12 ticks: " + ", ".join(bad_returns))
	if enforce and not failures.is_empty():
		push_error("Unplanned easy routes: " + ", ".join(failures))
	quit(1 if not bad_returns.is_empty() or (enforce and not failures.is_empty()) else 0)

func try_room(path: String, profile: Vector4i) -> Attempt:
	global.reset_level_data()
	game.load_level(path)
	var level: Node = game.get_node("LevelHolder").get_child(0)
	var player: CharacterBody2D = level.player
	for i in 5 + profile.w:
		await physics_frame
	send_key(KEY_D, true)
	if profile.z:
		send_key(KEY_SHIFT, true)
	var result := Attempt.new()
	result.farthest = player.position.x
	var return_started := -1
	for i in 780:
		if i % profile.x == 0:
			send_key(KEY_SPACE, true)
		elif i % profile.x == profile.y:
			send_key(KEY_SPACE, false)
		await physics_frame
		result.farthest = maxf(result.farthest, player.position.x)
		if level.returning and return_started < 0:
			return_started = i
		elif not level.returning and return_started >= 0:
			var duration := i - return_started
			result.recoveries += 1
			result.longest_return = maxi(result.longest_return, duration)
			result.recovery_ok = result.recovery_ok and duration <= 12 \
				and not player.cinematic_locked and player.position.distance_to(level.respawn_point) < 5.0
			return_started = -1
		if level.door.overlaps_body(player) and level._is_gate_open():
			result.exit_reached = true
			break
	send_key(KEY_D, false)
	send_key(KEY_SHIFT, false)
	send_key(KEY_SPACE, false)
	return result

func send_key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
