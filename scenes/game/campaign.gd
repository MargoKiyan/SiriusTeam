extends RefCounted

const OFFICE := "res://scenes/levels/world_1/area_1_lab.tscn"
const WORKSHOP := "res://scenes/levels/world_1/area_2.tscn"
const SHAFT := "res://scenes/levels/world_1/area_3.tscn"
const ROUTES := "res://scenes/levels/campaign/"
const HOUSE := "res://scenes/levels/house/"
const TITLES := ["Prototype Workshop", "Power Shaft", "Outer Works", "Production Block", "The Last Relay"]
const CHAPTERS := [
	[OFFICE, WORKSHOP, ROUTES + "calibration.tscn", ROUTES + "load_frame.tscn", ROUTES + "test_bay.tscn"],
	[SHAFT, ROUTES + "lift_well.tscn", ROUTES + "counterweight.tscn", ROUTES + "bus_bars.tscn"],
	[ROUTES + "windbreak.tscn", ROUTES + "west_truss.tscn", ROUTES + "skybridge.tscn", ROUTES + "gale_deck.tscn"],
	[ROUTES + "sorting_floor.tscn", ROUTES + "switchyard.tscn", ROUTES + "press_line.tscn", ROUTES + "rolling_mill.tscn"],
	[ROUTES + "signal_vault.tscn", ROUTES + "watch_room.tscn", ROUTES + "return_loop.tscn", ROUTES + "crown_channel.tscn", ROUTES + "uplink.tscn", HOUSE + "vestibule.tscn", HOUSE + "archive.tscn", HOUSE + "study.tscn"],
]

# The shaft lends a tether. The next room starts with Morgan's fitted reel.
static func modules(path: String) -> Array:
	if path == OFFICE or chapter_of(path) == 0:
		return []
	var result := ["run", "jump", "dash", "climb", "attack", "dash_strike"]
	if chapter_of(path) >= 2 and path != SHAFT:
		result.append("grapple")
	if path.begins_with(HOUSE): result.append("pulse")
	return result

static func chapter_of(path: String) -> int:
	for index in CHAPTERS.size():
		if path in CHAPTERS[index]:
			return index + 1
	return 0

static func after(path: String, practice: bool) -> String:
	var chapter := chapter_of(path)
	if chapter == 0:
		return ""
	var rooms: Array = CHAPTERS[chapter - 1]
	var index := rooms.find(path)
	if index + 1 < rooms.size():
		return rooms[index + 1]
	if not practice and chapter < CHAPTERS.size():
		return CHAPTERS[chapter][0]
	return ""
