extends HBoxContainer

## ActionBar - Bottom action buttons: Reset, Hint, Done

@onready var reset_button: Button = $ResetButton
@onready var hint_button: Button = $HintButton
@onready var done_button: Button = $DoneButton

signal reset_requested
signal hint_requested
signal done_requested

var _hints_used: int = 0
var _undos_used: int = 0
var _max_hints: int = 3
var _max_undos: int = 3

func _ready() -> void:
	reset_button.pressed.connect(_on_reset_pressed)
	hint_button.pressed.connect(_on_hint_pressed)
	done_button.pressed.connect(_on_done_pressed)

	# Set button texts from localization
	reset_button.text = LocalizationManager.translate("btn_reset")
	hint_button.text = LocalizationManager.translate("btn_hint")
	done_button.text = LocalizationManager.translate("btn_done")

func _on_reset_pressed() -> void:
	AudioManager.play_button()
	reset_requested.emit()

func _on_hint_pressed() -> void:
	AudioManager.play_button()
	hint_requested.emit()

func _on_done_pressed() -> void:
	AudioManager.play_button()
	done_requested.emit()

func set_hints_used(count: int) -> void:
	_hints_used = count
	_update_hint_button()

func set_undos_used(count: int) -> void:
	_undos_used = count
	# Undo button state handled by GameplayController

func _update_hint_button() -> void:
	if _hints_used >= _max_hints:
		hint_button.disabled = false  # Can watch ad for hint
		hint_button.text = LocalizationManager.translate("btn_hint") + " (Ad)"
	else:
		hint_button.disabled = false
		hint_button.text = LocalizationManager.translate("btn_hint")

func set_max_hints(max_h: int) -> void:
	_max_hints = max_h

func set_max_undos(max_u: int) -> void:
	_max_undos = max_u

func set_buttons_enabled(enabled: bool) -> void:
	reset_button.disabled = not enabled
	hint_button.disabled = not enabled
	done_button.disabled = not enabled