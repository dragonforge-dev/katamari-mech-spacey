class_name Radar extends Area2D

var objects_detected: Array[Node2D]


func _ready() -> void:
	body_entered.connect(_on_entered)
	body_exited.connect(_on_exited)
	area_entered.connect(_on_entered)
	area_exited.connect(_on_exited)


func _on_entered(node: Node2D) -> void:
	objects_detected.append(node)


func _on_exited(node: Node2D) -> void:
	objects_detected.erase(node)
