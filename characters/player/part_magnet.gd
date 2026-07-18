class_name PartMagnet extends Area2D

#signal item_arrived(item: Node2D)

@export var on: bool = true
	#set(value):
		#on = value
		#if on:
			#gravity_space_override = Area2D.SPACE_OVERRIDE_REPLACE
		#else:
			#gravity_space_override = Area2D.SPACE_OVERRIDE_DISABLED
	
@export var strength := 1000.0
@export var arrived_distance := 100.0

@onready var trash_collector: Node2D = %"Trash Collector"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_body_entered)



func _process(delta: float) -> void:
	if Input.is_action_just_pressed("magnet"):
		on = !on
	if not on:
		return
	
	for item: Node2D in get_tree().get_nodes_in_group("_attracted"):
		var speed: float = item.get_meta("speed")
		item.global_position = item.global_position.move_toward(global_position, speed * delta)
		item.set_meta("speed", speed + strength * delta)
		#if item.global_position.distance_to(global_position) <= arrived_distance:
			#item.reparent(trash_collector)
			#item.remove_from_group("_attracted")
			#item_arrived.emit(item)



func _on_body_entered(part: Node2D) -> void:
	print("Trash Detected!")
	part.add_to_group("_attracted")
	part.set_meta("speed", 0.0)
