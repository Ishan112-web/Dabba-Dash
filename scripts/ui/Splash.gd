extends Control

## Splash - Loading screen with animated progress bar

@onready var progress_bar: ProgressBar = $VBoxContainer/ProgressBar
@onready var label: Label = $VBoxContainer/Label

func _ready() -> void:
	# Apply language
	label.text = LocalizationManager.get_text("loading", "Loading...")

	# Animate progress bar
	var tween = create_tween()
	tween.tween_property(progress_bar, "value", 100.0, 1.5)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(_on_loading_complete)

func _on_loading_complete() -> void:
	# Go to main menu
	GameManager.change_scene("res://scenes/main_menu.tscn")
