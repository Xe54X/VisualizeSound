extends AudioStreamPlayer

#=============================================================================#
var capture: WASAPILoopback
var playback: AudioStreamGeneratorPlayback
var _active: bool = false

#=============================================================================#
func _ready() -> void:
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 48000.0
	generator.buffer_length = 0.03
	stream = generator
	bus = "Audio"

#=============================================================================#
func start_capture() -> void:
	if _active:
		return
	_active = true
	if playing:
		stop()
	play()
	playback = get_stream_playback() as AudioStreamGeneratorPlayback
	if capture != null:
		capture.stop()
		capture = null
	capture = WASAPILoopback.new()
	capture.start()

#=============================================================================#
func stop_capture() -> void:
	if not _active:
		return
	_active = false
	if capture:
		capture.stop()
		capture = null
	playback = null
	if playing:
		stop()

#=============================================================================#
func _process(_delta: float) -> void:
	if not _active or playback == null or capture == null:
		return
	var bytes: PackedByteArray = capture.get_buffer()
	if bytes.is_empty():
		return
	var data: PackedFloat32Array = bytes.to_float32_array()
	var frames: int = int(data.size() / 2.0)
	var available: int = playback.get_frames_available()
	frames = min(frames, available)
	for i in frames:
		playback.push_frame(Vector2(data[i * 2], data[i * 2 + 1]))

#=============================================================================#
