#Game Autoload
extends GameBase

# Fixing Pipeline Stutter Lag by preloading all the Particle Materials.
const ASTEROID_BIG = preload("uid://wml0qhoqvyci")
const ASTEROID_BIG_2 = preload("uid://brlwlicu4ta0y")
const ASTEROID_MEDIUM = preload("uid://hqml88uwp5re")
const ASTEROID_MEDIUM_2 = preload("uid://sp4adin7r8nh")
const PICKUP = preload("uid://dcvhgsrbxnmya")
#Achievements
const INNER_BORDER_BRONZE = preload("uid://cof00p0fl2kkq")
const INNER_BORDER_GOLD = preload("uid://cgaejrw0stwqj")
const INNER_BORDER_SILVER = preload("uid://cg6gun3qkl1qy")
const CREDITS_ACHIEVEMENT_10 = preload("uid://4dfdyanaadfv")
const CREDITS_ACHIEVEMENT_50 = preload("uid://ydwe4hyn7dvt")
const CREDITS_ACHIEVEMENT_100 = preload("uid://bbmqx7awgruk5")
const KILLS_ACHIEVEMENT_5 = preload("uid://wfcn5phbgxvo")
const KILLS_ACHIEVEMENT_25 = preload("uid://1m5ugbmtgban")
const KILLS_ACHIEVEMENT_50 = preload("uid://do1mcl3isjtn8")
const ASTEROIDS_ACHIEVEMENT_10 = preload("uid://cw1rvyll42db8")
const ASTEROIDS_ACHIEVEMENT_50 = preload("uid://ca0n1dxr403lu")
const ASTEROIDS_ACHIEVEMENT_100 = preload("uid://daxrn8kmyn7ct")
const SLINGSHOT_ACHIEVEMENT_5 = preload("uid://pflmcjaw4qjf")
const SLINGSHOT_ACHIEVEMENT_25 = preload("uid://cpj38fxy4iq5c")
const SLINGSHOT_ACHIEVEMENT_50 = preload("uid://dchi7enbcy1r7")


@warning_ignore("unused_signal")
signal terminal_message(message: String, image: Texture2D)
@warning_ignore("unused_signal")
signal comm_call_start(comm: int)
@warning_ignore("unused_signal")
signal comm_call_end(comm: int)
@warning_ignore("unused_signal")
signal comm_message(message: String, avatar: Texture2D, line: AudioStream, comm: int)
@warning_ignore("unused_signal")
signal comm_voice_message(message: String, avatar: Texture2D, line: AudioStream, comm: int)
# debug message queue.
@warning_ignore("unused_signal")
signal debug_message(category: String, message: String)
signal debug_toggled(value: bool)
@warning_ignore("unused_signal")
signal credits_changed
@warning_ignore("unused_signal")
signal achievement(texture: Texture2D, border_texture: Texture2D)


@export var materials_to_compile: Array[Material] = []
## Whether debug is on or not.
@export var debug: bool = false:
	set(value):
		if not OS.is_debug_build(): #Can't turn debug on outside the editor or a debug build.
			value = false
		debug = value
		debug_toggled.emit(value)

var current_level: MapLevel2D
#Turning off because it's not working the way I want.
var starfield_panning: bool = false:
	set(value):
		starfield_panning = value
		Disk.save_setting(starfield_panning, "starfield_panning")
#Turning off because it's not working the way I want.
var starfield_acceleration: bool = false:
	set(value):
		starfield_acceleration = value
		Disk.save_setting(starfield_acceleration, "starfield_acceleration")
# Used for mouse with editor interface.
var is_dragging := false
var achievements: Dictionary[String,bool]
var credits: int = 0:
	set(value):
		credits = value
		credits_changed.emit()
		Disk.save_game()
		if credits >= 10 and not achievements.has("CREDITS_ACHIEVEMENT_10"):
			hit_achievement("CREDITS_ACHIEVEMENT_10", CREDITS_ACHIEVEMENT_10, INNER_BORDER_BRONZE)
		if credits >= 50 and not achievements.has("CREDITS_ACHIEVEMENT_50"):
			hit_achievement("CREDITS_ACHIEVEMENT_50", CREDITS_ACHIEVEMENT_50, INNER_BORDER_SILVER)
		if credits >= 100 and not achievements.has("CREDITS_ACHIEVEMENT_100"):
			hit_achievement("CREDITS_ACHIEVEMENT_100", CREDITS_ACHIEVEMENT_100, INNER_BORDER_GOLD)
var kills: int = 0:
	set(value):
		kills = value
		Disk.save_game()
		if kills >= 5 and not achievements.has("KILLS_ACHIEVEMENT_5"):
			hit_achievement("KILLS_ACHIEVEMENT_5", KILLS_ACHIEVEMENT_5, INNER_BORDER_BRONZE)
		if kills >= 25 and not achievements.has("KILLS_ACHIEVEMENT_25"):
			hit_achievement("KILLS_ACHIEVEMENT_25", KILLS_ACHIEVEMENT_25, INNER_BORDER_SILVER)
		if kills >= 50 and not achievements.has("KILLS_ACHIEVEMENT_50"):
			hit_achievement("KILLS_ACHIEVEMENT_50", KILLS_ACHIEVEMENT_50, INNER_BORDER_GOLD)
var asteroids: int = 0:
	set(value):
		asteroids = value
		Disk.save_game()
		if asteroids >= 10 and not achievements.has("ASTEROIDS_ACHIEVEMENT_10"):
			hit_achievement("ASTEROIDS_ACHIEVEMENT_10", ASTEROIDS_ACHIEVEMENT_10, INNER_BORDER_BRONZE)
		if asteroids >= 50 and not achievements.has("ASTEROIDS_ACHIEVEMENT_50"):
			hit_achievement("ASTEROIDS_ACHIEVEMENT_50", ASTEROIDS_ACHIEVEMENT_50, INNER_BORDER_SILVER)
		if asteroids >= 100 and not achievements.has("ASTEROIDS_ACHIEVEMENT_100"):
			hit_achievement("ASTEROIDS_ACHIEVEMENT_100", ASTEROIDS_ACHIEVEMENT_100, INNER_BORDER_GOLD)


func _ready() -> void:
	super()
	if Disk.load_setting("starfield_panning") != null:
		starfield_panning = Disk.load_setting("starfield_panning")
	if Disk.load_setting("starfield_acceleration") != null:
		starfield_acceleration = Disk.load_setting("starfield_acceleration")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug"):
		debug = !debug


# Save game in progress status.
func save_node() -> Dictionary:
	var save_data: Dictionary = {
		"credits": credits,
		"kills": kills,
		"asteroids": asteroids,
		"achievements": achievements,
		"level_path": level_path,
	}
	return save_data


# Load game in progress status.
func load_node(save_data: Dictionary) -> void:
	if not save_data.is_empty():
		if save_data.has("credits"):
			credits = save_data["credits"]
		if save_data.has("kills"):
			kills = save_data["kills"]
		if save_data.has("asteroids"):
			asteroids = save_data["asteroids"]
		if save_data.has("achievements"):
			achievements = save_data["achievements"]
		level_path = save_data["level_path"]


func hit_achievement(achievement_name: String, texture: Texture2D, border_texture: Texture2D) -> void:
	achievements[achievement_name] = true
	achievement.emit(texture, border_texture)
	terminal_message.emit(achievement_name, null)
	Disk.save_game()
