extends Node

## Test Piece Validation - Unit tests for piece shapes, rotations, and FoodDatabase

func _ready() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	print("=== Running Piece Validation Tests ===")

	FoodDatabase.load_food_data()
	while not FoodDatabase.is_loaded():
		await get_tree().process_frame

	_test_food_database()
	_test_piece_shapes()
	_test_rotations()
	_test_cell_offsets()

	print("=== All Piece Validation Tests Passed ===")
	get_tree().quit()

func _test_food_database() -> void:
	print("Test 1: FoodDatabase loading...")
	assert(FoodDatabase.is_loaded() == true)
	assert(FoodDatabase.has_piece("roti") == true)
	assert(FoodDatabase.has_piece("invalid") == false)

	var roti = FoodDatabase.get_piece("roti")
	assert(roti.get("id") == "roti")
	assert(roti.get("cells") == 2)
	assert(roti.get("rotation_states") == 2)
	assert(roti.get("color") == "#E8A87C")

	var color = FoodDatabase.get_piece_color("roti")
	assert(color.r > 0.9 and color.g > 0.6 and color.b > 0.5)

	print("  PASSED")

func _test_piece_shapes() -> void:
	print("Test 2: Piece base shapes...")

	# Roti: 1x2 horizontal
	var shape = FoodDatabase.get_piece_shape("roti")
	assert(shape.size() == 1)
	assert(shape[0].size() == 2)
	assert(shape[0][0] == 1)
	assert(shape[0][1] == 1)

	# Sabzi: 2x2 square
	shape = FoodDatabase.get_piece_shape("sabzi")
	assert(shape.size() == 2)
	assert(shape[0].size() == 2)
	assert(shape[0][0] == 1)
	assert(shape[0][1] == 1)
	assert(shape[1][0] == 1)
	assert(shape[1][1] == 1)

	# Chutney: 1x1
	shape = FoodDatabase.get_piece_shape("chutney")
	assert(shape.size() == 1)
	assert(shape[0].size() == 1)
	assert(shape[0][0] == 1)

	# Rice: 1x3
	shape = FoodDatabase.get_piece_shape("rice")
	assert(shape.size() == 1)
	assert(shape[0].size() == 3)

	# Dal: L-tromino (2x2 with one missing)
	shape = FoodDatabase.get_piece_shape("dal")
	assert(shape.size() == 2)
	assert(shape[0].size() == 2)
	assert(shape[0][0] == 1)
	assert(shape[0][1] == 0)
	assert(shape[1][0] == 1)
	assert(shape[1][1] == 1)

	# Pickle: T-tetromino
	shape = FoodDatabase.get_piece_shape("pickle")
	assert(shape.size() == 2)
	assert(shape[0].size() == 3)
	assert(shape[0] == [0, 1, 0])
	assert(shape[1] == [1, 1, 1])

	print("  PASSED")

func _test_rotations() -> void:
	print("Test 3: Rotations...")

	# Roti: 2 rotation states (horizontal, vertical)
	var rot0 = FoodDatabase.get_rotated_shape("roti", 0)
	assert(rot0 == [[1, 1]])

	var rot1 = FoodDatabase.get_rotated_shape("roti", 1)
	assert(rot1 == [[1], [1]])

	var rot2 = FoodDatabase.get_rotated_shape("roti", 2)
	assert(rot2 == [[1, 1]])

	var rot3 = FoodDatabase.get_rotated_shape("roti", 3)
	assert(rot3 == [[1], [1]])

	# Sabzi: 1 rotation state (square is symmetric)
	rot0 = FoodDatabase.get_rotated_shape("sabzi", 0)
	rot1 = FoodDatabase.get_rotated_shape("sabzi", 1)
	assert(rot0 == rot1)

	# Dal: 4 rotation states (L-shape)
	rot0 = FoodDatabase.get_rotated_shape("dal", 0)  # [[1,0],[1,1]]
	assert(rot0 == [[1, 0], [1, 1]])

	rot1 = FoodDatabase.get_rotated_shape("dal", 1)  # [[1,1],[1,0]] rotated CW
	assert(rot1 == [[1, 1], [1, 0]])

	rot2 = FoodDatabase.get_rotated_shape("dal", 2)  # [[1,1],[0,1]]
	assert(rot2 == [[1, 1], [0, 1]])

	rot3 = FoodDatabase.get_rotated_shape("dal", 3)  # [[0,1],[1,1]]
	assert(rot3 == [[0, 1], [1, 1]])

	# Pickle: 4 rotation states (T-shape)
	rot0 = FoodDatabase.get_rotated_shape("pickle", 0)  # T pointing up
	assert(rot0 == [[0, 1, 0], [1, 1, 1]])

	rot1 = FoodDatabase.get_rotated_shape("pickle", 1)  # T pointing right
	assert(rot1 == [[1, 0], [1, 1], [1, 0]])

	rot2 = FoodDatabase.get_rotated_shape("pickle", 2)  # T pointing down
	assert(rot2 == [[1, 1, 1], [0, 1, 0]])

	rot3 = FoodDatabase.get_rotated_shape("pickle", 3)  # T pointing left
	assert(rot3 == [[0, 1], [1, 1], [0, 1]])

	print("  PASSED")

func _test_cell_offsets() -> void:
	print("Test 4: Cell offsets and bounds...")

	# Roti horizontal
	var offsets = FoodDatabase.get_piece_cell_offsets("roti", 0)
	assert(offsets.size() == 2)
	assert(offsets[0] == Vector2i(0, 0))
	assert(offsets[1] == Vector2i(1, 0))

	var bounds = FoodDatabase.get_piece_bounds("roti", 0)
	assert(bounds == Vector2i(2, 1))

	# Roti vertical
	offsets = FoodDatabase.get_piece_cell_offsets("roti", 1)
	assert(offsets.size() == 2)
	assert(offsets[0] == Vector2i(0, 0))
	assert(offsets[1] == Vector2i(0, 1))

	bounds = FoodDatabase.get_piece_bounds("roti", 1)
	assert(bounds == Vector2i(1, 2))

	# Sabzi (2x2)
	offsets = FoodDatabase.get_piece_cell_offsets("sabzi", 0)
	assert(offsets.size() == 4)

	bounds = FoodDatabase.get_piece_bounds("sabzi", 0)
	assert(bounds == Vector2i(2, 2))

	# Pickle (T-shape)
	offsets = FoodDatabase.get_piece_cell_offsets("pickle", 0)
	assert(offsets.size() == 4)

	bounds = FoodDatabase.get_piece_bounds("pickle", 0)
	assert(bounds == Vector2i(3, 2))

	# Rotation changes bounds
	bounds = FoodDatabase.get_piece_bounds("pickle", 1)
	assert(bounds == Vector2i(2, 3))

	print("  PASSED")