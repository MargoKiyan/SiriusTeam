extends SceneTree

const WORKSHOP := "res://scenes/levels/world_1/area_2.tscn"
const SHAFT := "res://scenes/levels/world_1/area_3.tscn"
const FLOW := preload("res://scenes/game/campaign.gd")

var game: Node
var level: Node
var player: CharacterBody2D
var global: Node
var saves: Node
var shots := OS.get_environment("PROSTHESIS_SHOT_DIR")
var completed := false
var failed := false
var rooms_cleared := 0
var held_keys: Array[Key] = []
var physics_steps := 0
var variation := clampi(int(OS.get_environment("PROSTHESIS_TIMING_VARIATION")), -1, 1)
var return_ticks: Array[int] = []
var clip: Array[Image] = []
var last_clip_tick := -10

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	global = root.get_node("Global")
	saves = root.get_node("SaveManager")
	saves.save_path = "user://trials_regression_%d.json" % OS.get_process_id()
	create_timer(550).timeout.connect(func():
		if not completed:
			printerr("Timed out before completing the trials regression.")
			quit(1))

	if not shots.is_empty():
		load("res://scenes/ui/settings/settings.gd").set("window_preference_loaded",true)
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	var fullscreen := OS.get_environment("PROSTHESIS_FULLSCREEN") == "1"
	var window_size := Vector2i(800, 600) if OS.get_environment("PROSTHESIS_SMALL_VIEW") == "1" else Vector2i(1100, 760)
	if not shots.is_empty():
		root.mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
		if not fullscreen:
			root.size = window_size
	await frames(4)
	if not shots.is_empty():
		check(root.mode == (Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED))
		check(fullscreen or root.size == window_size)
		print("Rendered campaign: %s %s" % ["fullscreen" if fullscreen else "windowed", root.size])
	check(game.main_menu.visible)
	await screenshot("main-menu")
	await menu_key(KEY_ENTER)
	await frames(6)
	bind_level()
	await verify_office()
	await verify_workshop()
	await verify_calibration()
	await verify_load_frame()
	await verify_test_bay()
	await verify_shaft()
	await verify_new_rooms()
	await verify_practice()

	for suffix in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(saves.save_path + suffix):
			DirAccess.remove_absolute(saves.save_path + suffix)
	if failed:
		quit(1)
		return
	completed = true
	var expected_rooms := 0
	for chapter in FLOW.CHAPTERS:
		expected_rooms += chapter.size()
	check(rooms_cleared == expected_rooms, "Expected to play every campaign room.")
	print("PASS: real-input route from New game through all %s rooms to the campaign ending, %.1f simulation seconds."
		% [rooms_cleared, float(physics_steps) / Engine.physics_ticks_per_second])
	print("Return to first controllable frame (physics ticks): ", return_ticks)
	await global.audio.shutdown()
	quit()

func verify_office() -> void:
	tap_key(KEY_ENTER)
	await frames(20)
	check_outfit(false)
	check(player.story_limited and not level.intro_active and player.is_on_floor())
	await screenshot("office-orientation")
	await walk_to(151)
	tap_key(KEY_E)
	await frames(40)
	check("desk" in level.tutorial.completed, "Desk did not accept E.")
	await walk_to(360)
	await jump_to(459)
	check("obstacle" in level.tutorial.completed, "Office obstacle did not complete.")
	await walk_to(719)
	tap_key(KEY_E)
	await frames(38)
	check(level.tutorial.can_exit(), "Required office tasks are incomplete.")
	await screenshot("office-blueprint")
	await walk_to(level.door.position.x, 500)
	await frames(70)
	bind_level()
	check(level.scene_file_path == WORKSHOP and global.current_level == 1)
	rooms_cleared += 1
	var data: Dictionary = saves.read_progress()
	check(data.next_scene == WORKSHOP and not data.story_progress.prosthesis_built)
	print("PASS: office movement, obstacle, desk and blueprint, write and automatic transition.")

func check_outfit(fitted: bool) -> void:
	var animator := player.get_node("PlayerAnimator")
	var timeline: AnimationPlayer = animator.get_node("AnimationPlayer")
	var prefix := "res://assets/game_assets/main_character/fitted/"
	var pose: Sprite2D = animator.get_node("MotionPose")
	check(pose.texture.resource_path.begins_with(prefix)==fitted,"Unexpected motion sheet")
	var sprite: Sprite2D = animator.get_node("Sprite2D")
	check(sprite.texture.atlas.resource_path.begins_with(prefix)==fitted,"Unexpected active hero texture")
	for key in timeline.get_animation_list():
		var clip := timeline.get_animation(key)
		for index in clip.track_get_key_count(0):
			var frame := clip.track_get_key_value(0,index) as AtlasTexture
			check(frame != null and frame.atlas.resource_path.begins_with(prefix)==fitted,"Unexpected outfit in "+key)

func verify_workshop() -> void:
	check(player.story_limited and global.energy_cells == 0)
	check(player.position.distance_to(level.get_node("PlayerSpawn").position) < 4)
	check_outfit(false)
	await screenshot("workshop-entry")
	await walk_to(106)
	check(not level.get_node("AccessBarrier/CollisionShape2D").disabled)
	tap_key(KEY_E)
	await frames(24)
	check(not player.story_limited and level.get_node("AccessBarrier/CollisionShape2D").disabled)
	check_outfit(true)
	await screenshot("workshop-fitted")
	check(not player.tether_enabled and "dash" in saves.read_progress().unlocked_abilities)
	tap_key(KEY_X)
	await frames(2)
	check(player.is_dashing, "A single press should dash on the fitting deck.")
	await check_trial_camera(16)
	check(not player.is_dashing and absf(player.velocity.x) < 8 and player.can_dash)
	await walk_to(139)
	await jump_to(173, false, 4)
	check(absf(player.position.y - 137.0) < 3.0, "The tap jump should land on the gauge step.")
	await screenshot("workshop-clearance")
	await walk_to(201)
	check(global.energy_cells == 1)
	send_key(KEY_D, true)
	for i in 42:
		if player.position.x >= 239.0:
			break
		await frames(1)
	send_key(KEY_D, false)
	await check_trial_camera(80)
	check(level.active_checkpoint.name == &"GapApproach")
	check(player.position.distance_to(level.respawn_point) < 5 and global.energy_cells == 1)
	await walk_to(205)
	await jump_to(304, true, 15)
	await walk_to(342)
	check(global.energy_cells == 2 and level.active_checkpoint != null)
	check(not level.has_node("Cells/Cell1") and not player.story_limited)
	await resume_from_menu()
	check_outfit(true)
	await screenshot("workshop-resumed")
	check(level.active_checkpoint.name == &"Relay" and not player.story_limited
		and global.energy_cells == 2 and not level.has_node("Cells/Cell1") and not level.has_node("Cells/Cell2"))
	check(absf(player.position.x - level.respawn_point.x) < 3.0)
	check(level.get_node("AccessBarrier/CollisionShape2D").disabled)

	await walk_to(429)
	await ride_coil_to(504, 57, true)
	check(global.energy_cells == 3)
	await screenshot("workshop-gallery")
	await walk_to(571)
	await frames(24)
	await walk_to(602)
	send_key(KEY_S, true)
	for i in 30:
		if player.position.y > 109.0:
			break
		await frames(1)
	send_key(KEY_S, false)
	await frames(36)
	check(player.is_on_floor() and absf(player.position.y - 164.0) < 2.0,
		"The maintenance ledge should catch the drop: %s" % player.position)
	await screenshot("workshop-maintenance")
	await jump_to(666, false, 20)
	await walk_to(669)
	await jump_to(712, false, 17)
	await walk_to(718)
	check(level.active_checkpoint.name == &"TestBay")
	await fight_drone()
	check(global.energy_cells == 4 and not level.has_node("TestDrone"), "The drone should yield the fourth cell.")
	await walk_to(871)
	await jump_to(938, false, 14)
	await walk_to(969)
	tap_key(KEY_E)
	await frames(12)
	bind_level()
	check(level.scene_file_path.ends_with("calibration.tscn") and global.energy_cells == 0 and global.current_level == 1)
	rooms_cleared += 1
	var data: Dictionary = saves.read_progress()
	check(data.next_scene.ends_with("calibration.tscn") and data.story_progress.prosthesis_built and "blueprint" in data.completed_tasks)
	print("PASS: fitting the prototype, checkpoint recovery, coil, maintenance ledge, drone and workshop save.")

func verify_shaft() -> void:
	check(player.tether_enabled and player.tether_borrowed and "grapple" not in saves.read_progress().unlocked_abilities)
	check(level.scene_file_path == SHAFT and global.current_level == 2 and not player.story_limited)
	await walk_to(149)
	check(global.energy_cells == 1)
	await jump_to(220, true, 13)

	var plate: Area2D = level.get_node("PulsePlates/BreakerPulse")
	await wait_for_safe(plate)
	await walk_to(269)
	for i in 180:
		if plate.phase == 1:
			break
		await frames(1)
	check(plate.phase == 1 and plate.overlaps_body(player))
	await screenshot("shaft-warning")
	for i in 160:
		if level.respawn_pending:
			break
		await frames(1)
	await frames(40)
	check(level.active_checkpoint.name == &"BreakerApproach")
	check(absf(player.position.x - level.respawn_point.x) < 5)
	check(global.energy_cells == 1, "Shock recovery keeps the first cell.")

	await wait_for_safe(plate)
	await walk_to(321)
	await jump_to(380, false, 20)
	await walk_to(388)
	check(global.energy_cells == 2 and level.active_checkpoint.name == &"Relay",
		"Expected the relay cell and lamp, found %s cells at %s." % [global.energy_cells, player.position])
	tap_key(KEY_ESCAPE)
	await frames(3)
	var elapsed: float = plate.elapsed
	check(paused and game.get_node("UILayer/Pause").visible and not level.get_node("RoomUI").visible)
	await frames(10)
	check(is_equal_approx(plate.elapsed, elapsed))
	tap_key(KEY_ESCAPE)
	await frames(5)
	check(not paused)

	await walk_to(390)
	await ride_coil_to(496, 29, true)
	await walk_to(480)
	await walk_to(515)
	check(global.energy_cells == 3, "Crossing the cable gantry should collect the high cell.")
	await screenshot("shaft-catwalk")
	await walk_to(529)
	await jump_to(615, true, 15)
	await walk_to(620)
	await jump_to(690, false, 16)
	check(level.active_checkpoint.name == &"Transfer")
	await walk_to(701)
	await ride_lift()
	await walk_to(921)
	check(global.energy_cells == 4)
	await walk_to(882)
	await ride_lift(true)
	await resume_from_menu()
	check(level.active_checkpoint.name == &"Transfer" and global.energy_cells == 4
		and level.get_node("Cells").get_child_count() == 0 and not player.story_limited)
	check(absf(player.position.x - level.respawn_point.x) < 3.0)
	await wait_for_safe(level.get_node("PulsePlates/OutputPulse"))
	await walk_to(574)
	await jump_to(549, false, 23)
	await jump_to(520, false, 25)
	check(player.position.y < 28.0, "The high cell must stay reachable from the far side.")
	await walk_to(531)
	await jump_to(615, true, 15)
	await walk_to(620)
	await jump_to(690, false, 16)
	await walk_to(701)
	await ride_lift()
	await walk_to(945)
	await jump_to(1007, false, 21)
	tap_key(KEY_E)
	await frames(12)
	bind_level()
	check(level.scene_file_path.ends_with("lift_well.tscn"))
	check(player.tether_enabled and not player.tether_borrowed and "grapple" in saves.read_progress().unlocked_abilities)
	rooms_cleared += 1
	print("PASS: rebuilt Power Shaft, shock recovery, pause, high catwalk and transfer lift.")

func verify_calibration() -> void:
	await walk_to(131)
	await jump_to(192, true, 2)
	check(absf(player.position.y - 133.0) < 3.0)
	await walk_to(247)
	await jump_to(312, false, 24)
	check(absf(player.position.y - 90.0) < 3.0, "The gauge deck requires a held jump.")
	await walk_to(336)
	await try_running_jumps()
	check(level.active_checkpoint.position.x == 315.0 and absf(player.position.x - 315.0) < 3.0,
		"Repeated jumps should not cross the load trench without a dash.")
	await walk_to(346)
	await jump_to(584, true, 23, 21)
	await screenshot("calibration")
	await walk_to(620)
	await jump_to(745, true, 18)
	await leave_new_room()

func verify_load_frame() -> void:
	await walk_to(119)
	await jump_to(198, false, 24)
	await walk_to(230)
	await climb_to(287)
	check(absf(player.position.y - 47.0) < 3.0, "Expected the cap above the training wall.")
	await walk_to(345)
	await screenshot("load-frame-launch")
	await early_dash()
	await walk_to(345 + variation * 2)
	await jump_to(576, true, 23, 21 + variation)
	await walk_to(610)
	await jump_to(723, true, 22)
	await screenshot("load-frame")
	await leave_new_room()

func verify_test_bay() -> void:
	await walk_to(127)
	await jump_to(193, false, 14)
	var enemies := get_nodes_in_group("route_drone")
	await flank_drone(enemies[0], 202, 236, 104)
	await walk_to(322)
	await jump_to(395, false, 18)
	await flank_drone(enemies[1], 399, 444, 83)
	await walk_to(541)
	await jump_to(616, false, 22)
	await leave_new_room()

func verify_new_rooms() -> void:
	await walk_to(111)
	await ride_new_lift(0, 267)
	await walk_to(316)
	await jump_to(388, false, 20)
	await wait_for_safe(level.machines[0])
	await walk_to(393)
	await jump_to(470, true, 20)
	await walk_to(475)
	await jump_to(544, false, 23)
	await walk_to(551)
	await ride_new_lift(1, 689)
	await screenshot("lift-well")
	await leave_new_room()

	await verify_counterweight()

	await walk_to(145)
	await swing_to(372, [Vector2(148, 268)])
	await wait_for_safe(level.machines[0])
	await walk_to(434)
	await swing_to(696, [Vector2(438, 548), Vector2(568, 619)], 626.0)
	await walk_to(771)
	await swing_to(938, [Vector2(776, 859)])
	check(absf(player.position.y - 143.0) < 3.0, "An early release should use the lower catch deck.")
	await walk_to(986)
	await jump_to(1016, false, 23)
	await walk_to(1032)
	await jump_to(1060, false, 18)
	await resume_from_menu()
	check(level.active_checkpoint.position.x == 739.0)
	await walk_to(771)
	await swing_to(985, [Vector2(776, 896)], 904.0)
	check(player.position.y < 60.0, "A late release should reach the upper dock at %s." % player.position)
	await screenshot("bus-bars")
	await leave_new_room()

	# Continue should resume the current room after an actual menu transition.
	check(level.scene_file_path.ends_with("windbreak.tscn"))
	await walk_to(133)
	await screenshot("windbreak-launch")
	await try_running_jumps()
	await walk_to(133 + variation * 2)
	await swing_to(380, [Vector2(136 + variation * 2, 270 + variation * 2)])
	await walk_to(379)
	check(saves.read_progress().get("return_lamp", -1) == 0)
	await pause_to_menu(3)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	await frames(10)
	bind_level()
	check(level.scene_file_path.ends_with("windbreak.tscn") and global.current_level == 3)
	check(absf(player.position.x - 379.0) < 3.0 and level.active_checkpoint != null)
	await walk_to(431)
	await swing_to(683, [Vector2(434, 588)])
	await leave_new_room()

	await walk_to(141)
	await swing_to(500, [Vector2(145, 259), Vector2(296, 388)], 394.0)
	await screenshot("west-truss")
	await walk_to(572)
	await jump_to(663, true, 23)
	await leave_new_room()

	await walk_to(119)
	await swing_to(299, [Vector2(122, 225)])
	await walk_to(331)
	await swing_to(672, [Vector2(333, 458), Vector2(484, 554)], 560.0)
	await leave_new_room()

	await verify_gale_deck()

	await walk_to(164)
	await jump_to(230, false, 16)
	tap_key(KEY_E)
	await frames(5)
	check(level.isolated)
	await walk_to(433)
	await ride_new_lift(0, 681)
	await leave_new_room()

	await walk_to(132)
	await swing_to(331, [Vector2(135, 244)])
	await walk_to(391)
	await swing_to(562, [Vector2(395, 459)], 477.0)
	await wait_for_safe(level.machines[0])
	await walk_to(647)
	await jump_to(859, true, 23, 18)
	await leave_new_room()

	await walk_to(132)
	await jump_to(194, false, 16)
	await wait_for_press(level.press_heads[0])
	await walk_to(305)
	await swing_to(476, [Vector2(308, 406)])
	await wait_for_press(level.press_heads[1])
	await walk_to(584)
	await jump_to(771, true, 23, 20)
	await screenshot("press-line")
	await leave_new_room()

	await verify_rolling_mill()

	await walk_to(136)
	await jump_to(206, true, 8)
	await walk_to(309)
	await swing_to(619, [Vector2(312, 443), Vector2(467, 539)], 550.0)
	await leave_new_room()

	await walk_to(190)
	await jump_to(281, false, 18)
	await leave_new_room()

	await walk_to(148)
	await jump_to(223, false, 20)
	await climb_to(279)
	check(player.is_on_floor() and player.position.y < 73.0, "Expected the ledge after climbing: %s" % player.position)
	await walk_to(354)
	await swing_to(654, [Vector2(357, 483), Vector2(509, 558)], 566.0)
	await leave_new_room()

	await verify_crown_channel()

	await walk_to(131)
	await jump_to(231, true, 19)
	await wait_for_safe(level.machines[0])
	await walk_to(305)
	await swing_to(624, [Vector2(308, 427), Vector2(462, 535)], 544.0)
	await walk_to(655)
	await swing_to(855, [Vector2(658, 750)], 763.0)
	await walk_to(954)
	await jump_to(1045, true, 24)
	await walk_to(1107)
	check(not level.relay_online)
	await screenshot("relay-before")
	tap_key(KEY_E)
	await frames(24)
	check(level.relay_online, "The relay console must energize the beacon.")
	await screenshot("uplink")
	await leave_new_room()
	await verify_house()
	check(game.get_node_or_null("UILayer/EndScreen") != null and not global.is_game_started)
	check(saves.read_progress().story_progress.get("campaign_complete", false))
	await frames(16)
	await screenshot("ending")

func verify_house() -> void:
	for chapter in 3:
		check(level.encounter==chapter)
		await frames(32)
		if chapter == 2:
			await resume_from_menu()
			check_outfit(true)
			check(level.encounter==2 and level.life==5 and level.foe.hp==9)
			# Let the Director win once. Check that the entire fight resets.
			for i in 1800:
				if player.defeated: break
				await frames(1)
			check(player.defeated,"No death after standing in attacks")
			await frames(72)
			check(level.life==5 and level.foe.hp==9 and not player.cinematic_locked)
			print("PASS: Director Continue, defeat and checkpoint reset.")
		var seen := {}
		for tick in 3600:
			if level.cleared or level.final_time >= 0: break
			var foe = level.foe
			var state := "%s-%s" % [foe.role,foe.phase]
			if not seen.has(state):
				print("Encounter ",state," life ",level.life)
				seen[state] = true
				await screenshot("house-"+state)
			var dx: float = foe.position.x-player.position.x
			var key := KEY_D if dx>0 else KEY_A
			if foe.hp>0 and not player.is_attacking and not player.is_dashing:
				if foe.mode=="warn" and foe.pattern=="quake" and foe.seconds<0.24 and player.is_on_floor():
					send_key(KEY_SPACE,true)
					await frames(22)
					send_key(KEY_SPACE,false)
				elif foe.mode=="strike" and foe.pattern=="rush" and absf(dx)<58 and dx*foe.face<0:
					send_key(key,true)
					tap_key(KEY_X)
					send_key(key,false)
				elif not foe.armoured() and player.is_on_floor() and (absf(dx)<30 or player.pulse_cooldown<=0):
					send_key(key,true)
					if absf(dx)<30: mouse_attack()
					else: tap_key(KEY_F)
					send_key(key,false)
			await frames(1)
		check(level.cleared or level.final_time>=0,"Fight stalled %s %s" % [chapter,level.foe.hp])
		if chapter<2:
			check(seen.size()==2)
			await leave_new_room()
		else:
			check(seen.size()==3)
			await frames(561)
			await screenshot("collapse")
			await frames(355)
			rooms_cleared+=1
			print("INPUT PASS 25  study.tscn")

func verify_counterweight() -> void:
	await walk_to(115)
	await ride_new_lift(0, 251)
	await wait_for_safe(level.machines[0])
	await walk_to(286)
	await swing_to(395, [Vector2(290, 362)])
	check(player.position.y < 83.0)
	await walk_to(414)
	await swing_to(555, [Vector2(418, 521)])
	check(player.position.y < 27.0)
	await wait_for_safe(level.machines[1])
	await walk_to(604)
	await jump_to(695, true, 24)
	await screenshot("counterweight")
	await leave_new_room()

func verify_gale_deck() -> void:
	await walk_to(139)
	await try_running_jumps()
	await walk_to(139)
	await swing_to(497, [Vector2(143, 254), Vector2(294, 387)], 391.0)
	await walk_to(521)
	await swing_to(860, [Vector2(525, 640), Vector2(667, 753)], 765.0)
	await walk_to(880)
	await jump_to(986, true, 22)
	await screenshot("gale-deck")
	await leave_new_room()

func verify_rolling_mill() -> void:
	await walk_to(129)
	await jump_to(200, false, 16)
	var ram: Node2D = level.press_heads[0]
	await wait_for_press(ram)
	await walk_to(250)
	for i in 155:
		if ram.phase == ram.Phase.WARNING:
			break
		await frames(1)
	check(ram.phase == ram.Phase.WARNING)
	await screenshot("rolling-mill-warning")
	for i in 120:
		if level.returning:
			break
		await frames(1)
	check(level.returning and level.notice == "Pressed under the ram")
	await measure_return()
	check(absf(player.position.x - 199.0) < 3.0)
	await wait_for_press(ram)
	await walk_to(308)
	await wait_for_press(level.press_heads[1])
	await walk_to(425)
	await jump_to(624, true, 24, 18)
	await walk_to(673)
	await jump_to(768, true, 21)
	await leave_new_room()

func verify_crown_channel() -> void:
	await walk_to(127)
	await jump_to(204, false, 21)
	await walk_to(219)
	var record := not shots.is_empty() and OS.get_environment("PROSTHESIS_CAPTURE_CHAIN") == "1"
	if record:
		RenderingServer.frame_post_draw.connect(capture_chain_frame)
	await climb_to(277)
	await walk_to(308)
	await swing_to(617, [Vector2(311, 423), Vector2(447, 550)], 555.0)
	await walk_to(665)
	if record:
		RenderingServer.frame_post_draw.disconnect(capture_chain_frame)
		var folder := shots.path_join("chain")
		DirAccess.make_dir_recursive_absolute(folder)
		for i in clip.size():
			check(clip[i].save_png(folder.path_join("%03d.png" % i)) == OK)
		print("CAPTURE: %s frames from the Crown Channel swing." % clip.size())
	await jump_to(750, true, 21)
	await leave_new_room()

func climb_to(x: float) -> void:
	send_key(KEY_D, true)
	send_key(KEY_W, true)
	for i in 125:
		if player.position.x >= x:
			break
		await frames(1)
	send_key(KEY_W, false)
	send_key(KEY_D, false)
	await frames(23)
	check(absf(player.position.x - x) < 8.0 and player.is_on_floor(), "Could not climb to the platform at %s." % x)

func try_running_jumps() -> void:
	send_key(KEY_SHIFT, true)
	send_key(KEY_D, true)
	for i in 110:
		if i % 12 == 0:
			tap_key(KEY_SPACE)
		await frames(1)
		if level.returning:
			break
	check(level.returning, "Running jumps should fall short of the next room's receiving deck.")
	send_key(KEY_D, false)
	send_key(KEY_SHIFT, false)
	send_key(KEY_SPACE, false)
	await measure_return()

func early_dash() -> void:
	send_key(KEY_D, true)
	send_key(KEY_SHIFT, true)
	await frames(7)
	send_key(KEY_SPACE, true)
	await frames(4)
	tap_key(KEY_X)
	await frames(20)
	send_key(KEY_SPACE, false)
	for i in 75:
		if level.returning:
			break
		await frames(1)
	check(level.returning, "An early dash should fall below the receiving deck.")
	send_key(KEY_D, false)
	send_key(KEY_SHIFT, false)
	await measure_return()

func measure_return() -> void:
	var start := physics_steps
	for i in 22:
		if not level.returning:
			break
		await frames(1)
	var duration := physics_steps - start
	check(not level.returning and not player.cinematic_locked and duration >= 8 and duration <= 12,
		"Checkpoint return took %d ticks." % duration)
	return_ticks.append(duration)
	await frames(15)

func pause_to_menu(row: int) -> void:
	tap_key(KEY_ESCAPE)
	await frames(4)
	check(paused)
	for i in row:
		await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	check(game.main_menu.visible and not paused)

func resume_from_menu() -> void:
	await pause_to_menu(3)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	await frames(12)
	bind_level()

func verify_practice() -> void:
	var original := FileAccess.get_file_as_string(saves.save_path)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	check(game.main_menu.visible)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	check(game.get_node_or_null("UILayer/EndScreen") != null)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	check(game.main_menu.levels.visible)
	await screenshot("level-select")
	for i in 4:
		await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	await frames(8)
	bind_level()
	check(game.practice_run and global.current_level == 5 and level.scene_file_path.ends_with("signal_vault.tscn"))
	tap_key(KEY_ESCAPE)
	await frames(4)
	for i in 2:
		await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	await frames(8)
	bind_level()
	check(game.practice_run and not paused and player.position.distance_to(level.get_node("PlayerSpawn").position) < 5)
	await pause_to_menu(3)
	check(FileAccess.get_file_as_string(saves.save_path) == original)
	await verify_inspection_route()
	check(FileAccess.get_file_as_string(saves.save_path) == original)
	print("PASS: Continue, five chapter entries, practice and restart preserve the campaign slot.")

func verify_inspection_route() -> void:
	await menu_key(KEY_DOWN)
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	check(game.main_menu.levels.visible)
	for i in 3:
		await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	await frames(10)
	bind_level()
	check(game.practice_run and level.scene_file_path.ends_with("sorting_floor.tscn"))
	await walk_to(164)
	await jump_to(225, false, 16)
	await wait_for_safe(level.machines[0])
	await walk_to(235)
	await jump_to(288, false, 25)
	check(player.position.y < 110.0)
	await walk_to(319)
	await jump_to(433, true, 23)
	await walk_to(443)
	await jump_to(679, true, 23, 20)
	check(not level.isolated and is_instance_valid(level.shutter) and player.position.y < 103.0)
	await screenshot("sorting-inspection")
	await pause_to_menu(3)
	print("PASS: inspection shelves crossed with the lower circuit live.")

func leave_new_room() -> void:
	var path: String = level.scene_file_path
	await walk_to(level.door_at.x)
	tap_key(KEY_E)
	await frames(11)
	check(not is_instance_valid(level) or game.current_level_path != path or not global.is_game_started,
		"Exit did not activate in " + path)
	rooms_cleared += 1
	print("INPUT PASS %02d  %s" % [rooms_cleared, path.get_file()])
	if global.is_game_started:
		bind_level()

func ride_new_lift(index: int, dock: float) -> void:
	var lifts := get_nodes_in_group("route_lift")
	var lift: AnimatableBody2D = lifts[index]
	for i in 340:
		if lift.position.distance_to(lift.home) < 1.0 and not lift.moving:
			break
		await frames(1)
	var step: float = lift.home.x + 25.0
	send_key(KEY_D, true)
	for i in 55:
		if player.position.x >= step:
			break
		await frames(1)
	send_key(KEY_D, false)
	var endpoint: Vector2 = lift.home + lift.travel
	for i in 245:
		if not lift.moving and lift.position.distance_to(endpoint) < 1.0:
			break
		await frames(1)
	check(absf(player.position.y - (endpoint.y - 8.0)) < 4.0, "Lift did not carry player to %s: %s" % [endpoint, player.position])
	await walk_to(dock)

func swing_to(landing: float, holds: Array, dash_at := INF) -> void:
	check(player.is_on_floor(), "Expected take-off before swinging in %s: %s" % [level.scene_file_path, player.position])
	send_key(KEY_D, true)
	send_key(KEY_SPACE, true)
	var next := 0
	var held := false
	var saw_anchor := false
	var dashed := false
	var pictured := false
	for i in 160:
		var x: float = player.position.x
		if next < holds.size():
			if not held and x >= holds[next].x:
				send_key(KEY_CTRL, true)
				held = true
				saw_anchor = false
			if held and is_instance_valid(player.grapple.anchor):
				saw_anchor = true
				if not pictured and level.scene_file_path.ends_with("west_truss.tscn") and next == 1:
					pictured = true
					await screenshot("west-truss-tether")
			if held and x >= holds[next].y:
				check(saw_anchor, "Anchor did not latch in %s, at %s" % [level.scene_file_path, player.position])
				send_key(KEY_CTRL, false)
				held = false
				next += 1
		if i == 19:
			send_key(KEY_SPACE, false)
		if not dashed and x >= dash_at:
			tap_key(KEY_X)
			dashed = true
		if x >= landing - 25.0:
			break
		await frames(1)
	send_key(KEY_CTRL, false)
	send_key(KEY_SPACE, false)
	send_key(KEY_D, false)
	if player.velocity.x > 145.0:
		send_key(KEY_A, true)
		for i in 10:
			if player.velocity.x < 55.0:
				break
			await frames(1)
		send_key(KEY_A, false)
	await frames(35)
	check(next == holds.size() and player.is_on_floor() and absf(player.position.x - landing) < 52.0,
		"Swing landing in %s expected x=%s; found %s; releases %d/%d"
		% [level.scene_file_path, landing, player.position, next, holds.size()])

func fight_drone(drone: Area2D = null) -> void:
	if drone == null:
		drone = level.get_node("TestDrone")
	var attack_started := false
	var telegraphed := false
	var moving := false
	for i in 320:
		if not is_instance_valid(drone):
			break
		if drone.state == drone.State.WARNING and not telegraphed:
			telegraphed = true
			await screenshot("workshop-drone")
		var distance := drone.position.x - player.position.x
		var approach: bool = distance > 28.0 and not player.cinematic_locked and drone.state != drone.State.CHARGING
		if approach != moving:
			moving = approach
			send_key(KEY_D, moving)
		if distance > 0.0 and distance < 29.0 and not player.is_attacking and telegraphed:
			mouse_attack()
			attack_started = true
		await frames(1)
	send_key(KEY_D, false)
	check(attack_started and telegraphed, "The telegraph should give a chance to strike.")

func flank_drone(drone: Area2D, approach: float, perch: float, perch_y: float) -> void:
	await walk_to(approach)
	for i in 220:
		if drone.state == drone.State.WARNING:
			break
		await frames(1)
	check(drone.state == drone.State.WARNING, "Expected telegraph. Drone %s state %s, hero %s"
		% [drone.position, drone.state, player.position])
	if perch_y > 100.0:
		await screenshot("bay-telegraph")
	await jump_to(perch, false, 17)
	check(is_equal_approx(roundf(player.position.y), perch_y - 8), "The perch should clear the charge lane.")
	for i in 110:
		if drone.state == drone.State.RECOVERING:
			break
		await frames(1)
	check(drone.state == drone.State.RECOVERING and not level.returning)
	if perch_y > 100.0:
		await screenshot("bay-open-core")
	send_key(KEY_S, true)
	await frames(10)
	send_key(KEY_S, false)
	for i in 64:
		if not is_instance_valid(drone):
			break
		var distance := drone.position.x - player.position.x
		var align: bool = absf(distance) > 12.0 or player.get_horizontal_facing() * distance < 0.0
		send_key(KEY_A, align and distance < 0.0)
		send_key(KEY_D, align and distance > 0.0)
		if absf(distance) <= 25.0 and absf(player.position.y - drone.position.y) < 13.0 and not player.is_attacking:
			mouse_attack()
		await frames(1)
	send_key(KEY_A, false)
	send_key(KEY_D, false)
	check(not is_instance_valid(drone), "The attack should land while the drone's core is open.")

func ride_lift(returning := false) -> void:
	var lift: AnimatableBody2D = level.get_node("RailLift")
	var dock: Vector2 = lift.home + (lift.travel if returning else Vector2.ZERO)
	for i in 235:
		if lift.position.distance_to(dock) < 1.5 and not lift.moving:
			break
		await frames(1)
	await walk_to(dock.x)
	check(player.is_on_floor(), "The player should step onto the lift.")
	var target: Vector2 = lift.home + (Vector2.ZERO if returning else lift.travel)
	for i in 150:
		if lift.position.distance_to(target) < 1.5 and not lift.moving:
			break
		await frames(1)
	check(absf(player.position.x - target.x) < 16.0 and absf(player.position.y - target.y + 8.0) < 4.0,
		"The lift must carry the player both across and up the shaft: %s" % player.position)
	if returning:
		await walk_to(699)
	else:
		await screenshot("shaft-lift")

func bind_level() -> void:
	level = game.get_node("LevelHolder").get_child(0)
	check(level != null)
	player = level.get_node("Player")

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		physics_steps += 1
		if physics_steps%1800==0:
			print("Sample ", physics_steps, " static ", OS.get_static_memory_usage(), " nodes ", get_node_count(), " ms since launch ", Time.get_ticks_msec())
		# The OS releases held keys if the capture window loses focus.
		for code in held_keys:
			if not Input.is_physical_key_pressed(code):
				dispatch_key(code, true)

func tap_key(code: Key) -> void:
	send_key(code, true)
	send_key(code, false)

func menu_key(code: Key) -> void:
	send_key(code, true)
	await frames(2)
	send_key(code, false)
	await frames(3)

func send_key(code: Key, down: bool) -> void:
	if down and not held_keys.has(code):
		held_keys.append(code)
	elif not down:
		held_keys.erase(code)
	dispatch_key(code, down)

func dispatch_key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func mouse_attack() -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	Input.parse_input_event(event)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func walk_to(x: float, limit := 360) -> void:
	var direction := signf(x - player.position.x)
	var key := KEY_D if direction > 0 else KEY_A
	send_key(key, true)
	for i in limit:
		if not is_instance_valid(player) or (player.position.x - x) * direction >= -1:
			break
		await frames(1)
	send_key(key, false)
	await frames(14)
	if not is_instance_valid(player):
		return
	check(absf(player.position.x - x) < 13, "Could not reach x=%s, actual position %s" % [x, player.position])

func jump_to(x: float, run := false, hold_frames := 4, dash_frame := -1) -> void:
	check(player.is_on_floor(), "Expected floor before jump; position %s" % player.position)
	var heading := signf(x - player.position.x)
	var travel_key := KEY_D if heading > 0.0 else KEY_A
	if run:
		send_key(KEY_SHIFT, true)
	send_key(travel_key, true)
	await frames(7)
	send_key(KEY_SPACE, true)
	var moving := true
	for i in 90:
		if i == hold_frames:
			send_key(KEY_SPACE, false)
		if i == dash_frame:
			tap_key(KEY_X)
		if moving and (player.position.x - x) * heading >= -(20.0 if run else 5.0):
			moving = false
			send_key(travel_key, false)
			if run:
				send_key(KEY_SHIFT, false)
		if not moving and i >= hold_frames:
			break
		await frames(1)
	send_key(travel_key, false)
	send_key(KEY_SPACE, false)
	if run:
		send_key(KEY_SHIFT, false)
	await frames(33)
	check(player.is_on_floor() and absf(player.position.x - x) < 24, "Gap jump in %s missed target %s: %s" % [level.scene_file_path, x, player.position])

func ride_coil_to(x: float, floor_y: float, run := false) -> void:
	if run:
		send_key(KEY_SHIFT, true)
	send_key(KEY_D, true)
	var peak := INF
	for i in 100:
		peak = minf(peak, player.position.y)
		if player.position.x >= x:
			break
		await frames(1)
	send_key(KEY_D, false)
	if run:
		send_key(KEY_SHIFT, false)
	await frames(40)
	check(peak < floor_y - 7 and player.is_on_floor() and player.position.y < floor_y, "Coil route missed at %s, peak y %s" % [player.position, peak])

func wait_for_safe(plate: Area2D) -> void:
	for i in 270:
		if plate.phase == 0 and plate.elapsed < 0.20:
			return
		await frames(1)
	check(false, "Pulse plate never returned to its safe phase.")

func wait_for_press(press: Node2D) -> void:
	for i in 260:
		if press.phase == press.Phase.OPEN and press.elapsed < 0.18:
			return
		await frames(1)
	check(false, "The ram never reopened the lane.")

func check_trial_camera(count: int) -> void:
	var camera := player.get_node("Camera2D") as Camera2D
	var center := camera.get_screen_center_position()
	var returning := false
	for i in count:
		await frames(1)
		var next_center := camera.get_screen_center_position()
		returning = returning or level.respawn_pending
		if not returning:
			check(center.distance_to(next_center) < 12.0, "The camera jumped during normal movement.")
		center = next_center

func screenshot(name: String) -> void:
	if shots.is_empty():
		return
	RenderingServer.force_draw(false)
	check(root.get_texture().get_image().save_png(shots.path_join(name + ".png")) == OK)

func capture_chain_frame() -> void:
	var tick := Engine.get_physics_frames()
	if tick - last_clip_tick < 3 or clip.size() >= 120:
		return
	last_clip_tick = tick
	var frame := root.get_texture().get_image()
	if frame != null and not frame.is_empty():
		clip.append(frame)

func check(condition: bool, reason := "Unexpected test state.") -> void:
	if condition:
		return
	failed = true
	push_error(reason)
	quit(1)
	assert(condition, reason)
