class_name Terminal extends PanelContainer

const TERMINAL_MESSAGE = preload("uid://bii56nat5oeli")

@onready var message_queue: VBoxContainer = $"Message Queue"


func _ready() -> void:
	Game.terminal_message.connect(_on_message_received)


func _process(_delta: float) -> void:
	if message_queue.get_child_count() > 5:
		message_queue.get_child(0).queue_free()


func _on_message_received(message: String, image: Texture2D) -> void:
	var terminal_message: TerminalMessage = TERMINAL_MESSAGE.instantiate()
	message_queue.add_child(terminal_message)
	terminal_message.message_label.text = tr(message)
	terminal_message.texture_rect.texture = image
	
