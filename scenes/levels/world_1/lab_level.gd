extends Node2D
class_name LabLevel
## Personal office before the prosthesis.
@export_file("*.tscn") var next_scene_path := ""
@export var next_spawn_id := ""
const OFFICE_RIGHT := 1056
@onready var player: PlatformerHeroController = $Player
@onready var tutorial: Node = $TutorialController
@onready var tutorial_ui: CanvasLayer = $TutorialUI
@onready var door: Area2D = $ExitDoor
@onready var background: Parallax2D = $BackgroundParallax
var ground_y := 512.0
var intro_active := true
var intro_tween: Tween
var exit_started := false
var entry_failed := false
var interaction_targets: Array[Area2D] = []
var selected_target: Area2D
var line_timer := 0.0

func _ready() -> void:
	if get_tree().current_scene != null and get_tree().current_scene.has_node("UILayer/HUD"):
		get_tree().current_scene.get_node("UILayer/HUD").configure_for_level(false, [])
	tutorial_ui.bind_tutorial(tutorial)
	player.story_motion.connect(tutorial.observe_motion)
	for child in $Props.get_children():
		if child is Area2D:
			interaction_targets.append(child)
			child.used.connect(_interact)
	door.body_entered.connect(_entered_door)
	door.body_exited.connect(func(body: Node2D):
		if body == player and entry_failed: exit_started = false)
	tutorial.exit_unlocked.connect(_unlock_door)
	tutorial.task_completed.connect(_task_finished)
	get_viewport().size_changed.connect(_fit_background)
	player.cinematic_locked = true
	var camera: Camera2D = player.get_node("Camera2D")
	camera.zoom = Vector2(3, 3)
	camera.offset = Vector2.ZERO
	camera.limit_left = 0
	camera.limit_right = OFFICE_RIGHT
	camera.limit_top = 336
	camera.limit_bottom = 552
	camera.drag_vertical_enabled = false
	camera.drag_top_margin = 0.8
	camera.drag_bottom_margin = 0.8
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7
	camera.position = Vector2(88, -60)
	add_child(preload("res://scenes/levels/campaign/atelier.gd").new())
	intro_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel(true)
	intro_tween.tween_property(tutorial_ui.fade, "modulate:a", 0.0, 0.9)
	intro_tween.tween_property(camera, "position", Vector2(40, -60), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	intro_tween.chain().tween_callback(finish_intro)
	tutorial_ui.say("PERSONAL LABORATORY  /  02:14 AM", 2.2)
	_animate_monitors()

func _fit_background() -> void:
	var camera: Camera2D = player.get_node("Camera2D")
	var view := get_viewport_rect().size / camera.zoom
	var travel := Vector2(maxf(OFFICE_RIGHT - view.x, 0), 0)
	var needed := view + travel * background.scroll_scale + Vector2(80, 80)
	var sprite: Sprite2D = background.get_node("BackgroundSprite")
	var texture_size := sprite.texture.get_size()
	var factor := maxf(needed.x / texture_size.x, needed.y / texture_size.y)
	sprite.scale = Vector2.ONE * factor
	# Center the non-repeating image over the complete camera sweep.
	sprite.position = get_viewport_rect().size * 0.5 * (Vector2.ONE - background.scroll_scale) + Vector2(OFFICE_RIGHT * 0.5, 444) * background.scroll_scale

func finish_intro() -> void:
	if not intro_active: return
	intro_active = false
	if intro_tween and intro_tween.is_running(): intro_tween.kill()
	player.get_node("Camera2D").position = Vector2(40, -60)
	player.cinematic_locked = false
	player.jump_buffer = 0
	tutorial_ui.fade.modulate.a = 0
	tutorial_ui.panel.modulate.a = 0.80
	var tween := create_tween()
	tween.tween_property(tutorial_ui.panel, "modulate:a", 1.0, 0.24)
	tutorial_ui.say("That pain again... The usual treatments no longer help.", 4.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo(): return
	if intro_active and (event.is_action_pressed("ui_accept") or event.is_action_pressed("jump")):
		get_viewport().set_input_as_handled()
		finish_intro()
	elif not intro_active and event.is_action_pressed("interact"):
		if selected_target and selected_target.activate():
			get_viewport().set_input_as_handled()
		elif door.overlaps_body(player) and tutorial.can_exit() and (not exit_started or entry_failed):
			exit_started = false
			_entered_door(player)

func _process(_delta: float) -> void:
	selected_target = null
	var closest := INF
	for target in interaction_targets:
		if target.nearby_player == player:
			var distance := player.global_position.distance_squared_to(target.global_position)
			if distance < closest:
				closest = distance
				selected_target = target
	if intro_active: tutorial_ui.prompt.text = tr("ENTER / %s  Skip introduction") % tutorial_ui.key("jump")
	elif selected_target:
		tutorial_ui.prompt.text = "[ %s ]  %s" % [tutorial_ui.key("interact"), tr(selected_target.prompt)]
	elif door.overlaps_body(player):
		if not tutorial.can_exit():
			tutorial_ui.prompt.text = tr("Before leaving: ") + tutorial_ui.task_label(tutorial.active_task())
		elif entry_failed:
			tutorial_ui.prompt.text = tr("Save failed  /  [%s] Retry") % tutorial_ui.key("interact")
		else:
			tutorial_ui.prompt.text = "Exit ready" if not exit_started else "Entering the prototype workshop…"
	elif absf(player.position.x - 400.0) < 62.0 and "obstacle" not in tutorial.completed:
		tutorial_ui.prompt.text = tr("[%s]  Jump over the equipment case") % tutorial_ui.key("jump")
	else:
		tutorial_ui.prompt.text = ""

func _interact(id: String) -> void:
	player.interaction_hold = 0.23
	Global.audio.cue("ratchet")
	tutorial.interacted(id)
	match id:
		"desk": tutorial_ui.say("The company wants a demonstration. I'll test the joint on my own leg.")
		"computer": tutorial_ui.say("Company order: reserve the new joints for employees. Why?")
		"blueprint":
			tutorial_ui.say("Assistant: I left the actuator on the fitting bench. Try it tonight.", 5)
			$Props/ProsthesisBlueprint/Visual.modulate = Color("afece3")
		"workbench": tutorial_ui.say("The joint and actuator are ready. I can assemble them in the workshop.")

func _task_finished(id: String) -> void:
	if id == "obstacle": tutorial_ui.say("Even a small step takes effort. The design has to change that.")

func _unlock_door() -> void:
	Global.audio.cue("spring")
	$ExitDoor/Visual.modulate = Color("8ee4c7")
	$ExitDoor/Status.text = "ACCESS GRANTED"
	$ExitDoor/Status.modulate = Color("8ee4c7")
	if door.overlaps_body(player): _entered_door(player)

func _entered_door(body: Node2D) -> void:
	if body != player or exit_started or intro_active: return
	if not tutorial.can_exit():
		tutorial_ui.say("I should finish my notes before I leave.")
		return
	exit_started = true
	entry_failed = false
	tutorial.record("exit")
	var data := {"current_level": "scientist_office", "next_scene": next_scene_path, "spawn_id": next_spawn_id, "tutorial_complete": true, "completed_tasks": tutorial.completed.duplicate(), "story_progress": {"prototype_planned": true, "prosthesis_built": false}, "unlocked_abilities": [], "available_hud": []}
	var manager := get_tree().current_scene
	var practice: bool = manager.get("practice_run") == true
	if not practice and not SaveManager.write_progress(data):
		entry_failed = true
		tutorial_ui.say(tr(SaveManager.last_error) + tr(" Press the interaction key to retry."), 8)
		return
	var reason := SaveManager.continue_status(data)
	if not reason.is_empty():
		tutorial_ui.say(reason, 9)
		return
	var validation: String = manager.validate_story_destination(data)
	if not validation.is_empty():
		entry_failed = true
		tutorial_ui.say(validation, 8)
		return
	player.cinematic_locked = true
	var tween := create_tween()
	tween.tween_property(tutorial_ui.fade, "modulate:a", 1.0, 0.8)
	await tween.finished
	if manager.has_method("next_level"):
		manager.next_level()
	else:
		manager.continue_game()

func _animate_monitors() -> void:
	for name in ["Computer", "Workbench"]:
		var visual := $Props.get_node(name).get_node("Visual") as Sprite2D
		var tween := create_tween().set_loops()
		tween.tween_property(visual, "modulate", Color(0.75, 1.0, 1.0), 1.8)
		tween.tween_property(visual, "modulate", Color.WHITE, 2.6)
