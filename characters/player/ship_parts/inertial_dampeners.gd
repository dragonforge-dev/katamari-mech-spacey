@icon("res://assets/textures/ship_parts/engines/spaceParts_082.png")
class_name InertialDampener extends ShipPart

@export var deceleration_speed: float = 125.0:
	set(value):
		ship.deceleration_speed -= deceleration_speed
		deceleration_speed = value
		ship.deceleration_speed += deceleration_speed


func _ready() -> void:
	super()
	ship.ready.connect(_on_ship_ready)


func _on_ship_ready() -> void:
	ship.deceleration_speed += deceleration_speed


func _enter_tree() -> void:
	if ship:
		ship.deceleration_speed += deceleration_speed


func _exit_tree() -> void:
	if ship:
		ship.deceleration_speed -= deceleration_speed


func _physics_process(delta: float) -> void:
	# Deceleration Calculation
	if not ship: #We are not attached to a ship.
		return
	if ship is Player:
		var thrust := Input.get_action_strength("thrust")
		if not thrust:
			ship.velocity = ship.velocity.move_toward(Vector2.ZERO, ship.deceleration_speed * delta)
	if ship is Enemy:
		if not ship.target_detected: #If the ship isn't in a 25 degree arc in front of us.
			ship.velocity = ship.velocity.move_toward(Vector2.ZERO, ship.deceleration_speed * delta)
