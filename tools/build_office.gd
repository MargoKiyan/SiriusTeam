extends SceneTree
## Reproducible editor bake. Coordinates were checked against atlas_inspect.gd.
const LAB = "res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/"
const CEILING_FIXTURE = preload("res://scenes/levels/world_1/office/ceiling_fixture.tscn")
var level: Node2D
var lab_set: TileSet
var decor_set: TileSet

func _initialize() -> void:
	call_deferred("build")

func attach(node: Node, parent: Node, label: String) -> Node:
	node.name = label
	parent.add_child(node)
	node.owner = level
	return node

func curated_set(physical: bool) -> TileSet:
	var result := TileSet.new()
	result.tile_size = Vector2i(32, 32)
	if physical:
		result.add_physics_layer()
		result.set_physics_layer_collision_layer(0, 256)
	var source := TileSetAtlasSource.new()
	source.texture = load(LAB + "Tileset/level_tileset.png")
	source.texture_region_size = Vector2i(32, 32)
	source.margins = Vector2i.ZERO
	source.separation = Vector2i.ZERO
	result.add_source(source, 0)
	var coords := [Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(3,0), Vector2i(0,1), Vector2i(3,1), Vector2i(0,2), Vector2i(3,2), Vector2i(0,3), Vector2i(1,3), Vector2i(2,3), Vector2i(3,3), Vector2i(1,1), Vector2i(2,1), Vector2i(1,2), Vector2i(2,2), Vector2i(6,3), Vector2i(7,3), Vector2i(8,3), Vector2i(6,4), Vector2i(7,4), Vector2i(8,4), Vector2i(6,5), Vector2i(7,5), Vector2i(8,5), Vector2i(6,6), Vector2i(8,6), Vector2i(6,7), Vector2i(7,7), Vector2i(8,7), Vector2i(5,1)]
	for coord in coords:
		source.create_tile(coord)
		if physical:
			var data := source.get_tile_data(coord, 0)
			data.set_collision_polygons_count(0, 1)
			data.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-16,-16),Vector2(16,-16),Vector2(16,16),Vector2(-16,16)]))
	return result

func tile_layer(label: String, parent: Node, tiles: TileSet, z: int) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.tile_set = tiles
	layer.z_index = z
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	attach(layer, parent, label)
	return layer

func text_at(parent: Node, label: String, text: String, point: Vector2, font_size: int = 10) -> Label:
	var item := Label.new()
	item.position = point
	item.text = text
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", Color("a0bac4"))
	attach(item, parent, label)
	return item

func sprite_at(parent: Node, label: String, texture: Texture2D, point: Vector2, scale_value: float = 1.0) -> Sprite2D:
	var item := Sprite2D.new()
	item.position = point
	item.texture = texture
	item.scale = Vector2.ONE * scale_value
	item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	attach(item, parent, label)
	return item

func area(parent: Node, label: String, point: Vector2, dimensions: Vector2) -> Area2D:
	var item := Area2D.new()
	item.position = point
	item.collision_layer = 0
	item.collision_mask = 1
	attach(item, parent, label)
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collider.shape = shape
	attach(collider, item, "CollisionShape2D")
	return item

func interactive(parent: Node, label: String, id: String, prompt: String, x: float, image: String) -> Area2D:
	var item := area(parent, label, Vector2(x, 488), Vector2(72, 60))
	item.set_script(load("res://scenes/levels/world_1/office/office_interactable.gd"))
	item.set("interaction_id", id)
	item.set("prompt", prompt)
	sprite_at(item, "Visual", load(image), Vector2(0, -8), 2.0 if id != "blueprint" else 1.0)
	return item

func build() -> void:
	level = Node2D.new()
	level.name = "LabLevel"
	level.set_script(load("res://scenes/levels/world_1/lab_level.gd"))
	var parallax := Parallax2D.new()
	parallax.scroll_scale = Vector2(0.25, 0.1)
	parallax.autoscroll = Vector2.ZERO
	parallax.ignore_camera_scroll = false
	parallax.follow_viewport = true
	parallax.repeat_size = Vector2.ZERO
	parallax.z_index = -100
	parallax.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	attach(parallax, level, "BackgroundParallax")
	var bg := sprite_at(parallax, "BackgroundSprite", load("res://assets/backgrounds/lab_background.jpg"), Vector2(256, 41.8))
	bg.modulate = Color(0.50, 0.60, 0.69, 1)
	var environment := Node2D.new()
	attach(environment, level, "Environment")
	lab_set = curated_set(false)
	var collision_set := curated_set(true)
	ResourceSaver.save(lab_set, "res://resources/tilesets/office_background.tres")
	ResourceSaver.save(collision_set, "res://resources/tilesets/office_ground.tres")
	lab_set = load("res://resources/tilesets/office_background.tres")
	collision_set = load("res://resources/tilesets/office_ground.tres")
	decor_set = load(LAB + "Generated/foozle_decor_tileset.tres")
	var walls := tile_layer("BackgroundTileMap", environment, lab_set, -30)
	var ground := tile_layer("GroundTileMap", environment, collision_set, -5)
	var decor := tile_layer("DecorTileMap", environment, decor_set, -15)
	var front := tile_layer("ForegroundTileMap", environment, lab_set, 2)
	for x in 64:
		for y in range(8, 16):
			# Large observation windows expose the real industrial parallax image.
			var in_window := y >= 10 and y <= 13 and ((x >= 9 and x <= 17) or (x >= 27 and x <= 37) or (x >= 46 and x <= 57))
			if not in_window: walls.set_cell(Vector2i(x,y), 0, Vector2i(8,3))
		for y in range(16,20):
			var coord := Vector2i(1 + x % 2, 0 if y == 16 else 1 if y == 17 else 2 if y == 18 else 3)
			if x == 0: coord.x = 0
			if x == 63: coord.x = 3
			ground.set_cell(Vector2i(x,y),0,coord)
		# Solid ceiling and side walls; no collidable background decorations.
		ground.set_cell(Vector2i(x,7),0,Vector2i(1+x%2,3))
	for y in range(8,16):
		ground.set_cell(Vector2i(0,y),0,Vector2i(0,1))
		ground.set_cell(Vector2i(63,y),0,Vector2i(3,1))
	for x in [2,7,19,25,39,44,59,61]:
		walls.set_cell(Vector2i(x,9),0,Vector2i(6,3))
		for y in range(10,16):
			walls.set_cell(Vector2i(x,y),0,Vector2i(8,4))
	for x in range(2,62):
		walls.set_cell(Vector2i(x,8),0,Vector2i(7,5))
	for point in [Vector2i(54,15),Vector2i(55,15),Vector2i(23,15),Vector2i(26,15),Vector2i(34,15),Vector2i(41,15),Vector2i(46,15),Vector2i(49,15),Vector2i(52,15),Vector2i(57,15)]:
		decor.set_cell(point,0,Vector2i(1,0) if point.x % 2 == 0 else Vector2i(0,0))
	for x in [3,40,60]: front.set_cell(Vector2i(x,18),0,Vector2i(6,3))
	# The only obstacle is a 13 px case. Its solid polygon matches its visible extent.
	var obstacle_source := TileSetAtlasSource.new()
	obstacle_source.texture = load(LAB + "Decor/Individual_PNGs/decor_6.png")
	obstacle_source.texture_region_size = Vector2i(32,32)
	collision_set.add_source(obstacle_source, 1)
	obstacle_source.create_tile(Vector2i.ZERO)
	var obstacle_data := obstacle_source.get_tile_data(Vector2i.ZERO,0)
	# The original crate art occupies the lower part of its 32px cell.
	obstacle_data.set_collision_polygons_count(0,1)
	obstacle_data.set_collision_polygon_points(0,0,PackedVector2Array([Vector2(-10,3),Vector2(10,3),Vector2(10,16),Vector2(-10,16)]))
	ground.set_cell(Vector2i(20,15),1,Vector2i.ZERO)
	ResourceSaver.save(collision_set,"res://resources/tilesets/office_ground.tres")
	var props := Node2D.new()
	props.z_index = -1
	attach(props,level,"Props")
	interactive(props,"Desk","desk","Review the research notes",160,LAB+"Decor/Individual_PNGs/decor_8.png")
	interactive(props,"Computer","computer","Read the medical research log",416,LAB+"Decor/Individual_PNGs/decor_3.png")
	interactive(props,"Workbench","workbench","Inspect the unfinished actuator",1056,LAB+"Decor/Individual_PNGs/decor_3.png")
	interactive(props,"ProsthesisBlueprint","blueprint","Study the prosthesis blueprint",1168,"res://assets/office/blueprint.svg")
	sprite_at(props,"Chair",load("res://assets/office/chair.svg"),Vector2(216,496))
	sprite_at(props,"Documents",load("res://assets/office/documents.svg"),Vector2(144,493))
	for x in [1440,1568,1696]:
		sprite_at(props,"Equipment%d"%x,load(LAB+"Decor/Individual_PNGs/decor_4.png"),Vector2(x,480),2)
	sprite_at(props,"SpecimenCabinet",load(LAB+"Decor/Individual_PNGs/decor_5.png"),Vector2(1510,480),2)
	var monitor := AnimatedSprite2D.new()
	monitor.sprite_frames = load(LAB+"Generated/foozle_control_panel.tres")
	monitor.position = Vector2(1632,496)
	monitor.modulate = Color(0.65,0.8,0.85)
	monitor.autoplay = "idle"
	attach(monitor,props,"DiagnosticMonitor")
	text_at(props,"PersonalSign","PERSONAL RESEARCH / DR. MORGAN",Vector2(72,366),10)
	text_at(props,"DeskSign","01 / PRIVATE OFFICE",Vector2(72,350),12)
	text_at(props,"ResearchSign","02 / PROSTHETICS RESEARCH",Vector2(960,350),12)
	text_at(props,"TechnicalSign","03 / DIAGNOSTICS",Vector2(1408,350),12)
	text_at(props,"BlueprintSign","LOWER LIMB / PROTOTYPE 01",Vector2(1104,440),8)
	text_at(props,"Wayfinding","RESEARCH >",Vector2(704,436),10)
	var lighting := Node2D.new()
	attach(lighting,level,"Lighting")
	for x in [144,416,736,1056,1392,1712,1936]:
		var lamp := CEILING_FIXTURE.instantiate() as Node2D
		lamp.position = Vector2(x, 254)
		attach(lamp, lighting, "Lamp%d" % x)
	var spawn := Marker2D.new()
	spawn.position = Vector2(256,504)
	attach(spawn,level,"PlayerSpawn")
	var player: CharacterBody2D = load("res://scenes/entities/player/player.tscn").instantiate()
	player.set("story_limited",true)
	player.set("fall_limit_y",768)
	player.position = spawn.position
	attach(player,level,"Player")
	var tutorial := Node.new()
	tutorial.set_script(load("res://scenes/levels/world_1/office/tutorial_controller.gd"))
	attach(tutorial,level,"TutorialController")
	var triggers := Node2D.new()
	attach(triggers,level,"TutorialTriggers")
	area(triggers,"AfterObstacle",Vector2(708,472),Vector2(48,80))
	var door := area(level,"ExitDoor",Vector2(1944,484),Vector2(42,56))
	var door_sprite := sprite_at(door,"Visual",load("res://assets/office/door.svg"),Vector2(0,-12),2)
	door_sprite.modulate = Color("909cac")
	text_at(door,"Status","ACCESS LOCKED",Vector2(-36,-62),9)
	var ui := CanvasLayer.new()
	ui.set_script(load("res://scenes/levels/world_1/office/tutorial_ui.gd"))
	attach(ui,level,"TutorialUI")
	var packed := PackedScene.new()
	assert(packed.pack(level)==OK)
	assert(ResourceSaver.save(packed,"res://scenes/levels/world_1/area_1_lab.tscn")==OK)
	for layer in [walls,ground,decor,front]: print(layer.name, ": ",layer.get_used_cells().size(), " cells")
	level.free()
	quit()
