extends Node

## Progression - Chapter/level unlock logic, star/coin calculations
## Autoload singleton accessible as `Progression`

signal level_unlocked(level_id: int)
signal chapter_unlocked(chapter_id: String)

const LEVELS_PER_CHAPTER = 15

func _ready() -> void:
	pass

## Check if a level is unlocked based on current progress
func is_level_unlocked(level_id: int) -> bool:
	return level_id <= GameManager.unlocked_level

## Check if a chapter is unlocked (first level of chapter is unlocked)
func is_chapter_unlocked(chapter_id: String) -> bool:
	var first_level = _get_first_level_of_chapter(chapter_id)
	return first_level > 0 and is_level_unlocked(first_level)

## Get the first level ID of a chapter
func _get_first_level_of_chapter(chapter_id: String) -> int:
	var chapters = LevelData.get_chapters()
	for chapter in chapters:
		if chapter.get("id") == chapter_id:
			var levels = chapter.get("levels", [])
			if levels:
				return levels[0]
	return 0

## Get the last level ID of a chapter
func _get_last_level_of_chapter(chapter_id: String) -> int:
	var chapters = LevelData.get_chapters()
	for chapter in chapters:
		if chapter.get("id") == chapter_id:
			var levels = chapter.get("levels", [])
			if levels:
				return levels[-1]
	return 0

## Get all levels in a chapter
func get_levels_in_chapter(chapter_id: String) -> Array[int]:
	var chapters = LevelData.get_chapters()
	for chapter in chapters:
		if chapter.get("id") == chapter_id:
			return chapter.get("levels", [])
	return []

## Get chapter ID for a level
func get_chapter_for_level(level_id: int) -> String:
	return GameManager._get_chapter_for_level(level_id)

## Calculate stars earned for a level completion
## Returns: {stars: int, coins: int, perfect_pack: bool}
func calculate_rewards(level_id: int, moves_used: int, hints_used: int, undos_used: int) -> Dictionary:
	var level_data = LevelData.load_level(level_id)
	if level_data.is_empty():
		return {"stars": 0, "coins": 0, "perfect_pack": false}

	var par_moves = level_data.get("par_moves", 5)
	var move_limit = level_data.get("move_limit", 10)

	# Star 1: Level completed
	var stars = 1

	# Star 2: Completed within par moves
	if moves_used <= par_moves:
		stars = 2

	# Star 3: Perfect pack (completed within par moves AND no empty cells in used compartments)
	# Note: Perfect pack detection is done in Board.check_win() and passed here
	# For now, we assume perfect_pack is determined externally

	# Calculate coins
	# Base: 10 coins
	# +10 per star earned (above previous best)
	# +20 bonus for 3 stars (perfect pack)
	var coins = 10

	# Get previous best for this level
	var level_str = str(level_id)
	var prev_stars = 0
	if GameManager.level_data.has(level_str):
		prev_stars = GameManager.level_data[level_str].get("stars", 0)

	var star_diff = max(0, stars - prev_stars)
	coins += star_diff * 10

	if stars == 3:
		coins += 20  # Perfect pack bonus

	return {
		"stars": stars,
		"coins": coins,
		"perfect_pack": (stars == 3)
	}

## Calculate coins for level completion (legacy method for compatibility)
func calculate_coins(stars: int, prev_stars: int, perfect_pack: bool) -> int:
	var coins = 10
	var star_diff = max(0, stars - prev_stars)
	coins += star_diff * 10
	if perfect_pack:
		coins += 20
	return coins

## Check if level qualifies for perfect pack (3 stars)
func is_perfect_pack(level_id: int, moves_used: int, empty_cells_in_used_compartments: int) -> bool:
	var level_data = LevelData.load_level(level_id)
	if level_data.is_empty():
		return false

	var par_moves = level_data.get("par_moves", 5)

	# Must complete within par moves AND have no empty cells
	return (moves_used <= par_moves) and (empty_cells_in_used_compartments == 0)

## Get total stars possible for a chapter
func get_chapter_max_stars(chapter_id: String) -> int:
	var levels = get_levels_in_chapter(chapter_id)
	return levels.size() * 3

## Get stars earned in a chapter
func get_chapter_stars_earned(chapter_id: String) -> int:
	var levels = get_levels_in_chapter(chapter_id)
	var total = 0
	for level_id in levels:
		total += GameManager.get_level_stars(level_id)
	return total

## Get chapter progress as percentage (0.0 to 1.0)
func get_chapter_progress(chapter_id: String) -> float:
	var max_stars = get_chapter_max_stars(chapter_id)
	if max_stars == 0:
		return 0.0
	var earned = get_chapter_stars_earned(chapter_id)
	return earned / max_stars

## Get next locked level
func get_next_locked_level() -> int:
	return GameManager.unlocked_level + 1

## Check if daily challenge is unlocked (after level 10)
func is_daily_challenge_unlocked() -> bool:
	return GameManager.unlocked_level > 10

## Get chapter display name
func get_chapter_name(chapter_id: String, language: String = "en") -> String:
	var chapters = LevelData.get_chapters()
	for chapter in chapters:
		if chapter.get("id") == chapter_id:
			var key = "name_" + language
			return chapter.get(key, chapter.get("name_en", chapter_id))
	return chapter_id

## Get all chapters
func get_all_chapters() -> Array[Dictionary]:
	return LevelData.get_chapters()

## Get chapter index (0-based) for a level
func get_chapter_index(level_id: int) -> int:
	var chapter_id = get_chapter_for_level(level_id)
	var chapters = LevelData.get_chapters()
	for i in range(chapters.size()):
		var chapter = chapters[i]
		if chapter.get("id") == chapter_id:
			return i
	return 0

## Check if a level is the last in its chapter
func is_last_level_in_chapter(level_id: int) -> bool:
	var chapter_id = get_chapter_for_level(level_id)
	var last_level = _get_last_level_of_chapter(chapter_id)
	return level_id == last_level

## Get number of completed levels
func get_completed_levels_count() -> int:
	var count = 0
	var level_data = GameManager.level_data
	for key in level_data.keys():
		if level_data[key].get("completed", false):
			count += 1
	return count

## Get number of perfect packs
func get_perfect_packs_count() -> int:
	var stats = SaveManager.get_statistics()
	return stats.get("perfect_packs", 0)

## Format play time for display
func format_play_time(seconds: float) -> String:
	var hours = int(seconds / 3600)
	var minutes = (int(seconds) % 3600) / 60
	if hours > 0:
		return str(hours) + "h " + str(minutes) + "m"
	return str(minutes) + "m"

## Get level star rating text
func get_star_text(stars: int) -> String:
	match stars:
		3: return "⭐⭐⭐"
		2: return "⭐⭐☆"
		1: return "⭐☆☆"
		_: return "☆☆☆"