extends HBoxContainer

## Hud - Top HUD showing level, stars, moves, hints, undos

@onready var level_label: Label = $LevelLabel
@onready var star1: Label = $StarsContainer/Star1
@onready var star2: Label = $StarsContainer/Star2
@onready var star3: Label = $StarsContainer/Star3
@onready var hints_label: Label = $HintsLabel
@onready var undos_label: Label = $UndosLabel
@onready var moves_label: Label = $MovesLabel

var _current_level_id: int = 1
var _max_hints: int = 3
var _max_undos: int = 3

func _ready() -> void:
	setup_hud(_current_level_id)

	# Listen for GameManager signals
	GameManager.level_started.connect(_on_level_started)

func setup_hud(level_id: int) -> void:
	_current_level_id = level_id

	# Level label
	level_label.text = LocalizationManager.trf("hud_level", [level_id])

	# Reset stars
	star1.text = "☆"
	star2.text = "☆"
	star3.text = "☆"

	# Reset hints/undos/moves
	_max_hints = 3
	_max_undos = 3
	hints_label.text = "💡 " + str(_max_hints)
	undos_label.text = "↩️ " + str(_max_undos)
	moves_label.text = LocalizationManager.trf("hud_moves", [0])

func _on_level_started(level_id: int) -> void:
	setup_hud(level_id)

func update_moves(moves: int) -> void:
	moves_label.text = LocalizationManager.trf("hud_moves", [moves])

func update_hints(used: int) -> void:
	var remaining = max(0, _max_hints - used)
	hints_label.text = "💡 " + str(remaining)

func update_undos(used: int) -> void:
	var remaining = max(0, _max_undos - used)
	undos_label.text = "↩️ " + str(remaining)

func set_stars(stars: int) -> void:
	var stars_array = [star1, star2, star3]
	for i in range(3):
		if i < stars:
			stars_array[i].text = "⭐"
		else:
			stars_array[i].text = "☆"

func animate_star(star_index: int, filled: bool) -> void:
	var stars_array = [star1, star2, star3]
	if star_index < 0 or star_index >= 3:
		return

	var star = stars_array[star_index]
	var tween = create_tween()
	tween.tween_property(star, "scale", Vector2(1.5, 1.5), 0.2)
	tween.tween_property(star, "scale", Vector2(1.0, 1.0), 0.2)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BOUNCE)

	if filled:
		tween.tween_callback(_set_star_filled.bind(star))
		AudioManager.play_star()
	else:
		tween.tween_callback(_set_star_empty.bind(star))

func _set_star_filled(star: Label) -> void:
	star.text = "⭐"

func _set_star_empty(star: Label) -> void:
	star.text = "☆"

func show_level_stars(level_id: int) -> void:
	var stars = GameManager.get_level_stars(level_id)
	set_stars(stars)