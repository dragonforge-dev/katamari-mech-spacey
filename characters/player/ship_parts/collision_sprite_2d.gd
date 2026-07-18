@icon("res://assets/textures/icons/collision_sprite_2d.svg")
class_name CollisionSprite2D extends Sprite2D
## A Sprite2D that creates collision shapes that match the outline of the
## texture, ignoring pixels with their alpha set to 0.
# Modified from https://shaggydev.com/2022/04/13/sprite-collision-polygons/

## Rectangle describing the size of the texture in pixels.
var size: Vector2i
## Stores all the CollisionSpritePolygon2D nodes created.
var collision_polygons: Array[CollisionSpritePolygon2D]
## Tracks whether the polygons in collision_polygons are diabled
var is_collision_disabled: bool = false


func _ready() -> void:
	create_collision_polygon_2d()


## Creates a CollisionSpritePolygon2D and parents it to the first
## CollisionObject2D it find up the node tree.
func create_collision_polygon_2d() -> void:
	if collision_polygons: #Delete all existing polygons if they exist.
		for polygon: CollisionSpritePolygon2D in collision_polygons:
			polygon.queue_free()
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(texture.get_image())
	size = bitmap.get_size()

	var polys: Array[PackedVector2Array] = bitmap.opaque_to_polygons(Rect2(Vector2.ZERO, texture.get_size()))
	for poly: PackedVector2Array in polys:
		var collision_polygon := CollisionSpritePolygon2D.new(self)
		collision_polygons.append(collision_polygon)
		collision_polygon.polygon = poly
		add_child(collision_polygon) # Add this here first so that the starting rotation and position will match this node's.
		collision_polygon.reparent.call_deferred(find_collision_2d_object(self)) # Then move it to the CollisionObject2D


## Returns the first CollisionObject2D found up the node tree.
func find_collision_2d_object(node: Node) -> CollisionObject2D:
	var object: Node = node.get_parent()
	if object is CollisionObject2D:
		return object
	if object is MapLevel2D:
		return null
	else:
		return find_collision_2d_object(object)


## Disable all polygons created by this node. Pass in false to enable them.
func disable_polygons(disabled: bool = true) -> void:
	if collision_polygons:
		for polygon: CollisionSpritePolygon2D in collision_polygons:
			polygon.set_deferred("disabled", disabled)
	is_collision_disabled = disabled
