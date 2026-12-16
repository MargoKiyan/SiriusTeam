extends SceneTree

var game
var room
var actor
var errors := 0

func _initialize() -> void:
	call_deferred("verify")

func frames(count: int) -> void:
	for i in count: await physics_frame

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ",label)
	else:
		push_error(label)
		errors += 1

func verify() -> void:
	var saves = root.get_node("SaveManager")
	var global = root.get_node("Global")
	saves.save_path = "user://legacy-house-%d.json"%OS.get_process_id()
	var legacy := {"current_level":"uplink","next_scene":"res://scenes/levels/campaign/uplink.tscn","spawn_id":"PlayerSpawn","tutorial_complete":true,"completed_tasks":[],"story_progress":{"campaign_complete":true},"unlocked_abilities":[],"available_hud":[]}
	check(saves.write_progress(legacy),"Write isolated original Uplink completion")
	var original := FileAccess.get_file_as_string(saves.save_path)
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await frames(5)
	check(game.continue_game(),"Continue previous campaign")
	await frames(8)
	room = game.level_holder.get_child(0)
	actor = room.player
	check(room.encounter==0 and actor.pulse_enabled and not saves.read_progress().story_progress.has("campaign_complete"),"Old completion loads vestibule with pulse")
	check(original==FileAccess.get_file_as_string(saves.save_path),"Migration is non-destructive")
	var foe = room.foe
	var hp: int = foe.hp
	room._solid(Vector2(155,127),Vector2(7,50))
	room.fire(Vector2(78,136),Vector2.RIGHT,true)
	await frames(43)
	check(foe.hp==hp,"Pulse blocked by wall")
	for node in room.get_children():
		if node is StaticBody2D and node.position.x==155: node.queue_free()
	await frames(2)
	actor.current_direction = 1
	var input := InputEventAction.new()
	input.action = "pulse"
	input.pressed = true
	actor._unhandled_input(input)
	await frames(24)
	var remaining: float = actor.pulse_cooldown
	actor._unhandled_input(input)
	check(not actor.is_attacking and remaining>0.0,"Pulse cooldown prevents repeat")
	await frames(26)
	check(foe.hp==hp-1,"Friendly shot damages exactly once")
	room.fire(actor.position+Vector2(16,-8),Vector2.LEFT,false)
	await frames(9)
	check(room.life==4,"Hostile shot damages Morgan")
	room.hurt()
	check(room.life==4,"Hurt immunity")
	global.reduced_shake = true
	await frames(12)
	actor.get_node("Camera2D").impact()
	check(actor.get_node("Camera2D").offset==Vector2.ZERO,"Camera shake off")
	game.load_level("res://scenes/levels/house/study.tscn")
	await frames(12)
	room = game.level_holder.get_child(0)
	room.foe.take_hit("pulse")
	check(room.foe.hp==9,"Closed boss armour")
	room.foe._state("open",1)
	room.foe.take_hit("melee")
	check(room.foe.hp==7,"Open boss takes two melee damage")
	room.player.charge_dash(Vector2.RIGHT)
	room.hurt()
	check(room.life==5,"Dash evasion")
	game.show_menu()
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(saves.save_path+suffix):
			DirAccess.remove_absolute(saves.save_path+suffix)
	await frames(5)
	quit(1 if errors else 0)
