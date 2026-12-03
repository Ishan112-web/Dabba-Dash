extends Node2D

## GameplayController - Main gameplay logic
## Integrates Board, PiecePalette, OrderDisplay, Hud, ActionBar

@onready var hud: HBoxContainer = $UI/HUD
@onready var order_display: VBoxContainer = $UI/OrderDisplay
@onready var tiffin_grid: GridContainer = $UI/TiffinGrid
@onready var piece_palette_container: HBoxContainer = $UI/PiecePalette
@onready var action_bar: HBoxContainer = $UI/ActionBar
@onready var pause_menu: Control = $UI/PauseMenu
@onready var resume_button: Button = $UI/PauseMenu/PausePanel/ResumeButton
@onready var menu_button: Button = $UI/PauseMenu/PausePanel/MenuButton
@onready var restart_button: Button = $UI/PauseMenu/PausePanel/RestartButton

# Core gameplay components (created in code)
var board: Board
var piece_palette: PiecePalette
var order_display_script: OrderDisplay
var hud_script: Hud
var action_bar_script: ActionBar
var tutorial_overlay: Control

# Grid cell references for piece placement
var _grid_cells: Array = []
var _cell_size: float = 78.0

# Drag state
var _dragging_piece: Node = null
var _drag_ghost: Node = null
var _drag_start_pos: Vector2 = Vector2(0, 0)

# Undo stack
var _undo_stack: Array[Dictionary] = []
var _max_undo_stack: int = 10

# Tutorial state
var _tutorial_step: int = 0
var _tutorial_active: bool = false

func _ready() -> void:
	_initialize_components()
	_setup_signals()
	_load_level()
	_start_gameplay_music()

	# Handle pause input
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _initialize_components() -> void:
	# Create Board instance
	board = Board.new()
	add_child(board)
	board.setup_level(GameManager.current_level_id)

	# Create PiecePalette instance and pass board reference
	piece_palette = PiecePalette.new()
	piece_palette_container.add_child(piece_palette)
	piece_palette.setup_palette(GameManager.current_level_id)
	piece_palette.set_board(board)

	# Create OrderDisplay instance
	order_display_script = OrderDisplay.new()
	order_display.add_child(order_display_script)
	order_display_script.set_board(board)
	order_display_script.setup_order(GameManager.current_level_id)

	# Create Hud instance
	hud_script = Hud.new()
	hud.add_child(hud_script)
	hud_script.setup_hud(GameManager.current_level_id)

	# Create ActionBar instance
	action_bar_script = ActionBar.new()
	action_bar.add_child(action_bar_script)

	# Create TutorialOverlay instance (on top of everything in UI)
	tutorial_overlay = TutorialOverlay.new()
	$UI.add_child(tutorial_overlay)

	# Initialize grid cells for visual representation
	_initialize_grid_cells()

func _setup_signals() -> void:
	# Board signals
	board.piece_placed.connect(_on_piece_placed)
	board.piece_removed.connect(_on_piece_removed)
	board.win_detected.connect(_on_win_detected)
	board.invalid_placement.connect(_on_invalid_placement)

	# PiecePalette signals
	piece_palette.piece_drag_started.connect(_on_palette_piece_drag_started)
	piece_palette.piece_drag_ended.connect(_on_palette_piece_drag_ended)

	# ActionBar signals
	action_bar_script.reset_requested.connect(_on_reset_requested)
	action_bar_script.hint_requested.connect(_on_hint_requested)
	action_bar_script.done_requested.connect(_on_done_requested)

	# Pause menu
	resume_button.pressed.connect(_on_resume_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	# GameManager signals
	GameManager.level_started.connect(_on_level_started)

func _initialize_grid_cells() -> void:
	_grid_cells = []
	tiffin_grid.clear_children()
	tiffin_grid.columns = 8

	for y in range(8):
		var row: Array[Panel] = []
		for x in range(8):
			var cell = Panel.new()
			cell.custom_minimum_size = Vector2(_cell_size, _cell_size)
			cell.add_theme_stylebox_override("panel", _create_cell_style(x, y))
			tiffin_grid.add_child(cell)
			row.append(cell)
		_grid_cells.append(row)

func _create_cell_style(x: int, y: int) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.2, 1)
	style.border_width_bottom = 1
	style.border_width_top = 1
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_color = Color(0.3, 0.3, 0.35, 1)

	# Check if cell is in a compartment
	var in_compartment = false
	var compartment_index = -1
	var comps = board.get_compartments()
	for i in range(comps.size()):
		var comp = comps[i]
		if comp.has_point(Vector2i(x, y)):
			in_compartment = true
			compartment_index = i
			break

	if in_compartment:
		style.bg_color = Color(0.2, 0.18, 0.15, 1)
		style.border_color = Color(0.5, 0.4, 0.3, 1)

	# Check if cell is blocked
	if board.get_grid()[y][x] == -1:
		style.bg_color = Color(0.1, 0.1, 0.12, 1)
		style.border_color = Color(0.2, 0.2, 0.25, 1)

	return style

func _load_level() -> void:
	# Level is loaded in _initialize_components via Board.setup_level()
	_show_tutorial_if_any()

func _show_tutorial_if_any() -> void:
	if tutorial_overlay == null:
		return
	var tutorial_type: String = LevelData.get_level_tutorial(GameManager.current_level_id)
	tutorial_overlay.show_tutorial(tutorial_type)

func _start_gameplay_music() -> void:
	AudioManager.play_gameplay_music()

func _on_level_started(level_id: int) -> void:
	_reload_level()

func _reload_level() -> void:
	GameManager.moves_used = 0
	GameManager.hints_used = 0
	GameManager.undos_used = 0
	_undo_stack.clear()

	# Reset board
	board.setup_level(GameManager.current_level_id)

	# Reset palette
	piece_palette.setup_palette(GameManager.current_level_id)

	# Reset order display
	order_display_script.set_board(board)
	order_display_script.setup_order(GameManager.current_level_id)

	# Reset HUD
	hud_script.setup_hud(GameManager.current_level_id)

	# Reset grid visuals
	_initialize_grid_cells()
	_refresh_all_pieces()

	# Reset action bar
	action_bar_script.set_hints_used(0)
	action_bar_script.set_undos_used(0)

	# Show tutorial again if this level has one
	_show_tutorial_if_any()

	# Restart music
	AudioManager.play_gameplay_music()

func _on_piece_placed(piece_id: int, compartment_index: int, grid_pos: Vector2i, rotation: int) -> void:
	# Push to undo stack
	_undo_stack.append({
		"action": "place",
		"piece_id": piece_id,
		"food_id": board.get_placed_pieces()[piece_id].food_id,
		"compartment_index": compartment_index,
		"grid_pos": grid_pos,
		"rotation": rotation
	})
	if _undo_stack.size() > _max_undo_stack:
		_undo_stack.pop_front()

	# Update move counter
	GameManager.increment_moves()
	hud_script.update_moves(GameManager.get_moves_used())

	# Update order display
	var food_id = board.get_placed_pieces()[piece_id].food_id
	var placed_counts = _count_placed_by_food()
	order_display_script.update_placed_count(food_id, placed_counts.get(food_id, 0))

	# Visual: add piece to grid cell
	_add_piece_to_grid(piece_id)

	# Play sound
	AudioManager.play_place()

	# Check if this piece came from palette (remove from palette)
	# The palette handles this via drag_ended signal

func _on_piece_removed(piece_id: int) -> void:
	# Update move counter (undo reduces move count)
	# Handled by GameManager.increment_undos()

	# Update order display
	var placed_counts = _count_placed_by_food()
	for food_id in placed_counts:
		order_display_script.update_placed_count(food_id, placed_counts[food_id])

	# Visual: remove piece from grid
	_remove_piece_from_grid(piece_id)

	# Play sound
	AudioManager.play_undo()

func _on_win_detected(stars: int, moves_used: int, empty_cells: int) -> void:
	# Animate stars
	hud_script.animate_star(0, true)
	var tween = create_tween()
	tween.set_delay(0.3)
	tween.tween_callback(hud_script.animate_star.bind(1, stars >= 2))
	if stars >= 3:
		tween.set_delay(0.6)
		tween.tween_callback(hud_script.animate_star.bind(2, true))

	# Complete level after animation
	var complete_tween = create_tween()
	complete_tween.set_delay(1.2)
	complete_tween.tween_callback(_complete_level.bind(stars, moves_used))

func _complete_level(stars: int, moves: int) -> void:
	GameManager.complete_level(stars, moves)

func _on_invalid_placement(reason: String) -> void:
	AudioManager.play_error()
	# Visual feedback could be added here (shake, flash, etc.)

func _on_palette_piece_drag_started(piece: Node) -> void:
	_dragging_piece = piece
	_drag_start_pos = piece.global_position

	# Create ghost piece for dragging
	_create_drag_ghost(piece)

	# Hide original piece
	piece.modulate = Color(1, 1, 1, 0.3)

	# Disable other palette pieces during drag
	_set_palette_pieces_interactive(false, piece)

func _on_palette_piece_drag_ended(piece: Node, grid_pos: Vector2i, compartment_index: int, rotation: int) -> void:
	_dragging_piece = null

	# Remove ghost
	if _drag_ghost:
		_drag_ghost.queue_free()
		_drag_ghost = null

	# Show original piece
	piece.modulate = Color(1, 1, 1, 1)

	# Re-enable palette pieces
	_set_palette_pieces_interactive(true)

	# Try to place the piece
	if compartment_index >= 0:
		var piece_id = board.place_piece(piece.food_id, compartment_index, grid_pos, rotation)
		if piece_id > 0:
			# Successfully placed - piece is removed from palette automatically
			pass
		else:
			# Failed - return to palette position
			_return_piece_to_palette(piece)
	else:
		# Dropped outside grid - return to palette
		_return_piece_to_palette(piece)

func _create_drag_ghost(piece: Node) -> void:
	_drag_ghost = piece.duplicate()
	get_tree().root.add_child(_drag_ghost)
	_drag_ghost.global_position = piece.global_position

	# Make ghost semi-transparent
	for child in _drag_ghost.get_children():
		if child is ColorRect:
			child.color = Color(child.color.r, child.color.g, child.color.b, 0.5)
		if child is Node2D:
			child.modulate = Color(1, 1, 1, 0.5)

func _return_piece_to_palette(piece: Node) -> void:
	# Animate back to original position
	var tween = create_tween()
	tween.tween_property(piece, "global_position", _drag_start_pos, 0.3)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)

func _set_palette_pieces_interactive(enabled: bool, exclude: Node = null) -> void:
	for child in piece_palette.get_children():
		if child != exclude and child.has_method("set_drag_enabled"):
			child.set_drag_enabled(enabled)

func _count_placed_by_food() -> Dictionary:
	var counts: Dictionary = {}
	for piece_id in board.get_placed_pieces():
		var food_id = board.get_placed_pieces()[piece_id].food_id
		counts[food_id] = counts.get(food_id, 0) + 1
	return counts

func _add_piece_to_grid(piece_id: int) -> void:
	var piece = board.get_placed_pieces()[piece_id]
	var cells = piece.cells

	for pos in cells:
		if pos.x >= 0 and pos.x < 8 and pos.y >= 0 and pos.y < 8:
			var cell = _grid_cells[pos.y][pos.x]
			# Create piece visual in cell
			var piece_visual = _create_piece_visual(piece.food_id, piece.rotation)
			piece_visual.name = "Piece_" + str(piece_id)
			cell.add_child(piece_visual)
			# Center in cell
			piece_visual.position = Vector2(_cell_size / 2, _cell_size / 2)

func _remove_piece_from_grid(piece_id: int) -> void:
	for y in range(8):
		for x in range(8):
			var cell = _grid_cells[y][x]
			var piece_node = cell.get_node_or_null("Piece_" + str(piece_id))
			if piece_node:
				piece_node.queue_free()

func _refresh_all_pieces() -> void:
	# Clear all piece visuals
	for y in range(8):
		for x in range(8):
			var cell = _grid_cells[y][x]
			for child in cell.get_children():
				if child.name.begins_with("Piece_"):
					child.queue_free()

	# Re-add all placed pieces
	for piece_id in board.get_placed_pieces():
		_add_piece_to_grid(piece_id)

func _create_piece_visual(food_id: String, rotation: int) -> Node2D:
	var piece = Piece.new()
	piece.food_id = food_id
	piece.is_palette_piece = false
	piece.set_board(board)
	piece.set_rotation(rotation)
	piece.set_cell_size(_cell_size * 0.9)  # Slightly smaller in grid
	return piece

func _on_reset_requested() -> void:
	# Show confirmation dialog (for now, just reload)
	_reload_level()

func _on_hint_requested() -> void:
	if GameManager.hints_used >= 3:
		# Show ad for hint
		if AdManager.show_rewarded_ad(AdManager.PLACEMENT_HINT):
			GameManager.increment_hints()
			hud_script.update_hints(GameManager.get_hints_used())
			action_bar_script.set_hints_used(GameManager.hints_used)
			_show_hint()
	else:
		GameManager.increment_hints()
		hud_script.update_hints(GameManager.get_hints_used())
		action_bar_script.set_hints_used(GameManager.hints_used)
		_show_hint()

func _show_hint() -> void:
	var hint = board.find_hint()
	if not hint.is_empty():
		# Highlight the suggested placement
		var food_id = hint.food_id
		var comp_idx = hint.compartment_index
		var grid_pos = hint.grid_pos
		var rotation = hint.rotation

		# Visual feedback: flash the target cells
		var check = board.can_place(food_id, comp_idx, grid_pos, rotation)
		if check.can_place:
			for pos in check.cells:
				if pos.x >= 0 and pos.x < 8 and pos.y >= 0 and pos.y < 8:
					var cell = _grid_cells[pos.y][pos.x]
					var tween = create_tween()
					tween.tween_property(cell, "modulate", Color(0, 1, 0, 1), 0.2)
					tween.tween_property(cell, "modulate", Color(1, 1, 1, 1), 0.2)
					tween.set_loops(3)

		AudioManager.play_hint()
	else:
		# No valid hint found
		AudioManager.play_error()

func _on_done_requested() -> void:
	# Check win condition manually
	var placed_counts = _count_placed_by_food()
	var all_placed = true
	for order_item in LevelData.get_level_order(GameManager.current_level_id):
		var food_id = order_item.food_id
		var required = order_item.quantity
		var placed = placed_counts.get(food_id, 0)
		if placed < required:
			all_placed = false
			break

	if all_placed:
		# Trigger win detection
		board._check_win()
	else:
		AudioManager.play_error()
		# Show "order incomplete" feedback

func _on_resume_pressed() -> void:
	AudioManager.play_button()
	_toggle_pause()

func _on_menu_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/main_menu.tscn")

func _on_restart_pressed() -> void:
	AudioManager.play_button()
	_reload_level()
	_toggle_pause()

func _toggle_pause() -> void:
	var paused = not pause_menu.visible
	pause_menu.visible = paused
	if paused:
		AudioManager.pause_music()
	else:
		AudioManager.resume_music()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		_toggle_pause()

	# Handle drag ghost movement
	if _dragging_piece and _drag_ghost:
		var mouse_pos = get_global_mouse_position()
		_drag_ghost.global_position = mouse_pos

		# Check validity and update ghost color
		var grid_pos = _screen_to_grid(mouse_pos)
		var compartment_index = _get_compartment_at_screen(mouse_pos)

		var food_id = _dragging_piece.food_id
		var check = board.can_place(food_id, compartment_index, grid_pos, _dragging_piece.get_rotation())

		var ghost_color = Color(0, 1, 0, 0.5) if check.can_place else Color(1, 0, 0, 0.5)
		for child in _drag_ghost.get_children():
			if child is ColorRect:
				child.color = ghost_color

func _screen_to_grid(screen_pos: Vector2) -> Vector2i:
	# Convert screen position to grid coordinates
	# Get the grid's top-left in global coordinates
	var grid_global_pos = tiffin_grid.get_global_transform().origin
	var relative_pos = screen_pos - grid_global_pos

	var x = int(relative_pos.x / _cell_size)
	var y = int(relative_pos.y / _cell_size)

	return Vector2i(clamp(x, 0, 7), clamp(y, 0, 7))

func _get_compartment_at_screen(screen_pos: Vector2) -> int:
	var grid_pos = _screen_to_grid(screen_pos)
	return board.get_compartment_at(grid_pos)

## Undo last move
func undo_last_move() -> void:
	if _undo_stack.is_empty():
		return

	var last_action = _undo_stack.pop_back()
	if last_action.action == "place":
		var piece_id = last_action.piece_id
		if board.remove_piece(piece_id):
			GameManager.increment_undos()
			hud_script.update_undos(GameManager.get_undos_used())
			action_bar_script.set_undos_used(GameManager.undos_used)
			AudioManager.play_undo()

func _process(delta: float) -> void:
	# Update drag ghost position if dragging
	if _dragging_piece and _drag_ghost:
		var mouse_pos = get_global_mouse_position()
		_drag_ghost.global_position = mouse_pos