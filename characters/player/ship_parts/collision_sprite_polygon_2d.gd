class_name CollisionSpritePolygon2D extends CollisionPolygon2D

var creator: CollisionSprite2D


func _init(collision_sprite_2d: CollisionSprite2D) -> void:
	creator = collision_sprite_2d


func _ready() -> void:
	# Handle Visibility
	creator.visibility_changed.connect(_on_visibility_changed)
	visible = creator.visible
	
	# Generated polygon will not take into account the half-width and half-height offset
	# of the image when "centered" is on. So move it backwards by this amount so it lines up.
	if creator.centered:
		position -= Vector2(creator.size) / 2
	if creator.flip_h:
		scale.x *= -1
		position.x += creator.size.x
	if creator.flip_v:
		scale.y *= -1
		position.y += creator.size.y

func _on_visibility_changed() -> void:
	visible = creator.visible
