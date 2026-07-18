extends GameStateGameplay


func _start_level() -> void:
	super()
	Game.current_level = current_level
