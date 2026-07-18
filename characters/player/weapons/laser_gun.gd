@icon("res://assets/textures/ship_parts/guns/gun02.png")
class_name LaserGun extends ShipPart

@export var fire_rate: float = 0.5
@export var laser_scene: PackedScene

var is_gun_ready := true

@onready var fire_laser_sound: AudioStreamPlayer2D = $"Fire Laser Sound"
@onready var gun_port: Marker2D = $"Gun Port"


func _physics_process(_delta: float) -> void:
	if not ship or not is_gun_ready: #We are not attached to a ship.
		return
	if ship is Player:
		if Input.is_action_pressed("fire") and ship.is_alive:
			is_gun_ready = false
			shoot()
			await get_tree().create_timer(fire_rate).timeout
			is_gun_ready = true
	if ship is Enemy:
		if ship.target_detected: # Ship is in 90 degree front cone
			if ship.target is Player and ship.target.is_alive: #target acquired and is alive
				is_gun_ready = false
				shoot()
				await get_tree().create_timer(fire_rate).timeout
				is_gun_ready = true


func shoot() -> void:
	fire_laser_sound.play()
	var laser: Area2D = laser_scene.instantiate()
	laser.global_position = gun_port.global_position
	laser.global_rotation = global_rotation
	laser.direction = (gun_port.global_position - global_position).normalized()
	if ship is Player:
		laser.collision_mask = 12 #Asteroids and Enemies
	if ship is Enemy:
		laser.collision_mask = 2 # Player
	Game.current_level.add_child(laser)
