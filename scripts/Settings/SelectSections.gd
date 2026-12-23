extends Panel

#=============================================================================#
@onready var button_vizualize: Button = $HBoxContainer/ScrollContainer/Buttons/Vizualize
@onready var button_language: Button = $HBoxContainer/ScrollContainer/Buttons/Language

@onready var section_vizualize: ScrollContainer = $"../SectionVizualize"
@onready var section_language: ScrollContainer = $"../SectionLanguage"

#=============================================================================#
func _ready() -> void:
	section_vizualize.visible = true
	section_language.visible = false
	signal_conect()

func signal_conect():
	button_vizualize.pressed.connect(_on_vizualize_pressed)
	button_language.pressed.connect(_on_language_pressed)

#=============================================================================#
func _on_vizualize_pressed() -> void:
	_show_section(section_vizualize)

func _on_language_pressed() -> void:
	_show_section(section_language)

func _show_section(target: Control) -> void:
	section_vizualize.visible = false
	section_language.visible = false
	target.visible = true

#=============================================================================#
