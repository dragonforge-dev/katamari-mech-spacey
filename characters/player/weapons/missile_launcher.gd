@icon("res://assets/textures/ship_parts/guns/gun00.png")
class_name MissileLauncher extends ShipPart

@export var fire_rate: float = 0.5
@export var missile_scene: PackedScene
## Optional: For the out of ammo message.
@export var out_of_ammo_texture: Texture2D
@onready var out_of_ammo_sound: AudioStreamPlayer = $"Out Of Ammo Sound"

var is_missile_ready := true

@onready var fire_missile_sound: AudioStreamPlayer2D = $"Fire Missile Sound"
@onready var missile_port: Marker2D = $"Missile Port"


func _physics_process(_delta: float) -> void:
	if not ship or not is_missile_ready: #We are not attached to a ship.
		return
	if ship is Player:
		if Input.is_action_pressed("fire_missile") and ship.is_alive:
			if ship.missiles > 0:
				is_missile_ready = false
				fire_missile()
				await get_tree().create_timer(fire_rate).timeout
				is_missile_ready = true
			elif Input.is_action_just_pressed("fire_missile") and out_of_ammo_sound.playing == false:
				out_of_ammo_sound.play()
				Game.terminal_message.emit("OUT_OF_MISSILES", out_of_ammo_texture)
	if ship is Enemy:
		if ship.target_detected and ship.missiles > 0: # Ship is in 90 degree front cone and has missiles
			if ship.target is Player and ship.target.is_alive: #target acquired and is alive
				is_missile_ready = false
				fire_missile()
				await get_tree().create_timer(fire_rate).timeout
				is_missile_ready = true


func fire_missile() -> void:
	fire_missile_sound.play()
	var missile: Area2D = missile_scene.instantiate()
	missile.global_position = missile_port.global_position
	missile.global_rotation = global_rotation
	missile.direction = (missile_port.global_position - global_position).normalized()
	if ship is Player:
		missile.collision_mask = 12 #Asteroids and Enemies
	if ship is Enemy:
		missile.collision_mask = 2 # Player
	Game.current_level.add_child(missile)
	ship.missiles -= 1
