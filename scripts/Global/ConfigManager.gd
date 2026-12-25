extends Node

#=============================================================================#
const CONFIG_PATH := "user://config.cfg"

#=============================================================================#
var _config: ConfigFile = ConfigFile.new()

#=============================================================================#
func _ready() -> void:
	_load()

#=============================================================================#
func _load() -> void:
	var err := _config.load(CONFIG_PATH)
	if err != OK:
		# Файла ещё нет — это нормально, просто используем значения по умолчанию
		return

func _save() -> void:
	var err := _config.save(CONFIG_PATH)
	if err != OK:
		push_error("ConfigManager: не удалось сохранить конфиг: %s" % CONFIG_PATH)

#=============================================================================#
func get_value(section: String, key: String, default_value = null) -> Variant:
	return _config.get_value(section, key, default_value)

#=============================================================================#
func set_value(section: String, key: String, value) -> void:
	_config.set_value(section, key, value)
	_save()

#=============================================================================#
func has_value(section: String, key: String) -> bool:
	return _config.has_section_key(section, key)

#=============================================================================#
func remove_value(section: String, key: String) -> void:
	if _config.has_section_key(section, key):
		_config.erase_section_key(section, key)
		_save()

#=============================================================================#
func clear() -> void:
	_config = ConfigFile.new()
	_save()

#=============================================================================#
