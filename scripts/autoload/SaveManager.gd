extends Node

## SaveManager - Local persistence using JSON
## Autoload singleton accessible as `SaveManager`

signal save_completed(success: bool)

const SAVE_PATH = "user://save.json"
const SAVE_VERSION = 1

var _save_data: Dictionary = {}
var _dirty: bool = false

func _ready() -> void:
	load_game()

func load_game() -> bool:
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		# First run - create default save
		_create_default_save()
		return true

	var json_text = file.get_as_text()
	file.close()

	var parse_result = JSON.parse_string(json_text)
	if parse_result == null:
		push_error("Failed to parse save file")
		_create_default_save()
		return false

	_save_data = parse_result
	_migrate_save()
	_dirty = false
	return true

func save_game() -> bool:
	if not _dirty:
		return true

	_save_data["version"] = SAVE_VERSION
	_save_data["last_saved"] = Time.get_datetime_string_from_system()

	var json_text = JSON.stringify(_save_data, "\t")
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not file:
		push_error("Failed to open save file for writing")
		save_completed.emit(false)
		return false

	file.store_string(json_text)
	file.close()
	_dirty = false
	save_completed.emit(true)
	return true

func reset_all() -> void:
	_create_default_save()
	save_game()

func _create_default_save() -> void:
	_save_data = {
		"version": SAVE_VERSION,
		"coins": 0,
		"total_stars": 0,
		"levels": {},
		"settings": {
			"sound_enabled": true,
			"music_enabled": true,
			"language": "en",
			"haptics_enabled": true,
			"ads_removed": false
		},
		"unlocked_level": 1,
		"daily_challenge": {
			"date": "",
			"completed": false
		},
		"statistics": {
			"total_play_time": 0.0,
			"levels_completed": 0,
			"perfect_packs": 0,
			"hints_used": 0,
			"undos_used": 0
		}
	}
	_dirty = true

func _migrate_save() -> void:
	var version = _save_data.get("version", 0)
	if version < SAVE_VERSION:
		# Future migrations go here
		# For now, just ensure all keys exist
		_ensure_keys()
		_save_data["version"] = SAVE_VERSION
		_dirty = true

func _ensure_keys() -> void:
	if not _save_data.has("coins"):
		_save_data["coins"] = 0
	if not _save_data.has("total_stars"):
		_save_data["total_stars"] = 0
	if not _save_data.has("levels"):
		_save_data["levels"] = {}
	if not _save_data.has("settings"):
		_save_data["settings"] = {
			"sound_enabled": true,
			"music_enabled": true,
			"language": "en",
			"haptics_enabled": true,
			"ads_removed": false
		}
	if not _save_data.has("unlocked_level"):
		_save_data["unlocked_level"] = 1
	if not _save_data.has("daily_challenge"):
		_save_data["daily_challenge"] = {"date": "", "completed": false}
	if not _save_data.has("statistics"):
		_save_data["statistics"] = {
			"total_play_time": 0.0,
			"levels_completed": 0,
			"perfect_packs": 0,
			"hints_used": 0,
			"undos_used": 0
		}

## Getters
func get_coins() -> int:
	return _save_data.get("coins", 0)

func get_total_stars() -> int:
	return _save_data.get("total_stars", 0)

func get_unlocked_level() -> int:
	return _save_data.get("unlocked_level", 1)

func get_level_data() -> Dictionary:
	return _save_data.get("levels", {})

func get_sound_enabled() -> bool:
	return _save_data.get("settings", {}).get("sound_enabled", true)

func get_music_enabled() -> bool:
	return _save_data.get("settings", {}).get("music_enabled", true)

func get_language() -> String:
	return _save_data.get("settings", {}).get("language", "en")

func get_haptics_enabled() -> bool:
	return _save_data.get("settings", {}).get("haptics_enabled", true)

func get_ads_removed() -> bool:
	return _save_data.get("settings", {}).get("ads_removed", false)

func get_statistics() -> Dictionary:
	return _save_data.get("statistics", {})

func get_daily_challenge() -> Dictionary:
	return _save_data.get("daily_challenge", {})

## Setters
func set_coins(value: int) -> void:
	_save_data["coins"] = max(0, value)
	_dirty = true

func set_total_stars(value: int) -> void:
	_save_data["total_stars"] = max(0, value)
	_dirty = true

func set_unlocked_level(value: int) -> void:
	_save_data["unlocked_level"] = max(1, value)
	_dirty = true

func set_level_data(data: Dictionary) -> void:
	_save_data["levels"] = data
	_dirty = true

func set_sound_enabled(value: bool) -> void:
	_save_data["settings"]["sound_enabled"] = value
	_dirty = true

func set_music_enabled(value: bool) -> void:
	_save_data["settings"]["music_enabled"] = value
	_dirty = true

func set_language(value: String) -> void:
	_save_data["settings"]["language"] = value
	_dirty = true

func set_haptics_enabled(value: bool) -> void:
	_save_data["settings"]["haptics_enabled"] = value
	_dirty = true

func set_ads_removed(value: bool) -> void:
	_save_data["settings"]["ads_removed"] = value
	_dirty = true

func add_play_time(seconds: float) -> void:
	_save_data["statistics"]["total_play_time"] += seconds
	_dirty = true

func increment_levels_completed() -> void:
	_save_data["statistics"]["levels_completed"] += 1
	_dirty = true

func increment_perfect_packs() -> void:
	_save_data["statistics"]["perfect_packs"] += 1
	_dirty = true

func increment_hints_used() -> void:
	_save_data["statistics"]["hints_used"] += 1
	_dirty = true

func increment_undos_used() -> void:
	_save_data["statistics"]["undos_used"] += 1
	_dirty = true

func set_daily_challenge(date: String, completed: bool) -> void:
	_save_data["daily_challenge"] = {"date": date, "completed": completed}
	_dirty = true