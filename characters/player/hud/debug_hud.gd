extends PanelContainer

@onready var v_box_container: VBoxContainer = $VBoxContainer

func _ready() -> void:
	visible = Game.debug
	Game.debug_toggled.connect(_on_debug_toggled)
	_on_debug_toggled(Game.debug)


func _on_debug_toggled(value: bool) -> void:
	if value:
		Game.debug_message.connect(_debug_message_received)
		show()
	else:
		hide()
		if Game.debug_message.is_connected(_debug_message_received):
			Game.debug_message.disconnect(_debug_message_received)


func _debug_message_received(category: String, message: String) -> void:
	for node in v_box_container.get_children():
		if node.name == category:
			node.text = message
