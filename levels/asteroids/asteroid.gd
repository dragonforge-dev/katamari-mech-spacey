class_name Asteroid extends RigidBody2D

@export var health: float = 40.0:
	set(value):
		health = value
		if health <= 0.0:
			die()
@export var textures: Array[Texture2D]
@export var radar_icons: Array[Texture2D]
@export var debris: PackedScene
@export var min_debris: int = 2
@export var max_debris: int = 4

var collision_sprite_2d: CollisionSprite2D
var radar_icon: Texture2D

@onready var explosion_sound: AudioStreamPlayer2D = $"Explosion Sound"
@onready var explosion: GPUParticles2D = $Explosion
@onready var explosion_2: GPUParticles2D = $Explosion2


func _ready() -> void:
	collision_sprite_2d = CollisionSprite2D.new()
	collision_sprite_2d.texture = textures[randi_range(0, textures.size() - 1)]
	add_child(collision_sprite_2d)
	radar_icon = radar_icons[randi_range(0, radar_icons.size() - 1)]

func hit(damage: float) -> void:
	health -= damage


func die() -> void:
	Game.asteroids += 1
	explosion_sound.play()
	explosion.emitting = true
	explosion_2.emitting = true
	collision_sprite_2d.hide()
	collision_sprite_2d.disable_polygons()
	if debris:
		for i in randi_range(min_debris, max_debris):
			var new_debris: Node2D = debris.instantiate()
			if new_debris is Asteroid:
				var impulse: Vector2 = Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))
				new_debris.global_position = global_position + impulse
			else:
				new_debris.global_position = global_position
			call_deferred("add_sibling", new_debris)
	await get_tree().create_timer(max(explosion_sound.stream.get_length(), explosion.lifetime, explosion_2.lifetime)).timeout
	queue_free()
