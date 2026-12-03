extends Control

## SettingsMenu - Settings screen

@onready var close_button: Button = $Panel/CloseButton
@onready var sound_fx_toggle: CheckButton = $Panel/ScrollContainer/SettingsContainer/AudioSection/SoundFXContainer/SoundFXToggle
@onready var music_toggle: CheckButton = $Panel/ScrollContainer/SettingsContainer/AudioSection/MusicContainer/MusicToggle
@onready var sound_volume_slider: HSlider = $Panel/ScrollContainer/SettingsContainer/AudioSection/SoundVolumeContainer/SoundVolumeSlider
@onready var sound_volume_label: Label = $Panel/ScrollContainer/SettingsContainer/AudioSection/SoundVolumeContainer/SoundVolumeLabel
@onready var music_volume_slider: HSlider = $Panel/ScrollContainer/SettingsContainer/AudioSection/MusicVolumeContainer/MusicVolumeSlider
@onready var music_volume_label: Label = $Panel/ScrollContainer/SettingsContainer/AudioSection/MusicVolumeContainer/MusicVolumeLabel
@onready var haptics_toggle: CheckButton = $Panel/ScrollContainer/SettingsContainer/GameplaySection/HapticsContainer/HapticsToggle
@onready var language_button: Button = $Panel/ScrollContainer/SettingsContainer/GameplaySection/LanguageContainer/LanguageButton
@onready var remove_ads_button: Button = $Panel/ScrollContainer/SettingsContainer/AccountSection/RemoveAdsContainer/RemoveAdsButton
@onready var reset_progress_button: Button = $Panel/ScrollContainer/SettingsContainer/AccountSection/ResetProgressContainer/ResetProgressButton

func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	sound_fx_toggle.toggled.connect(_on_sound_fx_toggled)
	music_toggle.toggled.connect(_on_music_toggled)
	sound_volume_slider.value_changed.connect(_on_sound_volume_changed)
	music_volume_slider.value_changed.connect(_on_music_volume_changed)
	haptics_toggle.toggled.connect(_on_haptics_toggled)
	language_button.pressed.connect(_on_language_pressed)
	remove_ads_button.pressed.connect(_on_remove_ads_pressed)
	reset_progress_button.pressed.connect(_on_reset_progress_pressed)

	# Listen for language changes
	LocalizationManager.language_changed.connect(_update_language_display)

	# Load current settings
	_load_settings()

func _load_settings() -> void:
	sound_fx_toggle.button_pressed = GameManager.sound_enabled
	music_toggle.button_pressed = GameManager.music_enabled
	sound_volume_slider.value = AudioManager.get_sfx_volume()
	music_volume_slider.value = AudioManager.get_music_volume()
	haptics_toggle.button_pressed = GameManager.haptics_enabled
	_update_language_display(LocalizationManager.current_language)
	_update_sound_volume_label()
	_update_music_volume_label()

	# Update remove ads button
	if GameManager.ads_removed:
		remove_ads_button.text = LocalizationManager.translate("settings_ads") + " (Purchased)"
		remove_ads_button.disabled = true

func _update_language_display(lang: String) -> void:
	language_button.text = lang.to_upper()

func _update_sound_volume_label() -> void:
	sound_volume_label.text = LocalizationManager.translate("settings_sound") + " Volume: " + str(int(sound_volume_slider.value * 100)) + "%"

func _update_music_volume_label() -> void:
	music_volume_label.text = LocalizationManager.translate("settings_music") + " Volume: " + str(int(music_volume_slider.value * 100)) + "%"

func _on_close_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/main_menu.tscn")

func _on_sound_fx_toggled(pressed: bool) -> void:
	AudioManager.play_button()
	GameManager.set_sound_enabled(pressed)
	AudioManager.set_sound_enabled(pressed)

func _on_music_toggled(pressed: bool) -> void:
	AudioManager.play_button()
	GameManager.set_music_enabled(pressed)
	AudioManager.set_music_enabled(pressed)

func _on_sound_volume_changed(value: float) -> void:
	AudioManager.set_sfx_volume(value)
	_update_sound_volume_label()

func _on_music_volume_changed(value: float) -> void:
	AudioManager.set_music_volume(value)
	_update_music_volume_label()

func _on_haptics_toggled(pressed: bool) -> void:
	AudioManager.play_button()
	GameManager.set_haptics_enabled(pressed)

func _on_language_pressed() -> void:
	AudioManager.play_button()
	var new_lang = "hi" if LocalizationManager.current_language == "en" else "en"
	LocalizationManager.set_language(new_lang)
	GameManager.set_language(new_lang)

func _on_remove_ads_pressed() -> void:
	AudioManager.play_button()
	# TODO: Implement IAP for remove ads
	# For now, simulate purchase
	GameManager.ads_removed = true
	SaveManager.set_ads_removed(true)
	remove_ads_button.text = LocalizationManager.translate("settings_ads") + " (Purchased)"
	remove_ads_button.disabled = true

func _on_reset_progress_pressed() -> void:
	AudioManager.play_error()
	# TODO: Show confirmation dialog
	# For now, just reset
	_confirm_reset()

func _confirm_reset() -> void:
	GameManager.reset_game()
	_load_settings()
	# Show feedback
	AudioManager.play_complete()