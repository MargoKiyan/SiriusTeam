extends SceneTree
var audio
var failures := 0
func _initialize():
	call_deferred("run")
func check(ok: bool, label: String):
	print("PASS " if ok else "FAIL ",label)
	if not ok: failures += 1
func press(action):
	var event = InputMap.action_get_events(action)[0].duplicate()
	for down in [true,false]:
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		event = event.duplicate()
func current():
	var result = []
	for v in audio.voices:
		if v.playing and v.bus == "SFX":
			result.append(v.stream.resource_path.get_file())
	return result
func run():
	var g=root.get_node("Global")
	audio=g.audio
	root.get_node("SaveManager").save_path="user://strike-check.json"
	var game=load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(960,600)
	game.start_practice(5)
	game.load_level("res://scenes/levels/house/vestibule.tscn")
	var room=game.level_holder.get_child(0)
	room.foe.set_physics_process(false)
	await create_timer(.48).timeout
	for i in 3:
		press("attack_left")
		for tick in 5: await physics_frame
		var cues=current()
		check(cues==["swing_%d.wav"%(i+1)],"melee "+str(cues))
		press("attack_left")
		await physics_frame
		check(current()==cues,"no duplicate")
		await create_timer(.48).timeout
	press("pulse")
	for tick in 2: await physics_frame
	check(current().is_empty(),"silent windup")
	for tick in 5: await physics_frame
	check(current()==["pulse_blaster.wav"],"shot "+str(current()))
	check(room.find_children("*","AudioStreamPlayer2D",true,false).is_empty(),"no spring on player shot")
	await create_timer(.55).timeout
	room.fire(Vector2(185,50),Vector2.RIGHT,false)
	var effects=room.find_children("*","AudioStreamPlayer2D",true,false)
	check(effects.size()==1 and effects[0].stream==audio.CUES.spring,"enemy sound preserved")
	game.show_menu()
	await audio.shutdown()
	quit(failures)
