extends Node

signal progress_saved

const FORMAT_VERSION := 1
const SAVE_PATH := "user://story_progress_v1.json"
const WORKSHOP_PATH := "res://scenes/levels/world_1/area_2.tscn"
const SHAFT_PATH := "res://scenes/levels/world_1/area_3.tscn"
const REQUIRED_FIELDS := {
	"current_level": TYPE_STRING,
	"next_scene": TYPE_STRING,
	"spawn_id": TYPE_STRING,
	"tutorial_complete": TYPE_BOOL,
	"completed_tasks": TYPE_ARRAY,
	"story_progress": TYPE_DICTIONARY,
	"unlocked_abilities": TYPE_ARRAY,
	"available_hud": TYPE_ARRAY,
}
const DAMAGED := "The story save is damaged."
const UNSUPPORTED := "This story save uses an unsupported version."
const UNREADABLE := "Cannot read the story save."

var last_error := ""
var save_path := SAVE_PATH

func read_progress(path: String = "") -> Dictionary:
	if path.is_empty():
		path = save_path
	var result := _read_slot(path)
	if result.error == DAMAGED or result.missing:
		var backup := _read_slot(path + ".bak")
		if not backup.data.is_empty():
			result = backup
	last_error = result.error
	var data: Dictionary = result.data
	# Saves from before the workshop existed omitted the destination.
	if not data.is_empty() and data.current_level == "scientist_office" and data.tutorial_complete and data.next_scene.is_empty():
		data.next_scene = WORKSHOP_PATH
		data.spawn_id = "PlayerSpawn"
	if not data.is_empty() and data.current_level == "power_shaft" and data.next_scene == SHAFT_PATH and data.story_progress.get("power_shaft_cleared", false):
		data.next_scene = "res://scenes/levels/campaign/windbreak.tscn"
	# The former end of the vertical slice now leads into the house.
	if data.get("current_level") == "uplink" and data.next_scene.ends_with("/uplink.tscn") and data.story_progress.get("campaign_complete",false):
		data.story_progress.erase("campaign_complete")
		data.next_scene = "res://scenes/levels/house/vestibule.tscn"
		data.unlocked_abilities = preload("res://scenes/game/campaign.gd").modules(data.next_scene)
	return data

func _read_slot(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"data": {}, "error": "", "missing": true}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"data": {}, "error": UNREADABLE, "missing": false}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {"data": {}, "error": DAMAGED, "missing": false}
	var value = parser.data
	if not value is Dictionary or not value.has("format_version"):
		return {"data": {}, "error": DAMAGED, "missing": false}
	if value.format_version != FORMAT_VERSION:
		return {"data": {}, "error": UNSUPPORTED, "missing": false}
	for field in REQUIRED_FIELDS:
		if not value.has(field) or typeof(value[field]) != REQUIRED_FIELDS[field]:
			return {"data": {}, "error": DAMAGED, "missing": false}
	return {"data": value, "error": "", "missing": false}

func write_progress(data: Dictionary, path: String = "") -> bool:
	if path.is_empty():
		path = save_path
	var existing := _read_slot(path)
	last_error = existing.error
	if not last_error.is_empty():
		if last_error != DAMAGED:
			return false
		# Preserve a damaged primary even when no usable backup exists.
		if _read_slot(path + ".bak").data.is_empty():
			var source := ProjectSettings.globalize_path(path)
			var quarantine := source + ".damaged-" + str(Time.get_ticks_usec())
			if DirAccess.copy_absolute(source, quarantine) != OK:
				return false
	var payload := data.duplicate(true)
	payload["format_version"] = FORMAT_VERSION
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		last_error = "Cannot write progress. Check available disk space and permissions."
		return false
	var serialized := JSON.stringify(payload, "\t")
	file.store_string(serialized)
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		last_error = "Writing progress failed."
		return false
	if _read_slot(temporary).data.is_empty() or FileAccess.get_file_as_string(temporary) != serialized:
		last_error = "Save verification failed."
		return false
	var absolute_path := ProjectSettings.globalize_path(path)
	if not existing.data.is_empty():
		if DirAccess.copy_absolute(absolute_path, absolute_path + ".bak") != OK:
			last_error = "Cannot back up the previous save."
			return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), absolute_path) != OK:
		last_error = "Cannot finalize the story save."
		return false
	if _read_slot(path).data.is_empty() or FileAccess.get_file_as_string(path) != serialized:
		last_error = "Final save verification failed."
		return false
	last_error = ""
	progress_saved.emit()
	return true

func continue_status(data: Dictionary) -> String:
	if data.is_empty():
		return last_error if not last_error.is_empty() else "No story progress saved yet."
	if data.next_scene.is_empty():
		return "Progress saved. The next story level has not been added yet."
	if not ResourceLoader.exists(data.next_scene, "PackedScene"):
		return "The saved next level is unavailable."
	if data.spawn_id.is_empty():
		return "The next level spawn point has not been configured."
	return ""
