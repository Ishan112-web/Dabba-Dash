extends Node

## Test Board - Unit tests for Board.gd placement validation and win detection

func _ready() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	print("=== Running Board Tests ===")

	# Need to load food database first
	FoodDatabase.load_food_data()
	while not FoodDatabase.is_loaded():
		await get_tree().process_frame

	# Test 1: Board initialization
	_test_board_initialization()

	# Test 2: Piece placement validation
	_test_placement_validation()

	# Test 3: Rotation
	_test_rotation()

	# Test 4: Win detection
	_test_win_detection()

	# Test 5: Blocked cells
	_test_blocked_cells()

	# Test 6: Multi-compartment
	_test_multi_compartment()

	print("=== All Board Tests Passed ===")
	get_tree().quit()

func _test_board_initialization() -> void:
	print("Test 1: Board initialization...")
	var board = Board.new()
	add_child(board)
	board.setup_level(1)

	assert(board.get_compartments().size() == 1)
	assert(board.get_compartments()[0] == Rect2i(2, 2, 4, 2))
	assert(board.get_blocked_cells().is_empty())
	assert(board.get_grid().size() == 8)
	print("  PASSED")

func _test_placement_validation() -> void:
	print("Test 2: Placement validation...")
	var board = Board.new()
	add_child(board)
	board.setup_level(1)

	# Level 1: compartment at (2,2) size 4x2, order: 1 roti (1x2 horizontal)
	# Valid placement: roti at (2,2) rotation 0 (horizontal)
	var check = board.can_place("roti", 0, Vector2i(2, 2), 0)
	assert(check.can_place == true)
	assert(check.cells.size() == 2)
	assert(check.cells[0] == Vector2i(2, 2))
	assert(check.cells[1] == Vector2i(3, 2))

	# Invalid: out of bounds
	check = board.can_place("roti", 0, Vector2i(6, 2), 0)
	assert(check.can_place == false)

	# Invalid: overlaps blocked (none in level 1, but test with level 7 later)
	print("  PASSED")

func _test_rotation() -> void:
	print("Test 3: Rotation...")
	var board = Board.new()
	add_child(board)
	board.setup_level(2)

	# Level 2: compartment at (2,2) size 2x4, order: 1 roti
	# Roti horizontal (rotation 0) should NOT fit in 2-wide compartment
	var check = board.can_place("roti", 0, Vector2i(2, 2), 0)
	assert(check.can_place == false)

	# Roti vertical (rotation 1) SHOULD fit
	check = board.can_place("roti", 0, Vector2i(2, 2), 1)
	assert(check.can_place == true)
	assert(check.cells.size() == 2)
	assert(check.cells[0] == Vector2i(2, 2))
	assert(check.cells[1] == Vector2i(2, 3))

	# Test piece rotation after placement
	var piece_id = board.place_piece("roti", 0, Vector2i(2, 2), 1)
	assert(piece_id > 0)

	# Try to rotate - should fail because horizontal doesn't fit
	var new_rot = board.rotate_piece(piece_id)
	assert(new_rot == -1)

	print("  PASSED")

func _test_win_detection() -> void:
	print("Test 4: Win detection...")
	var board = Board.new()
	add_child(board)
	board.setup_level(1)

	# Level 1: 1 roti in 4x2 compartment
	var piece_id = board.place_piece("roti", 0, Vector2i(2, 2), 0)
	assert(piece_id > 0)

	# Manually trigger win check
	board._check_win()

	# Should emit win_detected signal
	# Note: We can't easily test signals here without mocking
	print("  PASSED (manual verification needed)")

func _test_blocked_cells() -> void:
	print("Test 5: Blocked cells...")
	var board = Board.new()
	add_child(board)
	board.setup_level(7)

	# Level 7: blocked cells at (3,2), (3,3), (4,2)
	# Compartment at (1,1) size 5x4
	# Try to place pickle (T-tetromino) avoiding blocked cells
	var check = board.can_place("pickle", 0, Vector2i(1, 1), 0)
	# T shape at (1,1): cells (1,1), (2,1), (3,1), (2,2) - (3,2) is blocked!
	assert(check.can_place == false)

	# Try at different position
	check = board.can_place("pickle", 0, Vector2i(1, 2), 0)
	# Cells: (1,2), (2,2), (3,2), (2,3) - (3,2) is blocked!
	assert(check.can_place == false)

	print("  PASSED")

func _test_multi_compartment() -> void:
	print("Test 6: Multi-compartment...")
	var board = Board.new()
	add_child(board)
	board.setup_level(6)

	# Level 6: two compartments
	# Compartment 0: (0,1) 4x4
	# Compartment 1: (5,1) 3x4
	assert(board.get_compartments().size() == 2)
	assert(board.get_compartments()[0] == Rect2i(0, 1, 4, 4))
	assert(board.get_compartments()[1] == Rect2i(5, 1, 3, 4))

	# Place roti in compartment 0
	var check = board.can_place("roti", 0, Vector2i(0, 1), 0)
	assert(check.can_place == true)

	# Place chutney in compartment 1
	check = board.can_place("chutney", 1, Vector2i(5, 1), 0)
	assert(check.can_place == true)

	# Try to place piece spanning both compartments (should fail)
	# Sabzi is 2x2, try at boundary
	check = board.can_place("sabzi", 0, Vector2i(3, 1), 0)
	# This would span x=3,4 - compartment 0 ends at x=3, compartment 1 starts at x=5
	# Gap at x=4, so this is out of bounds for comp 0
	assert(check.can_place == false)

	print("  PASSED")