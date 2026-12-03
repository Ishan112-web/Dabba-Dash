extends Node

## Test Level Parsing - Unit tests for LevelData.gd loading and validation

func _ready() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	print("=== Running Level Parsing Tests ===")

	FoodDatabase.load_food_data()
	while not FoodDatabase.is_loaded():
		await get_tree().process_frame

	LevelData.load_index()
	while not LevelData.is_index_loaded():
		await get_tree().process_frame

	_test_level_index()
	_test_load_levels()
	_test_level_validation()
	_test_level_queries()

	print("=== All Level Parsing Tests Passed ===")
	get_tree().quit()

func _test_level_index() -> void:
	print("Test 1: Level index loading...")
	assert(LevelData.is_index_loaded() == true)

	var chapters = LevelData.get_chapters()
	assert(chapters.size() == 4)
	assert(chapters[0].get("id") == "home_kitchen")
	assert(chapters[1].get("id") == "school_tiffin")
	assert(chapters[2].get("id") == "office_lunch")
	assert(chapters[3].get("id") == "festival_feast")

	var levels = LevelData.get_level_ids_for_chapter("home_kitchen")
	assert(levels.size() == 15)
	assert(levels[0] == 1)
	assert(levels[-1] == 15)

	var path = LevelData.get_level_path(1)
	assert(path == "levels/level_001.json")

	print("  PASSED")

func _test_load_levels() -> void:
	print("Test 2: Loading individual levels...")

	for level_id in range(1, 11):
		var level = LevelData.load_level(level_id)
		assert(not level.is_empty(), "Level " + str(level_id) + " failed to load")
		assert(level.get("level_id") == level_id)
		assert(level.has("order"))
		assert(level.has("compartments"))
		assert(level.has("move_limit"))
		assert(level.has("par_moves"))

	print("  All 10 prototype levels loaded successfully")

	# Test caching
	var level1a = LevelData.load_level(1)
	var level1b = LevelData.load_level(1)
	assert(level1a == level1b)

	print("  PASSED")

func _test_level_validation() -> void:
	print("Test 3: Level validation...")

	# Level 1: basic tutorial
	var level1 = LevelData.load_level(1)
	assert(level1.get("order").size() == 1)
	assert(level1.get("order")[0].get("food_id") == "roti")
	assert(level1.get("order")[0].get("quantity") == 1)
	assert(level1.get("compartments").size() == 1)
	assert(level1.get("compartments")[0] == {"x": 2, "y": 2, "w": 4, "h": 2})
	assert(level1.get("blocked_cells").is_empty())
	assert(level1.get("par_moves") == 1)
	assert(level1.get("move_limit") == 10)

	# Level 2: rotation tutorial
	var level2 = LevelData.load_level(2)
	assert(level2.get("compartments")[0] == {"x": 2, "y": 2, "w": 2, "h": 4})

	# Level 3: multiple pieces
	var level3 = LevelData.load_level(3)
	assert(level3.get("order").size() == 1)
	assert(level3.get("order")[0].get("quantity") == 2)

	# Level 6: multi-compartment
	var level6 = LevelData.load_level(6)
	assert(level6.get("compartments").size() == 2)
	assert(level6.get("order").size() == 3)

	# Level 7: blocked cells
	var level7 = LevelData.load_level(7)
	assert(level7.get("blocked_cells").size() == 3)
	assert(level7.get("blocked_cells")[0] == [3, 2])

	# Level 8: move limit
	var level8 = LevelData.load_level(8)
	assert(level8.get("move_limit") == 3)
	assert(level8.get("par_moves") == 2)

	# Level 10: perfect pack
	var level10 = LevelData.load_level(10)
	assert(level10.get("order").size() == 4)
	assert(level10.get("par_moves") == 5)

	print("  PASSED")

func _test_level_queries() -> void:
	print("Test 4: Level query helpers...")

	var compartments = LevelData.get_level_compartments(1)
	assert(compartments.size() == 1)
	assert(compartments[0] == Rect2i(2, 2, 4, 2))

	var blocked = LevelData.get_level_blocked_cells(7)
	assert(blocked.size() == 3)
	assert(blocked[0] == Vector2i(3, 2))

	var move_limit = LevelData.get_level_move_limit(8)
	assert(move_limit == 3)

	var par_moves = LevelData.get_level_par_moves(1)
	assert(par_moves == 1)

	var tutorial = LevelData.get_level_tutorial(1)
	assert(tutorial == "drag_place")

	var tutorial2 = LevelData.get_level_tutorial(2)
	assert(tutorial2 == "rotate")

	var tutorial3 = LevelData.get_level_tutorial(3)
	assert(tutorial3 == "multiple")

	var tutorial4 = LevelData.get_level_tutorial(4)
	assert(tutorial4 == "")

	var title_en = LevelData.get_level_title(1, "en")
	assert(title_en == "First Tiffin")

	var title_hi = LevelData.get_level_title(1, "hi")
	assert(title_hi == "पहला टिफिन")

	var total = LevelData.get_total_levels()
	assert(total >= 10)

	print("  PASSED")