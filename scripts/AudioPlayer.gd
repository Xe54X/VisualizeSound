extends HBoxContainer

#=============================================================================#
@onready var audio_stream_player: AudioStreamPlayer = $"../../../../Other/AudioStreamPlayer"
@onready var audio_time: Label = $Track/AudioTime
@onready var audio_track: HSlider = $Track/Track
@onready var audio_length: Label = $Track/AudioLength
@onready var button_play: Button = $Buttons/Play
@onready var button_pause: Button = $Buttons/Pause
@onready var button_stop: Button = $Buttons/Stop

#=============================================================================#
var _is_seeking: bool = false

#=============================================================================#
func _ready() -> void:
	audio_stream_player.add_to_group("audio_player")
	signal_conect()
	audio_track.min_value = 0.0
	audio_track.max_value = 1.0
	audio_track.step = 0.001
	audio_track.value = 0.0
	audio_track.editable = true
	_update_buttons()
	_update_time_labels()

func signal_conect():
	button_play.pressed.connect(_on_play_pressed)
	button_pause.pressed.connect(_on_pause_pressed)
	button_stop.pressed.connect(_on_stop_pressed)
	audio_track.drag_started.connect(_on_track_drag_started)
	audio_track.drag_ended.connect(_on_track_drag_ended)
	audio_track.value_changed.connect(_on_track_value_changed)
	audio_stream_player.finished.connect(_on_finished)

#=============================================================================#
func _process(_delta: float) -> void:
	_update_buttons()
	_update_time_labels()
	if not audio_stream_player.playing:
		return
	if _is_seeking:
		return
	var stream: AudioStream = audio_stream_player.stream
	if stream == null:
		return
	var length: float = stream.get_length()
	if length <= 0.0:
		return
	audio_track.value = audio_stream_player.get_playback_position() / length

#=============================================================================#
func _update_time_labels() -> void:
	var stream: AudioStream = audio_stream_player.stream
	var length: float = 0.0
	if stream != null:
		length = stream.get_length()
	audio_length.text = _format_time(length)
	var pos: float = 0.0
	if _is_seeking and length > 0.0:
		pos = audio_track.value * length
	elif audio_stream_player.playing and not audio_stream_player.stream_paused:
		pos = audio_stream_player.get_playback_position()
	elif audio_stream_player.playing and audio_stream_player.stream_paused:
		pos = audio_track.value * length
	elif length > 0.0:
		pos = audio_track.value * length
	audio_time.text = _format_time(pos)

func _format_time(seconds: float) -> String:
	if seconds < 0.0:
		seconds = 0.0
	var total: int = int(seconds)
	var mins: int = int(total / 60.0)
	var secs: int = total % 60
	return "%02d:%02d" % [mins, secs]

#=============================================================================#
func _update_buttons() -> void:
	var playing: bool = audio_stream_player.playing and not audio_stream_player.stream_paused
	button_play.visible = not playing
	button_pause.visible = playing

#=============================================================================#
func _on_play_pressed() -> void:
	if audio_stream_player.stream == null:
		return
	if audio_stream_player.playing and not audio_stream_player.stream_paused:
		return
	audio_stream_player.stream_paused = false
	if not audio_stream_player.playing:
		audio_stream_player.play()
	_update_buttons()

func _on_pause_pressed() -> void:
	if audio_stream_player.stream == null:
		return
	if audio_stream_player.playing:
		audio_stream_player.stream_paused = true
	_update_buttons()

func _on_stop_pressed() -> void:
	if audio_stream_player.stream == null:
		return
	audio_stream_player.stop()
	audio_stream_player.stream_paused = false
	audio_track.value = 0.0
	_update_buttons()
	_update_time_labels()

func _on_finished() -> void:
	audio_track.value = 0.0
	audio_stream_player.stream_paused = false
	_update_buttons()
	_update_time_labels()

#=============================================================================#
func _on_track_drag_started() -> void:
	_is_seeking = true

func _on_track_drag_ended(_value_changed: bool) -> void:
	_is_seeking = false
	_seek_to_track()

func _on_track_value_changed(_value: float) -> void:
	if _is_seeking:
		_seek_to_track()

#=============================================================================#
func _seek_to_track() -> void:
	var stream: AudioStream = audio_stream_player.stream
	if stream == null:
		return
	var length: float = stream.get_length()
	if length <= 0.0:
		return
	var target: float = audio_track.value * length
	if audio_stream_player.stream_paused:
		audio_stream_player.stream_paused = false
		audio_stream_player.play(target)
		audio_stream_player.stream_paused = true
	elif audio_stream_player.playing:
		audio_stream_player.seek(target)
	else:
		audio_stream_player.play(target)
		audio_stream_player.stream_paused = true
	_update_time_labels()

#=============================================================================#
