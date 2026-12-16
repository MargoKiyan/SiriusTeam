extends Node2D
## Presentation only. All state, timing and contact tests belong to the original room.
const ROOT := "res://assets/art/environment16/devices/"
const PANEL := preload(ROOT+"panel.png")
const WAKE := preload(ROOT+"wake.png")
const BURST := preload(ROOT+"burst.png")
const PICKUP := preload(ROOT+"pickup.png")
const SIGNAL := preload(ROOT+"signal.png")
const RELAY := preload(ROOT+"relay.png")
var room
var office: bool
var district := false
var voice: Sprite2D
var transcript: Label
var inset: StyleBox
var original_alignment: HorizontalAlignment
var original_height: float
var original_vertical: VerticalAlignment
var gate: Sprite2D
var socket: Sprite2D
var pad: Sprite2D
var door: Sprite2D
var lamp: Sprite2D
var bench_light: Sprite2D
var unlocked := false
var elapsed := 0.0
var dash_icon: TextureRect
var restored: Array[Callable] = []
var relays: Array[Sprite2D] = []
var cells: Array[Sprite2D] = []
var tags := {}

func _part(parent: Node, tex: Texture2D, frames: int, pos: Vector2) -> Sprite2D:
	var part := Sprite2D.new()
	part.name = tex.resource_path.get_file().get_basename().capitalize().replace(" ","")
	part.texture = tex
	part.hframes = frames
	part.position = pos
	part.texture_filter = TEXTURE_FILTER_NEAREST
	parent.add_child(part,true)
	return part

func _frame(panel: Control, margin: int, slot := "panel") -> void:
	var old := panel.get_theme_stylebox(slot)
	var local := panel.has_theme_stylebox_override(slot)
	var style := StyleBoxTexture.new()
	style.texture = PANEL
	for side in 4: style.set_texture_margin(side,10)
	style.set_content_margin_all(margin)
	panel.add_theme_stylebox_override(slot,style)
	restored.append(func():
		if is_instance_valid(panel):
			if local: panel.add_theme_stylebox_override(slot,old)
			else: panel.remove_theme_stylebox_override(slot))

func _exit_tree() -> void:
	for undo in restored: undo.call()
	restored.clear()

func _ready() -> void:
	room = get_parent().get_parent()
	office = room.has_node("TutorialController")
	var main := get_tree().current_scene
	if main and main.has_node("UILayer/Pause"):
		for panel in main.get_node("UILayer/Pause").find_children("*","PanelContainer",true,false):
			_frame(panel,18)
	district = not office and not room.has_node("AccessBarrier")
	if district:
		_district()
	else:
		_first_rooms()
	if office: return
	if main and main.has_node("UILayer/HUD"):
		var hud = main.get_node("UILayer/HUD")
		for path in ["TopBar/Objective","TopBar/Level","BottomBar/Dash"]:
			_frame(hud.get_node(path),10)
		var count: TextureRect = hud.energy_label.get_parent().get_child(0)
		var old := count.texture
		count.texture = preload(ROOT+"capsule.png")
		var wake := TextureRect.new()
		dash_icon = wake
		wake.texture = _region(WAKE,Rect2(0,0,48,16))
		wake.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.dash_label.add_child(wake)
		wake.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		wake.offset_left = -48
		wake.offset_right = 0
		wake.offset_top = -8
		wake.offset_bottom = 8
		restored.append(func():
			if is_instance_valid(count):
				count.texture = old
			if is_instance_valid(wake): wake.queue_free())

func _first_rooms() -> void:
	door = room.get_node("ExitDoor/Visual")
	door.texture = preload(ROOT+"oak_open.png") if office else preload(ROOT+"freight_open.png")
	door.hframes = 4
	door.offset.y = -32
	room.get_node("ExitDoor/Status").hide()
	lamp = _part(room.get_node("ExitDoor"),SIGNAL,1,Vector2.ZERO)
	lamp.global_position = door.global_position + Vector2(-20,-48)
	lamp.z_index = -4
	if office:
		_frame(room.tutorial_ui.panel,12)
		_portrait(room.tutorial_ui.dialogue)
		for target in room.interaction_targets:
			var visual: Sprite2D = target.get_node("Visual")
			var pin := _part(visual,RELAY,1,Vector2(11,-27))
			pin.region_enabled = true
			pin.region_rect = Rect2(3,0,7,7)
			pin.offset = Vector2.ZERO
			tags[target] = pin
			target.used.connect(func(_id): pin.set_meta("used",true); effect(PICKUP,pin.global_position))
		return
	room.get_node("Workbench/Status").hide()
	room.get_node("LiftLabel").hide()
	_frame(room.get_node("RoomUI/Bottom"),10)
	bench_light = _part(room.get_node("Workbench/Panel"),RELAY,1,Vector2(12,-25))
	bench_light.region_enabled = true
	room.get_node("AccessBarrier/Visual").hide()
	gate = _part(room.get_node("AccessBarrier"),preload(ROOT+"gate.png"),8,Vector2(0,-32))
	socket = _part(self,gate.texture,1,Vector2(216,155))
	socket.region_enabled = true
	socket.region_rect = Rect2(7*32,54,32,10)
	socket.z_index = -1
	socket.hide()
	for point in room.get_node("Checkpoints").get_children():
		point.self_modulate.a = 0
		relays.append(_part(point,RELAY,4,Vector2(-6 if point.name == &"GapApproach" else 0,-16)))
	var coil = room.get_node("LiftCoil")
	coil.self_modulate.a = 0
	pad = _part(coil,preload(ROOT+"spring.png"),4,Vector2(0,-10))
	var enemy = room.get_node("TestDrone")
	enemy.defeated.connect(func(): effect(BURST,enemy.global_position))
	for item in room.get_node("Cells").get_children():
		var icon: Sprite2D = item.get_node("Cell")
		icon.region_enabled = false
		icon.texture = preload(ROOT+"cell.png")
		icon.hframes = 4
		icon.texture_filter = TEXTURE_FILTER_NEAREST
		cells.append(icon)
		item.tree_exiting.connect(_collected.bind(item))

func _portrait(label: Label) -> void:
	transcript = label
	original_alignment = label.horizontal_alignment
	original_vertical = label.vertical_alignment
	original_height = label.custom_minimum_size.y
	if office:
		var frame := StyleBoxTexture.new()
		frame.texture = PANEL
		for side in 4: frame.set_texture_margin(side, 10)
		frame.set_content_margin_all(10.0)
		inset = frame
		label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	else:
		inset = StyleBoxEmpty.new()
	inset.content_margin_left = 68.0 if office else 58.0
	voice = _part(label,preload("res://assets/art/environment16/campaign/voice.png"),3,Vector2.ZERO)
	voice.hide()
	voice.z_index = 2

func _district() -> void:
	if "encounter" in room:
		for node in room.layer.get_children():
			if node is PanelContainer: _frame(node,12)
		_portrait(room.message)
		return
	if room.has_node("PulsePlates"):
		_portrait(room.hint)
		_frame(room.get_node("RoomUI/Bottom"),10)
		room.get_node("LiftLabel").hide()
		var coil = room.get_node("LiftCoil")
		coil.self_modulate.a = 0
		pad = _part(coil,preload(ROOT+"spring.png"),4,Vector2(0,-10))
		for item in room.get_node("Cells").get_children():
			var icon: Sprite2D = item.get_node("Cell")
			icon.region_enabled = false
			icon.texture = preload(ROOT+"cell.png")
			icon.hframes = 4
			icon.texture_filter = TEXTURE_FILTER_NEAREST
			cells.append(icon)
			item.tree_exiting.connect(_collected.bind(item))
	else:
		_frame(room.panel,10)
		_portrait(room.hint_label)
	for node in room.get_children():
		if node.is_in_group("route_drone"):
			node.defeated.connect(func(): effect(BURST,node.global_position))

func _region(tex: Texture2D, rect: Rect2) -> AtlasTexture:
	var slice := AtlasTexture.new()
	slice.atlas = tex
	slice.region = rect
	return slice

func _collected(item: Area2D) -> void:
	if item.get("collected") and is_inside_tree():
		effect(PICKUP,item.global_position)

func effect(tex: Texture2D, at: Vector2, direction := Vector2.ZERO) -> void:
	if not is_inside_tree(): return
	var spark := _part(self,tex,3,Vector2.ZERO)
	spark.global_position = at.round()
	spark.z_index = 5
	spark.flip_h = direction.x < 0
	if Global.reduced_flash: spark.modulate.a = 0.35
	var anim := spark.create_tween()
	anim.tween_property(spark,"frame",2,0.17)
	anim.parallel().tween_property(spark,"position",spark.position-direction*14+Vector2.UP*4,0.17)
	anim.tween_property(spark,"modulate:a",0.0,0.06)
	anim.tween_callback(spark.queue_free)

func _process(delta: float) -> void:
	elapsed += delta
	var pulse := int(elapsed*12)
	if voice:
		var speaking := transcript.text.begins_with("Assistant:") or transcript.text.begins_with(tr("Assistant:"))
		if speaking != voice.visible:
			voice.visible = speaking
			if speaking:
				transcript.add_theme_stylebox_override("normal", inset)
			else:
				transcript.remove_theme_stylebox_override("normal")
			transcript.custom_minimum_size.y = maxf(original_height, 48) if speaking else original_height
			transcript.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if speaking else original_alignment
			transcript.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if speaking else original_vertical
		voice.frame = 2 if pulse%37==0 else pulse%2
		voice.position = Vector2(34 if office else 24, roundf(transcript.size.y * 0.5))
	if district:
		if pad:
			pad.frame = 2 if pad.get_parent().pressed_for>0 else 0
			for icon in cells:
				if is_instance_valid(icon): icon.frame = pulse%4
		return
	var ready_now: bool = room.tutorial.can_exit() if office else room._exit_ready()
	if ready_now != unlocked:
		unlocked = ready_now
		door.modulate = Color.WHITE
		door.create_tween().tween_property(door,"frame",3 if unlocked else 0,0.18)
		lamp.texture = RELAY if unlocked else SIGNAL
		lamp.region_enabled = unlocked
		lamp.region_rect = Rect2(51,0,7,7)
	if unlocked: door.modulate = Color.WHITE
	if office:
		for target in tags:
			var pin: Sprite2D = tags[target]
			var state: int = 3 if pin.has_meta("used") else 2 if target == room.selected_target else 1
			pin.region_rect = Rect2(3+16*state,0,7,7)
		return
	var fitted: bool = not room.player.story_limited
	if is_instance_valid(dash_icon): dash_icon.visible = room.player.can_dash and not room.player.is_dashing
	var near: bool = room.bench.overlaps_body(room.player)
	bench_light.region_rect = Rect2(3+16*(3 if fitted else 2 if near else 1),0,7,7)
	socket.visible = not gate.get_parent().visible
	if fitted:
		gate.frame = 7 if gate.get_parent().position.y < 117 else 6
	else:
		gate.frame = 1 if pulse < 2 else 2+pulse%4
	for pin in relays:
		if pin.get_parent().active:
			pin.frame = 2 if pin.frame == 1 else 3
		else:
			pin.frame = 1
	for icon in cells:
		if is_instance_valid(icon): icon.frame = pulse%4
	pad.frame = clampi(1+int((0.19-pad.get_parent().pressed_for)*15),1,3) if pad.get_parent().pressed_for>0 else 0
