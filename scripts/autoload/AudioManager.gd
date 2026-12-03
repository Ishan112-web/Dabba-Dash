extends Node

## AudioManager - Sound and music control
## Autoload singleton accessible as `AudioManager`

signal music_changed(track_name: String)

var sound_enabled: bool = true
var music_enabled: bool = true

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _max_sfx_channels: int = 8
var _current_music: String = ""
var _music_volume: float = 0.5
var _sfx_volume: float = 1.0

## Sound effect paths (to be populated with actual assets)
var sfx_paths: Dictionary = {
	"place": "res://assets/audio/sfx/place.wav",
	"rotate": "res://assets/audio/sfx/rotate.wav",
	"error": "res://assets/audio/sfx/error.wav",
	"complete": "res://assets/audio/sfx/complete.wav",
	"button": "res://assets/audio/sfx/button.wav",
	"star": "res://assets/audio/sfx/star.wav",
	"coin": "res://assets/audio/sfx/coin.wav",
	"hint": "res://assets/audio/sfx/hint.wav",
	"undo": "res://assets/audio/sfx/undo.wav",
	"level_up": "res://assets/audio/sfx/level_up.wav"
}

var music_paths: Dictionary = {
	"menu": "res://assets/audio/music/menu.ogg",
	"gameplay": "res://assets/audio/music/gameplay.ogg",
	"level_complete": "res://assets/audio/music/level_complete.ogg"
}

func _ready() -> void:
	# Create music player
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)

	# Create SFX player pool
	for i in range(_max_sfx_channels):
		var player = AudioStreamPlayer.new()
		player.bus = "SFX"
		_sfx_players.append(player)
		add_child(player)

	# Apply saved settings
	_music_player.volume_db = linear_to_db(_music_volume)
	_set_sfx_volume(_sfx_volume)

func _set_sfx_volume(vol: float) -> void:
	for player in _sfx_players:
		player.volume_db = linear_to_db(vol)

func linear_to_db(linear: float) -> float:
	if linear <= 0.0:
		return -80.0
	return 20.0 * log(linear)

## Music control
func play_music(track_name: String, fade_time: float = 1.0) -> void:
	if not music_enabled:
		return

	if not music_paths.has(track_name):
		push_warning("Music track not found: " + track_name)
		return

	if _current_music == track_name and _music_player.playing:
		return

	var stream = load(music_paths[track_name])
	if not stream:
		push_error("Failed to load music: " + str(music_paths[track_name]))
		return

	if _music_player.playing:
		# Crossfade
		var tween = create_tween()
		tween.tween_property(_music_player, "volume_db", -80.0, fade_time * 0.5)
		tween.tween_callback(_switch_music.bind(stream, track_name, fade_time * 0.5))
	else:
		_switch_music(stream, track_name, fade_time)

func _switch_music(stream: AudioStream, track_name: String, fade_in_time: float) -> void:
	_music_player.stream = stream
	_music_player.play()
	_current_music = track_name
	music_changed.emit(track_name)

	var tween = create_tween()
	tween.tween_property(_music_player, "volume_db", linear_to_db(_music_volume), fade_in_time)

func stop_music(fade_time: float = 1.0) -> void:
	if not _music_player.playing:
		return

	var tween = create_tween()
	tween.tween_property(_music_player, "volume_db", -80.0, fade_time)
	tween.tween_callback(_music_player.stop.bind())
	_current_music = ""

func pause_music() -> void:
	_music_player.pause()

func resume_music() -> void:
	if music_enabled and _current_music != "":
		_music_player.play()

func set_music_volume(volume: float) -> void:
	_music_volume = clamp(volume, 0.0, 1.0)
	if _music_player.playing:
		_music_player.volume_db = linear_to_db(_music_volume)

func get_music_volume() -> float:
	return _music_volume

## SFX control
func play_sfx(sfx_name: String, volume: float = 1.0, pitch: float = 1.0) -> void:
	if not sound_enabled:
		return

	if not sfx_paths.has(sfx_name):
		push_warning("SFX not found: " + sfx_name)
		return

	var stream = load(sfx_paths[sfx_name])
	if not stream:
		push_error("Failed to load SFX: " + str(sfx_paths[sfx_name]))
		return

	# Find available player
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.volume_db = linear_to_db(_sfx_volume * volume)
			player.pitch_scale = pitch
			player.play()
			return

	# All channels busy - use first one (will cut off previous)
	var player = _sfx_players[0]
	player.stream = stream
	player.volume_db = linear_to_db(_sfx_volume * volume)
	player.pitch_scale = pitch
	player.play()

func stop_all_sfx() -> void:
	for player in _sfx_players:
		player.stop()

## Settings
func set_sound_enabled(enabled: bool) -> void:
	sound_enabled = enabled
	if not enabled:
		stop_all_sfx()

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if not enabled:
		stop_music()
	elif _current_music != "":
		play_music(_current_music)

func set_sfx_volume(volume: float) -> void:
	_sfx_volume = clamp(volume, 0.0, 1.0)
	_set_sfx_volume(_sfx_volume)

func get_sfx_volume() -> float:
	return _sfx_volume

## Convenience methods for gameplay
func play_place() -> void:
	play_sfx("place")

func play_rotate() -> void:
	play_sfx("rotate", 0.7)

func play_error() -> void:
	play_sfx("error")

func play_complete() -> void:
	play_sfx("complete")

func play_button() -> void:
	play_sfx("button", 0.8)

func play_star() -> void:
	play_sfx("star")

func play_coin() -> void:
	play_sfx("coin")

func play_hint() -> void:
	play_sfx("hint")

func play_undo() -> void:
	play_sfx("undo")

func play_level_up() -> void:
	play_sfx("level_up")

func play_menu_music() -> void:
	play_music("menu")

func play_gameplay_music() -> void:
	play_music("gameplay")

func play_level_complete_music() -> void:
	play_music("level_complete")