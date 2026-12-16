extends Node

@onready var level_holder: Node2D = $LevelHolder
@onready var main_menu: Control = $UILayer/MainMenu
@onready var ui_layer: CanvasLayer = $UILayer
@onready var room_fade: ColorRect = $UILayer/RoomFade

const CAMPAIGN = preload("res://scenes/game/campaign.gd")
const LEVEL_PATH = CAMPAIGN.OFFICE
var practice_run := false
var current_level_path: String = LEVEL_PATH
var transitioning := false
var fade_tween: Tween

const END_SCREEN_PATH = "res://scenes/ui/menus/end_screen.tscn"

func _ready() -> void:
	Global.is_game_started = false
	Global.set_pause(false)
	Global.reset_level_data()
	main_menu.visible = true

func load_level(level_path: String) -> void:
	var level_scene := load(level_path) as PackedScene
	if level_scene == null:
		push_error("Could not load level: " + level_path)
		return

	if level_path in [LEVEL_PATH, END_SCREEN_PATH]:
		Global.audio.play_music(Global.audio.CALM)
	elif level_path == CAMPAIGN.HOUSE + "study.tscn":
		Global.audio.play_music(Global.audio.EPIC)
	elif level_path.begins_with(CAMPAIGN.HOUSE):
		Global.audio.play_music(Global.audio.SIEGE)
	else:
		Global.audio.play_music(Global.audio.ACTIVE)
	_clear_current_level()
	$UILayer/HUD.configure_for_level(level_path != LEVEL_PATH)
	var level = level_scene.instantiate()
	if level_path == END_SCREEN_PATH:
		ui_layer.add_child(level)
	else:
		current_level_path = level_path
		Global.current_level = maxi(1, CAMPAIGN.chapter_of(level_path))
		var hero := level.get_node_or_null("Player") as PlatformerHeroController
		if hero:
			hero.tether_borrowed = level_path == CAMPAIGN.SHAFT
			hero.tether_enabled = hero.tether_borrowed or "grapple" in CAMPAIGN.modules(level_path)
		level_holder.add_child(level)

func _clear_current_level() -> void:
	for child in level_holder.get_children():
		level_holder.remove_child(child)
		child.queue_free()
	var ending = ui_layer.get_node_or_null("EndScreen")
	if ending != null:
		ui_layer.remove_child(ending)
		ending.queue_free()

func start_new_game() -> void:
	_start_at(1, false)

func start_practice(chapter: int) -> void:
	_start_at(chapter, true)

func _start_at(chapter: int, practice: bool) -> void:
	if chapter < 1 or chapter > CAMPAIGN.CHAPTERS.size():
		return
	practice_run = practice
	Global.is_game_started = true
	Global.current_level = chapter
	Global.set_pause(false)
	Global.reset_level_data()
	main_menu.close_windows()
	main_menu.hide()
	load_level(CAMPAIGN.CHAPTERS[chapter - 1][0])

func next_level() -> void:
	var destination := CAMPAIGN.after(current_level_path, practice_run)
	if not destination.is_empty():
		Global.reset_level_data()
		load_level(destination)
	elif practice_run:
		show_menu()
	else:
		Global.is_game_started = false
		Global.reset_level_data()
		load_level(END_SCREEN_PATH)

func advance_room(flags: Dictionary = {}) -> bool:
	if transitioning:
		return false
	transitioning = true
	var destination := CAMPAIGN.after(current_level_path, practice_run)
	if not practice_run:
		var data := SaveManager.read_progress()
		var story: Dictionary = data.get("story_progress", {})
		story.merge(flags, true)
		if destination == CAMPAIGN.CHAPTERS[2][0]:
			story["power_shaft_cleared"] = true
		if destination.is_empty():
			story["campaign_complete"] = true
		if not SaveManager.write_progress({
			"current_level": current_level_path.get_file().get_basename(),
			"next_scene": destination if not destination.is_empty() else current_level_path,
			"spawn_id": "PlayerSpawn",
			"tutorial_complete": true,
			"completed_tasks": data.get("completed_tasks", []),
			"story_progress": story,
			"unlocked_abilities": CAMPAIGN.modules(destination if not destination.is_empty() else current_level_path),
			"available_hud": ["Level", "Dash"],
		}):
			transitioning = false
			return false
	Global.audio.cue("ratchet", -5.0, 0.72)
	var actor := level_holder.find_child("Player", true, false) as PlatformerHeroController
	if actor:
		actor.cinematic_locked = true
		actor.grapple.release(false)
	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	fade_tween.tween_property(room_fade, "modulate:a", 1.0, 0.075)
	fade_tween.tween_callback(next_level)
	fade_tween.tween_callback(func(): transitioning = false)
	fade_tween.tween_property(room_fade, "modulate:a", 0.0, 0.16)
	return true

func chapter_title() -> String:
	return CAMPAIGN.TITLES[clampi(Global.current_level - 1, 0, CAMPAIGN.TITLES.size() - 1)]

func save_return_lamp(index: int, room: Node) -> void:
	if practice_run or transitioning or not is_instance_valid(room) or room.get_parent() != level_holder:
		return
	var data := SaveManager.read_progress()
	if data.get("next_scene") != current_level_path or data.story_progress.get("campaign_complete", false):
		return
	data["return_lamp"] = index
	if not SaveManager.write_progress(data):
		room._show("Lamp active for this run only. Save failed.", 4.0)

func save_trial_resume(room: Node, state: Dictionary) -> bool:
	if practice_run or transitioning or room.get_parent() != level_holder:
		return true
	var data := SaveManager.read_progress()
	if data.get("next_scene") != current_level_path:
		return false
	data["trial_resume"] = state
	if state.get("fitted", false):
		data.unlocked_abilities = CAMPAIGN.modules(current_level_path)
		data.available_hud = ["Level", "Objective", "Dash"]
		if current_level_path == CAMPAIGN.SHAFT and state.get("reel_calibrated", false):
			data.unlocked_abilities.append("grapple")
	data.story_progress["prosthesis_built"] = state.get("fitted", false)
	return SaveManager.write_progress(data)

func restart_level() -> void:
	_clear_room_fade()
	Global.set_pause(false)
	Global.reset_level_data()
	load_level(current_level_path)

func show_menu() -> void:
	Global.audio.play_music(Global.audio.CALM)
	_clear_room_fade()
	practice_run = false
	Global.set_pause(false)
	Global.is_game_started = false
	Global.reset_level_data()
	main_menu.call("close_windows")
	main_menu.visible = true
	_clear_current_level()

func _clear_room_fade() -> void:
	if fade_tween:
		fade_tween.kill()
	room_fade.modulate.a = 0.0
	transitioning = false

func exit_game() -> void:
	Global.exit_game()

func validate_story_destination(data: Dictionary) -> String:
	var reason := SaveManager.continue_status(data)
	if not reason.is_empty(): return reason
	if CAMPAIGN.chapter_of(data.next_scene) == 0 or data.spawn_id != "PlayerSpawn":
		return "Unknown campaign room or return point."
	var packed := load(str(data.next_scene)) as PackedScene
	if packed == null: return "The next scene is not a playable level."
	var instance := packed.instantiate()
	var spawn := instance.get_node_or_null(NodePath(str(data.spawn_id)))
	var actor := instance.find_child("Player", true, false)
	var valid := spawn is Marker2D and actor is CharacterBody2D
	instance.free()
	return "" if valid else "The next level needs a valid Player and spawn marker."

func continue_game() -> bool:
	var data := SaveManager.read_progress()
	var reason := validate_story_destination(data)
	if not reason.is_empty():
		main_menu.show_continue_message(reason)
		return false
	Global.set_pause(false)
	Global.is_game_started = true
	practice_run = false
	Global.current_level = maxi(CAMPAIGN.chapter_of(data.next_scene), 1)
	Global.reset_level_data()
	main_menu.close_windows()
	main_menu.hide()
	if data.story_progress.get("campaign_complete", false):
		Global.is_game_started = false
		load_level(END_SCREEN_PATH)
		return true
	load_level(str(data.next_scene))
	var level := level_holder.get_child(0)
	var marker := level.get_node(NodePath(str(data.spawn_id))) as Marker2D
	var actor := level.find_child("Player", true, false) as CharacterBody2D
	var trial_state = data.get("trial_resume")
	if trial_state is Dictionary and level.has_method("restore_trial_resume"):
		level.restore_trial_resume(trial_state)
		return true
	var lamp = data.get("return_lamp")
	if (lamp is int or lamp is float) and level.has_method("restore_return_lamp") and level.restore_return_lamp(int(lamp)):
		return true
	elif actor is PlatformerHeroController:
		actor.reset_at(marker.global_position)
	else:
		actor.global_position = marker.global_position
		actor.velocity = Vector2.ZERO
		actor.reset_physics_interpolation()
		var camera := actor.get_node_or_null("Camera2D") as Camera2D
		if camera:
			camera.reset_smoothing()
	return true
