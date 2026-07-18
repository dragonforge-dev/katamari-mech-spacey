@icon("res://assets/textures/ship_parts/engines/engine3.png")
class_name AttitudeThruster extends ShipPart

@export var rotation_sensitivity: float = 2.5

@onready var right_jet: AnimatedSprite2D = $RightJet
@onready var left_jet: AnimatedSprite2D = $LeftJet
@onready var thruster_sound: AudioStreamPlayer2D = $"Thruster Sound"


func _ready() -> void:
	super()
	thruster_sound.stream_paused = true


func _physics_process(delta: float) -> void:
	if not ship:
		right_jet.hide()
		left_jet.hide()
		thruster_sound.stream_paused = true
		return
	if ship is Player and ship.is_alive:
		# Rotation
		var rotate_direction: float = Input.get_axis("rotate_left", "rotate_right")
		ship.rotation += rotate_direction * rotation_sensitivity * delta
		
		# Thruster Sound which is an AudioStream2D node with a 500 pixel range
		if rotate_direction:
			if thruster_sound.stream_paused:
				thruster_sound.play()
		else:
			thruster_sound.stream_paused = true
		
		# Thruster fire visibility
		if rotate_direction > 0:
			right_jet.show()
			left_jet.hide()
		elif rotate_direction < 0:
			left_jet.show()
			right_jet.hide()
		else:
			right_jet.hide()
			left_jet.hide()

	elif ship is Enemy:
		if ship.target:
			#if ship.navigation_agent_2d.is_navigation_finished():
				#if Game.debug: Game.debug_message.emit("enemy_attiturde_thrusters", "Navigation Finished")
				#return
			if not ship.target_lock.is_colliding():
				if Game.debug: Game.debug_message.emit("enemy_target_lock", "Target Lock: Searching")
				#ship.navigation_agent_2d.target_position = ship.target.global_position
				#var next_point: Vector2 = ship.navigation_agent_2d.get_next_path_position()
				var rotate_direction: float = ship.get_rotation_direction()
				#var rotate_direction: float = global_position.angle_to(next_point)
				ship.rotation += rotate_direction * rotation_sensitivity * 0.5 * delta
				if Game.debug: Game.debug_message.emit("enemy_attiturde_thrusters", "Rotation: %s" % ship.rotation)
			
				# Thruster Sound which is an AudioStream2D node with a 500 pixel range
				if rotate_direction:
					if thruster_sound.stream_paused:
						thruster_sound.play()
				else:
					thruster_sound.stream_paused = true
			
				# Thruster fire visibility
				if rotate_direction > 0:
					right_jet.show()
					left_jet.hide()
				elif rotate_direction < 0:
					left_jet.show()
					right_jet.hide()
				else:
					right_jet.hide()
					left_jet.hide()
			else:
				if Game.debug: Game.debug_message.emit("enemy_target_lock", "Target Lock: Locked")
				right_jet.hide()
				left_jet.hide()
		else:
			right_jet.hide()
			left_jet.hide()
