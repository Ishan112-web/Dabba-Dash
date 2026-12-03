extends Control
class_name TutorialOverlay

## TutorialOverlay - Full-screen tutorial hint shown at level start (levels 1-3)
## Blocks gameplay input until dismissed with a tap.

signal dismissed

var _tutorial_key: String = ""
var _panel: PanelContainer = null
var _text_label: Label = null
var _tap_label: Label = null

func _init() -> void:
	# Full-screen, blocks mouse input underneath
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	# Dim background
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# Centered panel
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.12, 0.18, 0.95)
	style.border_color = Color(0.9, 0.6, 0.2, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.content_margin_left = 32
	style.content_margin_right = 32
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	_panel.add_theme_stylebox_override("panel", style)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(vbox)

	# "TUTORIAL" header
	var header := Label.new()
	header.text = "TUTORIAL"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 20)
	header.add_theme_color_override("font_color", Color(0.9, 0.6, 0.2))
	vbox.add_child(header)

	# Tutorial text
	_text_label = Label.new()
	_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.custom_minimum_size = Vector2(560, 0)
	_text_label.add_theme_font_size_override("font_size", 26)
	_text_label.add_theme_color_override("font_color", Color(0.95, 0.95, 1))
	vbox.add_child(_text_label)

	# "Tap to continue" hint
	_tap_label = Label.new()
	_tap_label.text = "- " + LocalizationManager.translate("btn_continue") + " -"
	_tap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tap_label.add_theme_font_size_override("font_size", 18)
	_tap_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8, 0.8))
	vbox.add_child(_tap_label)

	# Center the panel on screen
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH

## Show the tutorial for a level, if it has one.
## tutorial_type comes from level data: "drag_place", "rotate", "multiple".
func show_tutorial(tutorial_type: String) -> void:
	if tutorial_type.is_empty():
		dismiss()
		return

	_tutorial_key = "tutorial_" + tutorial_type
	var text = LocalizationManager.get_text(_tutorial_key, "")
	if text.is_empty() or text == _tutorial_key:
		# Unknown tutorial type - don't block the player
		dismiss()
		return

	_text_label.text = text
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate = Color(1, 1, 1, 0)

	# Fade in
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.3)

func dismiss() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	dismissed.emit()

func _gui_input(event: InputEvent) -> void:
	# Any click or tap dismisses the tutorial
	if visible and (event is InputEventMouseButton or event is InputEventScreenTouch):
		if not event.is_pressed():
			return
		AudioManager.play_button()
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 0.2)
		tween.tween_callback(dismiss)