class_name ModLoader
extends RefCounted
## Data-only mods; files never instantiate objects or execute scripts.
## Supported schema: metadata and allowlisted player movement overrides.

const ALLOWED_STATS := {
	"move_speed": Vector2(50.0, 400.0),
	"acceleration": Vector2(100.0, 4000.0),
	"dash_speed": Vector2(100.0, 900.0),
	"dash_duration": Vector2(0.05, 0.5),
	"dash_cooldown": Vector2(0.2, 3.0),
}

var loaded_ids: Array[String] = []


func load_directory(directory: String) -> Dictionary:
	# Reset each load. Caller can merge bundled and user results in that order.
	loaded_ids.clear()
	var overrides: Dictionary = {}
	if not DirAccess.dir_exists_absolute(directory):
		return overrides
	var files := DirAccess.get_files_at(directory)
	files.sort()
	for filename in files:
		if filename.get_extension().to_lower() != "json":
			continue
		var path := directory.path_join(filename)
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			push_warning("Cannot read mod: %s" % path)
			continue
		var json := JSON.new()
		if json.parse(file.get_as_text()) != OK:
			push_warning("Invalid JSON in %s at line %d: %s" % [
				path, json.get_error_line(), json.get_error_message()])
			continue
		var data: Variant = json.data
		if not _is_valid_mod(data):
			push_warning("Invalid mod schema or duplicate ID: %s" % path)
			continue
		loaded_ids.append(data["id"])
		overrides.merge(data["player"], true)
	return overrides


func _is_valid_mod(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	if data.get("schema_version") != 1:
		return false
	for field in ["id", "name", "version"]:
		if not data.get(field) is String or data[field].strip_edges().is_empty():
			return false
	if loaded_ids.has(data["id"]):
		return false
	if not data.get("player") is Dictionary:
		return false
	for stat in data["player"]:
		if not ALLOWED_STATS.has(stat):
			return false
		var value: Variant = data["player"][stat]
		if not (value is float or value is int):
			return false
		var bounds: Vector2 = ALLOWED_STATS[stat]
		if not is_finite(float(value)) or value < bounds.x or value > bounds.y:
			return false
	return true
