extends SceneTree
const FLOW = preload("res://scenes/game/campaign.gd")
var sound
var game
var failures := 0
func _initialize():
	call_deferred("run")
func check(ok: bool, what: String):
	if not ok:
		push_error(what)
		failures += 1
func inspect(label: String, expected):
	await create_timer(1.2).timeout
	var count := 0
	for node in root.find_children("*","AudioStreamPlayer",true,false):
		if node.bus=="Music": count+=1
	var peak := AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Music"),0)
	print(label," ",sound.music.stream.resource_path," players=",count," peak=",peak," position=",sound.music.get_playback_position())
	check(count==1 and sound.music.playing and sound.music.stream==expected,label)
	check(sound.music.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,label+" loop")
	check(peak > -75 and peak < 0,label+" output")
func run():
	var g=root.get_node("Global")
	sound=g.audio
	root.get_node("SaveManager").save_path="user://score-test.json"
	game=load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(960,600)
	await inspect("menu",sound.CALM)
	game.start_practice(1)
	await inspect("office",sound.CALM)
	game.load_level(FLOW.WORKSHOP)
	await inspect("workshop",sound.ACTIVE)
	var before=sound.music.get_playback_position()
	game.load_level(FLOW.ROUTES+"watch_room.tscn")
	await inspect("watch",sound.ACTIVE)
	check(sound.music.get_playback_position()>before,"same track continuity")
	game.restart_level()
	g.set_pause(true)
	await inspect("pause",sound.ACTIVE)
	g.set_pause(false)
	game.load_level(FLOW.HOUSE+"vestibule.tscn")
	await inspect("vestibule",sound.SIEGE)
	game.load_level(FLOW.HOUSE+"archive.tscn")
	await inspect("archive",sound.SIEGE)
	game.load_level(FLOW.HOUSE+"study.tscn")
	await inspect("boss",sound.EPIC)
	check(sound.music.stream.stereo and absf(sound.music.stream.get_length()-76.32)<0.02,"boss cue")
	sound.music.seek(76.10)
	await create_timer(0.55).timeout
	check(sound.music.playing and sound.music.get_playback_position()<1.0,"boss loop")
	print("Boss loop at ",sound.music.get_playback_position())
	game.level_holder.get_child(0).defeat()
	await inspect("victory",sound.CALM)
	game.load_level(game.END_SCREEN_PATH)
	await inspect("credits",sound.CALM)
	game.start_practice(2)
	await create_timer(0.13).timeout
	game.show_menu()
	await inspect("quick return",sound.CALM)
	game.start_practice(2)
	await create_timer(0.5).timeout
	game.show_menu()
	await inspect("during fade in",sound.CALM)
	print("Failures: ",failures)
	await sound.shutdown()
	quit(failures)
