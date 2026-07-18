class_name Trash extends Area2D

var rotation_velocity: float = 0.0
var velocity: Vector2 = Vector2.ZERO

@onready var collision_sound: AudioStreamPlayer2D = $"Collision Sound"

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	rotation_degrees += rotation_velocity * delta
	position += velocity * delta


func _on_body_entered(body: Node2D) -> void:
	print("%s Collided with: %s" % [self.name, body.name])
	if body.has_method("collect_trash"):
		body.collect_trash(self)
		set_physics_process(false)
		collision_sound.play()
		
