extends Node

## Board - 8x8 grid, compartments, placement validation, win detection
## Used by GameplayController

signal piece_placed(piece_id: int, compartment_index: int, grid_pos: Vector2i, rotation: int)
signal piece_removed(piece_id: int)
signal win_detected(stars: int, moves_used: int, empty_cells: int)
signal invalid_placement(reason: String)

## Grid state: 0 = empty, -1 = blocked, >0 = piece_id
var grid: Array = []
var compartments: Array[Rect2i] = []
var blocked_cells: Array[Vector2i] = []
var placed_pieces: Dictionary = {}  # piece_id -> {food_id, compartment_index, grid_pos, rotation, shape}
var _next_piece_id: int = 1

## Current level order for win checking
var current_order: Array[Dictionary] = []

func _ready() -> void:
	_initialize_grid()

func _initialize_grid() -> void:
	grid = []
	for y in range(8):
		var row: Array[int] = []
		for x in range(8):
			row.append(0)
		grid.append(row)

## Setup board from level data
func setup_level(level_id: int) -> void:
	_initialize_grid()
	compartments = []
	blocked_cells = []
	placed_pieces = {}
	_next_piece_id = 1

	var level_data = LevelData.load_level(level_id)
	if level_data.is_empty():
		push_error("Failed to load level data for level " + str(level_id))
		return

	# Parse compartments
	for comp in level_data.get("compartments", []):
		var rect = Rect2i(comp.get("x", 0), comp.get("y", 0), comp.get("w", 0), comp.get("h", 0))
		compartments.append(rect)

	# Parse blocked cells
	for cell in level_data.get("blocked_cells", []):
		var pos = Vector2i(cell[0], cell[1])
		blocked_cells.append(pos)
		if _is_in_bounds(pos):
			grid[pos.y][pos.x] = -1

	# Store order for win checking
	current_order = level_data.get("order", [])

## Check if position is within grid bounds
func _is_in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < 8 and pos.y >= 0 and pos.y < 8

## Get compartment index for a position, or -1 if none
func get_compartment_at(pos: Vector2i) -> int:
	for i in range(compartments.size()):
		var rect = compartments[i]
		if rect.has_point(pos):
			return i
	return -1

## Check if a piece can be placed at the given position with rotation
## Returns: {can_place: bool, reason: String, cells: Array[Vector2i]}
func can_place(food_id: String, compartment_index: int, grid_pos: Vector2i, rotation: int) -> Dictionary:
	var result = {"can_place": false, "reason": "", "cells": []}

	# Validate compartment index
	if compartment_index < 0 or compartment_index >= compartments.size():
		result.reason = "Invalid compartment"
		return result

	var compartment = compartments[compartment_index]
	var piece_cells = FoodDatabase.get_piece_cell_offsets(food_id, rotation)

	# Calculate absolute positions
	var absolute_cells: Array[Vector2i] = []
	for offset in piece_cells:
		var abs_pos = grid_pos + offset
		absolute_cells.append(abs_pos)

	# Check all cells are in bounds
	for pos in absolute_cells:
		if not _is_in_bounds(pos):
			result.reason = "Piece out of bounds"
			return result

	# Check all cells are within the compartment
	for pos in absolute_cells:
		if not compartment.has_point(pos):
			result.reason = "Piece extends outside compartment"
			return result

	# Check no overlap with blocked cells
	for pos in absolute_cells:
		if grid[pos.y][pos.x] == -1:
			result.reason = "Piece overlaps blocked cell"
			return result

	# Check no overlap with other pieces
	for pos in absolute_cells:
		if grid[pos.y][pos.x] > 0:
			result.reason = "Piece overlaps another piece"
			return result

	# Check piece doesn't span multiple compartments (already checked by compartment.has_point)
	# But also verify all cells map to same compartment
	for pos in absolute_cells:
		if get_compartment_at(pos) != compartment_index:
			result.reason = "Piece spans multiple compartments"
			return result

	result.can_place = true
	result.cells = absolute_cells
	return result

## Place a piece on the board
## Returns piece_id if successful, 0 if failed
func place_piece(food_id: String, compartment_index: int, grid_pos: Vector2i, rotation: int) -> int:
	var check = can_place(food_id, compartment_index, grid_pos, rotation)
	if not check.can_place:
		invalid_placement.emit(check.reason)
		return 0

	var piece_id = _next_piece_id
	_next_piece_id += 1

	# Mark grid cells
	for pos in check.cells:
		grid[pos.y][pos.x] = piece_id

	# Store piece info
	placed_pieces[piece_id] = {
		"food_id": food_id,
		"compartment_index": compartment_index,
		"grid_pos": grid_pos,
		"rotation": rotation,
		"cells": check.cells,
		"shape": FoodDatabase.get_rotated_shape(food_id, rotation)
	}

	piece_placed.emit(piece_id, compartment_index, grid_pos, rotation)
	_check_win()
	return piece_id

## Remove a piece from the board
func remove_piece(piece_id: int) -> bool:
	if not placed_pieces.has(piece_id):
		return false

	var piece = placed_pieces[piece_id]
	for pos in piece.cells:
		if _is_in_bounds(pos) and grid[pos.y][pos.x] == piece_id:
			grid[pos.y][pos.x] = 0

	placed_pieces.erase(piece_id)
	piece_removed.emit(piece_id)
	return true

## Get piece info at grid position (for tapping to rotate)
func get_piece_at(pos: Vector2i) -> int:
	if _is_in_bounds(pos):
		return grid[pos.y][pos.x]
	return 0

## Try to rotate a placed piece
## Returns new rotation if successful, -1 if failed
func rotate_piece(piece_id: int) -> int:
	if not placed_pieces.has(piece_id):
		return -1

	var piece = placed_pieces[piece_id]
	var food_id = piece.food_id
	var compartment_index = piece.compartment_index
	var grid_pos = piece.grid_pos
	var current_rotation = piece.rotation
	var new_rotation = (current_rotation + 1) % 4

	# Check if new rotation is valid
	var check = can_place(food_id, compartment_index, grid_pos, new_rotation)
	if not check.can_place:
		invalid_placement.emit("Cannot rotate: " + check.reason)
		return -1

	# Remove old placement
	for pos in piece.cells:
		if _is_in_bounds(pos) and grid[pos.y][pos.x] == piece_id:
			grid[pos.y][pos.x] = 0

	# Place with new rotation
	piece.rotation = new_rotation
	piece.cells = check.cells
	piece.shape = FoodDatabase.get_rotated_shape(food_id, new_rotation)

	for pos in check.cells:
		grid[pos.y][pos.x] = piece_id

	return new_rotation

## Check win condition
func _check_win() -> void:
	# Count placed pieces per food type
	var placed_counts: Dictionary = {}
	for piece_id in placed_pieces:
		var food_id = placed_pieces[piece_id].food_id
		placed_counts[food_id] = placed_counts.get(food_id, 0) + 1

	# Check if all required pieces are placed
	for order_item in current_order:
		var food_id = order_item.food_id
		var required = order_item.quantity
		var placed = placed_counts.get(food_id, 0)
		if placed < required:
			return  # Not all pieces placed yet

	# All pieces placed - calculate stars
	var stars = 1  # Base star for completion

	# Get move count from GameManager
	var moves_used = GameManager.get_moves_used()
	var par_moves = LevelData.get_level_par_moves(LevelData.load_level(GameManager.current_level_id).get("level_id", 1))

	# Star 2: Within par moves
	if moves_used <= par_moves:
		stars = 2

	# Star 3: Perfect pack (within par moves AND no empty cells in used compartments)
	# Need to check if there are empty cells in compartments that have pieces
	if stars == 2:
		var empty_cells = _count_empty_cells_in_used_compartments()
		if empty_cells == 0:
			stars = 3
		else:
			stars = 2

	win_detected.emit(stars, moves_used, _count_empty_cells_in_used_compartments())

## Count empty cells in compartments that have at least one piece
func _count_empty_cells_in_used_compartments() -> int:
	var used_compartments: Array[int] = []
	for piece_id in placed_pieces:
		var comp_idx = placed_pieces[piece_id].compartment_index
		if comp_idx not in used_compartments:
			used_compartments.append(comp_idx)

	var empty_count = 0
	for comp_idx in used_compartments:
		var rect = compartments[comp_idx]
		for y in range(rect.position.y, rect.position.y + rect.size.y):
			for x in range(rect.position.x, rect.position.x + rect.size.x):
				var pos = Vector2i(x, y)
				if grid[y][x] == 0:  # Empty (not blocked, not occupied)
					empty_count += 1
	return empty_count

## Get empty cells in a specific compartment (for hints)
func get_empty_cells_in_compartment(compartment_index: int) -> Array[Vector2i]:
	if compartment_index < 0 or compartment_index >= compartments.size():
		return []

	var rect = compartments[compartment_index]
	var empty: Array[Vector2i] = []

	for y in range(rect.position.y, rect.position.y + rect.size.y):
		for x in range(rect.position.x, rect.position.x + rect.size.x):
			if grid[y][x] == 0:
				empty.append(Vector2i(x, y))

	return empty

## Find a valid placement for any unplaced piece (for hint system)
## Returns {food_id, compartment_index, grid_pos, rotation} or empty dict
func find_hint() -> Dictionary:
	# Count placed pieces per food type
	var placed_counts: Dictionary = {}
	for piece_id in placed_pieces:
		var food_id = placed_pieces[piece_id].food_id
		placed_counts[food_id] = placed_counts.get(food_id, 0) + 1

	# Find first unplaced piece type
	for order_item in current_order:
		var food_id = order_item.food_id
		var required = order_item.quantity
		var placed = placed_counts.get(food_id, 0)
		if placed < required:
			# Try to place this piece
			var hint = _find_placement_for_piece(food_id)
			if not hint.is_empty():
				return hint

	return {}

## Find valid placement for a specific piece type
func _find_placement_for_piece(food_id: String) -> Dictionary:
	var rotation_states = FoodDatabase.get_piece_rotation_states(food_id)

	for comp_idx in range(compartments.size()):
		var compartment = compartments[comp_idx]
		# Try each cell in compartment as potential top-left
		for y in range(compartment.position.y, compartment.position.y + compartment.size.y):
			for x in range(compartment.position.x, compartment.position.x + compartment.size.x):
				var grid_pos = Vector2i(x, y)
				for rot in range(rotation_states):
					var check = can_place(food_id, comp_idx, grid_pos, rot)
					if check.can_place:
						return {
							"food_id": food_id,
							"compartment_index": comp_idx,
							"grid_pos": grid_pos,
							"rotation": rot
						}
	return {}

## Get all placed pieces info (for rendering)
func get_placed_pieces() -> Dictionary:
	return placed_pieces

## Get grid state (for rendering/debugging)
func get_grid() -> Array:
	return grid

## Get compartments
func get_compartments() -> Array[Rect2i]:
	return compartments

## Get blocked cells
func get_blocked_cells() -> Array[Vector2i]:
	return blocked_cells

## Reset board to empty state
func reset() -> void:
	_initialize_grid()
	# Re-apply blocked cells
	for pos in blocked_cells:
		if _is_in_bounds(pos):
			grid[pos.y][pos.x] = -1
	placed_pieces = {}
	_next_piece_id = 1