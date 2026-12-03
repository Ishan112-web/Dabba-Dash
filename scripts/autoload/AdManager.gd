extends Node

## AdManager - Rewarded ad integration (post-MVP)
## Autoload singleton accessible as `AdManager`

signal ad_rewarded(placement: String)
signal ad_failed(placement: String, error: String)
signal ad_closed(placement: String)

var _ads_removed: bool = false
var _ad_loading: bool = false
var _pending_reward: String = ""

## Ad placement identifiers
const PLACEMENT_HINT = "hint"
const PLACEMENT_UNDO = "undo"
const PLACEMENT_DOUBLE_COINS = "double_coins"
const PLACEMENT_BONUS_COINS = "bonus_coins"

func _ready() -> void:
	_ads_removed = SaveManager.get_ads_removed()
	_initialize_ads()

func _initialize_ads() -> void:
	# Initialize ad SDK here (Google AdMob, Unity Ads, etc.)
	# For now, this is a stub implementation
	pass

## Check if ads are removed via IAP
func are_ads_removed() -> bool:
	return _ads_removed

func set_ads_removed(removed: bool) -> void:
	_ads_removed = removed
	SaveManager.set_ads_removed(removed)

## Show rewarded ad for a specific placement
## Returns true if ad was shown (or simulated), false if not available
func show_rewarded_ad(reward_type: String) -> bool:
	if _ads_removed:
		# Simulate ad completion for testing
		_on_ad_completed(reward_type)
		return true

	if _ad_loading:
		push_warning("Ad already loading")
		return false

	# In production, this would show actual ad
	# For development/testing, simulate ad
	_simulate_ad(reward_type)
	return true

func _simulate_ad(reward_type: String) -> void:
	_ad_loading = true
	_pending_reward = reward_type

	# Simulate ad load + watch (2 seconds)
	var tween = create_tween()
	tween.tween_callback(_on_ad_simulation_complete.bind(reward_type))
	tween.set_delay(0.5)  # Quick simulation for testing

func _on_ad_simulation_complete(reward_type: String) -> void:
	_ad_loading = false
	_on_ad_completed(reward_type)

func _on_ad_completed(reward_type: String) -> void:
	ad_rewarded.emit(reward_type)
	GameManager.add_coins(_get_reward_coins(reward_type))
	_save_ad_reward(reward_type)

func _on_ad_failed(reward_type: String, error: String) -> void:
	_ad_loading = false
	ad_failed.emit(reward_type, error)

func _on_ad_closed(reward_type: String) -> void:
	ad_closed.emit(reward_type)

func _get_reward_coins(reward_type: String) -> int:
	match reward_type:
		PLACEMENT_HINT: return 0  # Hint is the reward itself
		PLACEMENT_UNDO: return 0  # Undo is the reward itself
		PLACEMENT_DOUBLE_COINS: return GameManager.get_total_coins()  # Double current
		PLACEMENT_BONUS_COINS: return 50
		_: return 0

func _save_ad_reward(reward_type: String) -> void:
	# Track ad rewards for analytics
	var stats = SaveManager.get_statistics()
	if not stats.has("ad_rewards"):
		stats["ad_rewards"] = {}
	stats["ad_rewards"][reward_type] = stats["ad_rewards"].get(reward_type, 0) + 1
	SaveManager.set_statistics(stats)

## Check if ad is ready for placement
func is_ad_ready(placement: String) -> bool:
	if _ads_removed:
		return true
	# In production, check ad SDK readiness
	return true

## Get reward description for UI
func get_reward_description(placement: String) -> String:
	match placement:
		PLACEMENT_HINT: return LocalizationManager.translate("ad_reward_hint")
		PLACEMENT_UNDO: return LocalizationManager.translate("ad_reward_undo")
		PLACEMENT_DOUBLE_COINS: return LocalizationManager.translate("ad_reward_double_coins")
		PLACEMENT_BONUS_COINS: return LocalizationManager.translate("ad_reward_bonus_coins")
		_: return ""

## Initialize ad SDK (call on app start)
func initialize() -> void:
	# Initialize Google Mobile Ads SDK, Unity Ads, etc.
	# MobileAds.initialize() or equivalent
	pass

## Set test device IDs for ad testing
func add_test_device(device_id: String) -> void:
	# AdRequest.Builder().addTestDevice(device_id)
	pass