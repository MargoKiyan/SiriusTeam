extends SceneTree

var checked := 0
var failures := 0
var missing: Dictionary = {}

func _initialize() -> void:
	call_deferred("verify")

func walk(path: String) -> void:
	for directory in DirAccess.get_directories_at(path):
		if directory.begins_with(".") or directory == "addons":
			continue
		walk(path.path_join(directory))
	for file in DirAccess.get_files_at(path):
		if file.get_extension() not in ["tscn", "tres", "gd"]:
			continue
		if not dependencies_exist(path.path_join(file), {}):
			failures += 1
			continue
		var resource := load(path.path_join(file))
		checked += 1
		if resource == null:
			failures += 1
			push_error("Could not load " + path.path_join(file))
		elif resource is PackedScene:
			var scene: Node = resource.instantiate()
			if scene == null:
				failures += 1
			else:
				scene.free()

func verify() -> void:
	walk("res://")
	print("Resource integrity: %d checked, %d failures" % [checked, failures])
	quit(1 if failures else 0)

func dependencies_exist(path: String, visited: Dictionary) -> bool:
	if visited.has(path): return true
	visited[path] = true
	var valid := true
	for entry in ResourceLoader.get_dependencies(path):
		var parts := entry.split("::")
		var dependency: String = parts[parts.size() - 1]
		if dependency.begins_with("uid://"):
			dependency = ResourceUID.get_id_path(ResourceUID.text_to_id(dependency))
		if not FileAccess.file_exists(dependency):
			if not missing.has(dependency):
				missing[dependency] = true
				printerr("MISSING DEPENDENCY: ", dependency, " referenced by ", path)
			valid = false
		elif not dependencies_exist(dependency, visited):
			valid = false
	return valid
