extends Node

## FoodDatabase - Food piece definitions and lookup
## Autoload singleton accessible as `FoodDatabase`

signal food_data_loaded

var _food_data: Dictionary = {}
var _loaded: bool = false

func _ready() -> void:
	load_food_data()

func load_food_data() -> void:
	var file = FileAccess.open("res://data/food_items.json", FileAccess.READ)
	if not file:
		push_error("Failed to open food_items.json")
		return

	var json_text = file.get_as_text()
	file.close()

	var result = JSON.parse_string(json_text)
	if result == null:
		push_error("Failed to parse food_items.json")
		return

	_food_data = result
	_loaded = true
	food_data_loaded.emit()

func is_loaded() -> bool:
	return _loaded

func get_piece(food_id: String) -> Dictionary:
	if not _loaded:
		push_error("FoodDatabase not loaded yet")
		return {}
	if not _food_data.has(food_id):
		push_error("Food item not found: " + food_id)
		return {}
	return _food_data[food_id]

func get_all_pieces() -> Array[Dictionary]:
	if not _loaded:
		push_error("FoodDatabase not loaded yet")
		return []
	return _food_data.values()

func get_piece_shape(food_id: String) -> Array:
	var piece = get_piece(food_id)
	return piece.get("shape", [])

func get_piece_cells(food_id: String) -> int:
	var piece = get_piece(food_id)
	return piece.get("cells", 0)

func get_piece_color(food_id: String) -> Color:
	var piece = get_piece(food_id)
	var color_str = piece.get("color", "#FFFFFF")
	return Color.html(color_str)

func get_piece_rotation_states(food_id: String) -> int:
	var piece = get_piece(food_id)
	return piece.get("rotation_states", 1)

func get_piece_name(food_id: String, language: String = "en") -> String:
	var piece = get_piece(food_id)
	var key = "name_" + language
	return piece.get(key, piece.get("name_en", food_id))

func get_piece_sprite_path(food_id: String) -> String:
	var piece = get_piece(food_id)
	return piece.get("sprite", "res://assets/sprites/food/" + food_id + ".png")

func has_piece(food_id: String) -> bool:
	return _food_data.has(food_id)

## Get rotated shape for a piece at given rotation (0-3)
func get_rotated_shape(food_id: String, rotation: int) -> Array:
	var shape = get_piece_shape(food_id)
	if shape.is_empty():
		return []

	rotation = rotation % 4
	if rotation == 0:
		return shape

	var rotated = shape.duplicate(true)
	for _i in range(rotation):
		rotated = _rotate_90_cw(rotated)

	return rotated

func _rotate_90_cw(matrix: Array) -> Array:
	var rows = matrix.size()
	if rows == 0:
		return []
	var cols = matrix[0].size()

	var result: Array = []
	for c in range(cols):
		var new_row: Array[int] = []
		for r in range(rows - 1, -1, -1):
			new_row.append(matrix[r][c])
		result.append(new_row)

	return result

## Get cell offsets for a piece at given rotation (relative to top-left of bounding box)
func get_piece_cell_offsets(food_id: String, rotation: int) -> Array[Vector2i]:
	var shape = get_rotated_shape(food_id, rotation)
	var offsets: Array[Vector2i] = []

	for y in range(shape.size()):
		for x in range(shape[y].size()):
			if shape[y][x] == 1:
				offsets.append(Vector2i(x, y))

	return offsets

## Get bounding box size for a piece at given rotation
func get_piece_bounds(food_id: String, rotation: int) -> Vector2i:
	var shape = get_rotated_shape(food_id, rotation)
	if shape.is_empty():
		return Vector2i(0, 0)
	return Vector2i(shape[0].size(), shape.size())