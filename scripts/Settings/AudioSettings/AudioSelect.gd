extends VBoxContainer

#=============================================================================#
@onready var label: Label = $Label
@onready var buttn_select: Button = $Select
@onready var audio_stream_player: AudioStreamPlayer = $"../../../../../../../../Audio/AudioStreamPlayer"

#=============================================================================#
func _ready() -> void:
	signal_conect()

func signal_conect():
	buttn_select.pressed.connect(_on_select_pressed)

#=============================================================================#
func _on_select_pressed() -> void:
	var folder := OS.get_system_dir(OS.SYSTEM_DIR_MUSIC)
	DisplayServer.file_dialog_show(
		"Выберите аудиофайл",
		folder,
		"",
		false,
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
		PackedStringArray([
			"*.mp3 ; MP3",
			"*.ogg ; Ogg Vorbis",
			"*.wav ; WAV",
			"*.* ; Все файлы"
		]),
		_on_file_selected
	)

#=============================================================================#
func _on_file_selected(status: bool, paths: PackedStringArray, _filter_index: int) -> void:
	if not status or paths.is_empty():
		return
	var path := paths[0]
	label.text = path.get_file()
	_load_and_play(path)

#=============================================================================#
func _load_and_play(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Не удалось открыть файл: " + path)
		return
	var bytes: PackedByteArray = file.get_buffer(file.get_length())
	file.close()
	var ext: String = path.get_extension().to_lower()
	var stream: AudioStream = null
	match ext:
		"ogg":
			stream = AudioStreamOggVorbis.load_from_buffer(bytes)
		"mp3":
			stream = AudioStreamMP3.load_from_buffer(bytes)
		"wav":
			stream = AudioStreamWAV.load_from_buffer(bytes)
		_:
			push_error("Неподдерживаемый формат: " + ext)
			return
	if stream == null:
		push_error("Не удалось создать аудиопоток из: " + path)
		return
	audio_stream_player.stream = stream
	audio_stream_player.stop()

#=============================================================================#
