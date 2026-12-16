extends Node2D

const DECK = preload("res://scenes/objects/trials/deck.gd")
const ANCHOR = preload("res://scenes/objects/trials/grapple_anchor.gd")
const PULSE = preload("res://scenes/objects/trials/pulse_plate.gd")
const LIFT = preload("res://scenes/objects/trials/rail_lift.gd")
const CHECKPOINT = preload("res://scenes/objects/trials/checkpoint.gd")
const DRONE = preload("res://scenes/objects/trials/patrol_drone.gd")
const RAM = preload("res://scenes/objects/trials/press_ram.gd")
const SHUTTER = preload("res://scenes/objects/trials/isolation_shutter.gd")
const ART = preload("res://scenes/levels/campaign/city_detail.gd")
const IMPACT = preload("res://scenes/objects/trials/impact.gd")
const MARK = preload("res://assets/trials/checkpoint.tres")
const TRIP = preload("res://assets/trials/trip.tres")
const WIND = preload("res://assets/campaign/gantry.tres")
const MACHINES = preload("res://assets/campaign/machines.tres")
const RADIO = preload("res://assets/campaign/radio.tres")
const PRESS_STRIKE = preload("res://assets/trials/coil.tres")
const CARRIER_LATCH = preload("res://assets/campaign/architecture/carrier_latch.wav")
const RELAY_SIGNAL = preload("res://assets/campaign/architecture/relay_signal.wav")

@export var title := ""
@export var lesson := ""
@export var lesson_zones: Dictionary[Rect2, String] = {}
@export var line := ""
@export var theme_id := 0
@export var bounds := Rect2(0, -80, 720, 420)
@export var kill_y := 240.0
@export var decks: Array[Rect2] = []
@export var ledges: Array[Rect2] = []
@export var overhangs: Array[Rect2] = []
@export var return_shelves: Array[Rect2] = []
@export var set_dressing: PackedScene
@export var dressed_anchor_mounts := false
## Position of floor contact for each return lamp.
@export var checkpoints: Array[Vector2] = []
@export var anchors: Array[Vector2] = []
@export var chargers: Array[Vector2] = []
## Left edge, floor Y, width.
@export var pulses: Array[Vector3] = []
## Left edge, floor Y, width, and offset in the press cycle.
@export var presses: Array[Vector4] = []
## Left dock (X, Y), destination (X, Y). Lift width is 56 px.
@export var lifts: Array[Vector4] = []
## Home (X, Y), distance left and right.
@export var drones: Array[Vector4] = []
@export var guarded_drones := false
@export var switch_at := Vector2.INF
@export var isolation_gate := Rect2()
@export var lifts_start_on_isolation := false
@export var door_at := Vector2(650, 150)
@export var exit_label := "Continue"
@export var signal_tower := false
@export var relay_at := Vector2.INF

@onready var player = $Player
@onready var camera: PlatformerFollowCamera = $Player/Camera2D
@onready var respawn_point: Vector2 = $PlayerSpawn.position
var door: Area2D
var isolator: Area2D
var shutter: AnimatableBody2D
var relay_console: Area2D
var relay_online := false
var scenery: Node2D
var active_checkpoint: Area2D
var hint_label: Label
var panel: PanelContainer
var room_ui: CanvasLayer
var return_fade: ColorRect
var door_sprite: Sprite2D
var sound: AudioStreamPlayer
var ambience: AudioStreamPlayer
var machines: Array[Area2D] = []
var press_heads: Array[Node2D] = []
var return_lamps: Array[Area2D] = []
var drone_count := 0
var returning := false
var respawn_tween: Tween
var changing_room := false
var isolated := false
var notice := ""
var notice_time := 0.0

func _ready() -> void:
	camera.zoom = Vector2(2.65, 2.65)
	for rect in decks:
		_make_deck(rect, false)
	for rect in ledges:
		_make_deck(rect, true)
	for rect in overhangs:
		_make_deck(rect, false)
	for rect in return_shelves:
		_make_return_shelf(rect)
	for spec in lifts:
		_make_lift(spec)
	for point in anchors:
		var hook := ANCHOR.new()
		hook.position = point
		add_child(hook)
	for point in checkpoints:
		_make_checkpoint(point)
	for point in chargers:
		_make_charger(point)
	for spec in pulses:
		_make_pulse(spec)
	for spec in presses:
		_make_press(spec)
	for spec in drones:
		_make_drone(spec)
	if switch_at.is_finite():
		isolator = _make_trigger(switch_at - Vector2(0, 13), Vector2(28, 29))
	if isolation_gate.has_area():
		shutter = SHUTTER.new()
		shutter.position = isolation_gate.position
		shutter.span = isolation_gate.size
		shutter.z_index = 1
		add_child(shutter)
	if relay_at.is_finite():
		relay_console = _make_trigger(relay_at - Vector2(0, 15), Vector2(32, 32))
	door = _make_trigger(door_at - Vector2(0, 16), Vector2(26, 34))
	door_sprite = Sprite2D.new()
	door_sprite.texture = preload("res://assets/art/environment16/devices/freight_open.png")
	door_sprite.hframes = 4
	door_sprite.z_index = -5
	door_sprite.position.y = -16
	door.add_child(door_sprite)
	_refresh_gate()
	_build_ui()
	_build_audio()
	camera.limit_left = int(bounds.position.x)
	camera.limit_right = int(bounds.end.x)
	camera.limit_top = int(bounds.position.y)
	camera.limit_bottom = int(bounds.end.y)
	camera.track(Vector2(43, -22), Vector2(-INF, INF), decks, anchors)
	var game := get_tree().current_scene
	if game != null and game.has_node("UILayer/HUD"):
		game.get_node("UILayer/HUD").configure_trial(true, false)
	Global.pause_state_changed.connect(func(paused: bool): room_ui.visible = not paused)
	scenery = ART.new()
	add_child(scenery)
	if theme_id == 2: _add_skyline(scenery)
	if not line.is_empty():
		_show(line, 3.4)

func _add_skyline(dressing: Node) -> void:
	var skyline := Parallax2D.new()
	skyline.name = "DistantDistrict"
	var sector := ["windbreak","west_truss","skybridge","gale_deck"].find(scene_file_path.get_file().get_basename())
	skyline.scroll_scale = Vector2(0.14 + sector * 0.035, 0.12)
	dressing.add_child(skyline)
	skyline.z_index = -95
	var city := Sprite2D.new()
	city.texture = preload("res://assets/art/environment16/sky/vesper.png")
	city.modulate = [Color("c4c7e1df"),Color("eabca5df"),Color("97c3d6e0"),Color("ba9bbfee")][sector]
	city.flip_h = sector in [1,3]
	skyline.add_child(city)
	get_viewport().size_changed.connect(_fit_skyline.bind(city, skyline))
	_fit_skyline(city, skyline)
	var rain := CPUParticles2D.new()
	rain.name = "Drizzle"
	rain.texture = preload("res://assets/art/environment16/motion/rain.png")
	rain.amount = 180
	rain.lifetime = 2.6
	rain.preprocess = 2.6
	rain.position = Vector2(bounds.get_center().x + 45, bounds.position.y)
	rain.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	rain.emission_rect_extents = Vector2(bounds.size.x * 0.6, 8)
	rain.direction = Vector2(-0.2, 1)
	rain.spread = 3
	rain.gravity = Vector2.ZERO
	rain.initial_velocity_min = 220
	rain.initial_velocity_max = 260
	rain.color = Color(0.81, 0.9, 1.0, 0.29)
	rain.z_index = -1
	add_child(rain)

func _fit_skyline(city: Sprite2D, skyline: Parallax2D) -> void:
	var screen := get_viewport_rect().size
	var view := screen / camera.zoom
	var travel := (bounds.size - view).max(Vector2.ZERO)
	var cover := view + travel * skyline.scroll_scale + Vector2(36, 36)
	var ratio := cover / city.texture.get_size()
	city.scale = Vector2.ONE * maxf(ratio.x, ratio.y)
	city.position = screen * 0.5 * (Vector2.ONE - skyline.scroll_scale) + bounds.get_center() * skyline.scroll_scale

func _physics_process(_delta: float) -> void:
	if player.position.y > kill_y or player.position.x < bounds.position.x - 12 or player.position.x > bounds.end.x + 12:
		_fail(player, "Back to the return lamp")

func _process(delta: float) -> void:
	notice_time = maxf(0.0, notice_time - delta)
	if returning or (notice_time > 0.0 and (notice.contains("Save failed") or notice.contains("could not be saved"))):
		hint_label.text = notice
	elif isolator != null and not isolated and isolator.overlaps_body(player):
		hint_label.text = tr("[%s]  Isolate the floor circuit") % _key("interact")
	elif relay_console != null and not relay_online and relay_console.overlaps_body(player):
		hint_label.text = tr("[%s]  Close the relay contact") % _key("interact")
	elif door.overlaps_body(player):
		if _is_gate_open():
			hint_label.text = "[%s]  %s" % [_key("interact"), tr(exit_label)]
		else:
			hint_label.text = "Close the relay contact first." if relay_console != null else "Disable the test drones to open the gate."
	else:
		var instructions := notice if notice_time > 0.0 and notice == line else _local_lesson()
		if instructions.is_empty():
			instructions = notice if notice_time > 0.0 else lesson
		hint_label.text = tr(instructions).format({"dash": _key("dash"), "charge": _key("charge"), "jump": _key("jump"),
			"run": _key("run"), "up": _key("move_up"), "down": _key("move_down"), "attack": _key("attack_left")})

func _local_lesson() -> String:
	for area in lesson_zones:
		if area.has_point(player.position):
			return lesson_zones[area]
	return ""

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or returning or changing_room or not event.is_action_pressed("interact"):
		return
	if isolator != null and not isolated and isolator.overlaps_body(player):
		_isolate()
		get_viewport().set_input_as_handled()
	elif relay_console != null and not relay_online and relay_console.overlaps_body(player):
		_energize_relay()
		get_viewport().set_input_as_handled()
	elif _is_gate_open() and door.overlaps_body(player):
		_leave.call_deferred()
		get_viewport().set_input_as_handled()

func _make_deck(rect: Rect2, one_way: bool) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 512 if one_way else 256
	body.collision_mask = 0
	body.set_meta(&"climbable", not one_way and rect.size.x <= 22.0 and rect.size.y >= 55.0)
	_add_deck_parts(body, rect.size, one_way)
	add_child(body)
	return body

func _make_return_shelf(rect: Rect2) -> void:
	var shelf := _make_deck(rect, true)
	shelf.get_child(1).return_surface = true
	var sensor := _make_trigger(rect.position + Vector2(rect.size.x * 0.5, -2.0), Vector2(rect.size.x - 2.0, 4.0))
	sensor.body_entered.connect(_fail.bind("Caught by the service shelf. Try the jump again."))

func _add_deck_parts(body: Node2D, size: Vector2, one_way: bool) -> void:
	var collider := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = size
	collider.shape = box
	collider.position = size * 0.5
	collider.one_way_collision = one_way
	collider.one_way_collision_margin = 2.0
	body.add_child(collider)
	var paint := DECK.new()
	paint.size = size
	paint.finish = theme_id
	paint.grip_panel = body.get_meta(&"climbable", false)
	if guarded_drones and one_way:
		paint.mark_left_edge = true
		paint.mark_right_edge = size.x >= 46.0
	elif theme_id == 2 and size.y <= 38.0 and size.x >= 46.0:
		paint.mark_left_edge = one_way
	body.add_child(paint)

func _make_lift(spec: Vector4) -> void:
	var body := AnimatableBody2D.new()
	body.set_script(LIFT)
	body.position = Vector2(spec.x, spec.y)
	body.collision_layer = 512
	body.collision_mask = 0
	body.travel = Vector2(spec.z, spec.w) - body.position
	body.travel_time = clampf(body.travel.length() / 93.0, 0.8, 1.45)
	body.dwell_time = 0.70
	body.starts_powered = not lifts_start_on_isolation
	body.lamp_center = 28.0
	body.docked.connect(func():
		if body.position.distance_to(player.position) < 130.0:
			_cue(CARRIER_LATCH))
	body.add_to_group("route_lift")
	_add_deck_parts(body, Vector2(56, 8), true)
	add_child(body)

func _make_trigger(point: Vector2, size: Vector2, script: GDScript = null) -> Area2D:
	var area := Area2D.new()
	if script:
		area.set_script(script)
	area.position = point
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := RectangleShape2D.new()
	shape.size = size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	area.add_child(collider)
	add_child(area)
	return area

func _make_checkpoint(point: Vector2) -> void:
	var flag := _make_trigger(point, Vector2(28, 42), CHECKPOINT)
	var index := return_lamps.size()
	return_lamps.append(flag)
	flag.get_child(0).position.y = -15
	flag.body_entered.connect(func(body: Node2D):
		if body != player or returning or active_checkpoint == flag or flag.position.x < respawn_point.x:
			return
		_set_return_lamp(flag)
		_show("Return lamp set", 1.2)
		_cue(MARK)
		var main := get_tree().current_scene
		if main.has_method("save_return_lamp") and drones.is_empty():
			main.save_return_lamp.call_deferred(index, self))

func _set_return_lamp(lamp: Area2D) -> void:
	if is_instance_valid(active_checkpoint):
		active_checkpoint.set_active(false)
	active_checkpoint = lamp
	respawn_point = lamp.position - Vector2(0, 9)
	lamp.set_active(true)

func restore_return_lamp(index: int) -> bool:
	if index < 0 or index >= return_lamps.size() or not drones.is_empty():
		return false
	_set_return_lamp(return_lamps[index])
	player.reset_at(respawn_point)
	return true

func _make_charger(point: Vector2) -> void:
	var area := _make_trigger(point, Vector2(23, 23))
	area.body_entered.connect(func(body: Node2D):
		if body == player and not player.can_dash:
			player.recharge_dash()
			IMPACT.burst(self, point, Color("b5e8d2"))
			_cue(MARK))

func _make_pulse(spec: Vector3) -> void:
	var plate := _make_trigger(Vector2(spec.x + spec.z * 0.5, spec.y), Vector2(spec.z, 23), PULSE)
	plate.get_child(0).position.y = -11.5
	plate.width = spec.z
	plate.elapsed = fposmod(machines.size() * 1.12, 4.1)
	plate.z_index = 1
	plate.shocked.connect(_fail.bind("Live contact"))
	machines.append(plate)

func _make_press(spec: Vector4) -> void:
	var press := RAM.new()
	press.position = Vector2(spec.x + spec.z * 0.5, spec.y)
	press.width = spec.z
	press.elapsed = spec.w
	press.z_index = 2
	press.crushed.connect(_fail.bind("Pressed under the ram"))
	press.slammed.connect(func():
		if press.position.distance_to(player.position) < 190.0:
			_cue(PRESS_STRIKE))
	add_child(press)
	press_heads.append(press)

func _make_drone(spec: Vector4) -> void:
	var body := _make_trigger(Vector2(spec.x, spec.y), Vector2(20, 17), DRONE)
	body.collision_layer = 1
	body.z_index = 1
	body.patrol_range = Vector2(-spec.z, spec.w)
	body.guarded = guarded_drones
	body.double_pass = guarded_drones and drone_count > 0
	body.add_to_group("route_drone")
	drone_count += 1
	body.hit_player.connect(_fail.bind("Drone hit"))
	body.defeated.connect(func():
		drone_count -= 1
		_refresh_gate()
		IMPACT.burst(self, body.global_position, Color("f2ba78"))
		_cue(MARK))

func _isolate() -> void:
	isolated = true
	if is_instance_valid(shutter):
		shutter.retract()
	if lifts_start_on_isolation:
		for carrier in get_children():
			if carrier.is_in_group(&"route_lift"):
				carrier.start_service()
	for plate in machines:
		plate.set_physics_process(false)
		plate.phase = 0
		plate.elapsed = 0.0
		plate.queue_redraw()
	scenery.queue_redraw()
	_show("Floor circuit isolated. The upper route is still open.", 2.6)
	_cue(MARK)

func _refresh_gate() -> void:
	var next_frame := 3 if _is_gate_open() else 0
	if not is_node_ready():
		door_sprite.frame = next_frame
	elif door_sprite.frame != next_frame:
		door_sprite.create_tween().tween_property(door_sprite,"frame",next_frame,0.18)

func _is_gate_open() -> bool:
	return drone_count == 0 and (relay_console == null or relay_online)

func _energize_relay() -> void:
	relay_online = true
	_refresh_gate()
	scenery.queue_redraw()
	IMPACT.burst(self, relay_at - Vector2(0, 24), Color("f4d995"), 1.3)
	_cue(RELAY_SIGNAL)
	_show("Assistant: The relay traced the orders to the Director's house. I'm opening the gate.", 3.0)

func _fail(body: Node2D, reason: String) -> void:
	if body != player or returning or changing_room:
		return
	returning = true
	player.cinematic_locked = true
	player.velocity = Vector2.ZERO
	player.grapple.release(false)
	_show(reason, 0.5)
	IMPACT.burst(self, player.global_position, Color("f79668"))
	_cue(TRIP)
	return_fade.color = Color.TRANSPARENT if Global.reduced_flash else Color(0.20, 0.067, 0.063, 0.30)
	if respawn_tween:
		respawn_tween.kill()
	respawn_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	respawn_tween.tween_property(return_fade, "color", Color(0.035, 0.059, 0.071, 1.0), 0.16)
	respawn_tween.tween_callback(_return_to_lamp)
	respawn_tween.tween_property(return_fade, "color:a", 0.0, 0.15)

func _return_to_lamp() -> void:
	player.reset_at(respawn_point)
	player.cinematic_locked = false
	returning = false

func _leave() -> void:
	if changing_room or returning or not _is_gate_open() or not door.overlaps_body(player):
		return
	changing_room = true
	var main := get_tree().current_scene
	if main == self:
		get_tree().change_scene_to_file("res://main_game.tscn")
	elif not main.advance_room({"prosthesis_built": true}):
		changing_room = false
		_show("Progress could not be saved. Try the door again.", 3.0)

func _show(text: String, seconds: float) -> void:
	notice = text
	notice_time = seconds

func _key(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
		if event is InputEventMouseButton:
			return tr("LMB") if event.button_index == MOUSE_BUTTON_LEFT else event.as_text()
	return "?"

func _build_ui() -> void:
	room_ui = CanvasLayer.new()
	room_ui.layer = 8
	add_child(room_ui)
	return_fade = ColorRect.new()
	room_ui.add_child(return_fade)
	return_fade.z_index = 1
	return_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return_fade.color = Color.TRANSPARENT
	panel = PanelContainer.new()
	room_ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 242
	panel.offset_right = -40
	panel.offset_top = -89
	panel.offset_bottom = -20
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := panel.get_theme_stylebox("panel").duplicate() as StyleBox
	style.set_content_margin_all(10.0)
	panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var room_title := Label.new()
	room_title.text = title
	room_title.modulate = Color("a8cdbc")
	room_title.add_theme_font_size_override("font_size", 21)
	column.add_child(room_title)
	hint_label = Label.new()
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_font_size_override("font_size", 22)
	column.add_child(hint_label)

func _build_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	ambience = AudioStreamPlayer.new()
	ambience.bus = "Ambience"
	ambience.stream = WIND if theme_id == 2 else (RADIO if theme_id == 4 else MACHINES)
	ambience.volume_db = -14.0
	add_child(ambience)
	ambience.play()
	sound = AudioStreamPlayer.new()
	sound.bus = "SFX"
	sound.volume_db = -7.0
	add_child(sound)

func _cue(stream: AudioStream) -> void:
	if sound != null:
		sound.stream = stream
		sound.play()

func _exit_tree() -> void:
	for channel in [ambience, sound]:
		if is_instance_valid(channel):
			channel.stop()
			channel.stream = null
