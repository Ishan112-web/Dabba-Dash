extends Node

## GameManager - Global game state and scene transitions
## Autoload singleton accessible as `GameManager`

signal level_started(level_id: int)
signal level_completed(level_id: int, stars: int, moves_used: int)
signal level_failed(level_id: int, reason: String)
signal scene_changed(scene_path: String)

## Current level state
var current_level_id: int = 1
var current_chapter: String = "home_kitchen"
var moves_used: int = 0
var hints_used: int = 0
var undos_used: int = 0
var level_start_time: float = 0.0

## Game progression (persisted via SaveManager)
var total_coins: int = 0
var total_stars: int = 0
var unlocked_level: int = 1
var level_data: Dictionary = {}

## Settings (persisted via SaveManager)
var sound_enabled: bool = true
var music_enabled: bool = true
var language: String = "en"
var haptics_enabled: bool = true
var ads_removed: bool = false

## Scene transition
var _transitioning: bool = false
var _fade_duration: float = 0.3

func _ready() -> void:
	# Load saved game state
	SaveManager.load_game()
	_restore_state()

	# Apply settings
	AudioManager.set_sound_enabled(sound_enabled)
	AudioManager.set_music_enabled(music_enabled)
	LocalizationManager.set_language(language)

func _restore_state() -> void:
	total_coins = SaveManager.get_coins()
	total_stars = SaveManager.get_total_stars()
	unlocked_level = SaveManager.get_unlocked_level()
	level_data = SaveManager.get_level_data()
	sound_enabled = SaveManager.get_sound_enabled()
	music_enabled = SaveManager.get_music_enabled()
	language = SaveManager.get_language()
	haptics_enabled = SaveManager.get_haptics_enabled()
	ads_removed = SaveManager.get_ads_removed()

func _save_state() -> void:
	SaveManager.set_coins(total_coins)
	SaveManager.set_total_stars(total_stars)
	SaveManager.set_unlocked_level(unlocked_level)
	SaveManager.set_level_data(level_data)
	SaveManager.set_sound_enabled(sound_enabled)
	SaveManager.set_music_enabled(music_enabled)
	SaveManager.set_language(language)
	SaveManager.set_haptics_enabled(haptics_enabled)
	SaveManager.set_ads_removed(ads_removed)
	SaveManager.save_game()

## Scene transition with fade
func change_scene(target_scene: String) -> void:
	if _transitioning:
		return
	_transitioning = true

	var current_scene = get_tree().current_scene
	if current_scene:
		# Fade out
		var tween = create_tween()
		tween.tween_property(current_scene, "modulate:a", 0.0, _fade_duration)
		tween.tween_callback(_do_scene_change.bind(target_scene))
		tween.tween_property(current_scene, "modulate:a", 1.0, _fade_duration)
		tween.tween_callback(_on_transition_complete)
	else:
		_do_scene_change(target_scene)

func _do_scene_change(target_scene: String) -> void:
	get_tree().change_scene_to_file(target_scene)
	scene_changed.emit(target_scene)

func _on_transition_complete() -> void:
	_transitioning = false

## Level management
func start_level(level_id: int) -> void:
	if level_id > unlocked_level:
		push_error("Level " + str(level_id) + " is locked!")
		return

	current_level_id = level_id
	moves_used = 0
	hints_used = 0
	undos_used = 0
	level_start_time = Time.get_ticks_msec() / 1000.0

	# Find chapter for this level
	current_chapter = _get_chapter_for_level(level_id)

	level_started.emit(level_id)
	change_scene("res://scenes/gameplay.tscn")

func complete_level(stars: int, moves: int) -> void:
	var level_str = str(current_level_id)
	var prev_stars = 0
	var prev_moves = 0
	var completed = false

	if level_data.has(level_str):
		prev_stars = level_data[level_str].get("stars", 0)
		prev_moves = level_data[level_str].get("best_moves", 0)
		completed = level_data[level_str].get("completed", false)

	# Update if better stars or same stars with fewer moves
	var stars_improved = stars > prev_stars
	var moves_improved = (stars == prev_stars) and (moves < prev_moves or prev_moves == 0)

	if stars_improved or moves_improved:
		# Calculate star difference for coins
		var star_diff = stars - prev_stars
		if star_diff < 0:
			star_diff = 0

		# Award coins: base 10 + 10 per new star
		var coins_earned = 10 + (star_diff * 10)
		if stars == 3:
			coins_earned += 20  # Perfect pack bonus

		total_coins += coins_earned
		total_stars += star_diff

		# Update level data
		level_data[level_str] = {
			"stars": stars,
			"best_moves": moves,
			"completed": true
		}

		# Unlock next level
		if current_level_id >= unlocked_level:
			unlocked_level = current_level_id + 1

		_save_state()

	level_completed.emit(current_level_id, stars, moves)

func fail_level(reason: String) -> void:
	level_failed.emit(current_level_id, reason)

func get_level_stars(level_id: int) -> int:
	var level_str = str(level_id)
	if level_data.has(level_str):
		return level_data[level_str].get("stars", 0)
	return 0

func get_level_best_moves(level_id: int) -> int:
	var level_str = str(level_id)
	if level_data.has(level_str):
		return level_data[level_str].get("best_moves", 0)
	return 0

func is_level_unlocked(level_id: int) -> bool:
	return level_id <= unlocked_level

func is_level_completed(level_id: int) -> bool:
	var level_str = str(level_id)
	if level_data.has(level_str):
		return level_data[level_str].get("completed", false)
	return false

func get_total_coins() -> int:
	return total_coins

func get_total_stars() -> int:
	return total_stars

func spend_coins(amount: int) -> bool:
	if total_coins >= amount:
		total_coins -= amount
		_save_state()
		return true
	return false

func add_coins(amount: int) -> void:
	total_coins += amount
	_save_state()

## Settings
func set_sound_enabled(enabled: bool) -> void:
	sound_enabled = enabled
	AudioManager.set_sound_enabled(enabled)
	_save_state()

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	AudioManager.set_music_enabled(enabled)
	_save_state()

func set_language(lang: String) -> void:
	language = lang
	LocalizationManager.set_language(lang)
	_save_state()

func set_haptics_enabled(enabled: bool) -> void:
	haptics_enabled = enabled
	_save_state()

func _get_chapter_for_level(level_id: int) -> String:
	# Chapters: 1-15 = home_kitchen, 16-30 = school_tiffin, etc.
	if level_id <= 15:
		return "home_kitchen"
	elif level_id <= 30:
		return "school_tiffin"
	elif level_id <= 45:
		return "office_lunch"
	else:
		return "festival_feast"

## Gameplay helpers
func increment_moves() -> void:
	moves_used += 1

func increment_hints() -> void:
	hints_used += 1

func increment_undos() -> void:
	undos_used += 1
	moves_used = max(0, moves_used - 1)

func get_moves_used() -> int:
	return moves_used

func get_hints_used() -> int:
	return hints_used

func get_undos_used() -> int:
	return undos_used

func get_level_time() -> float:
	return (Time.get_ticks_msec() / 1000.0) - level_start_time

func reset_game() -> void:
	total_coins = 0
	total_stars = 0
	unlocked_level = 1
	level_data = {}
	_save_state()