extends VBoxContainer

const END_COMM_02 = preload("uid://ch7pulos0k3xb")
const START_COMM_06 = preload("uid://cwvftu5kffx7k")
const GLASS_PANEL = preload("uid://bslfc57mber2u")

# FIFO Queue
var comm_queue: Array[CommMessage]
var last_message_complete: bool = true

@onready var monitors: Dictionary[int,PanelContainer] = {
	1: %Monitor1, # Lower left
	2: %Monitor2, # Top left,
	3: %Monitor3, # Lower right,
	4: %Monitor4, # Top right,
}
@onready var dialogue_player: AudioStreamPlayer = %"Dialogue Player"
@onready var loud_dialogue_player: AudioStreamPlayer = %"Loud Dialogue Player"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.comm_call_start.connect(_on_comm_call_start)
	Game.comm_voice_message.connect(_on_comm_voice_message)
	Game.comm_call_end.connect(_on_comm_call_end)


func _process(_delta: float) -> void:
	#If there are messages, and the previoud message is complete, process them
	if comm_queue and last_message_complete:
		_play_message(comm_queue.pop_front())


func _play_message(comm_message: CommMessage) -> void:
	if comm_message == null: #Just in case
		return
	
	var screen: TextureRect = monitors[comm_message.comm_number].get_node("Screen")
	
	last_message_complete = false
	
	if comm_message.message:
		Game.terminal_message.emit(comm_message.message, null)
	
	if comm_message.avatar:
		screen.material.set_shader_parameter("amount", 0.0)
		#if screen.material.get_shader_parameter("amount"):
			#var tween: Tween = create_tween()
			#tween.tween_property(screen, "material:shader_parameter/amount", 0.0, 0.2)
		screen.texture = comm_message.avatar
	
	if comm_message.start_call:
		screen.material.set_shader_parameter("amount", 20.0)
		screen.texture = GLASS_PANEL
		monitors[comm_message.comm_number].show()
		
		dialogue_player.stream = START_COMM_06
		dialogue_player.play()
		await dialogue_player.finished
		last_message_complete = true
		return
	
	if comm_message.end_call:
		screen.material.set_shader_parameter("amount", 20.0)
		screen.texture = GLASS_PANEL
		
		dialogue_player.stream = END_COMM_02
		dialogue_player.play()
		await dialogue_player.finished
		last_message_complete = true
		monitors[comm_message.comm_number].hide()
		return
	
	if comm_message.audio:
		if comm_message.message.contains("PRINCESS") \
		or comm_message.message.contains("SPIDER") \
		or comm_message.message.contains("ASSASSIN"):
			loud_dialogue_player.stream = comm_message.audio
			loud_dialogue_player.play()
			await loud_dialogue_player.finished
			last_message_complete = true
			return
		dialogue_player.stream = comm_message.audio
		dialogue_player.play()
		await dialogue_player.finished
		last_message_complete = true
		return


func _on_comm_call_start(comm_number: int) -> void:
	var comm_message := CommMessage.new()
	comm_message.start_call = true
	comm_message.comm_number = comm_number
	comm_queue.append(comm_message)


func _on_comm_call_end(comm_number: int) -> void:
	var comm_message := CommMessage.new()
	comm_message.end_call = true
	comm_message.comm_number = comm_number
	comm_queue.append(comm_message)


func _on_comm_voice_message(message: String, avatar: Texture2D, audio: AudioStream, comm_number: int) -> void:
	var comm_message := CommMessage.new()
	comm_message.message = message
	comm_message.avatar = avatar
	comm_message.audio = audio
	comm_message.comm_number = comm_number
	comm_queue.append(comm_message)
