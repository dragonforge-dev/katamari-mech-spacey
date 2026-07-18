class_name Spawner extends Polygon2D

#@export var scene: PackedScene
#@export var poisson_radius: float = 800.0
#@export var retries: int = 5	
#
#var points: Array
#
#
#
#func _ready() -> void:
	#if scene:
		#points = PoissonDiscSampling.generate_points_for_polygon(polygon, poisson_radius, retries)
		#for point: Vector2 in points:
			#var spawn := scene.instantiate()
			#spawn.global_position = point
			#get_parent().call_deferred("add_child", spawn)
