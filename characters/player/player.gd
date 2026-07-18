class_name Player extends CharacterBody2D

const SQUARE_BLUE = preload("uid://bax0sexsma2ri")
const SQUARE_WHITE = preload("uid://bcnfpy0s5vhq8")
const SQUARE_SHADOW = preload("uid://d0u3ff5f86h2m")
const avatars: Array[String] = [
	"demonic",
	"robotic",
	"adorable",
	"princess",
	"spider",
	"assassin",
	"engineer",
	"gunslinger",
]

@export_group("Speed Stats", "starting")
@export var deceleration_speed: float = 0.0
@export_group("Starting Stats", "starting")
@export var starting_shields: float = 0.0
@export var starting_missiles: int = 0
@export_group("Limits", "max")
@export var max_shields: float = 200.0
@export var max_missiles: int = 30
@export var temp_spawn_dialogue: Array[AudioStream]

var missiles: int = 0:
	set(value):
		if value <= 0:
			value = 0
			missile_hud.hide()
		elif missiles == 0 and value > 0:
			missile_hud.show()
		elif value > max_missiles:
			value = max_missiles
		missiles = value
		missile_hud.calculate(missiles)
var shields: float = 0.0:
	set(value):
		if value <= 0:
			value = 0
			shield_hud.hide()
			if shields > 0:
				Game.terminal_message.emit("SHIELDS_DEPLETED", SQUARE_SHADOW)
				die()
		elif shields == 0 and value > 0:
			Game.terminal_message.emit("CHARGING_SHIELDS", SQUARE_BLUE)
			shield_hud.show()
		elif shields <= 10 and value > 10:
			Game.terminal_message.emit("OVERCHARGING_SHIELDS", SQUARE_WHITE)
		elif value > max_shields:
			value = max_shields
			Game.terminal_message.emit("SHIELDS_AT_MAXIMUM", SQUARE_WHITE)
		shields = value
		Game.debug_message.emit("player_shields", "Shields: %s" % shields)
		shield_hud.calculate(shields)
var avatar_index: int
var avatar_option: int
var is_alive: bool = true

# HUD
@onready var missile_hud: PanelContainer = %"Missile HUD"
@onready var shield_hud: ShieldHUD = %"Shield HUD"
@onready var respawn_hud: PanelContainer = $"HUD/MarginContainer/Respawn HUD"
@onready var respawn_button: Button = %"Respawn Button"
# Comms HUD
@onready var monitor_2: PanelContainer = %Monitor2
# Death
@onready var explosion_sound: AudioStreamPlayer2D = $"Explosion Sound"
@onready var explosion: GPUParticles2D = $Explosion
#Shields
@onready var shield_visual_effect: Sprite2D = $"Shield Visual Effect"
@onready var shield_hit_sound: AudioStreamPlayer2D = $"Shield Hit Sound"
@onready var shield_destroyed_sound: AudioStreamPlayer2D = $"Shield Destroyed Sound"
#Trash
@onready var trash_collector: Node2D = %"Trash Collector"


func _ready() -> void:
	missiles = starting_missiles # Forces HUD calculation
	shields = starting_shields #Forces the HUD calculation
	respawn_hud.hide()
	random_character_select()
	respawn_button.pressed.connect(respawn)


func _physics_process(_delta: float) -> void:
	move_and_slide()


func _process(_delta: float) -> void:
	for node in get_children():
		if node is CollisionSpritePolygon2D:
			if node.creator == null:
				node.queue_free()


func hit(damage: float) -> void:
	if shields > 0.0:
		shields -= damage
		if shields <= 0:
			shield_destroyed_sound.play()
			var tween: Tween = create_tween()
			tween.tween_property(shield_visual_effect, "material:shader_parameter/inner_radius", 0.4, shield_destroyed_sound.stream.get_length()/2)
			tween.chain().tween_property(shield_visual_effect, "material:shader_parameter/inner_radius", 0.49, shield_destroyed_sound.stream.get_length()/2)
		else:
			shield_hit_sound.play()
			var tween: Tween = create_tween()
			tween.tween_property(shield_visual_effect, "material:shader_parameter/inner_radius", 0.4, shield_hit_sound.stream.get_length()/2)
			tween.chain().tween_property(shield_visual_effect, "material:shader_parameter/inner_radius", 0.49, shield_hit_sound.stream.get_length()/2)


func die() -> void:
	is_alive = false
	hide_ship_parts()
	explosion_sound.play()
	explosion.emitting = true
	set_physics_process(false)

	var audio: Dictionary[String,AudioStream] = get_random_voice_line(avatar_index, "dying")
	var key: String = audio.keys()[0]
	var comm_number: int = randi_range(1, 4)
	Game.comm_call_start.emit(comm_number)
	Game.comm_voice_message.emit(
		avatars[avatar_index].to_upper() + "_" + "DYING" + "_" + key,
		get_random_avatar(avatar_index, avatar_option), 
		audio[key], 
		comm_number)
	Game.comm_call_end.emit(comm_number)
	#await get_tree().create_timer(max(explosion_sound.stream.get_length(), explosion.lifetime)).timeout
	await get_tree().create_timer(audio[key].get_length()).timeout
	respawn_hud.show()
	respawn_button.grab_focus()
	


func respawn() -> void:
	is_alive = true
	respawn_hud.hide()
	show_ship_parts()
	shields = starting_shields
	missiles = starting_missiles
	set_physics_process(true)
	
	var audio: Dictionary[String,AudioStream] = get_random_voice_line(avatar_index, "respawn")
	var key: String = audio.keys()[0]
	var comm_number: int = randi_range(1, 4)
	Game.comm_call_start.emit(comm_number)
	Game.comm_voice_message.emit(
		avatars[avatar_index].to_upper() + "_" + "RESPAWN" + "_" + key, 
		get_random_avatar(avatar_index, avatar_option), 
		audio[key], 
		comm_number)
	Game.comm_call_end.emit(comm_number)


func add_powerup(power_up: PowerUp) -> void:
	match power_up.power_up_type:
		PowerUp.Type.SHIELD:
			shields += 10.0 * float(power_up.power)
		PowerUp.Type.MISSILE:
			missiles += power_up.power


func random_character_select() -> void:
	## Temp play start
	if not avatar_index:
		avatar_index = randi_range(0, 7)
	if not avatar_option:
		avatar_option = randi_range(1, 2)

	var audio: Dictionary[String,AudioStream] = get_random_voice_line(avatar_index, "character_selection")
	var key: String = audio.keys()[0]
	var comm_number: int = randi_range(1, 4)
	Game.comm_call_start.emit(comm_number)
	Game.comm_voice_message.emit(
		avatars[avatar_index].to_upper() + "_" + "CHARACTER_SELECTION" + "_" + key,
		get_random_avatar(avatar_index, avatar_option), 
		audio[key],
		comm_number)
	Game.comm_call_end.emit(comm_number)


func get_random_avatar(index: int, option: int) -> Texture2D:
	var texture_path: String = "res://assets/textures/avatars/"

	var file_path: String = texture_path + avatars[index] + "/background_" + str(option)
	var file_list: Array[String] = get_file_list(file_path, ".png")
	
	var avatar: Texture2D = load(file_path + "/" + file_list.pick_random())
	return avatar


func get_random_voice_line(index: int, category: String) -> Dictionary[String,AudioStream]:
	var audio_path: String = "res://assets/sound/dialogue/"

	var file_path: String = audio_path + avatars[index] + "/" + category
	var file_list: Array[String] = get_file_list(file_path, ".wav")
	
	var file_name: String = file_list.pick_random()
	var sound_file: AudioStream = load(file_path + "/" + file_name)
	
	#Get the option
	var regex := RegEx.new()
	regex.compile(r"\d")
	var option := regex.search(file_name)
	
	return {option.get_string(): sound_file}


##TDODO: Add to Disk
## Returns a list of files located in the passed file_path that have the passed
## extension.
## Wroks even in exported games.
func get_file_list(file_path: String, extension: String) -> Array[String]:
	if not DirAccess.dir_exists_absolute(file_path):
		return []
	
	var filenames: Array[String]
	var file_list: PackedStringArray = ResourceLoader.list_directory(file_path)
	for file_name: String in file_list:
		if file_name.ends_with(extension):
			filenames.append(file_name)
	
	return filenames


#Detaches all ship parts
func hide_ship_parts() -> void:
	for ship_part in get_children():
		if ship_part is CollisionSprite2D:
			ship_part.hide()
	trash_collector.hide()
	for polygon in get_children():
		if polygon is CollisionPolygon2D:
			polygon.set_deferred("disabled", true)


#Detaches all ship parts
func show_ship_parts() -> void:
	for ship_part in get_children():
		if ship_part is CollisionSprite2D:
			ship_part.show()
	trash_collector.show()
	for polygon in get_children():
		if polygon is CollisionPolygon2D:
			polygon.set_deferred("disabled", false)


func collect_trash(node: Trash) -> void:
	node.call_deferred("reparent", trash_collector)
	node.remove_from_group("_attracted")
