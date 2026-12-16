extends Node2D

var room: Node2D
var beacon_phase := 0.0

func _process(delta: float) -> void:
	if room.signal_tower and room.relay_online:
		beacon_phase = fposmod(beacon_phase + delta, 1.5)
		queue_redraw()

func _draw() -> void:
	var rect: Rect2 = room.bounds
	var top := rect.position.y
	var bottom := rect.end.y
	var width := rect.size.x
	var palette: Array = [
		[Color("211e22"), Color("33282a"), Color("594036"), Color("b38862")],
		[Color("0e2228"), Color("1b3438"), Color("385956"), Color("88a898")],
		[Color("172a36"), Color("233e46"), Color("4e6970"), Color("cca67b")],
		[Color("211d20"), Color("3b302d"), Color("6d4c39"), Color("d9a16e")],
		[Color("191c2b"), Color("262738"), Color("4f4d60"), Color("baac87")],
	][room.theme_id]
	var dark: Color = palette[0]
	var wall: Color = palette[1]
	var frame: Color = palette[2]
	var light: Color = palette[3]
	if room.set_dressing == null:
		draw_rect(rect.grow(280), dark)
		match room.theme_id:
			0:
				_draw_workshop_shell(width, top, bottom, dark, wall, frame)
				if room.guarded_drones:
					_draw_observation_bays(top, bottom, dark, frame)
				else:
					_draw_plant(bottom, wall, frame, light)
			1:
				_draw_well(width, top, bottom, wall, frame, light)
			2:
				_draw_horizon(width, top, bottom, wall, frame, light)
			3:
				_draw_foundry(width, top, bottom, dark, wall, frame)
			4:
				_draw_relay_hall(width, top, bottom, dark, wall, frame)
		_draw_deck_mounts(frame, light, top)

	for hood in room.overhangs:
		for x in [hood.position.x + 10, hood.end.x - 14]:
			draw_rect(Rect2(x, top, 4, hood.position.y - top), frame.darkened(0.19))
			draw_rect(Rect2(x - 3, hood.position.y - 8, 10, 8), frame)

	if not room.dressed_anchor_mounts:
		_draw_anchor_mounts(frame)
	for charger in room.chargers:
		draw_rect(Rect2(charger - Vector2(8, 8), Vector2(16, 16)), dark)
		draw_rect(Rect2(charger - Vector2(7, 7), Vector2(14, 14)), Color("9ccfaf"), false, 1.0)
		_poly([charger + Vector2(1, -5), charger + Vector2(-4, 1), charger + Vector2(0, 1),
			charger + Vector2(-1, 5), charger + Vector2(5, -1), charger + Vector2(1, -1)], Color("dbf2b4"))
	for lift in room.lifts:
		draw_line(Vector2(lift.x + 28, lift.y + 8), Vector2(lift.z + 28, lift.w + 8), frame, 3.0)
	if room.switch_at.is_finite():
		var point: Vector2 = room.switch_at - Vector2(0, 19)
		draw_rect(Rect2(point - Vector2(9, 8), Vector2(18, 25)), frame)
		draw_rect(Rect2(point - Vector2(6, 5), Vector2(12, 6)), Color("a4cbac") if room.isolated else Color("d9be7c"))
	if room.signal_tower:
		_draw_transmitter(room.relay_at if room.relay_at.is_finite() else room.door_at - Vector2(38, 0))

func _draw_workshop_shell(width: float, top: float, bottom: float, dark: Color, wall: Color, frame: Color) -> void:
	draw_rect(Rect2(-28, top + 27, width + 56, bottom - top - 35), wall)
	draw_rect(Rect2(0, top + 49, width, 14), dark)
	draw_rect(Rect2(0, top + 48, width, 3), frame)
	for x in range(25, int(width), 184):
		draw_rect(Rect2(x, top + 42, 18, bottom - top + 10), dark)
		draw_rect(Rect2(x + 3, top + 42, 4, bottom - top + 10), frame)
		for y in range(int(top) + 60, int(bottom), 101):
			draw_rect(Rect2(x - 4, y, 24, 6), frame.darkened(0.12))
			draw_rect(Rect2(x + 10, y + 1, 3, 2), frame.lightened(0.24))
		draw_rect(Rect2(x + 57, top + 84, 61, 34), dark)
		for y in range(89, 114, 5):
			draw_rect(Rect2(x + 63, top + y, 49, 2), frame.darkened(0.27))

func _draw_deck_mounts(frame: Color, light: Color, top: float) -> void:
	for deck: Rect2 in room.decks:
		if deck.size.x < 33:
			continue
		var sill := Vector2(deck.get_center().x, deck.end.y)
		var depth := minf(deck.size.x * 0.42, 45)
		draw_line(sill - Vector2(depth, 0), sill + Vector2(0, 40), frame.darkened(0.23), 4.0)
		draw_line(sill + Vector2(depth, 0), sill + Vector2(0, 40), frame.darkened(0.23), 4.0)
		draw_rect(Rect2(sill - Vector2(4, 0), Vector2(8, 75)), frame.darkened(0.16))
		if room.theme_id != 0 or deck.size.x < 62:
			continue
		var lamp := Vector2(deck.position.x + deck.size.x * 0.40, maxf(top + 69.0, deck.position.y - 76))
		draw_rect(Rect2(lamp.x - 1.0, top + 50.0, 2, lamp.y - top - 50.0), frame.darkened(0.13))
		draw_rect(Rect2(lamp - Vector2(17, 0), Vector2(34, 5)), frame)
		draw_rect(Rect2(lamp + Vector2(-11, 3), Vector2(23, 2)), light)
		_poly([lamp + Vector2(-12, 5), lamp + Vector2(12, 5), lamp + Vector2(55, 74), lamp + Vector2(-48, 74)],
			Color(1.0, 0.70, 0.42, 0.045))

func _draw_anchor_mounts(frame: Color) -> void:
	for hook: Vector2 in room.anchors:
		var collar := hook - Vector2(0, 55)
		var rail_y: float = minf(collar.y - 4.0, room.bounds.position.y + (72.0 if room.theme_id == 2 else 27.0))
		draw_rect(Rect2(collar.x - 2.0, rail_y, 4.0, collar.y - rail_y), frame.darkened(0.16))
		draw_rect(Rect2(collar - Vector2(15, 4), Vector2(30, 6)), frame.darkened(0.16))
		draw_line(collar + Vector2(-12, 0), hook + Vector2(0, -11), frame, 2.0)
		draw_line(collar + Vector2(12, 0), hook + Vector2(0, -11), frame, 2.0)
		draw_rect(Rect2(hook - Vector2(4, 16), Vector2(8, 5)), frame.lightened(0.18))

func _draw_foundry(width: float, top: float, bottom: float, dark: Color, wall: Color, frame: Color) -> void:
	draw_rect(Rect2(0, top + 34, width, bottom - top), wall.darkened(0.12))
	draw_rect(Rect2(0, top + 61, width, 27), dark)
	draw_rect(Rect2(0, top + 64, width, 3), frame)
	for x in range(17, int(width), 128):
		var y := top + 91
		var plate := Vector2(x, y)
		_poly([plate, plate + Vector2(72, 0), plate + Vector2(94, 29),
			plate + Vector2(94, 83), plate + Vector2(0, 83)], dark)
		draw_rect(Rect2(x + 5, y + 11, 60, 4), frame.darkened(0.21))
		for k in range(13, 63, 12):
			draw_rect(Rect2(x + k, y + 11, 4, 4), frame)
		draw_rect(Rect2(x + 91, y + 29, 4, bottom - y), frame.darkened(0.30))
		draw_rect(Rect2(x + 4, y + 82, 81, 3), frame.darkened(0.32))
	for press: Vector4 in room.presses:
		var neck := Vector2(press.x + press.z * 0.5, press.y - 121)
		draw_line(neck, Vector2(neck.x, top + 70), dark, 14.0)
		draw_line(neck - Vector2(3, 0), Vector2(neck.x - 3, top + 70), frame, 3.0)
		var base := Vector2(press.x - 7, press.y + 1)
		draw_rect(Rect2(base, Vector2(press.z + 14, 23)), Color("413329"))
		draw_rect(Rect2(base + Vector2(3, 18), Vector2(press.z + 8, 2)), frame)

func _draw_relay_hall(width: float, top: float, bottom: float, dark: Color, wall: Color, frame: Color) -> void:
	draw_rect(Rect2(0, top + 26, width, bottom - top), wall)
	for x in range(13, int(width), 118):
		var crown := Vector2(x + 43, top + 77 + (x % 3) * 9)
		var foot := Vector2(x, bottom)
		_poly([foot, Vector2(x, crown.y + 32), crown, crown + Vector2(43, 32),
			foot + Vector2(86, 0)], dark)
		draw_polyline(PackedVector2Array([foot + Vector2(7, 0), Vector2(x + 7, crown.y + 38),
			crown + Vector2(0, 9), crown + Vector2(36, 38), foot + Vector2(79, 0)]), frame.darkened(0.18), 3.0)
		draw_rect(Rect2(crown + Vector2(-4, 13), Vector2(8, 20)), frame.darkened(0.15))
		draw_rect(Rect2(crown + Vector2(-2, 17), Vector2(4, 7)), Color("8d806f"))
	for x in range(9, int(width), 91):
		draw_rect(Rect2(x, bottom - 116, 53, 4), frame.darkened(0.31))

func _draw_observation_bays(top: float, bottom: float, dark: Color, frame: Color) -> void:
	for lane in room.drones:
		var sill := Vector2(lane.x - lane.z - 12, lane.y - 59)
		var width: float = lane.z + lane.w + 24
		draw_rect(Rect2(sill - Vector2(1, 53), Vector2(width + 2, 58)), dark)
		draw_rect(Rect2(sill - Vector2(0, 50), Vector2(width, 50)), frame)
		draw_rect(Rect2(sill + Vector2(4, -46), Vector2(width - 8, 43)), Color("2a3435"))
		draw_rect(Rect2(sill + Vector2(width * 0.53, -46), Vector2(3, 43)), frame.darkened(0.2))
		draw_line(sill + Vector2(14, -16), sill + Vector2(56, -38), Color("3b4542"), 2.0)
		draw_rect(Rect2(sill - Vector2(5, 1), Vector2(width + 10, 5)), frame.lightened(0.13))
		for x in [sill.x + 10, sill.x + width - 13]:
			draw_rect(Rect2(x, top, 4, sill.y - top - 53), frame.darkened(0.20))
			draw_rect(Rect2(x, sill.y + 4, 3, bottom - sill.y - 4), frame.darkened(0.3))
		var bumper := Vector2(lane.x - lane.z, lane.y - 9)
		draw_rect(Rect2(bumper, Vector2(lane.z + lane.w, 4)), Color("6d5142"))
		for x in range(4, int(lane.z + lane.w), 16):
			draw_rect(Rect2(bumper + Vector2(x, 1), Vector2(6, 2)), Color("9a7150"))

func _draw_horizon(width: float, top: float, bottom: float, wall: Color, frame: Color, light: Color) -> void:
	draw_rect(Rect2(-280, top + 43, width + 560, bottom - top + 215), Color("2a3e4c"))
	draw_rect(Rect2(-280, top + 123, width + 560, bottom - top + 145), Color("3c4c55"))
	draw_rect(Rect2(-280, top + 210, width + 560, bottom - top + 78), Color("465159"))
	_poly([Vector2(-270, 175), Vector2(-47, 129), Vector2(69, 154), Vector2(209, 61),
		Vector2(328, 121), Vector2(460, 89), Vector2(622, 143), Vector2(779, 75),
		Vector2(width + 267, 132), Vector2(width + 267, bottom + 280), Vector2(-270, bottom + 280)], Color("334852"))
	_poly([Vector2(-260, bottom - 36), Vector2(12, bottom - 130), Vector2(158, bottom - 85),
		Vector2(365, bottom - 171), Vector2(width + 256, bottom - 53),
		Vector2(width + 256, bottom + 280), Vector2(-260, bottom + 280)], wall.darkened(0.22))
	draw_rect(Rect2(-180, top + 93, 430, 17), Color("2e424c"))
	draw_rect(Rect2(192, top + 122, width * 0.65, 8), Color("2c414c"))
	draw_rect(Rect2(width * 0.68, top + 160, 270, 13), Color("293d47"))
	var moon := Vector2(width * 0.74, top + 112)
	draw_circle(moon, 23, Color("a29a83"))
	draw_rect(Rect2(moon.x - 29, moon.y + 5, 82, 5), Color("2d414a"))
	draw_rect(Rect2(moon.x - 29, moon.y + 15, 111, 3), Color("2d414a"))
	for x in range(-65, int(width) + 190, 114):
		var y := bottom - 166 - (int(absf(x)) % 68)
		draw_rect(Rect2(x, y + 22, 41, bottom - y), Color("1e323a"))
		draw_rect(Rect2(x + 8, y, 24, 26), Color("203741"))
		draw_rect(Rect2(x + 12, y - 12, 3, 14), Color("29424a"))
		for iy in [26, 37, 71]:
			draw_rect(Rect2(x + 8, y + iy, 3, 2), Color("6e6650"))
			draw_rect(Rect2(x + 24, y + iy + 6, 4, 2), Color("38515a"))
	for x in range(-50, int(width) + 180, 107):
		var y := bottom - 75 - (int(absf(x)) % 57)
		draw_rect(Rect2(x, y, 27, bottom - y + 16), Color("20353d"))
		draw_line(Vector2(x + 6, y), Vector2(x + 6, y - 35), frame.darkened(0.33), 1.0)
		draw_rect(Rect2(x + 17, y + 5, 3, 2), light.darkened(0.40))
	for x in range(-20, int(width) + 40, 112):
		draw_line(Vector2(x, top + 85), Vector2(x, bottom), frame.darkened(0.40), 5.0)
		draw_line(Vector2(x, bottom - 10), Vector2(x + 90, bottom - 131), frame.darkened(0.43), 3.0)
	for x in range(35, int(width) - 45, 113):
		draw_line(Vector2(x, top + 36), Vector2(x + 66, top + 71), Color("273842"), 3.0)
	draw_line(Vector2(0, top + 37), Vector2(width, top + 37), Color("273842"), 4.0)
	draw_line(Vector2(0, top + 72), Vector2(width, top + 72), Color("273842"), 3.0)

func _draw_plant(bottom: float, wall: Color, frame: Color, light: Color) -> void:
	# Shafts, cylinders and cable trunks follow the actual machinery in each room.
	var stations: Array[Vector2] = []
	for spec in room.pulses:
		stations.append(Vector2(spec.x + spec.z * 0.5, spec.y))
	for spec in room.drones:
		stations.append(Vector2(spec.x, spec.y + 11.0))
	if stations.is_empty():
		for deck in room.decks:
			if deck.size.x >= 140 and deck.size.y < 80:
				stations.append(Vector2(deck.get_center().x, deck.position.y))
	for station in stations:
		var cap := station - Vector2(48, 138)
		draw_rect(Rect2(cap, Vector2(95, 104)), wall.darkened(0.36))
		_poly([cap, cap + Vector2(89, 0), cap + Vector2(98, 10), cap + Vector2(-7, 10)], frame)
		for x in [12.0, 44.0, 71.0]:
			var pipe := cap + Vector2(x, 14)
			draw_rect(Rect2(pipe, Vector2(13, 75)), frame.darkened(0.12))
			draw_rect(Rect2(pipe + Vector2(2, 0), Vector2(2, 74)), frame.lightened(0.15))
			for y in [13.0, 47.0]:
				draw_rect(Rect2(pipe + Vector2(-3, y), Vector2(18, 4)), frame)
		draw_rect(Rect2(cap + Vector2(10, 91), Vector2(74, 4)), frame)
		draw_rect(Rect2(cap + Vector2(13, 96), Vector2(27, 1)), light.darkened(0.46))
		draw_line(station + Vector2(-54, -21), Vector2(station.x - 54, bottom), frame.darkened(0.25), 3.0)
func _draw_well(width: float, top: float, bottom: float, wall: Color, frame: Color, light: Color) -> void:
	for x in range(-14, int(width) + 65, 121):
		var high := top + 26 + (x % 3) * 8
		draw_rect(Rect2(x, high, 97, bottom - high + 67), wall)
		draw_rect(Rect2(x + 6, high + 4, 54, bottom - high + 67), Color("122a30"))
		draw_rect(Rect2(x + 9, high + 8, 32, bottom - high + 29), Color("163136"))
		for rung in range(int(high) + 17, int(bottom) + 16, 34):
			draw_rect(Rect2(x + 10, rung, 37, 3), Color("294346"))
		draw_line(Vector2(x + 82, high), Vector2(x + 82, bottom + 65), frame, 7.0)
		draw_line(Vector2(x + 81, high), Vector2(x + 81, bottom + 65), frame.lightened(0.18), 1.0)
		for bracket in range(int(high) + 41, int(bottom), 71):
			draw_rect(Rect2(x + 74, bracket, 17, 5), frame.lightened(0.09))
	var stations: Array[Vector2] = []
	for spec in room.lifts:
		stations.append(Vector2(spec.z + 24, spec.w - 29))
	for anchor in room.anchors:
		stations.append(anchor + Vector2(-27, 72))
	for point in stations:
		draw_rect(Rect2(point - Vector2(45, 57), Vector2(90, 71)), wall.darkened(0.31))
		draw_rect(Rect2(point - Vector2(41, 53), Vector2(82, 3)), frame)
		draw_line(point - Vector2(33, 53), point + Vector2(33, 4), frame.darkened(0.20), 3.0)
		draw_line(point + Vector2(-29, 5), point + Vector2(31, -52), frame.darkened(0.28), 3.0)
		draw_rect(Rect2(point - Vector2(9, 28), Vector2(18, 13)), wall.darkened(0.27))
		draw_rect(Rect2(point - Vector2(7, 25), Vector2(4, 2)), light.darkened(0.26))
		draw_rect(Rect2(point - Vector2(1, 25), Vector2(4, 2)), light.darkened(0.47))
func _draw_transmitter(foot: Vector2) -> void:
	var trim := Color("717076")
	var metal := Color("444452")
	var current := Color("f6d892") if room.relay_online else Color("746c5e")
	var dish := foot - Vector2(9, 92)
	_poly([foot + Vector2(-48, 0), foot + Vector2(-43, -52), foot + Vector2(-19, -72),
		foot + Vector2(22, -72), foot + Vector2(41, -49), foot + Vector2(48, 0)], metal)
	draw_rect(Rect2(foot + Vector2(-21, -46), Vector2(42, 26)), Color("242635"))
	draw_rect(Rect2(foot + Vector2(-15, -34), Vector2(30, 3)), current)
	draw_rect(Rect2(foot + Vector2(-9, -29), Vector2(18, 1)), current)
	draw_rect(Rect2(foot + Vector2(-12, -19), Vector2(24, 19)), Color("3a3e46"))
	draw_rect(Rect2(foot + Vector2(-7, -16), Vector2(14, 3)), current)
	draw_line(foot + Vector2(-37, -8), foot + Vector2(-26, -55), trim, 5.0)
	draw_line(foot + Vector2(34, -8), foot + Vector2(25, -55), trim, 5.0)
	draw_line(dish, foot + Vector2(1, -42), trim, 5.0)
	draw_arc(dish, 42, 0.04, PI - 0.04, 16, metal, 10.0)
	draw_arc(dish, 38, 0.04, PI - 0.04, 16, current, 2.0)
	draw_arc(dish, 26, 0.13, PI - 0.13, 12, trim, 2.0)
	for x in [-32, -17, 0, 17, 32]:
		draw_line(dish + Vector2(x, 12), dish + Vector2(0, -17), trim.darkened(0.2), 2.0)
	draw_rect(Rect2(dish + Vector2(-6, -20), Vector2(12, 6)), current)
	if room.relay_online:
		for i in 3:
			var pulse := fposmod(beacon_phase + float(i) * 0.48, 1.5) / 1.5
			draw_arc(dish - Vector2(0, 12), 13.0 + pulse * 65.0, PI * 1.10, PI * 1.9, 13,
				Color(1.0, 0.87, 0.59, (1.0 - pulse) * 0.7), 2.0)
		draw_line(foot + Vector2(-88, -4), foot + Vector2(-18, -4), current.darkened(0.18), 1.0)
		for x in range(-79, 58, 18):
			draw_rect(Rect2(foot + Vector2(x, -8), Vector2(6, 2)), current)

func _poly(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
