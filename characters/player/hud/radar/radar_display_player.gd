class_name RadarDisplayPlayer extends Control

const PLAYER_LIFE_3_RED = preload("uid://bn08oeiaesd5q")

@export var radar: Radar

var radar_range: float
var display_range: float


func _ready() -> void:
	radar_range = radar.get_node("CollisionShape2D").shape.radius * 2
	display_range = minf(size.x, size.y)


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	for object in radar.objects_detected:
		var point: Vector2 = object.global_position - radar.global_position
		var position_on_radar: Vector2 = (point / radar_range) * display_range
		position_on_radar += get_size() / 2
		if object is Player:
			draw_set_transform(position_on_radar, object.rotation, Vector2(0.5, 0.5))
			draw_texture(PLAYER_LIFE_3_RED, Vector2.ZERO - PLAYER_LIFE_3_RED.get_size() / 2)
