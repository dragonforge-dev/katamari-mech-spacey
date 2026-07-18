extends PanelContainer

@onready var achievement_sound: AudioStreamPlayer = %"Achievement Sound"
@onready var timer: Timer = $Timer
@onready var texture_rect: TextureRect = $VBoxContainer/TextureRect
@onready var border: TextureRect = $BorderMargins/Border


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	timer.timeout.connect(_on_timer_timeout)
	Game.achievement.connect(_on_achievement)


func _on_visibility_changed() -> void:
	if visible:
		achievement_sound.play()
		timer.start()


func _on_timer_timeout() -> void:
	hide()


func _on_achievement(texture: Texture2D, border_texture: Texture2D) -> void:
	texture_rect.texture = texture
	border.texture = border_texture
	show()
