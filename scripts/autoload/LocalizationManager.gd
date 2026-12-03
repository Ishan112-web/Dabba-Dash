extends Node

## LocalizationManager - EN/HI language switching
## Autoload singleton accessible as `LocalizationManager`

signal language_changed(new_language: String)

var current_language: String = "en"

var _translations: Dictionary = {
	"en": {},
	"hi": {}
}

func _ready() -> void:
	_load_translations()

func _load_translations() -> void:
	# Load English
	var en_file = FileAccess.open("res://data/localization/en.json", FileAccess.READ)
	if en_file:
		var json_text = en_file.get_as_text()
		en_file.close()
		var result = JSON.parse_string(json_text)
		if result != null:
			_translations["en"] = result
		else:
			push_error("Failed to parse EN localization")
	else:
		push_warning("EN localization file not found, using fallbacks")

	# Load Hindi
	var hi_file = FileAccess.open("res://data/localization/hi.json", FileAccess.READ)
	if hi_file:
		var json_text = hi_file.get_as_text()
		hi_file.close()
		var result = JSON.parse_string(json_text)
		if result != null:
			_translations["hi"] = result
		else:
			push_error("Failed to parse HI localization")
	else:
		push_warning("HI localization file not found, using fallbacks")

func set_language(lang: String) -> void:
	if not _translations.has(lang):
		push_error("Unsupported language: " + lang)
		return

	if current_language == lang:
		return

	current_language = lang
	TranslationServer.set_locale(lang)
	language_changed.emit(lang)

func get_text(key: String, fallback: String = "") -> String:
	var lang_dict = _translations[current_language]
	if lang_dict.has(key):
		return lang_dict[key]

	# Fallback to English
	if current_language != "en" and _translations["en"].has(key):
		return _translations["en"][key]

	# Return fallback or key itself
	if fallback != "":
		return fallback
	return key

func translate(key: String) -> String:
	return get_text(key)

## Formatted text with placeholders
func trf(key: String, args: Array) -> String:
	var text = get_text(key)
	for i in range(args.size()):
		var arg = args[i]
		text = text.replace("{" + str(i) + "}", str(arg))
	return text

## Get available languages
func get_available_languages() -> Array[String]:
	return _translations.keys()

## Get language display name
func get_language_name(lang: String) -> String:
	match lang:
		"en": return "English"
		"hi": return "हिन्दी"
		_: return lang

## Get current language display name
func get_current_language_name() -> String:
	return get_language_name(current_language)

## Check if RTL (right-to-left)
func is_rtl() -> bool:
	# Hindi is LTR in Devanagari
	return false