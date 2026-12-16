extends Node2D
const FOE = preload("res://scenes/levels/house/syndicate.gd")
const FX = preload("res://scenes/objects/trials/impact.gd")
const BOLT = preload("res://scenes/levels/house/pulse.gd")
const UI = preload("res://scenes/ui/shared/menu_layout.gd")
const WAVES := [[0,1],[2,3],[4]]
const TITLES := ["THE VESTIBULE","THE PRIVATE ARCHIVE","THE DIRECTOR'S STUDY"]
const LINES := [
	"Assistant: You're inside. I've routed the spare charge to your wrist.",
	"Morgan: These are our patient files. The syndicate picked its recruits here.",
	"Director: You gave us the joints, Doctor. I gave them a purpose."
]
@export var encounter := 0
@onready var player: PlatformerHeroController = $Player
@onready var game = get_tree().current_scene
var foe
var wave := 0
var life := 5
var cleared := false
var door_at := Vector2(379,152)
@onready var layer := CanvasLayer.new()
var status: Label
var message: Label
var prompt: Label
var veil: ColorRect
var health: ProgressBar
var caption := ""
var time := 0.0
var collapse := 0.0
var final_time := -1.0
var fall := 0.0
@onready var door := Sprite2D.new()
var transitioning := false

func _frame_camera() -> void:
	var size := get_viewport_rect().size
	$Player/Camera2D.zoom = Vector2.ONE*minf(size.x/424,size.y/228)

func _ready() -> void:
	var cam := $Player/Camera2D as Camera2D
	cam.top_level = true
	cam.position = Vector2(210,81)
	cam.offset = Vector2.ZERO
	cam.position_smoothing_enabled = false
	get_viewport().size_changed.connect(_frame_camera)
	_frame_camera()
	texture_filter = TEXTURE_FILTER_NEAREST
	player.pulse_enabled = true
	game.get_node("UILayer/HUD").configure_trial(true,false)
	_solid(Vector2(210,182),Vector2(448,60))
	_solid(Vector2(0,55),Vector2(16,202))
	_solid(Vector2(420,55),Vector2(16,202))
	_solid(Vector2(210,-32),Vector2(420,16))
	for x in [119,300]:
		var ring := preload("res://scenes/objects/trials/grapple_anchor.gd").new()
		ring.position = Vector2(x,21)
		add_child(ring)
	door.texture = preload("res://assets/art/environment16/devices/oak_open.png")
	door.hframes = 4
	door.z_index = -5
	door.position = door_at-Vector2(0,32)
	add_child(door)
	door.modulate = Color("867279")
	_panel()
	_begin()
	add_child(preload("res://scenes/levels/campaign/city_detail.gd").new())

func _solid(at: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = at
	body.collision_layer = 256
	body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)

func _begin() -> void:
	life = 5
	wave = 0
	player.cinematic_locked = false
	player.get_node("PlayerAnimator").rotation = 0
	player.reset_at($PlayerSpawn.position)
	_spawn()
	_say(LINES[encounter],3.4)

func _spawn() -> void:
	foe = FOE.new()
	foe.role = WAVES[encounter][wave]
	foe.seconds = 2.8 if wave == 0 else 0.8
	foe.position = Vector2(328 if player.position.x<210 else 86,136)
	add_child(foe)
	health.max_value = foe.hp

func _panel() -> void:
	layer.layer = 8
	add_child(layer)
	Global.pause_state_changed.connect(_pause_changed)
	var top := PanelContainer.new()
	layer.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top.offset_left = -281
	top.offset_right = 281
	top.offset_top = 18
	var column := VBoxContainer.new()
	top.add_child(column)
	status = UI.label(column,"",22)
	health = ProgressBar.new()
	health.show_percentage = false
	health.custom_minimum_size.y = 7
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("da8655")
	health.add_theme_stylebox_override("fill",fill)
	column.add_child(health)
	prompt = UI.label(column,"",20)
	prompt.modulate = Color("a6e2d9")
	var lower := PanelContainer.new()
	layer.add_child(lower)
	lower.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	lower.offset_left = 244
	lower.offset_right = -34
	lower.offset_top = -81
	lower.offset_bottom = -18
	message = UI.label(lower,"",22)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	veil = ColorRect.new()
	layer.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color.TRANSPARENT
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lower.z_index = 1

func _pause_changed(paused: bool) -> void:
	layer.visible = not paused

func _say(line: String, duration: float) -> void:
	caption = line
	time = duration

func _key(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
	return "?"

func _physics_process(delta: float) -> void:
	if transitioning: return
	time -= delta
	if final_time >= 0:
		if not cleared: _finale(delta)
		return
	if fall>0:
		fall -= delta
		veil.color = Color(0.06,0.04,0.08,1.0-absf(fall-0.5)*2)
		if fall<=0:
			veil.color = Color.TRANSPARENT
			foe.set_physics_process(false)
			foe.queue_free()
			_begin()
	elif cleared:
		prompt.text = tr("[%s] Enter") % _key("interact") if player.position.distance_to(door_at)<30 else "Passage open   /   East door"
		if time <= 0: caption = "The stairwell leads to the private archive." if encounter==0 else "The Director is upstairs."
	elif is_instance_valid(foe):
		health.value = foe.hp
		status.text = "%s    /    %s    %d · %d" % [tr(TITLES[encounter]),tr(foe.NAMES[foe.role]),foe.hp,health.max_value]
		prompt.text = tr("MORGAN  %d/5     •     %s%s") % [life,tr("PHASE %d    /    ")%foe.phase if encounter==2 else "",tr(foe.hint())]
		if time<=0:
			caption = tr("[%s] Pulse %s     LMB  Strike     [%s] Dash     [%s] Hold to grapple") % [_key("pulse"),tr("ready") if player.pulse_cooldown<=0 else tr("%.1fs")%player.pulse_cooldown,_key("dash"),_key("charge")]
	message.text = caption

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed("interact") or transitioning: return
	if cleared and (encounter==2 or player.position.distance_to(door_at)<30): _advance()

func _advance() -> void:
	var flags := [{"house_entered":true},{"archive_exposed":true},{"director_defeated":true,"house_destroyed":true}][encounter] as Dictionary
	transitioning = game.advance_room(flags)
	if not transitioning:
		_say(tr("Save failed. Press [%s] to retry.") % _key("interact"),99)
		message.text = caption

func fire(at: Vector2, aim: Vector2, friendly: bool) -> void:
	if player.cinematic_locked: return
	var bolt := BOLT.new()
	bolt.position = at
	bolt.friendly = friendly
	bolt.velocity = aim*(360 if friendly else 158)
	bolt.z_index = 4
	add_child(bolt)
	if friendly:
		Global.audio.cue("blaster", -6.5)
	else:
		Global.audio.spatial(bolt, "spring", 0.85)
	FX.burst(self,at,Color("ffd486"),0.42)

func impact(point: Vector2) -> void:
	FX.burst(self,point,Color("ffbb59"),1.4)
	$Player/Camera2D.impact()
	Global.audio.cue("contact",-5,0.85)

func _clear_shots() -> void:
	for child in get_children():
		if child is BOLT:
			child.set_physics_process(false)
			child.queue_free()

func hurt() -> void:
	if player.is_dashing or player.hurt_time>0 or player.cinematic_locked or cleared: return
	player.hurt_time = 0.85
	life -= 1
	impact(player.position)
	if life <= 0:
		_clear_shots()
		player.cinematic_locked = true
		player.grapple.release(false)
		player.defeated = true
		fall = 1
		create_tween().tween_property($Player/PlayerAnimator,"rotation",-1.38,0.35)
		_say("Returning to the house checkpoint…",1)

func defeat() -> void:
	_clear_shots()
	health.value = 0
	if encounter == 2:
		player.cinematic_locked = true
		player.grapple.release(false)
		final_time = 0
		Global.audio.play_music(Global.audio.CALM)
		return
	await get_tree().create_timer(0.8,false,true).timeout
	wave += 1
	if wave < WAVES[encounter].size():
		foe.queue_free()
		_spawn()
		_say("Jump the incoming pulse." if encounter==0 else "Dash through the shield or wait for the guard to tire.",2.2)
	else:
		cleared = true
		door.modulate = Color.WHITE
		door.create_tween().tween_property(door,"frame",3,0.22)
		Global.audio.cue("ratchet")

func _finale(delta: float) -> void:
	final_time += delta
	status.text = "THE LAST ORDER"
	prompt.text = "Signal open   /   City broadcast"
	if final_time < 3.4:
		message.text = "Director: The company is the syndicate, Morgan. Every joint carries our override."
	elif final_time < 6.6:
		message.text = "Morgan: You heard him. Send the override codes to every clinic."
	elif final_time < 9:
		message.text = "Director: Then this house comes down with us."
	elif final_time < 11.4:
		if final_time-delta<9:
			Global.audio.cue("thrust",-2,0.52)
			if not Global.reduced_shake: create_tween().tween_property(self,"collapse",96,2)
		if Engine.get_physics_frames()%14==0:
			impact(Vector2(randi_range(14,406),randi_range(0,148)))
		queue_redraw()
		veil.color = Color(0.046,0.039,0.075,clampf((final_time-9)/2,0,1))
		message.text = "The Director trips the demolition switch."
	else:
		message.text = "The house falls. Neither Dr Morgan nor the Director survives."
		if final_time > 15 and not cleared:
			cleared = true
			_advance()

