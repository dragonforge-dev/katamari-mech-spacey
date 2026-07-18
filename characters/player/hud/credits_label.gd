extends Label


func _ready() -> void:
	Game.credits_changed.connect(_on_credits_changed)


func _on_credits_changed() -> void:
	text = ": " + str(Game.credits)
