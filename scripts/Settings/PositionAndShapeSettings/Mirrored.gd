extends VBoxContainer

#=============================================================================#
@onready var check_button_mirrored: CheckButton = $CheckButton
@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	check_button_mirrored.toggled.connect(_on_toggled)
	_on_toggled(check_button_mirrored.button_pressed)

#=============================================================================#
func _on_toggled(pressed: bool) -> void:
	if visualizer == null:
		return
	visualizer.mirrored = pressed

#=============================================================================#
