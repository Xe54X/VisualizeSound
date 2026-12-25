extends Node

#=============================================================================#
const CONFIG_FILE_NAME := "Config.cfg"

#=============================================================================#
var _config: ConfigFile
var _config_path: String = ""

#=============================================================================#
func _ready() -> void:
	_config_path = FolderManager.get_system_folder().path_join(CONFIG_FILE_NAME)
	_config = ConfigFile.new()
	_load_config()

#=============================================================================#
## Получить значение из конфига.
func get_value(section: String, key: String, default_value = null):
	return _config.get_value(section, key, default_value)

## Установить значение в конфиг и сразу сохранить на диск.
func set_value(section: String, key: String, value: Variant) -> void:
	_config.set_value(section, key, value)
	_save_config()

## Удалить ключ из конфига.
func erase_key(section: String, key: String) -> void:
	if _config.has_section_key(section, key):
		_config.erase_section_key(section, key)
		_save_config()

## Удалить целую секцию.
func erase_section(section: String) -> void:
	if _config.has_section(section):
		_config.erase_section(section)
		_save_config()

## Проверить, есть ли ключ.
func has_key(section: String, key: String) -> bool:
	return _config.has_section_key(section, key)

## Принудительно перечитать файл с диска.
func reload() -> void:
	_load_config()

## Принудительно сохранить текущее состояние на диск.
func save() -> void:
	_save_config()

## Получить путь к файлу конфига (для отладки).
func get_config_path() -> String:
	return _config_path

#=============================================================================#
func _load_config() -> void:
	if not FileAccess.file_exists(_config_path):
		return
	var err = _config.load(_config_path)
	if err != OK:
		push_warning("ConfigManager: Не удалось загрузить конфиг: " + _config_path)

func _save_config() -> void:
	var err = _config.save(_config_path)
	if err != OK:
		push_error("ConfigManager: Не удалось сохранить конфиг: " + _config_path)

#=============================================================================#
