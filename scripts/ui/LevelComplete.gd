extends Control

## LevelComplete - Level completion screen

@onready var title: Label = $Panel/Title
@onready var star1: Label = $Panel/StarsContainer/Star1
@onready var star2: Label = $Panel/StarsContainer/Star2
@onready var star3: Label = $Panel/StarsContainer/Star3
@onready var perfect_pack_label: Label = $Panel/PerfectPackLabel
@onready var coins_label: Label = $Panel/RewardsContainer/CoinsContainer/CoinsLabel
@onready var star_bonus_label: Label = $Panel/RewardsContainer/StarBonusLabel
@onready var next_button: Button = $Panel/ButtonsContainer/NextButton
@onready var replay_button: Button = $Panel/ButtonsContainer/ReplayButton
@onready var menu_button: Button = $Panel/ButtonsContainer/MenuButton
@onready var double_coins_button: Button = $Panel/ButtonsContainer/DoubleCoinsButton

var _stars_earned: int = 0
var _coins_earned: int = 0
var _perfect_pack: bool = false
var _animating: bool = false

func _ready() -> void:
	next_button.pressed.connect(_on_next_pressed)
	replay_button.pressed.connect(_on_replay_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	double_coins_button.pressed.connect(_on_double_coins_pressed)

	# Listen for level completion
	GameManager.level_completed.connect(_on_level_completed)

	# Hide initially
	visible = false

func _on_level_completed(level_id: int, stars: int, moves: int) -> void:
	_stars_earned = stars
	_perfect_pack = (stars == 3)

	# Calculate coins
	_coins_earned = 10 + (stars * 10)
	if _perfect_pack:
		_coins_earned += 20

	# Update UI text
	title.text = LocalizationManager.translate("level_complete")
	perfect_pack_label.text = LocalizationManager.translate("perfect_pack")
	perfect_pack_label.visible = _perfect_pack
	coins_label.text = "+" + str(_coins_earned)
	star_bonus_label.text = LocalizationManager.trf("stars_earned", [stars]) + " | " + LocalizationManager.trf("coins_earned", [_coins_earned])
	star_bonus_label.visible = true

	next_button.text = LocalizationManager.translate("btn_next")
	replay_button.text = LocalizationManager.translate("btn_replay")
	menu_button.text = LocalizationManager.translate("btn_menu")
	double_coins_button.text = LocalizationManager.translate("ad_reward_double_coins")

	# Show and animate
	visible = true
	_animate_stars()

	# Show double coins button if ads not removed
	double_coins_button.visible = not GameManager.ads_removed

	# Hide next button if last level
	next_button.visible = GameManager.current_level_id < GameManager.unlocked_level

func _animate_stars() -> void:
	_animating = true
	var stars = [star1, star2, star3]

	for i in range(3):
		var star = stars[i]
		var delay = i * 0.3
		var tween = create_tween()
		tween.set_delay(delay)
		tween.tween_property(star, "scale", Vector2(1.5, 1.5), 0.2)
		tween.tween_property(star, "scale", Vector2(1.0, 1.0), 0.2)
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_BOUNCE)

		if i < _stars_earned:
			tween.tween_callback(_set_star_filled.bind(star))
		else:
			tween.tween_callback(_set_star_empty.bind(star))

	var final_tween = create_tween()
	final_tween.set_delay(1.0)
	final_tween.tween_callback(_on_animation_complete)

func _set_star_filled(star: Label) -> void:
	star.text = "⭐"
	AudioManager.play_star()

func _set_star_empty(star: Label) -> void:
	star.text = "☆"

func _on_animation_complete() -> void:
	_animating = false
	AudioManager.play_level_complete_music()

func _on_next_pressed() -> void:
	AudioManager.play_button()
	var next_level = GameManager.current_level_id + 1
	if next_level <= GameManager.unlocked_level:
		GameManager.start_level(next_level)
	else:
		GameManager.change_scene("res://scenes/level_select.tscn")

func _on_replay_pressed() -> void:
	AudioManager.play_button()
	GameManager.start_level(GameManager.current_level_id)

func _on_menu_pressed() -> void:
	AudioManager.play_button()
	GameManager.change_scene("res://scenes/main_menu.tscn")

func _on_double_coins_pressed() -> void:
	AudioManager.play_button()
	if AdManager.show_rewarded_ad(AdManager.PLACEMENT_DOUBLE_COINS):
		double_coins_button.disabled = true
		double_coins_button.text = LocalizationManager.translate("ad_watching")