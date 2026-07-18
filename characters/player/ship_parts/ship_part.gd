class_name ShipPart extends CollisionSprite2D

#TODO: Changed to CharacterBody2D because this has to work on enemies too.
var ship: CharacterBody2D


func _ready() -> void:
	super()
	ship = find_player(self)
	tree_exiting.connect(_on_exiting_tree)


func find_player(node: Node) -> CharacterBody2D:
	var object: Node = node.get_parent()
	if object is CharacterBody2D: #TODO: Changed to CharacterBody2D because this has to work on enemies too.
		return object
	if object is MapLevel2D:
		return null
	else:
		return find_player(object)


func _on_exiting_tree() -> void:
	for polygon in collision_polygons:
		delay_reparent.call_deferred(polygon)


func _enter_tree() -> void:
	var new_ship: Variant = find_player(self)
	if new_ship is CharacterBody2D:
		ship = new_ship
		for polygon in collision_polygons:
			polygon.reparent.call_deferred(ship)


func attach(node: Node2D) -> void:
	for polygon in collision_polygons:
		polygon.reparent.call_deferred(node)


func delay_reparent(node: Node2D) -> void:
	if self.is_queued_for_deletion() or self == null:
		node.queue_free()
	else:
		node.reparent(self)
