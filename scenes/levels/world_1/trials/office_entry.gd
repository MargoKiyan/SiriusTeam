extends LabLevel
## Standalone playback from the editor. The campaign uses MainGame's existing methods.

func validate_story_destination(data: Dictionary) -> String:
	return SaveManager.continue_status(data)

func continue_game() -> void:
	Global.reset_level_data()
	get_tree().change_scene_to_file(next_scene_path)
