extends Parallax2D

var player: Player

@onready var starfield_texture: Sprite2D = $StarfieldTexture


# Given a player velocity, animate the starfield.
func _physics_process(_delta: float) -> void:
	if Game.starfield_panning:
		var limited_vector := player.velocity.limit_length()
		var panning_vector := Vector2(limited_vector.y, limited_vector.x)
		#print(panning_vector)
		starfield_texture.material.set_shader_parameter("pan_speed", panning_vector * 1.0)
	if Game.starfield_acceleration:
		if player.velocity.x < 0 or player.velocity.y < 0:
			starfield_texture.material.set_shader_parameter("anim_speed", 0.75)
		elif player.velocity.x > 0 or player.velocity.y > 0:
			starfield_texture.material.set_shader_parameter("anim_speed", -0.75)
		else:
			starfield_texture.material.set_shader_parameter("anim_speed", 0.2)
