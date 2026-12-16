extends SceneTree
# Real-time run without --fixed-fps. Use an isolated preferences directory.
const FLOW = preload("res://scenes/game/campaign.gd")
var peaks := [-200.0,-200.0,-200.0,-200.0,-200.0]
var folder := OS.get_environment("GALLERY")

func _initialize() -> void:
	call_deferred("run")

func capture(title: String, surface: Viewport = root) -> void:
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	var img := surface.get_texture().get_image()
	print(title, " pixels ", img.get_size())
	if img.save_png(folder.path_join(title+".png"))!=OK:
		push_error("Cannot save "+title)
		quit(1)

func run() -> void:
	# Ignore saved fullscreen preference in the profiler only.
	load("res://scenes/ui/settings/settings.gd").set("window_preference_loaded",true)
	var game = load("res://main_game.tscn").instantiate()
	root.get_node("SaveManager").save_path = "user://profiler-%d.json"%OS.get_process_id()
	root.add_child(game)
	current_scene = game
	root.mode = Window.MODE_WINDOWED
	for i in 18: await process_frame
	# Native fullscreen transitions can ignore window size requests on macOS.
	var surface := SubViewport.new()
	surface.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	surface.size = Vector2i(800,600)
	surface.size_2d_override = Vector2i(1152,864)
	surface.size_2d_override_stretch = true
	root.add_child(surface)
	var menu = load("res://scenes/ui/menus/main_screen.tscn").instantiate()
	surface.add_child(menu)
	await capture("small",surface)
	menu.options.show()
	menu.options._show_category(2)
	await capture("access",surface)
	menu.options._show_category(1)
	await capture("keys",surface)
	menu.options.hide()
	surface.size = Vector2i(1280,720)
	surface.size_2d_override = Vector2i(1152,648)
	await capture("wide",surface)
	surface.queue_free()
	await process_frame
	game.start_practice(1)
	var global := root.get_node("Global")
	global.audio.cue("switch")
	var samples_for_rooms := [FLOW.OFFICE,FLOW.CHAPTERS[2][2],FLOW.CHAPTERS[3][3],FLOW.CHAPTERS[4][4],FLOW.CHAPTERS[4][-1],FLOW.CHAPTERS[2][2]]
	var cycles := clampi(int(OS.get_environment("PROSTHESIS_PROFILE_CYCLES")),1,10)
	for step in samples_for_rooms.size()*cycles:
		var path: String = samples_for_rooms[step%samples_for_rooms.size()]
		game.load_level(path)
		var room = game.level_holder.get_child(0)
		if room.has_method("finish_intro"): room.finish_intro()
		if path.ends_with("study.tscn"):
			global.set_pause(true)
			await capture("pause")
			global.set_pause(false)
		for i in 35: await process_frame
		var samples := PackedFloat64Array()
		var start := Time.get_ticks_usec()
		var prev := start
		var calls := 0
		while Time.get_ticks_usec()-start < 5100000:
			await process_frame
			var stamp := Time.get_ticks_usec()
			samples.append((stamp-prev)/1000.0)
			prev = stamp
			calls = maxi(calls,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			for bus in 5:
				peaks[bus] = maxf(peaks[bus],maxf(AudioServer.get_bus_peak_volume_left_db(bus,0),AudioServer.get_bus_peak_volume_right_db(bus,0)))
			if samples.size()==5: global.audio.cue("switch")
		samples.sort()
		print(path.get_file()," pixels ",root.get_texture().get_image().get_size()," frames ",samples.size()," fps %.1f p50 %.2f p95 %.2f p99 %.2f ms"%[samples.size()*1000000.0/(prev-start),samples[samples.size()>>1],samples[int(samples.size()*0.95)],samples[int(samples.size()*0.99)]]," static ",OS.get_static_memory_usage()," nodes ",get_node_count()," max draws ",calls)
	for i in 5: print(AudioServer.get_bus_name(i)," sampled peak dB ", peaks[i])
	game.show_menu()
	await global.audio.shutdown()
	quit()
