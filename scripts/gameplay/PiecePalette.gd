extends HBoxContainer

## PiecePalette - Bottom tray of available pieces for current level
## Creates Piece nodes from level order data

signal piece_drag_started(piece: Node2D)
signal piece_drag_ended(piece: Node2D, grid_pos: Vector2i, compartment_index: int, rotation: int)

var _current_level_id: int = 1
var _pieces: Array[Node2D] = []
var _cell_size: float = 78.0
var _board: Node = null

func _ready() -> void:
	alignment = HBoxContainer.ALIGNMENT_CENTER
	setup_palette(_current_level_id)

func setup_palette(level_id: int) -> void:
	_current_level_id = level_id
	clear_palette()

	var order = LevelData.get_level_order(level_id)
	if order.is_empty():
		return

	# Create a piece for each required item (quantity times)
	for item in order:
		var food_id = item.food_id
		var quantity = item.quantity

		for i in range(quantity):
			var piece = _create_palette_piece(food_id)
			_pieces.append(piece)
			add_child(piece)

	# Add some spacing
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(20, 0)
	add_child(spacer)

func _create_palette_piece(food_id: String) -> Node2D:
	var piece = Piece.new()
	piece.food_id = food_id
	piece.is_palette_piece = true
	piece.set_cell_size(_cell_size * 1.1)  # Slightly larger in palette
	if _board:
		piece.set_board(_board)

	# Connect signals
	piece.drag_started.connect(_on_piece_drag_started)
	piece.drag_ended.connect(_on_piece_drag_ended)

	return piece

func set_board(board_ref: Node) -> void:
	_board = board_ref
	# Update existing pieces
	for piece in _pieces:
		piece.set_board(board_ref)

func clear_palette() -> void:
	for piece in _pieces:
		piece.queue_free()
	_pieces.clear()

	# Clear container children but keep the script node
	for child in get_children():
		if child != self:
			child.queue_free()

func _on_piece_drag_started(piece: Node2D) -> void:
	piece_drag_started.emit(piece)

func _on_piece_drag_ended(piece: Node2D, grid_pos: Vector2i, compartment_index: int, rotation: int) -> void:
	# If placement was valid, remove this piece from palette
	if piece.is_ghost_valid():
		# The GameplayController will handle actual placement
		# We just remove the visual piece from palette
		piece.queue_free()
		_pieces.erase(piece)

	piece_drag_ended.emit(piece, grid_pos, compartment_index, rotation)

func get_remaining_pieces() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for piece in _pieces:
		if piece.has_method("get_food_id"):
			result.append({"food_id": piece.food_id})
	return result

func get_piece_count() -> int:
	return _pieces.size()

func set_cell_size(size: float) -> void:
	_cell_size = size
	for piece in _pieces:
		piece.set_cell_size(size * 1.1)