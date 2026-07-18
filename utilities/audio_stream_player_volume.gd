extends AudioStreamPlayer


func _ready() -> void:
	volume_linear = Sound.get_bus_volume("SFX")
	Sound.volume_changed.connect(_on_volume_changed)


func _on_volume_changed(audio_bus: String, new_value: float) -> void:
	if audio_bus == "SFX":
		volume_linear = new_value
