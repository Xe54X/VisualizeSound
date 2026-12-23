extends Panel

#=============================================================================#
@onready var button_close_settings: Button = $VBoxContainer/Title/HBoxContainer/CloseSettings
@onready var button_opne_settings: Button = $"../VBoxContainer/Visualizer/OpneSettings"

#=============================================================================#
func _ready() -> void:
	signal_conect()

func signal_conect():
	button_close_settings.pressed.connect(_on_close_pressed)
	button_opne_settings.pressed.connect(_on_open_pressed)

#=============================================================================#
func _on_open_pressed() -> void:
	visible = true
	button_opne_settings.visible = false

func _on_close_pressed() -> void:
	visible = false
	button_opne_settings.visible = true

#=============================================================================#
