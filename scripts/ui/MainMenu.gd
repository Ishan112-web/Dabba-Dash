extends Control

## MainMenu - Main menu screen logic

@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var levels_button: Button = $VBoxContainer/LevelsButton
@onready var daily_button: Button = $VBoxContainer/DailyButton
@onready var customize_button: Button = $VBoxContainer/CustomizeButton
@onready var settings_button: Button = $TopBar/SettingsButton
@onready var stats_button: Button = $TopBar/StatsButton
@onready var language_button: Button = $LanguageToggle/LanguageButton
@onready var language_label: Label = $LanguageToggle/LanguageLabel
@onready var language_button_label: Label = $LanguageToggle/LanguageButton/LanguageButtonLabel

func _ready() -> void:
	# Connect signals
	play_button.pressed.connect(_on_play_pressed)
	levels_button.pressed.connect(_on_levels_pressed)
	daily_button.pressed.connect(_on_daily_pressed)
	customize_button.pressed.connect(_on_customize_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	stats_button.pressed.connect(_on_stats_pressed)
	language_button.pressed.connect(_on_language_pressed)

	# Listen for language changes
	LocalizationManager.language_changed.connect(_update_language_display)

	# Initial language display
	_update_language_display(LocalizationManager.current_language)

	# Start menu music
	AudioManager.play_menu_music()

	# Update daily button state
	_update_daily_button()

	# Check if we just completed a level (for animation)
	GameManager.level_completed.connect(_on_level_completed)

func _update_language_display(lang: String) -> void:
	var name = LocalizationManager.get_language_name(lang)
	language_button_label.text = lang.to_upper()
	language_label.text = LocalizationManager.translate("settings_language") + ":"

func _update_daily_button() -> void:
	# Daily challenge unlocks after level 10
	var unlocked = GameManager.unlocked_level > 10
	daily_button.disabled = not unlocked
	if unlocked:
		daily_button.get_node("DailyButtonLabel").theme_override_colors.font_color = Color(0.9, 0.9, 1, 1)
	else:
		daily_button.get_node("DailyButtonLabel").theme_override_colors.font_color = Color(0.6, 0.6, 0.7, 1)

func _on_play_pressed() -> void:
	AudioManager.play_button()
	GameManager.start_level(GameManager.unlocked_level)

func _on_levels_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/level_select.tscn")

func _on_daily_pressed() -> void:
	AudioManager.play_button()
	# TODO: Implement daily challenge scene
	GameManager.change_scene("res://scenes/daily_challenge.tscn")

func _on_customize_pressed() -> void:
	AudioManager.play_button()
	# TODO: Implement customize scene
	GameManager.change_scene("res://scenes/customize.tscn")

func _on_settings_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/settings.tscn")

func _on_stats_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/stats.tscn")

func _on_language_pressed() -> void:
	AudioManager.play_button()
	var new_lang = "hi" if LocalizationManager.current_language == "en" else "en"
	LocalizationManager.set_language(new_lang)
	GameManager.set_language(new_lang)

func _on_level_completed(level_id: int, stars: int, moves: int) -> void:
	# Daily button might unlock now
	_update_daily_button()