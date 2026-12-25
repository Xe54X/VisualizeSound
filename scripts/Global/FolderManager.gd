extends Node

#=============================================================================#
const FOLDER_NAME = "Visualizer soud"
const SYSTEM_FOLDER_NAME = "System"

#=============================================================================#
func get_notepad_folder() -> String:
	var base := ""
	match OS.get_name():
		"Windows":
			base = OS.get_environment("APPDATA")
			if base == "":
				base = OS.get_environment("USERPROFILE") + "\\AppData\\Roaming"
		"Linux":
			base = OS.get_environment("HOME") + "/.config"
		"macOS":
			base = OS.get_environment("HOME") + "/Library/Application Support"
		_:
			base = OS.get_user_data_dir()
	var path := base + "/" + FOLDER_NAME
	if OS.get_name() == "Windows":
		path = path.replace("/", "\\")
	return path

#=============================================================================#
func get_system_folder() -> String:
	var path := get_notepad_folder().path_join(SYSTEM_FOLDER_NAME)
	if not DirAccess.dir_exists_absolute(path):
		DirAccess.make_dir_recursive_absolute(path)
	return path

#=============================================================================#
func get_custom_folder() -> String:
	var saved = ConfigManager.get_value("Settings", "save_folder", "")
	if saved != "":
		return saved
	return get_notepad_folder()

func set_custom_folder(path: String) -> void:
	ConfigManager.set_value("Settings", "save_folder", path)
	if not DirAccess.dir_exists_absolute(path):
		DirAccess.make_dir_recursive_absolute(path)

func reset_to_default() -> void:
	ConfigManager.set_value("Settings", "save_folder", "")

#=============================================================================#
