class_name TerminalMessage extends HBoxContainer

const TERMINAL_MESSAGE_DISSOLVE = preload("uid://bbn3mi1s657at")

@onready var message_label: Label = $MessageLabel
@onready var texture_rect: TextureRect = $TextureRect
@onready var self_destruct_timer: Timer = $"Self Destruct Timer"


var dissolve_speed := 1.0

func _ready() -> void:
	message_label.material = TERMINAL_MESSAGE_DISSOLVE.duplicate()
	texture_rect.material = message_label.material
	self_destruct_timer.timeout.connect(_self_destruct)


func _self_destruct() -> void:
	var tween := create_tween()
	tween.tween_property(message_label, "material:shader_parameter/progress", 1.0, dissolve_speed)
	await get_tree().create_timer(dissolve_speed).timeout
	queue_free()
