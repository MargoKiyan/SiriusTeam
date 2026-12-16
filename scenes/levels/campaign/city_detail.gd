extends "res://scenes/levels/campaign/atelier.gd"

# Individual elevations in room coordinates. Furniture uses the actual deck top.
# Wall fixtures have their own clear bays, independent of platform count.
const ELEVATIONS := {
	"calibration":[["bench",92,156],["ortho",90,100],["tools",242,50],["pulse_display",419,62],["glass",536,35],["fuses",626,20],["locker",765,148],["louver",789,60]],
	"load_frame":[["valve",35,153],["rig",87,153],["freight_plan",192,74],["weight",430,36],["intake",526,15],["caution",579,29],["barrel",709,135],["manifold",713,52]],
	"test_bay":[["locker",96,146],["tools",95,70],["pulse_display",249,65],["intake",365,47],["horn",531,49],["terminal",622,140],["patch",636,53]],
	"area_3":[["valve",35,160],["dial",61,53],["fuses",251,58],["manifold",365,9],["glass",556,-15],["intake",687,13],["valve",878,86],["louver",950,-22]],
	"lift_well":[["winch",82,205],["freight_plan",90,101],["weight",285,24],["dial",438,-5],["intake",542,-62],["valve",693,-76]],
	"counterweight":[["weight",75,123],["barrel",104,204],["manifold",254,36],["caution",421,9],["louver",571,-68],["locker",696,-15],["dial",710,-92]],
	"bus_bars":[["dynamo",104,146],["patch",91,74],["intake",281,58],["fuses",431,40],["manifold",701,23],["glass",954,-15],["locker",1062,88],["horn",1082,-8]],
	"windbreak":[["lamp",81,150],["crate",422,120],["tower",687,153]],
	"west_truss":[["winch",105,156],["barrel",563,131],["lamp",646,90]],
	"skybridge":[["lamp",102,132],["crate",326,113],["stacks",690,117]],
	"gale_deck":[["tower",87,150],["barrel",519,111],["crate",882,118],["lamp",974,96]],
	"sorting_floor":[["crate",82,160],["barrel",109,160],["freight_plan",109,87],["glass",288,48],["glass",330,48],["bullion",520,26],["locker",719,106],["horn",729,35]],
	"switchyard":[["boiler",81,154],["dial",72,61],["patch",294,21],["louver",508,22],["fuses",660,47],["crate",851,104],["caution",869,37]],
	"press_line":[["engine",90,161],["tools",82,72],["intake",312,54],["manifold",445,66],["louver",650,65],["barrel",780,108]],
	"rolling_mill":[["valve",99,150],["louver",93,61],["caution",314,52],["bullion",437,35],["furnace",569,15],["glass",716,39],["crate",770,95],["dial",791,32]],
	"signal_vault":[["horn",55,59],["terminal",109,155],["records",282,128],["patch",227,48],["amber",460,85],["desk",647,104],["city_map",658,43]],
	"watch_room":[["desk",90,147],["regulator",89,84],["amber",166,78],["mail",266,65],["records",353,132]],
	"return_loop":[["clock",72,72],["desk",108,158],["amber",189,75],["patch",302,-4],["city_map",493,94],["amber",586,69],["terminal",669,90],["horn",693,27]],
	"crown_channel":[["planter",100,154],["amber",88,78],["fuses",205,38],["clock",302,-17],["patch",449,44],["amber",631,-22],["crate",740,13]],
	"uplink":[["desk",89,154],["city_map",95,88],["amber",245,52],["horn",436,57],["clock",628,21],["records",859,132],["patch",864,40],["amber",1043,31]]
}

# Sconces on masonry only. Exterior lighting is freestanding.
const SCONCES := {
	"calibration":[[46,87],[306,23],[690,70]],
	"load_frame":[[56,56],[324,-23],[638,23]],
	"test_bay":[[51,81],[154,73],[474,39]],
	"area_3":[[155,85],[313,54],[515,-44],[839,25]],
	"lift_well":[[42,133],[223,32],[359,-16],[632,-137]],
	"counterweight":[[121,118],[362,5],[651,-67]],
	"bus_bars":[[143,75],[337,55],[772,25],[1022,-29]],
	"sorting_floor":[[57,86],[183,66],[423,31],[687,32]],
	"switchyard":[[127,75],[350,35],[562,57],[791,31]],
	"press_line":[[38,89],[160,71],[584,67],[749,32]],
	"rolling_mill":[[49,79],[158,79],[484,70],[670,35]],
	"signal_vault":[[176,58],[330,54],[561,47]],
	"watch_room":[[44,77],[130,77],[316,54],[392,54]],
	"return_loop":[[119,73],[345,-8],[403,74],[542,72],[639,18]],
	"crown_channel":[[47,72],[132,72],[343,-30],[559,6]],
	"uplink":[[53,81],[139,81],[317,35],[785,52],[960,61]]
}

var falling: Array[Node2D] = []
var house := false
var shaft := false
var district := 0
var lever: Sprite2D
var sender: Sprite2D
var beacon: Sprite2D
var light: Sprite2D

func _ready() -> void:
	room = get_parent()
	key = room.scene_file_path.get_file().get_basename()
	name = "Environment16"
	texture_filter = TEXTURE_FILTER_NEAREST
	halo = preload("res://assets/art/environment16/motion/haze.png")
	shade = preload("res://assets/art/environment16/motion/shade.png")
	house = "encounter" in room
	shaft = key == "area_3"
	if house:
		_hall()
	else:
		district = 1 if shaft else room.theme_id
		_sector()
	for child in room.get_children():
		if child.is_in_group("grapple_anchor"):
			_suspend(child.position-Vector2(0,6),-27 if house else -280)
		if child.is_in_group("route_lift") or child.name == &"RailLift":
			var start: Vector2 = child.position+Vector2(child.lamp_center,4)
			var guide := Line2D.new()
			guide.points = PackedVector2Array([start,start+child.travel])
			guide.width = 3
			guide.texture = preload("res://assets/art/environment16/motion/braid.png")
			guide.texture_repeat = TEXTURE_REPEAT_ENABLED
			guide.texture_mode = Line2D.LINE_TEXTURE_TILE
			guide.modulate = Color("90859b")
			guide.z_index = -32
			add_child(guide)
	var devices := preload("res://scenes/levels/campaign/instruments.gd").new()
	devices.name = "Instruments"
	add_child(devices)

func _sector() -> void:
	var bounds: Rect2 = Rect2(0,-180,1056,448) if shaft else room.bounds
	var width := ceili(bounds.size.x)
	var top := floori(bounds.position.y)
	var bottom := ceili(bounds.end.y)
	var floors: Array = []
	if shaft:
		room.get_node("Surroundings").hide()
		room.get_node("Scenery").hide()
		for body in room.get_node("Architecture").get_children():
			if body.size.x > 60 and not body.hazard_surface:
				floors.append(Rect2(body.position,body.size))
		var door: Sprite2D = room.get_node("ExitDoor/Visual")
		door.texture = preload("res://assets/art/environment16/devices/freight_open.png")
		door.hframes = 4
		door.position = Vector2(0,-32)
		door.scale = Vector2.ONE
		door.z_index = -5
		room.get_node("ExitDoor/Status").hide()
	else:
		floors = room.decks
		if room.switch_at.is_finite(): lever = _put("lever",room.switch_at.x+15 if key=="sorting_floor" else room.switch_at.x,room.switch_at.y,-4)
		if room.relay_at.is_finite():
			sender = _put("wireless",room.relay_at.x,room.relay_at.y,-4)
			beacon = _put("winding",room.relay_at.x,room.relay_at.y-32,-8)
		for point in room.chargers:
			_suspend(point-Vector2(0,10),top)
			var charge := _put("winding",point.x,point.y+12,-4)
			var loop := charge.create_tween().set_loops()
			loop.tween_property(charge,"modulate",Color("72e7cb"),0.45)
			loop.tween_property(charge,"modulate",Color.WHITE,0.45)
	# Mount the status lens on the lintel, including outdoor exits with no wall.
	light = Sprite2D.new()
	light.texture = preload("res://assets/art/environment16/devices/relay.png")
	light.region_enabled = true
	light.region_rect = Rect2(3,0,7,7)
	light.position = room.door.position - Vector2(0,47 if shaft else 31)
	light.z_index = -4
	add_child(light)
	if district != 2:
		var tint: Color = [Color("787994"),Color("535d7a"),Color.WHITE,Color("74576a"),Color("68627d")][district]
		_walls(-32,top-32,ceili(width/32.0)+2,ceili(bounds.size.y/32.0)+3,[0,3,1,1,0][district],tint,5)
		# Keep mouldings away from the interactable strip at deck height.
		for y in [top+26,bottom-64]:
			_course([10,8,6,6,10][district],Vector2(0,y),width,-40,Color("867c88"))
		if district == 1:
			_course(8,Vector2(0,top+99),width,-42,Color("696777"),8)
		var previous := 12
		for x in range(176,width-76,192):
			for shift in [0,24,-24,48,-48,72,-72]:
				var axis: int = x+shift
				if axis-previous < 108 or width-axis < 75: continue
				if not _clear_post(axis,floors): continue
				previous = axis
				_column("pier" if district==4 else "girder",axis,bottom,ceili(bounds.size.y/32.0))
				break
		_column("pier" if district==4 else "girder",12,bottom,ceili(bounds.size.y/32.0))
	for deck: Rect2 in floors:
		if deck.size.x < 38 or deck.size.y < 16: continue
		var support := "pier" if district in [2,4] else "girder"
		var count := ceili((bottom-deck.end.y)/32.0)
		var base := deck.end.y+32*count-2
		if count < 1: continue
		var center := deck.get_center().x
		var spacing := deck.size.x*0.5-18
		if deck.size.x < 85:
			_column(support,center,base,count)
		else:
			for side in [-1,1]:
				_column(support,center+side*spacing,base,count)
		if district == 2 and deck.size.x>=120:
			_put("bridge",center,deck.end.y+61,-30,Color("91859c"))
	for item in ELEVATIONS[key]:
		var id: String = item[0]
		var x: int = item[1]
		var y: int = item[2]
		if id == "lamp": _pool(x,y-49,112,111,false,-23)
		_put(id,x,y,-24,Color.WHITE if id=="lamp" else Color("9e99ad"))
	for point in SCONCES.get(key,[]):
		_lamp(point[0],point[1])
	if not shaft:
		for hood in room.overhangs: _suspend(hood.get_center(),top)
		for press in room.presses:
			var mount := Vector2(press.x+press.z/2,press.y-110)
			_suspend(mount,top)
			var vent := preload("res://scenes/objects/trials/duct_exhaust.gd").new()
			vent.position = mount + Vector2(9,-16)
			vent.z_index = -7
			add_child(vent)

func _clear_post(x: int, floors: Array) -> bool:
	# Leave room for the load-bearing uprights below each platform.
	for deck: Rect2 in floors:
		if deck.size.y > 80 and absf(x-deck.get_center().x) < 28: return false
		if deck.size.x < 38 or deck.size.y < 16: continue
		var spacing := 0.0 if deck.size.x < 85 else deck.size.x*0.5-18
		if absf(absf(x-deck.get_center().x)-spacing) < 24: return false
	for item in ELEVATIONS[key]:
		if absf(x-item[1]) < ART[item[0]].get_width()*0.5+12: return false
	for point in SCONCES.get(key,[]):
		if absf(x-point[0]) < 22: return false
	if absf(x-room.door.position.x) < 52: return false
	if not shaft:
		for point in room.checkpoints + room.anchors + room.chargers:
			if absf(x-point.x)<22: return false
		for zone in room.pulses:
			if x>zone.x-12 and x<zone.x+zone.z+12: return false
		for press in room.presses:
			if x>press.x-12 and x<press.x+press.z+12: return false
	return true

func _hall() -> void:
	_walls(-304,-224,33,20,5 if key=="archive" else 0,Color("635971"))
	_course(10,Vector2(-304,-25),1056,-28)
	_course(14,Vector2(-304,152),1056,-3)
	_course(10,Vector2(-304,168),1056,-4)
	for x in [9,96,324,411]:
		_column("pier",x,152,5)
	for x in [126,294]:
		_lamp(x,89)
	if key != "archive":
		for x in [162,258]:
			_put("amber",x,72,-36,Color("ceacc0"))
	match key:
		"archive":
			_put("library",48,152,-20,Color("998797"))
			_put("clock",48,76,-26)
			_put("records",155,152,-20,Color("a0919b"))
			_put("mail",265,105,-26,Color("a0919b"))
			_put("ortho",372,70,-26,Color("a0919b"))
		"study":
			for x in [48,372]:
				_put("drapes",x,152,-26,Color("ab869a"))
			for x in [153,267]: _put("planter",x,152,-20)
		"vestibule":
			_put("city_map",49,86,-30,Color("ac90a2"))
			_put("planter",47,152,-20)
			_put("clock",374,70,-19)
	_put("lustre",210,43,-20)
	_pool(210,24,170,140,false,-23)
	_put({"archive":"desk","study":"throne","vestibule":"regulator"}[key],210,152,-15)
	if key == "study":
		room.door.hide()
		# Keep the walk line and the combatants anchored during demolition.
		for section in get_children():
			if section is Node2D and section.z_index <= -18 and section != wall:
				section.set_meta("rest_y",section.position.y)
				falling.append(section)

func _process(_delta: float) -> void:
	if house:
		if room.collapse > 0.0:
			for section in falling:
				section.position.y = float(section.get_meta("rest_y")) + roundf(room.collapse)
		return
	var ready_now: bool = room._exit_ready() if shaft else room._is_gate_open()
	light.region_rect = Rect2(51 if ready_now else 19,0,7,7)
	if shaft:
		room.get_node("ExitDoor/Visual").frame = 3 if ready_now else 0
	if lever:
		lever.flip_h = room.isolated
		lever.modulate = Color("87ecce") if room.isolated else Color.WHITE
	if sender:
		sender.modulate = Color("8affe4") if room.relay_online else Color.WHITE
		beacon.modulate = Color.WHITE if room.relay_online else Color("625372")
