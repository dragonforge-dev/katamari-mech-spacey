class_name HUDActionDisplay extends HBoxContainer

var _display_action: String

@onready var action_texture: TextureRect = %"Action Texture"
@onready var action_label: Label = %"Action Label"


func _ready() -> void:
	Controller.input_method_changed.connect(_on_input_type_changed)


func set_action(action: String) -> void:
	_display_action = action
	action_texture.texture = Controller.get_action_icon(_display_action)
	action_label.text = action.to_upper()


func _on_input_type_changed(last_input_type: Controller.LastInput) -> void:
	if _display_action:
		action_texture.texture = Controller.get_action_icon(_display_action, last_input_type)
