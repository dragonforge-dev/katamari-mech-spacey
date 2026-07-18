extends PanelContainer

@onready var panning: CheckButton = %Panning
@onready var acceleration: CheckButton = %Acceleration


func _ready() -> void:
	panning.button_pressed = Game.starfield_panning
	acceleration.button_pressed = Game.starfield_acceleration

	panning.toggled.connect(_on_panning_toggled)
	acceleration.toggled.connect(_on_acceleration_toggled)


func _on_panning_toggled(toggled_on: bool) -> void:
	Game.starfield_panning = toggled_on


func _on_acceleration_toggled(toggled_on: bool) -> void:
	Game.starfield_acceleration = toggled_on
