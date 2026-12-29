extends Panel

#=============================================================================#
@onready var button_close_settings: Button = $"../Visualizer/Visualizer/CloseSettings"
@onready var button_opne_settings: Button = $"../Visualizer/Visualizer/OpneSettings"
@onready var panel_settings: Panel = $"."
@onready var line: VSeparator = $"../Line"

#=============================================================================#
func _ready() -> void:
	panel_settings.visible = true
	line.visible = true
	signal_conect()

func signal_conect():
	button_close_settings.pressed.connect(_on_close_pressed)
	button_opne_settings.pressed.connect(_on_open_pressed)

#=============================================================================#
func _on_open_pressed() -> void:
	panel_settings.visible = true
	line.visible = true
	button_opne_settings.visible = false
	button_close_settings.visible = true

func _on_close_pressed() -> void:
	panel_settings.visible = false
	line.visible = false
	button_opne_settings.visible = true
	button_close_settings.visible = false

#=============================================================================#
