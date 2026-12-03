extends Node

## LevelData - Level parsing, validation, and resource management
## Autoload singleton accessible as `LevelData`

signal level_loaded(level_id: int)
signal level_load_failed(level_id: int, error: String)

var _level_index: Dictionary = {}
var _level_cache: Dictionary = {}
var _index_loaded: bool = false

func _ready() -> void:
	load_index()

func load_index() -> void:
	var file = FileAccess.open("res://data/levels/index.json", FileAccess.READ)
	if not file:
		push_error("Failed to open levels/index.json")
		return

	var json_text = file.get_as_text()
	file.close()

	var result = JSON.parse_string(json_text)
	if result == null:
		push_error("Failed to parse levels/index.json")
		return

	_level_index = result
	_index_loaded = true

func is_index_loaded() -> bool:
	return _index_loaded

func get_chapters() -> Array[Dictionary]:
	if not _index_loaded:
		return []
	return _level_index.get("chapters", [])

func get_level_path(level_id: int) -> String:
	var levels = _level_index.get("levels", {})
	return levels.get(str(level_id), "")

func get_level_ids_for_chapter(chapter_id: String) -> Array[int]:
	var chapters = _level_index.get("chapters", [])
	for chapter in chapters:
		if chapter.get("id") == chapter_id:
			return chapter.get("levels", [])
	return []

func load_level(level_id: int, use_cache: bool = true) -> Dictionary:
	if use_cache and _level_cache.has(level_id):
		return _level_cache[level_id]

	var path = get_level_path(level_id)
	if path == "":
		push_error("Level not found in index: " + str(level_id))
		level_load_failed.emit(level_id, "Level not found in index")
		return {}

	var file = FileAccess.open("res://" + path, FileAccess.READ)
	if not file:
		push_error("Failed to open level file: " + path)
		level_load_failed.emit(level_id, "Failed to open level file")
		return {}

	var json_text = file.get_as_text()
	file.close()

	var result = JSON.parse_string(json_text)
	if result == null:
		push_error("Failed to parse level file: " + path)
		level_load_failed.emit(level_id, "Failed to parse level file")
		return {}

	var level_data = result

	# Validate level data
	var validation_error = _validate_level(level_data)
	if validation_error != "":
		push_error("Level validation failed for level " + str(level_id) + ": " + validation_error)
		level_load_failed.emit(level_id, validation_error)
		return {}

	# Cache and return
	_level_cache[level_id] = level_data
	level_loaded.emit(level_id)
	return level_data

func _validate_level(level_data: Dictionary) -> String:
	# Required fields
	var required_fields = ["level_id", "chapter", "title_en", "title_hi", "order", "compartments", "move_limit", "par_moves"]
	for field in required_fields:
		if not level_data.has(field):
			return "Missing required field: " + field

	# Validate order
	var order = level_data.get("order", [])
	if not order:
		return "Order cannot be empty"

	var total_cells_required = 0
	for item in order:
		if not item.has("food_id") or not item.has("quantity"):
			return "Order item missing food_id or quantity"
		var food_id = item.get("food_id")
		var quantity = item.get("quantity", 0)
		if quantity <= 0:
			return "Order quantity must be positive"
		if not FoodDatabase.has_piece(food_id):
			return "Unknown food_id in order: " + food_id
		var cells = FoodDatabase.get_piece_cells(food_id)
		total_cells_required += cells * quantity

	# Validate compartments
	var compartments = level_data.get("compartments", [])
	if not compartments:
		return "At least one compartment required"

	var total_compartment_cells = 0
	var compartment_rects: Array[Rect2i] = []

	for i in range(compartments.size()):
		var comp = compartments[i]
		if not comp.has("x") or not comp.has("y") or not comp.has("w") or not comp.has("h"):
			return "Compartment " + str(i) + " missing x, y, w, or h"
		var x = comp.get("x", 0)
		var y = comp.get("y", 0)
		var w = comp.get("w", 0)
		var h = comp.get("h", 0)

		if w <= 0 or h <= 0:
			return "Compartment " + str(i) + " has invalid dimensions"
		if x < 0 or y < 0 or x + w > 8 or y + h > 8:
			return "Compartment " + str(i) + " out of bounds (8x8 grid)"

		var rect = Rect2i(x, y, w, h)
		# Check overlap with other compartments
		for other_rect in compartment_rects:
			if rect.intersects(other_rect):
				return "Compartment " + str(i) + " overlaps with another compartment"
		compartment_rects.append(rect)
		total_compartment_cells += w * h

	# Check capacity
	if total_compartment_cells < total_cells_required:
		return "Total compartment area (" + str(total_compartment_cells) + ") < required cells (" + str(total_cells_required) + ")"

	# Validate blocked cells
	var blocked_cells = level_data.get("blocked_cells", [])
	for cell in blocked_cells:
		if cell.size() != 2:
			return "Blocked cell must have 2 coordinates"
		var bx = cell[0]
		var by = cell[1]
		if bx < 0 or bx >= 8 or by < 0 or by >= 8:
			return "Blocked cell out of bounds: " + str(cell)
		# Check if blocked cell is inside a compartment
		var in_compartment = false
		for rect in compartment_rects:
			if rect.has_point(Vector2i(bx, by)):
				in_compartment = true
				break
		if not in_compartment:
			return "Blocked cell " + str(cell) + " not inside any compartment"

	# Validate move limits
	var move_limit = level_data.get("move_limit", 0)
	var par_moves = level_data.get("par_moves", 0)
	if move_limit < par_moves:
		return "move_limit must be >= par_moves"
	if move_limit <= 0:
		return "move_limit must be positive"

	return ""

func get_level_title(level_id: int, language: String = "en") -> String:
	var level = load_level(level_id)
	if level.is_empty():
		return "Level " + str(level_id)
	var key = "title_" + language
	return level.get(key, level.get("title_en", "Level " + str(level_id)))

func get_level_order(level_id: int) -> Array[Dictionary]:
	var level = load_level(level_id)
	return level.get("order", [])

func get_level_compartments(level_id: int) -> Array[Rect2i]:
	var level = load_level(level_id)
	var compartments = level.get("compartments", [])
	var rects: Array[Rect2i] = []
	for comp in compartments:
		rects.append(Rect2i(comp.get("x", 0), comp.get("y", 0), comp.get("w", 0), comp.get("h", 0)))
	return rects

func get_level_blocked_cells(level_id: int) -> Array[Vector2i]:
	var level = load_level(level_id)
	var blocked = level.get("blocked_cells", [])
	var cells: Array[Vector2i] = []
	for cell in blocked:
		cells.append(Vector2i(cell[0], cell[1]))
	return cells

func get_level_move_limit(level_id: int) -> int:
	var level = load_level(level_id)
	return level.get("move_limit", 10)

func get_level_par_moves(level_id: int) -> int:
	var level = load_level(level_id)
	return level.get("par_moves", 5)

func get_level_tutorial(level_id: int) -> String:
	var level = load_level(level_id)
	var tutorial = level.get("tutorial", "")
	# JSON "null" parses to GDScript null even though the key exists
	if tutorial == null:
		return ""
	return tutorial

func get_level_hint_cost(level_id: int) -> int:
	var level = load_level(level_id)
	return level.get("hint_cost", 10)

func get_total_levels() -> int:
	var max_id = 0
	var levels = _level_index.get("levels", {})
	for key in levels.keys():
		var id = key.to_int()
		if id > max_id:
			max_id = id
	return max_id

func preload_chapter(chapter_id: String) -> void:
	var level_ids = get_level_ids_for_chapter(chapter_id)
	for level_id in level_ids:
		load_level(level_id, false)