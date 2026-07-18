class_name DragAndDrop extends Area2D

const CLICK_2 = preload("uid://4xs4d73j5hhi")
const CLICK_4 = preload("uid://md0scbjv5ha4")
const ROLLOVER_3 = preload("uid://dom4ll278xk7l")
const SERVO_MOTOR_A = preload("uid://clgof1y886h0g")

var draggable := false
var is_inside_droppable := false
var slot: Node2D
var offset: Vector2
var initial_position: Vector2
var starting_position: Vector2
var previous_parent: Node

@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"
@onready var ship_part: ShipPart = $".."


func _ready() -> void:
	area_entered.connect(_on_slot_entered)
	area_exited.connect(_on_slot_exited)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	starting_position = global_position


func _process(_delta: float) -> void:
	if draggable:
		if Input.is_action_just_pressed("click"):
			_play_sound(CLICK_4)
			initial_position = global_position
			offset = get_global_mouse_position() - global_position
			Game.is_dragging = true
		if Input.is_action_pressed("click"):
			global_position = get_global_mouse_position()
		elif Input.is_action_just_released("click"):
			Game.is_dragging = false
			var tween: Tween = create_tween()
			if is_inside_droppable:
				_play_sound(SERVO_MOTOR_A)
				tween.tween_property(self, "global_position", slot.global_position, 0.2).set_ease(Tween.EASE_OUT)
				previous_parent = get_parent()
				call_deferred("reparent", slot)
			else:
				_play_sound(CLICK_2)
				tween.tween_property(self, "global_position", initial_position, 0.2).set_ease(Tween.EASE_OUT)
		if Input.is_action_just_pressed("rotate_left"):
			rotation -= deg_to_rad(90)
			if rad_to_deg(rotation) <= -360:
				rotation = 0
		elif Input.is_action_just_pressed("rotate_right"):
			rotation += deg_to_rad(90)
			if rad_to_deg(rotation) >= 360:
				rotation = 0
		if Input.is_action_just_pressed("flip"):
			ship_part.flip_h = !ship_part.flip_h

func _on_mouse_entered() -> void:
	if not Game.is_dragging:
		_play_sound(ROLLOVER_3)
		draggable = true
		scale = Vector2.ONE * 1.05


func _on_mouse_exited() -> void:
	if not Game.is_dragging:
		draggable = false
		scale = Vector2.ONE


func _on_slot_entered(area: Area2D) -> void:
	is_inside_droppable = true
	_play_sound(ROLLOVER_3)
	slot = area


func _on_slot_exited(_area: Area2D) -> void:
	is_inside_droppable = false
	slot = null


func _play_sound(sound: AudioStream) -> void:
	audio_stream_player.stream = sound
	audio_stream_player.play()


func reset() -> void:
	global_position = starting_position
	call_deferred("reparent", previous_parent)
