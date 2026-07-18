extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Game.in_progress:
		show()
	else:
		hide()
	Game.load_level.connect(_on_game_started)
	pressed.connect(_on_button_pressed)


func _on_game_started(_level_path: String, _player: Node, _target: String) -> void:
	show()


func _on_button_pressed() -> void:
	Game.load_level.emit(Game.level_path, Game.current_level.player, "")
