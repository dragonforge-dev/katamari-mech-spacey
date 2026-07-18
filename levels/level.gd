extends MapLevel2D

const ENEMY = preload("uid://cf3qmrwfy3vgc")
const ASTEROID_BIG = preload("uid://dg08wxhu0chbi")

@export_category("Music")
@export var level_playlist: Array[Song]
@export_category("Poisson")
@export var poisson_radius: float = 800.0
@export var enemy_poisson_radius: float = 1200.0
@export var retries: int = 5	

var points: Array

@onready var starfield: Parallax2D = $Starfield
@onready var asteroid_spawner: Polygon2D = $"Asteroid Spawner"
@onready var navigation_region_2d: NavigationRegion2D = $NavigationRegion2D
@onready var station: Area2D = $Station
@onready var coin_sound: AudioStreamPlayer = $"Coin Sound"


func _ready() -> void:
	super()
	Music.song_finished.connect(_on_song_finished)
	station.body_entered.connect(_on_ship_docked)


func start(incoming_player: Node, incoming_spawn_position: String) -> void:
	super(incoming_player, incoming_spawn_position)
	starfield.player = player
	
	# Add Asteroids
	points = PoissonDiscSampling.generate_points_for_polygon(asteroid_spawner.polygon, poisson_radius, retries)
	for point: Vector2 in points:
		var asteroid: Asteroid = ASTEROID_BIG.instantiate()
		asteroid.global_position = point
		navigation_region_2d.add_child(asteroid)
	
	# Calculate Navigation Region
	navigation_region_2d.bake_navigation_polygon()
	
	# Add enemies
	points.clear()
	points = PoissonDiscSampling.generate_points_for_polygon(asteroid_spawner.polygon, enemy_poisson_radius, retries)
	for point: Vector2 in points:
		var enemy := ENEMY.instantiate()
		enemy.global_position = point#Vector2(-600,-600) #point
		add_child(enemy)
	
	if level_playlist:
		level_playlist.pick_random().play()


func _on_song_finished() -> void:
	await get_tree().create_timer(3.0).timeout
	level_playlist.pick_random().play()


func _on_ship_docked(ship: Player) -> void:
	for trash: Trash in ship.trash_collector.get_children():
		Game.credits += 1
		trash.queue_free()
		coin_sound.play()
