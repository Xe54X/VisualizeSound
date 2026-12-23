extends HBoxContainer

#=============================================================================#
@onready var button_closed: Button = $Closed
@onready var button_open: Button = $Open
@onready var position_and_shape_settings: VBoxContainer = $"../PositionAndShapeSettings"

#=============================================================================#
func _ready() -> void:
	signal_conect()
	position_and_shape_settings.visible = false
	_update_buttons()

func signal_conect():
	button_closed.pressed.connect(_on_toggle_pressed)
	button_open.pressed.connect(_on_toggle_pressed)

#=============================================================================#
func _on_toggle_pressed() -> void:
	position_and_shape_settings.visible = not position_and_shape_settings.visible
	_update_buttons()

func _update_buttons() -> void:
	var is_open: bool = position_and_shape_settings.visible
	button_open.visible = is_open
	button_closed.visible = not is_open

#=============================================================================#
