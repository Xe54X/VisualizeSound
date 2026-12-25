extends ScrollContainer

#=============================================================================#
@onready var button_russian: Button = $VBoxContainer/GridContainer/Russian
@onready var button_english: Button = $VBoxContainer/GridContainer/English

#=============================================================================#
var current_language := "ru"

#=============================================================================#
func _ready() -> void:
	add_to_group("localization")
	#_load_language()
	_connect_signals()

#=============================================================================#
func _connect_signals() -> void:
	var language_buttons := {
		button_russian: "ru",
		button_english: "en"
	}
	for button in language_buttons:
		button.pressed.connect(_set_language.bind(language_buttons[button]))

#=============================================================================#
func _load_language() -> void:
	var saved_language = ConfigManager.get_value("Settings", "language", "ru")
	if saved_language in ["ru", "en"]:
		current_language = saved_language
		TranslationServer.set_locale(current_language)
		_update_ui()

#=============================================================================#
func _set_language(locale: String) -> void:
	current_language = locale
	TranslationServer.set_locale(locale)
	ConfigManager.set_value("Settings", "language", current_language)
	_update_ui()

#=============================================================================#
func _update_ui() -> void:
	get_tree().call_group("localizable", "update_localization")

#=============================================================================#
