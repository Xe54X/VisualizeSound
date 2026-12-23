extends HBoxContainer

#=============================================================================#
@onready var button_closed: Button = $Closed
@onready var button_open: Button = $Open
@onready var audio_settings: VBoxContainer = $"../AudioSettings"

#=============================================================================#
func _ready() -> void:
	signal_conect()
	audio_settings.visible = false
	_update_buttons()

func signal_conect():
	button_closed.pressed.connect(_on_toggle_pressed)
	button_open.pressed.connect(_on_toggle_pressed)

#=============================================================================#
func _on_toggle_pressed() -> void:
	audio_settings.visible = not audio_settings.visible
	_update_buttons()

func _update_buttons() -> void:
	var is_open: bool = audio_settings.visible
	button_open.visible = is_open
	button_closed.visible = not is_open

#=============================================================================#
