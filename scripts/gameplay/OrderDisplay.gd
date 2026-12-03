extends VBoxContainer

## OrderDisplay - Top-left order UI showing required food items and quantities
## Updates as pieces are placed

var _current_level_id: int = 1
var _order_items: Dictionary = {}  # food_id -> {required, placed, container, count_label}
var _board: Node = null

func _ready() -> void:
	alignment = VBoxContainer.ALIGNMENT_BEGIN
	setup_order(_current_level_id)

func setup_order(level_id: int) -> void:
	_current_level_id = level_id
	clear_order()

	var order = LevelData.get_level_order(level_id)
	if order.is_empty():
		return

	# Title label
	var title = Label.new()
	title.text = LocalizationManager.translate("order_label")
	title.theme_override_font_sizes.font_size = 18
	title.theme_override_colors.font_color = Color(0.7, 0.7, 0.8, 1)
	add_child(title)

	var items_container = HBoxContainer.new()
	items_container.alignment = HBoxContainer.ALIGNMENT_CENTER
	add_child(items_container)

	for item in order:
		var food_id = item.food_id
		var quantity = item.quantity

		var container = HBoxContainer.new()
		container.alignment = HBoxContainer.ALIGNMENT_CENTER

		# Food emoji/icon
		var icon = Label.new()
		icon.text = _get_emoji_for_food(food_id)
		icon.theme_override_font_sizes.font_size = 32
		container.add_child(icon)

		# Count label (shows remaining)
		var count_label = Label.new()
		count_label.text = "×" + str(quantity)
		count_label.theme_override_font_sizes.font_size = 24
		count_label.theme_override_colors.font_color = Color(0.9, 0.9, 1, 1)
		container.add_child(count_label)

		items_container.add_child(container)

		_order_items[food_id] = {
			"required": quantity,
			"placed": 0,
			"container": container,
			"count_label": count_label,
			"icon": icon
		}

func clear_order() -> void:
	for child in get_children():
		child.queue_free()
	_order_items = {}

func update_placed_count(food_id: String, placed: int) -> void:
	if _order_items.has(food_id):
		var item = _order_items[food_id]
		item.placed = placed
		var remaining = max(0, item.required - placed)
		item.count_label.text = "×" + str(remaining)

		# Visual feedback for completed items
		if remaining == 0:
			item.icon.modulate = Color(0.5, 1, 0.5, 1)
			item.count_label.modulate = Color(0.5, 1, 0.5, 1)
		else:
			item.icon.modulate = Color(1, 1, 1, 1)
			item.count_label.modulate = Color(1, 1, 1, 1)

func get_remaining_count(food_id: String) -> int:
	if _order_items.has(food_id):
		var item = _order_items[food_id]
		return max(0, item.required - item.placed)
	return 0

func is_order_complete() -> bool:
	for food_id in _order_items:
		var item = _order_items[food_id]
		if item.placed < item.required:
			return false
	return true

func _get_emoji_for_food(food_id: String) -> String:
	match food_id:
		"roti": return "🫓"
		"sabzi": return "🥘"
		"chutney": return "🫙"
		"rice": return "🍚"
		"dal": return "🍲"
		"papad": return "🫓"
		"pickle": return "🫙"
		"salad": return "🥗"
		"sweet": return "🍮"
		"egg": return "🥚"
		_: return "?"

func refresh_from_board() -> void:
	# Recalculate placed counts from Board
	var placed_counts: Dictionary = {}
	if _board:
		for piece_id in _board.get_placed_pieces():
			var food_id = _board.get_placed_pieces()[piece_id].food_id
			placed_counts[food_id] = placed_counts.get(food_id, 0) + 1

	for food_id in _order_items:
		var placed = placed_counts.get(food_id, 0)
		update_placed_count(food_id, placed)

func set_board(board_ref: Node) -> void:
	_board = board_ref