extends TextureRect

@export var action: = "help"


func _ready() -> void:
	texture = Controller.get_action_icon(action, Controller._last_input_type)
	Controller.input_method_changed.connect(_on_input_type_changed)


func _on_input_type_changed(last_input_type: Controller.LastInput) -> void:
	texture = Controller.get_action_icon(action, last_input_type)
