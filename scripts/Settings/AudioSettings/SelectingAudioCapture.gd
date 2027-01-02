extends VBoxContainer

#=============================================================================#
@onready var button_integral: Button = $HBoxContainer/Integral
@onready var button_external: Button = $HBoxContainer/External
@onready var audio_select: VBoxContainer = $"../AudioSelect"
@onready var wasapi_player: AudioStreamPlayer = $"../../../../../../../../Audio/WasapiCapturePlayer"
@onready var audio_player: Panel = $"../../../../../../../Visualizer/AudioPlayer"
@onready var line_audio_player: HSeparator = $"../../../../../../../Visualizer/Line"
@onready var line: HSeparator = $"../Line"

#=============================================================================#
func _ready() -> void:
	signal_conect()
	_apply_mode("integral")

func signal_conect():
	button_integral.pressed.connect(_on_integral_pressed)
	button_external.pressed.connect(_on_external_pressed)

#=============================================================================#
func _on_integral_pressed() -> void:
	_apply_mode("integral")

func _on_external_pressed() -> void:
	_apply_mode("external")

#=============================================================================#
func _apply_mode(mode: String) -> void:
	if mode == "external":
		audio_select.visible = false
		line.visible = false
		audio_player.visible = false
		line_audio_player.visible = false
		_stop_local_player()
		AudioServer.set_bus_mute(0, true)
		if wasapi_player and wasapi_player.has_method("start_capture"):
			wasapi_player.start_capture()
	else:
		audio_select.visible = true
		line.visible = true
		audio_player.visible = true
		line_audio_player.visible = true
		AudioServer.set_bus_mute(0, false)
		if wasapi_player and wasapi_player.has_method("stop_capture"):
			wasapi_player.stop_capture()
		_restart_local_player()

func _stop_local_player() -> void:
	var local := get_tree().get_first_node_in_group("audio_player") as AudioStreamPlayer
	if local and local.playing:
		local.stop()

func _restart_local_player() -> void:
	pass
#=============================================================================#
