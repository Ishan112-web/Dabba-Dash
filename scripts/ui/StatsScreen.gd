extends Control

## StatsScreen - Statistics screen

@onready var back_button: Button = $Panel/BottomButtons/BackButton
@onready var total_stars_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/TotalStarsCard/TotalStarsValue
@onready var total_coins_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/TotalCoinsCard/TotalCoinsValue
@onready var levels_completed_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/LevelsCompletedCard/LevelsCompletedValue
@onready var perfect_packs_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/PerfectPacksCard/PerfectPacksValue
@onready var play_time_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/PlayTimeCard/PlayTimeValue
@onready var hints_used_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/HintsUsedCard/HintsUsedValue
@onready var undos_used_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/UndosUsedCard/UndosUsedValue
@onready var current_level_value: Label = $Panel/ScrollContainer/StatsContainer/OverviewSection/OverviewGrid/CurrentLevelCard/CurrentLevelValue
@onready var progress_grid: GridContainer = $Panel/ScrollContainer/StatsContainer/ProgressSection/ProgressGrid

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	GameManager.level_completed.connect(_refresh_stats)

	_refresh_stats()

func _refresh_stats() -> void:
	var stats = SaveManager.get_statistics()

	total_stars_value.text = str(GameManager.get_total_stars())
	total_coins_value.text = str(GameManager.get_total_coins())
	levels_completed_value.text = str(stats.get("levels_completed", 0))
	perfect_packs_value.text = str(stats.get("perfect_packs", 0))

	var play_time = stats.get("total_play_time", 0.0)
	var hours = int(play_time / 3600)
	var minutes = int((play_time % 3600) / 60)
	if hours > 0:
		play_time_value.text = str(hours) + "h " + str(minutes) + "m"
	else:
		play_time_value.text = str(minutes) + "m"

	hints_used_value.text = str(stats.get("hints_used", 0))
	undos_used_value.text = str(stats.get("undos_used", 0))
	current_level_value.text = str(GameManager.current_level_id)

	_refresh_chapter_progress()

func _refresh_chapter_progress() -> void:
	progress_grid.clear_children()

	var chapters = [
		{"id": "home_kitchen", "name": LocalizationManager.translate("chapter_home_kitchen"), "start": 1, "end": 15},
		{"id": "school_tiffin", "name": LocalizationManager.translate("chapter_school_tiffin"), "start": 16, "end": 30},
		{"id": "office_lunch", "name": LocalizationManager.translate("chapter_office_lunch"), "start": 31, "end": 45},
		{"id": "festival_feast", "name": LocalizationManager.translate("chapter_festival_feast"), "start": 46, "end": 50}
	]

	for chapter in chapters:
		var container = VBoxContainer.new()
		container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		progress_grid.add_child(container)

		var header = HBoxContainer.new()
		container.add_child(header)

		var name_label = Label.new()
		name_label.text = chapter.name
		name_label.theme_override_font_sizes.font_size = 20
		name_label.theme_override_colors.font_color = Color(0.9, 0.9, 1, 1)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(name_label)

		var stars_earned = 0
		var stars_possible = (chapter.end - chapter.start + 1) * 3

		for level_id in range(chapter.start, chapter.end + 1):
			stars_earned += GameManager.get_level_stars(level_id)

		var progress_label = Label.new()
		progress_label.text = str(stars_earned) + " / " + str(stars_possible) + " ⭐"
		progress_label.theme_override_font_sizes.font_size = 18
		progress_label.theme_override_colors.font_color = Color(0.9, 0.6, 0.2, 1)
		header.add_child(progress_label)

		# Progress bar
		var progress_bar = ProgressBar.new()
		progress_bar.min_value = 0
		progress_bar.max_value = stars_possible
		progress_bar.value = stars_earned
		progress_bar.custom_minimum_size = Vector2(0, 16)
		progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		container.add_child(progress_bar)

func _on_back_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/main_menu.tscn")