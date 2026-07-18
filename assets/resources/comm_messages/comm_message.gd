class_name CommMessage extends Resource

#Note this is to queue comm messages

@export var comm_number: int
@export var message: String
@export var avatar: Texture2D
@export var audio: AudioStream
@export var start_call: bool = false
@export var end_call: bool = false
