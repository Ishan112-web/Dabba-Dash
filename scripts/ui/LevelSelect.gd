extends Control

## LevelSelect - Level selection screen

@onready var back_button: Button = $UI/TopBar/BackButton
@onready var coins_label: Label = $UI/TopBar/CoinsContainer/CoinsLabel
@onready var levels_grid: GridContainer = $UI/ScrollContainer/LevelsGrid

const LEVELS_PER_CHAPTER = 15
const TOTAL_LEVELS = 50

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	GameManager.level_completed.connect(_refresh_levels)

	_refresh_levels()
	_update_coins()

func _refresh_levels() -> void:
	levels_grid.clear_children()

	var unlocked = GameManager.unlocked_level
	var total_stars = GameManager.get_total_stars()

	# Create chapter headers and levels
	for chapter_idx in range(4):
		var chapter_start = chapter_idx * LEVELS_PER_CHAPTER + 1
		var chapter_end = min(chapter_start + LEVELS_PER_CHAPTER - 1, TOTAL_LEVELS)

		# Chapter header
		var chapter_names = [
			LocalizationManager.translate("chapter_home_kitchen"),
			LocalizationManager.translate("chapter_school_tiffin"),
			LocalizationManager.translate("chapter_office_lunch"),
			LocalizationManager.translate("chapter_festival_feast")
		]

		var header = HBoxContainer.new()
		header.custom_minimum_size = Vector2(960, 50)
		header.add_theme_stylebox_override("panel", _create_header_style())

		var label = Label.new()
		label.text = "  " + chapter_names[chapter_idx] + "  (" + str(chapter_start) + "-" + str(chapter_end) + ")"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.theme_override_font_sizes.font_size = 20
		label.theme_override_colors.font_color = Color(0.9, 0.6, 0.2, 1)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(label)

		levels_grid.add_child(header)

		# Level buttons for this chapter
		for level_id in range(chapter_start, chapter_end + 1):
			var btn = _create_level_button(level_id, level_id <= unlocked)
			levels_grid.add_child(btn)

func _create_level_button(level_id: int, unlocked: bool) -> Button:
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(160, 160)
	btn.flat = true

	var vbox = VBoxContainer.new()
	vbox.layout_mode = Control.LayoutMode.ANCHORED
	vbox.anchors_preset = Control.LayoutPreset.FULL_RECT
	vbox.alignment = VBoxContainer.ALIGNMENT_CENTER
	btn.add_child(vbox)

	var number_label = Label.new()
	number_label.text = str(level_id)
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.theme_override_font_sizes.font_size = 36
	number_label.theme_override_colors.font_color = Color(1, 1, 1, 1) if unlocked else Color(0.5, 0.5, 0.5, 1)
	vbox.add_child(number_label)

	var stars_container = HBoxContainer.new()
	stars_container.alignment = HBoxContainer.ALIGNMENT_CENTER
	vbox.add_child(stars_container)

	var stars = GameManager.get_level_stars(level_id)
	for i in range(3):
		var star = Label.new()
		if i < stars:
			star.text = "⭐"
		else:
			star.text = "☆"
		star.theme_override_font_sizes.font_size = 20
		star.modulate = Color(1, 1, 1, 1) if (unlocked and i < stars) else Color(0.5, 0.5, 0.5, 1)
		stars_container.add_child(star)

	var lock_label = Label.new()
	lock_label.text = "🔒"
	lock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lock_label.theme_override_font_sizes.font_size = 32
	lock_label.visible = not unlocked
	vbox.add_child(lock_label)

	if unlocked:
		btn.add_theme_stylebox_override("normal", _create_level_button_style())
		btn.add_theme_stylebox_override("hover", _create_level_button_style(true))
		btn.add_theme_stylebox_override("pressed", _create_level_button_style(false, true))
		btn.pressed.connect(_on_level_pressed.bind(level_id))
	else:
		btn.add_theme_stylebox_override("normal", _create_level_button_style_locked())
		btn.disabled = true

	return btn

func _create_level_button_style(hover: bool = false, pressed: bool = false) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	if pressed:
		style.bg_color = Color(0.7, 0.45, 0.15, 1)
		style.border_color = Color(0.6, 0.4, 0.1, 1)
	elif hover:
		style.bg_color = Color(0.25, 0.25, 0.3, 1)
		style.border_color = Color(0.9, 0.6, 0.2, 1)
	else:
		style.bg_color = Color(0.15, 0.15, 0.2, 1)
		style.border_color = Color(0.4, 0.4, 0.5, 1)

	style.border_width_bottom = 2
	style.border_width_top = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12

	return style

func _create_level_button_style_locked() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.15, 1)
	style.border_width_bottom = 2
	style.border_width_top = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_color = Color(0.3, 0.3, 0.35, 1)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	return style

func _create_header_style() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.12, 0.18, 1)
	style.border_width_bottom = 1
	style.border_color = Color(0.9, 0.6, 0.2, 0.5)
	return style

func _on_back_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/main_menu.tscn")

func _on_level_pressed(level_id: int) -> void:
	AudioManager.play_button()
	GameManager.start_level(level_id)

func _update_coins() -> void:
	coins_label.text = str(GameManager.get_total_coins())