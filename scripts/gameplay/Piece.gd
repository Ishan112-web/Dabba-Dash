extends Node2D
class_name Piece

## Piece - Draggable food piece with rotation and ghost preview
## Used by PiecePalette (palette pieces) and Board (placed pieces)

signal drag_started(piece: Node2D)
signal drag_ended(piece: Node2D, grid_pos: Vector2i, compartment_index: int, rotation: int)
signal piece_tapped(piece: Node2D)  # For rotation of placed pieces

@export var food_id: String = ""
@export var is_palette_piece: bool = true  # True = in palette (draggable), False = placed on board

# Reference to Board for placement validation during drag
var board: Node = null

var _shape: Array = []
var _rotation: int = 0
var _cell_size: float = 78.0
var _base_color: Color = Color(1, 1, 1)
var _sprite_texture: Texture2D = null

# Visual components
var _visual_container: Node2D = null
var _collision_area: Area2D = null

# Drag state
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2(0, 0)
var _original_position: Vector2 = Vector2(0, 0)
var _ghost_piece: Node2D = null
var _valid_placement: bool = false
var _drag_enabled: bool = true

func _ready() -> void:
	if food_id != "":
		_setup_piece()

func _setup_piece() -> void:
	_shape = FoodDatabase.get_piece_shape(food_id)
	_base_color = FoodDatabase.get_piece_color(food_id)
	_load_sprite_for_rotation(0)
	_create_visual()

func _create_visual() -> void:
	# Clear existing children
	for child in get_children():
		child.queue_free()

	# _sprite_texture should already be loaded by _setup_piece or set_rotation
	if _sprite_texture == null:
		_load_sprite_for_rotation(0)

	# Create shape visualization using sprites
	var shape = get_rotated_shape()
	var rows = shape.size()
	if rows == 0:
		return
	var cols = shape[0].size()

	_visual_container = Node2D.new()
	add_child(_visual_container)

	# Create a sprite for each cell in the shape
	for y in range(rows):
		for x in range(cols):
			if shape[y][x] == 1:
				var sprite = TextureRect.new()
				sprite.texture = _sprite_texture
				sprite.custom_minimum_size = Vector2(_cell_size, _cell_size)
				sprite.expand_mode = TextureRect.EXPAND_MODE_KEEP_SIZE_CENTERED
				sprite.position = Vector2(x * _cell_size, y * _cell_size)
				_visual_container.add_child(sprite)

	# Center the piece
	var width = cols * _cell_size
	var height = rows * _cell_size
	_visual_container.position = Vector2(-width / 2, -height / 2)

	# Apply rotation to visual container
	_visual_container.rotation = deg_to_rad(_rotation * 90)

	# Set collision for drag detection
	_collision_area = Area2D.new()
	_collision_area.name = "DragArea"
	var collision_shape = CollisionShape2D.new()
	var rect_shape = RectangleShape2D.new()
	rect_shape.size = Vector2(width, height)
	collision_shape.shape = rect_shape
	_collision_area.add_child(collision_shape)
	_collision_area.position = Vector2(-width / 2, -height / 2)
	_collision_area.connect("input_event", _on_drag_area_input_event.bind())
	_collision_area.connect("mouse_entered", _on_mouse_entered.bind())
	_collision_area.connect("mouse_exited", _on_mouse_exited.bind())
	add_child(_collision_area)

	# Set piece size
	custom_minimum_size = Vector2(width, height)

## Get current rotated shape
func get_rotated_shape() -> Array:
	return FoodDatabase.get_rotated_shape(food_id, _rotation)

## Get cell offsets for current rotation
func get_cell_offsets() -> Array[Vector2i]:
	return FoodDatabase.get_piece_cell_offsets(food_id, _rotation)

## Get bounding box size
func get_bounds() -> Vector2i:
	return FoodDatabase.get_piece_bounds(food_id, _rotation)

## Load sprite for a specific rotation (handles pieces with fewer rotation states)
func _load_sprite_for_rotation(rotation: int) -> void:
	var base_path = FoodDatabase.get_piece_sprite_path(food_id)
	var rotation_states = FoodDatabase.get_piece_rotation_states(food_id)
	# For pieces with fewer rotation states, map rotation to available sprite
	var sprite_rotation = rotation % rotation_states
	var sprite_path = base_path.replace(".png", "_" + str(sprite_rotation) + ".png")
	_sprite_texture = load(sprite_path)

## Set rotation (0-3)
func set_rotation(rotation: int) -> void:
	_rotation = rotation % 4
	_load_sprite_for_rotation(_rotation)
	if _visual_container:
		_visual_container.rotation = deg_to_rad(_rotation * 90)
		# Update sprites in visual container with new rotation texture
		for child in _visual_container.get_children():
			if child is TextureRect:
				child.texture = _sprite_texture
	# Update collision shape for new rotation
	var shape = get_rotated_shape()
	var rows = shape.size()
	if rows > 0:
		var cols = shape[0].size()
		var width = cols * _cell_size
		var height = rows * _cell_size
		if _collision_area:
			var collision_shape = _collision_area.get_node_or_null("CollisionShape2D")
			if collision_shape and collision_shape.shape:
				collision_shape.shape.size = Vector2(width, height)
			_collision_area.position = Vector2(-width / 2, -height / 2)
		custom_minimum_size = Vector2(width, height)

## Get current rotation
func get_rotation() -> int:
	return _rotation

## Rotate 90 degrees clockwise
func rotate_cw() -> int:
	_rotation = (_rotation + 1) % 4
	set_rotation(_rotation)
	return _rotation

## Set cell size (for scaling)
func set_cell_size(size: float) -> void:
	_cell_size = size
	_create_visual()

# Input handling for drag
func _on_drag_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if not is_palette_piece:
		# Placed piece - tap to rotate
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			piece_tapped.emit(self)
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_start_drag(event.position)
		else:
			_end_drag(event.position)

func _on_mouse_entered() -> void:
	if is_palette_piece and not _dragging:
		# Hover effect
		modulate = Color(1.1, 1.1, 1.1, 1)

func _on_mouse_exited() -> void:
	if is_palette_piece and not _dragging:
		modulate = Color(1, 1, 1, 1)

func _start_drag(mouse_pos: Vector2) -> void:
	if not _drag_enabled:
		return

	_dragging = true
	_original_position = global_position
	_drag_offset = global_position - mouse_pos

	# Create ghost piece
	_create_ghost()

	# Visual feedback
	modulate = Color(1, 1, 1, 0.5)
	drag_started.emit(self)

func _end_drag(mouse_pos: Vector2) -> void:
	if not _dragging:
		return

	_dragging = false
	modulate = Color(1, 1, 1, 1)

	# Remove ghost
	if _ghost_piece:
		_ghost_piece.queue_free()
		_ghost_piece = null

	# Check if dropped on valid grid position
	# The GameplayController will handle grid snapping and validation
	# We emit the position and let the controller handle it
	var grid_pos = _screen_to_grid(mouse_pos)
	var compartment_index = _get_compartment_at_screen(mouse_pos)

	drag_ended.emit(self, grid_pos, compartment_index, _rotation)

func _create_ghost() -> void:
	_ghost_piece = Node2D.new()
	get_tree().root.add_child(_ghost_piece)
	_ghost_piece.global_position = global_position

	var shape = get_rotated_shape()
	var rows = shape.size()
	if rows == 0:
		return
	var cols = shape[0].size()

	# Load correct sprite for current rotation (ghost uses same rotation as piece)
	_load_sprite_for_rotation(_rotation)

	# Create ghost sprites (semi-transparent)
	for y in range(rows):
		for x in range(cols):
			if shape[y][x] == 1:
				var sprite = TextureRect.new()
				sprite.texture = _sprite_texture
				sprite.custom_minimum_size = Vector2(_cell_size, _cell_size)
				sprite.expand_mode = TextureRect.EXPAND_MODE_KEEP_SIZE_CENTERED
				sprite.modulate = Color(1, 1, 1, 0.4)
				sprite.position = Vector2(x * _cell_size, y * _cell_size)
				_ghost_piece.add_child(sprite)

	var width = cols * _cell_size
	var height = rows * _cell_size
	_ghost_piece.position = Vector2(-width / 2, -height / 2)
	_ghost_piece.rotation = deg_to_rad(_rotation * 90)

func _process(delta: float) -> void:
	if _dragging and _ghost_piece and board:
		var mouse_pos = get_global_mouse_position()
		_ghost_piece.global_position = mouse_pos + _drag_offset

		# Check validity and update ghost color
		var grid_pos = _screen_to_grid(mouse_pos)
		var compartment_index = _get_compartment_at_screen(mouse_pos)

		var check = board.can_place(food_id, compartment_index, grid_pos, _rotation)
		_valid_placement = check.can_place

		var ghost_color = Color(0, 1, 0, 0.5) if _valid_placement else Color(1, 0, 0, 0.5)
		for child in _ghost_piece.get_children():
			if child is TextureRect:
				child.modulate = ghost_color

func _screen_to_grid(screen_pos: Vector2) -> Vector2i:
	# Convert screen position to grid coordinates
	# This needs to be calibrated based on the TiffinGrid position in the scene
	# For now, return a default - the GameplayController will handle proper conversion
	return Vector2i(0, 0)

func _get_compartment_at_screen(screen_pos: Vector2) -> int:
	# Convert screen position to compartment index
	# For now, return -1 - the GameplayController will handle proper conversion
	return -1

## Update ghost position externally (called by GameplayController)
func update_ghost_position(screen_pos: Vector2) -> void:
	if _dragging and _ghost_piece and board:
		_ghost_piece.global_position = screen_pos + _drag_offset

		var grid_pos = _screen_to_grid(screen_pos)
		var compartment_index = _get_compartment_at_screen(screen_pos)

		var check = board.can_place(food_id, compartment_index, grid_pos, _rotation)
		_valid_placement = check.can_place

		var ghost_color = Color(0, 1, 0, 0.5) if _valid_placement else Color(1, 0, 0, 0.5)
		for child in _ghost_piece.get_children():
			if child is TextureRect:
				child.modulate = ghost_color

## Get validity of current ghost position
func is_ghost_valid() -> bool:
	return _valid_placement

## Snap ghost to grid position (called when dropping)
func snap_ghost_to_grid(grid_pos: Vector2i, compartment_index: int) -> void:
	if _ghost_piece:
		# GameplayController will handle actual placement
		pass

## Enable/disable dragging
func set_drag_enabled(enabled: bool) -> void:
	_drag_enabled = enabled

## Set board reference for placement validation
func set_board(board_ref: Node) -> void:
	board = board_ref