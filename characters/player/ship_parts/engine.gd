@icon("res://assets/textures/ship_parts/engines/engine1.png")
class_name ShipEngine extends ShipPart

@export var max_speed: float = 500.0
@export var thrust_power: float = 250.0

@onready var engine_exhaust: AnimatedSprite2D = $EngineExhaust
@onready var engine_sound: AudioStreamPlayer2D = $"Engine Sound"


func _ready() -> void:
	super()
	engine_sound.stream_paused = true

func _physics_process(delta: float) -> void:
	if not ship: #We are not attached to a ship.
		engine_stop()
		return
	if ship is Player and ship.is_alive:
		var thrust := Input.get_action_strength("thrust")
		var thrust_direction := -ship.transform.y #TODO: Get this from engine rotation
		if thrust:
			ship.velocity += thrust_direction * thrust * thrust_power * delta
			engine_start()
		else:
			engine_stop()
	elif ship is Enemy:
		# If the ship CAN detect the player on RADAR
		if ship.target:
			#And the player is within the 90 degree forward arc, or we are looking for a nav buoy
			if ship.target_detected or ship.target == ship.nav_buoy:
				if Game.debug: Game.debug_message.emit("enemy_detected", "Ship in 90° Arc")
				#if Game.debug and ship.target_lock.is_colliding(): Game.debug_message.emit("enemy_distance", "Distance To Target: %s" % ship.target_lock.get_collider().global_position.distance_to(global_position))
				#if Game.debug and ship.target_lock.is_colliding(): Game.debug_message.emit("enemy_distance", "Target under %s pixels: %s" % [ship.weapons_range, ship.target_lock.get_collider().global_position.distance_to(global_position) < ship.weapons_range])
				# If player stright ahead, STOP
				if ship.target_lock.is_colliding():
					engine_stop()
				else:
				# Then move forward: START
					var thrust_direction := -ship.transform.y #TODO: Get this from engine rotation
					ship.velocity += thrust_direction * thrust_power# * delta
					engine_start()
			# If not in the 90 degree Arc, STOP
			else:
				if Game.debug: Game.debug_message.emit("enemy_detected", "Ship NOT in 90° Arc")
				engine_stop()
			#Output velocity
			if Game.debug: Game.debug_message.emit("enemy_velocity", "Enemy Velocity: %s" % ship.velocity.limit_length(max_speed)) 
		# If the ship CNNOT detect the player on RADAR: STOP
		else:
			engine_stop()

	#Max max_speed
	ship.velocity = ship.velocity.limit_length(max_speed)


# Starts sound and visuals for engine.
func engine_start() -> void:
	engine_exhaust.show()
	if engine_sound.stream_paused:
		engine_sound.play()


# Stops sound and visuals for engine.
func engine_stop() -> void:
	engine_exhaust.hide()
	engine_sound.stream_paused = true
