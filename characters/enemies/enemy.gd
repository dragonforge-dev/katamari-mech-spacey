class_name Enemy extends CharacterBody2D

const NAV_BUOY = preload("uid://ctcvpjbp57vma")
const TRASH = preload("uid://ddjaiu142u5y1")

@export var health: float = 40.0:
	set(value):
		health = value
		if health <= 0.0:
			die()
@export var missiles: int = 0
@export var textures: Array[Texture2D]
@export var radar_icons: Array[Texture2D]
@export var debris: PackedScene
@export var min_debris: int = 2
@export var max_debris: int = 4
@export_category("Ship Part Stats")
@export var deceleration_speed: float = 0.0
@export var weapons_range: float = 200.0

var collision_sprite_2d: CollisionSprite2D
var radar_icon: Texture2D
var target: Node2D
# Determines if the target is in the front 45 degree arc.
var target_detected: bool = false
# The next nav point for the enemy, randomly created
var nav_buoy: StaticBody2D

@onready var explosion_sound: AudioStreamPlayer2D = $"Explosion Sound"
@onready var explosion: GPUParticles2D = $Explosion

@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D
# When the player is detected by enemies.
@onready var radar: Area2D = $Radar
# Used to determine when to start thrusters to chase player - when they are
# within a 90 front arc.
@onready var front_detector: Area2D = $"Front Detector"
# Determine when the player is dead ahead.
@onready var target_lock: ShapeCast2D = $TargetLock
@onready var right: ShapeCast2D = $Right
@onready var left: ShapeCast2D = $Left
#Detects the nav buoy
@onready var buoy_detector: Area2D = $BuoyDetector
@onready var left_buoy: ShapeCast2D = $LeftBuoy
@onready var right_buoy: ShapeCast2D = $RightBuoy
#Prevents two ships butting heads and dropping the framerate. Also prevents
# ships from getting stuck on asteroids.
@onready var avoidance_shape_cast: ShapeCast2D = $AvoidanceShapeCast
@onready var avoidance_timer: Timer = $AvoidanceTimer


func _ready() -> void:
	var random_ship: int = randi_range(0, textures.size() - 1)
	collision_sprite_2d = CollisionSprite2D.new()
	collision_sprite_2d.texture = textures[random_ship]
	collision_sprite_2d.flip_v = true
	add_child(collision_sprite_2d)
	radar_icon = radar_icons[random_ship]
	
	# Arming
	missiles = randi_range(0, 8) - 5
	
	$Placeholder.hide()
	radar.body_entered.connect(_on_radar_entered)
	radar.body_exited.connect(_on_radar_exited)
	front_detector.body_entered.connect(_on_body_detected)
	front_detector.body_exited.connect(_on_body_lost)
	
	#NavBuoy
	nav_buoy = NAV_BUOY.instantiate()
	nav_buoy.global_position = global_position
	add_sibling(nav_buoy)
	deploy_nav_buoy()
	buoy_detector.area_entered.connect(_on_buoy_reached)
	
	#avoidance
	avoidance_timer.timeout.connect(_detect_obstacles)


func _physics_process(_delta: float) -> void:
	if target is Player:
		if not target.is_alive: #If the player is dead
			target = nav_buoy
	else:
			target = nav_buoy # Or the ship has no target
	move_and_slide()


func hit(damage: float) -> void:
	health -= damage


func die() -> void:
	Game.kills += 1
	explosion_sound.play()
	explosion.emitting = true
	collision_sprite_2d.hide()
	collision_sprite_2d.disable_polygons()
	drop_ship_parts()
	if debris:
		for i in randi_range(min_debris, max_debris):
			var new_debris: Node2D = debris.instantiate()
			if new_debris is Asteroid:
				var impulse: Vector2 = Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))
				new_debris.global_position = global_position + impulse
			else:
				new_debris.global_position = global_position
			call_deferred("add_sibling", new_debris)
	await get_tree().create_timer(max(explosion_sound.stream.get_length(), explosion.lifetime)).timeout
	queue_free()


func _on_radar_entered(player: Player) -> void:
	Game.debug_message.emit("enemy_radar", "Ship On RADAR")
	if player.is_alive:
		target = player


func _on_radar_exited(_player: Player) -> void:
	Game.debug_message.emit("enemy_radar", "Ship Off RADAR")
	target = null


func _on_body_detected(_player: Player) -> void:
	target_detected = true


func _on_body_lost(_player: Player) -> void:
	target_detected = false


#Detaches all ship parts
func drop_ship_parts() -> void:
	for ship_part in get_children():
		if ship_part is ShipPart:
			var trash: Trash = TRASH.instantiate()
			trash.global_position = ship_part.global_position
			trash.rotation_velocity = rotation_degrees
			trash.velocity = (trash.global_position - global_position) * 2.0
			get_parent().add_child(trash)
			ship_part.reparent(trash)
			ship_part.ship = null
			ship_part.attach(ship_part.find_collision_2d_object(ship_part))


## Returns -1 if the left detector, 1 if the right, and 0 if both or neither.
func get_rotation_direction() -> float:
	if left.is_colliding() and not right.is_colliding():
		return -1.0
	if right.is_colliding() and not left.is_colliding():
		return 1.0
	if left.is_colliding() and right.is_colliding():
		return 0.0
	if left_buoy.is_colliding() and not right_buoy.is_colliding():
		return -1.0
	if right_buoy.is_colliding() and not left_buoy.is_colliding():
		return 1.0
	return 0.0


func deploy_nav_buoy() -> void:
	nav_buoy.global_position += Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * 480


# If the buoy found is mine, send it out again. If not, ignore it.
func _on_buoy_reached(buoy: StaticBody2D) -> void:
	if buoy == nav_buoy:
		deploy_nav_buoy()


func _detect_obstacles() -> void:
	if avoidance_shape_cast.is_colliding():
		#print("Avoidance Triggered by %s" % name)
		deploy_nav_buoy()
