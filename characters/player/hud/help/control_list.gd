class_name ControlList extends VBoxContainer

const HUD_ACTION_DISPLAY = preload("uid://cvawg7yl0a33o")


@export var actions: Array[String] = [
	"zoom_in",
	"zoom_out",
	#"zoom_radar_in",
	#"zoom_radar_out",
	"rotate_left",
	"rotate_right",
	"thrust",
	"fire",
	"fire_missile",
	"pause",
]


func _ready() -> void:
	for action in actions:
		var action_display := HUD_ACTION_DISPLAY.instantiate()
		add_child(action_display)
		action_display.set_action(action)
