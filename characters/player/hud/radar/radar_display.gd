class_name RadarDisplay extends Control

const DOT_WHITE = preload("uid://lmk3ndm1psx7")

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
		draw_set_transform(position_on_radar, 0.0, Vector2(0.5, 0.5))
		if object is Player:
			continue
		if object is Enemy or object is Asteroid or object is Pickup or object is Station:
			draw_texture(object.radar_icon, Vector2.ZERO - object.radar_icon.get_size() / 2)
		else:
			draw_texture(DOT_WHITE, Vector2.ZERO)
