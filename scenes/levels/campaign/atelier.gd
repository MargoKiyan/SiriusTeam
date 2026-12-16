extends Node2D
## Decorative layer only. All positions are in the original gameplay coordinates.
const WALL := preload("res://assets/art/environment16/atlases/masonry.png")
const ART := {
	"ortho": preload("res://assets/art/environment16/fixtures/ortho.png"),
	"specimens": preload("res://assets/art/environment16/fixtures/specimens.png"),
	"intake": preload("res://assets/art/environment16/fixtures/intake.png"),
	"pulse_display": preload("res://assets/art/environment16/fixtures/pulse_display.png"),
	"weight": preload("res://assets/art/environment16/fixtures/weight.png"),
	"fuses": preload("res://assets/art/environment16/fixtures/fuses.png"),
	"louver": preload("res://assets/art/environment16/fixtures/louver.png"),
	"manifold": preload("res://assets/art/environment16/fixtures/manifold.png"),
	"furnace": preload("res://assets/art/environment16/fixtures/furnace.png"),
	"caution": preload("res://assets/art/environment16/fixtures/caution.png"),
	"freight_plan": preload("res://assets/art/environment16/fixtures/freight_plan.png"),
	"bullion": preload("res://assets/art/environment16/fixtures/bullion.png"),
	"patch": preload("res://assets/art/environment16/fixtures/patch.png"),
	"city_map": preload("res://assets/art/environment16/fixtures/city_map.png"),
	"horn": preload("res://assets/art/environment16/fixtures/horn.png"),
	"mail": preload("res://assets/art/environment16/fixtures/mail.png"),

	"lamp": preload("res://assets/art/environment16/architecture/lamp.png"),
	"bridge": preload("res://assets/art/environment16/campaign/props/bridge.png"),
	"claw": preload("res://assets/art/environment16/campaign/props/claw.png"),
	"drapes": preload("res://assets/art/environment16/campaign/props/drapes.png"),
	"isolator": preload("res://assets/art/environment16/campaign/props/isolator.png"),
	"lever": preload("res://assets/art/environment16/campaign/props/lever.png"),
	"lustre": preload("res://assets/art/environment16/campaign/props/lustre.png"),
	"piston": preload("res://assets/art/environment16/campaign/props/piston.png"),
	"records": preload("res://assets/art/environment16/campaign/props/records.png"),
	"regulator": preload("res://assets/art/environment16/campaign/props/regulator.png"),
	"stacks": preload("res://assets/art/environment16/campaign/props/stacks.png"),
	"throne": preload("res://assets/art/environment16/campaign/props/throne.png"),
	"tower": preload("res://assets/art/environment16/campaign/props/tower.png"),
	"trolley": preload("res://assets/art/environment16/campaign/props/trolley.png"),
	"turbine": preload("res://assets/art/environment16/campaign/props/turbine.png"),
	"winding": preload("res://assets/art/environment16/campaign/props/winding.png"),
	"wireless": preload("res://assets/art/environment16/campaign/props/wireless.png"),
	"amber": preload("res://assets/art/environment16/architecture/amber.png"),
	"freight": preload("res://assets/art/environment16/architecture/freight.png"),
	"girder": preload("res://assets/art/environment16/architecture/girder.png"),
	"glass": preload("res://assets/art/environment16/architecture/glass.png"),
	"guild": preload("res://assets/art/environment16/architecture/guild.png"),
	"oak": preload("res://assets/art/environment16/architecture/oak.png"),
	"pier": preload("res://assets/art/environment16/architecture/pier.png"),
	"twilight": preload("res://assets/art/environment16/architecture/twilight.png"),
	"valve": preload("res://assets/art/environment16/architecture/valve.png"),
	"barrel": preload("res://assets/art/environment16/industrial/barrel.png"),
	"crane": preload("res://assets/art/environment16/industrial/crane.png"),
	"engine": preload("res://assets/art/environment16/industrial/engine.png"),
	"fan": preload("res://assets/art/environment16/industrial/fan.png"),
	"gears": preload("res://assets/art/environment16/industrial/gears.png"),
	"tackle": preload("res://assets/art/environment16/industrial/tackle.png"),
	"winch": preload("res://assets/art/environment16/industrial/winch.png"),
	"apothecary": preload("res://assets/art/environment16/laboratory/apothecary.png"),
	"bench": preload("res://assets/art/environment16/laboratory/bench.png"),
	"boiler": preload("res://assets/art/environment16/laboratory/boiler.png"),
	"chair": preload("res://assets/art/environment16/laboratory/chair.png"),
	"clock": preload("res://assets/art/environment16/laboratory/clock.png"),
	"crate": preload("res://assets/art/environment16/laboratory/crate.png"),
	"desk": preload("res://assets/art/environment16/laboratory/desk.png"),
	"dynamo": preload("res://assets/art/environment16/laboratory/dynamo.png"),
	"library": preload("res://assets/art/environment16/laboratory/library.png"),
	"limb": preload("res://assets/art/environment16/laboratory/limb.png"),
	"locker": preload("res://assets/art/environment16/laboratory/locker.png"),
	"plan": preload("res://assets/art/environment16/laboratory/plan.png"),
	"planter": preload("res://assets/art/environment16/laboratory/planter.png"),
	"retorts": preload("res://assets/art/environment16/laboratory/retorts.png"),
	"rig": preload("res://assets/art/environment16/laboratory/rig.png"),
	"sconce": preload("res://assets/art/environment16/laboratory/sconce.png"),
	"terminal": preload("res://assets/art/environment16/devices/console.png"),
	"dial": preload("res://assets/art/environment16/devices/dial.png"),
	"arch": preload("res://assets/art/environment16/architecture/arch.png"),
	"tank": preload("res://assets/art/environment16/industrial/tank.png"),
	"tools": preload("res://assets/art/environment16/laboratory/tools.png"),
	"vesper": preload("res://assets/art/environment16/sky/vesper.png"),
}

var room
var wall: TileMapLayer
var halo: Texture2D
var shade: Texture2D
var key: String

func _ready() -> void:
	room = get_parent()
	key = room.scene_file_path.get_file().get_basename()
	name = "Environment16"
	texture_filter = TEXTURE_FILTER_NEAREST
	halo = preload("res://assets/art/environment16/motion/halo.png")
	shade = preload("res://assets/art/environment16/motion/shade.png")
	if key == "area_1_lab":
		_lab()
	elif key == "area_2":
		_workshop()
	var instruments := preload("res://scenes/levels/campaign/instruments.gd").new()
	instruments.name = "Instruments"
	add_child(instruments)

func _walls(x0: int, y0: int, cols: int, rows: int, material: int, tint: Color, plinth := -1) -> void:
	wall = TileMapLayer.new()
	wall.name = "Masonry"
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(16,16)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = WALL
	atlas.texture_region_size = tiles.tile_size
	tiles.add_source(atlas,0)
	wall.tile_set = tiles
	atlas.use_texture_padding = true
	rows *= 2
	cols *= 2
	wall.position = Vector2(x0,y0)
	wall.z_index = -50
	wall.modulate = tint
	wall.collision_enabled = false
	add_child(wall)
	for y in rows:
		for x in cols:
			var row := plinth if plinth>=0 and y>=rows-4 else material
			if key == "area_1_lab" and y0 == 320:
				if x < 13: row = 5 if y >= 3 else 14
				elif x >= 37 and x < 49: row = 3 if y < 8 else 14
				elif x >= 49 and y >= 8: row = 3
			if key == "area_2" and y > 16 and (x in range(17,21) or x in range(39,44) or x>57):
				row = 3 if y%4 else 7
			var variant := ((x*37 + y*13 + x*y)%9)
			var col := 20 if variant==1 else 21 if variant==4 else 0
			if y==0: col=1
			if y==rows-1: col=4
			if not atlas.has_tile(Vector2i(col,row)):
				atlas.create_tile(Vector2i(col,row))
			wall.set_cell(Vector2i(x,y),0,Vector2i(col,row))

func _sprite(s: Sprite2D, id: String, x: float, y: float, depth: int, tint: Color) -> Sprite2D:
	s.region_enabled = false
	s.texture = ART[id]
	s.centered = true
	s.offset = Vector2(0,-s.texture.get_height()*0.5)
	s.global_position = Vector2(x,y).round()
	s.scale = Vector2.ONE
	s.modulate = tint
	s.z_index = depth
	s.z_as_relative = false
	s.texture_filter = TEXTURE_FILTER_NEAREST
	return s

func _put(id: String,x: float,y: float,depth := -16,tint := Color.WHITE) -> Sprite2D:
	var s := Sprite2D.new()
	add_child(s)
	return _sprite(s,id,x,y,depth,tint)

func _pool(x: float,y: float,width: float,height: float,dark := false,depth := -8) -> void:
	var s := Sprite2D.new()
	s.texture = shade if dark else halo
	s.position = Vector2(x,y)
	s.z_index = depth
	s.scale = Vector2(width,height)/64.0
	s.texture_filter = TEXTURE_FILTER_LINEAR
	add_child(s)

func _prop(id: String,x: float,y: float) -> void:
	var span: float = ART[id].get_width()
	_pool(x,y-2,span*1.35,10,true,-13)
	_put(id,x,y,-10)

func _lamp(x: float,y: float) -> void:
	_pool(x+3,y-10,104,121,false,-21)
	_put("sconce",x,y,-18)

# Draw full texels, clipping the last course to the physical deck footprint.
func _course(row: int, at: Vector2, width: int, depth: int, tint := Color.WHITE, height := 16) -> void:
	var band := Node2D.new()
	band.position = at.round()
	band.z_index = depth
	band.modulate = tint
	band.draw.connect(func():
		for x in range(0,width,16):
			var span := Vector2(mini(16,width-x),height)
			var u := 16*20 if row == 8 and x % 160 != 64 else 0
			band.draw_texture_rect_region(WALL,Rect2(Vector2(x,0),span),Rect2(Vector2(u,16*row),span)))
	add_child(band)

func _deck(body: Node2D) -> void:
	body.hide()
	var size := Vector2i(body.get("size"))
	for y in range(0,size.y,16):
		var row := 13 if y == 0 else 6 if y == 16 or size.x == 16 else 7
		match body.name:
			&"EntryDeck": row = 12 if y == 0 else 3
			&"CoilDeck": row = 13 if y == 0 else 7 if y == 16 else 8
			&"ReceivingDeck": row = 14 if y == 0 else 6
			&"ServiceGallery", &"TestPerch": row = 12
		_course(row,body.position+Vector2(0,y),size.x,-2,Color.WHITE,mini(16,size.y-y))

func _column(id: String,x: float,base: float,segments: int) -> void:
	for i in range(segments*2):
		var s := _put(id,x,base-i*16,-31,Color("85899e"))
		s.region_enabled = true
		var cell := 3 if i==0 else 0 if i==segments*2-1 else 1
		s.region_rect = Rect2(0,cell*16,32,16)
		s.offset.y = -8

func _lab() -> void:
	# The original tilemap remains the source of the office collisions.
	room.get_node("Environment").hide()
	room.get_node("Lighting").hide()
	for child in room.get_node("Props").get_children():
		if not child is Area2D: child.hide()
	room.get_node("BackgroundParallax/BackgroundSprite").texture = ART.vesper
	room._fit_background()
	_walls(-16,320,34,6,0,Color("81859f"),5)
	_course(10,Vector2(-16,335),1088,-29)
	_course(14,Vector2(-16,450),1088,-39,Color("9e989d"))
	var window_wall := wall
	_walls(-16,512,34,4,0,Color("545577"))
	_course(12,Vector2(-16,512),1088,-2)
	_course(14,Vector2(0,512),384,-1)
	_course(5,Vector2(0,528),384,-3)
	_course(10,Vector2(384,528),384,-3,Color("898598"))
	_course(13,Vector2(768,512),256,-1)
	_course(6,Vector2(768,528),256,-3)
	for x in [193,385,775]: _column("pier",x,512,5)
	for x in [17,19,21]:
		for y in [5,6]:
			window_wall.erase_cell(Vector2i(x,y))
	for x in [264,296,328,481,923]:
		_put("twilight" if x<375 else "amber",x,448 if x<375 else 466,-37,Color("ccd0ea"))
		if x>375: _pool(x,426,93,135,false,-42)
	_course(10,Vector2(248,448),96,-36,Color("ad9b89"),6)
	_put("arch",296,449,-38)
	for x in [109,356,580,811,961]: _lamp(x,429)
	for item in [["chair",88,512],["clock",154,432],["apothecary",539,512],["locker",601,512],["tank",814,512],["planter",337,512],["dynamo",886,512],["limb",722,512]]:
		_prop(item[0],item[1],item[2])
	_put("tools",655,448)
	_put("dial",604,412,-20)
	_put("specimens",432,444,-28,Color("b8adac"))

	_put("library",48,512,-15,Color("b8adac"))
	_prop("retorts",451,512)
	_put("crate",410,512,-1)
	_pool(168,482,78,56,false,-12)
	_pool(678,476,80,74,false,-12)
	for row in [["Desk","desk",146,512],["Computer","terminal",299,512],["Workbench","bench",663,512],["ProsthesisBlueprint","plan",720,466]]:
		_sprite(room.get_node("Props/"+row[0]+"/Visual"),row[1],row[2],row[3],-9,Color.WHITE)
	_sprite(room.get_node("ExitDoor/Visual"),"oak",990,512,-10,Color.WHITE)
	room.get_node("ExitDoor/Status").position.y = -59

func _workshop() -> void:
	room.get_node("Surroundings").hide()
	room.get_node("Scenery").hide()
	for body in room.get_node("Architecture").get_children():
		_deck(body)
		if body.size.y > 20 and body.size.x>80:
			for anchor in [body.position.x+22,body.position.x+body.size.x-22]:
				_column("girder",anchor,body.position.y+143,4)
		elif body.name in ["ServiceGallery","ClearanceHood","TestPerch"]:
			_suspend(body.position+Vector2(body.size.x*0.5,0),-125)
	_walls(-32,-224,34,16,1,Color("666683"),3)
	for y in [-121,36,207]:
		_course(6,Vector2(-32,y),1088,-29,Color("787786"))
	for x in [13,263,419,639,855,1014]:
		_column("girder",x,226,14)
	for x in [43,239,389,560,757,921]:
		_lamp(x,83)
	for x in [76,113,331,685,724]:
		_put("glass",x,88,-37,Color("8990b5"))
	_course(8,Vector2(0,8),1024,-26,Color("af9b91"))
	_put("tools",194,82,-19)
	_put("caution",292,83,-23,Color("aea0ac"))
	_prop("locker",36,160)
	_pool(106,128,100,92,false,-14)
	_sprite(room.get_node("Workbench/Panel"),"bench",106,160,-9,Color.WHITE)
	room.get_node("Workbench/Status").position.y = -73
	_prop("limb",69,160)
	_prop("rig",382,143)
	_prop("boiler",511,143)
	_prop("barrel",1002,133)
	_put("manifold",599,96,-20,Color("bbaab3"))
	_put("dial",813,90,-20,Color("858599"))
	_put("louver",888,94,-20,Color("9997aa"))
	_prop("crate",934,133)
	_sprite(room.get_node("ExitDoor/Visual"),"freight",970,133,-11,Color.WHITE)
	room.get_node("ExitDoor/Status").position.y = -68

func _suspend(at: Vector2, ceiling: float) -> void:
	var y := at.y
	while y>ceiling:
		var s := _put("tackle",at.x,y,-22,Color("9396ad"))
		s.region_enabled = true
		s.region_rect = Rect2(29,22,6,26)
		s.offset.y = -13
		y -= 26
