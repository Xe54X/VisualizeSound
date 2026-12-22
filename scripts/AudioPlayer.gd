extends Panel

#=============================================================================#
@onready var audio_stream_player: AudioStreamPlayer = $"../../../Other/AudioStreamPlayer"
@onready var audio_time: Label = $HBoxContainer/Track/AudioTime
@onready var audio_track: HSlider = $HBoxContainer/Track/Track
@onready var audio_length: Label = $HBoxContainer/Track/AudioLength
@onready var button_play: Button = $HBoxContainer/PlayButtons/Play
@onready var button_pause: Button = $HBoxContainer/PlayButtons/Pause
@onready var button_stop: Button = $HBoxContainer/PlayButtons/Stop
@onready var button_mute: Button = $HBoxContainer/VolumeButtons/VolumeButtons/Mute
@onready var button_unmute: Button = $HBoxContainer/VolumeButtons/VolumeButtons/Unmute
@onready var slider_volume: VSlider = $HBoxContainer/VolumeButtons/Panel/VSlider
@onready var panel_volume: Panel = $HBoxContainer/VolumeButtons/Panel

#=============================================================================#
var _is_seeking: bool = false
var _is_muted: bool = false
var _saved_volume: float = 100.0

#=============================================================================#
const BUS_NAME := "Audio"

#=============================================================================#
func _ready() -> void:
	audio_stream_player.add_to_group("audio_player")
	signal_conect()
	audio_track.min_value = 0.0
	audio_track.max_value = 1.0
	audio_track.step = 0.001
	audio_track.value = 0.0
	audio_track.editable = true
	_setup_volume()
	_update_buttons()
	_update_time_labels()
	_update_mute_buttons()

func signal_conect():
	button_play.pressed.connect(_on_play_pressed)
	button_pause.pressed.connect(_on_pause_pressed)
	button_stop.pressed.connect(_on_stop_pressed)
	button_mute.pressed.connect(_on_mute_pressed)
	button_unmute.pressed.connect(_on_unmute_pressed)
	audio_track.drag_started.connect(_on_track_drag_started)
	audio_track.drag_ended.connect(_on_track_drag_ended)
	audio_track.value_changed.connect(_on_track_value_changed)
	audio_stream_player.finished.connect(_on_finished)

func _setup_volume() -> void:
	panel_volume.visible = false
	_saved_volume = slider_volume.value
	slider_volume.value_changed.connect(_on_volume_changed)
	var bus_idx: int = AudioServer.get_bus_index(BUS_NAME)
	if bus_idx != -1:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(slider_volume.value / 100.0))

#=============================================================================#
func _process(_delta: float) -> void:
	_update_buttons()
	_update_time_labels()
	_update_volume_panel_visibility()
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

func _update_volume_panel_visibility() -> void:
	var mouse_pos: Vector2 = get_global_mouse_position()
	var over_button: bool = button_mute.get_global_rect().has_point(mouse_pos) or button_unmute.get_global_rect().has_point(mouse_pos)
	var over_panel: bool = panel_volume.get_global_rect().has_point(mouse_pos)
	var should_show: bool = over_button or (panel_volume.visible and over_panel)
	if should_show != panel_volume.visible:
		panel_volume.visible = should_show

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

func _update_mute_buttons() -> void:
	button_unmute.visible = not _is_muted
	button_mute.visible = _is_muted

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
func _on_unmute_pressed() -> void:
	if _is_muted:
		return
	_apply_mute(true)

func _on_mute_pressed() -> void:
	if not _is_muted:
		return
	_apply_mute(false)

func _apply_mute(muted: bool) -> void:
	_is_muted = muted
	AudioServer.set_bus_mute(0, muted)
	if muted:
		_saved_volume = slider_volume.value
		slider_volume.set_value_no_signal(0.0)
	else:
		slider_volume.set_value_no_signal(_saved_volume)
	_update_mute_buttons()

#=============================================================================#
func _on_volume_changed(value: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index(BUS_NAME)
	if bus_idx != -1:
		var db: float = linear_to_db(value / 100.0)
		AudioServer.set_bus_volume_db(bus_idx, db)
	if value <= 0.0:
		if not _is_muted:
			_saved_volume = 100.0
			_apply_mute(true)
	else:
		if _is_muted:
			_saved_volume = value
			_apply_mute(false)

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
