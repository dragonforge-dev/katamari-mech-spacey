extends SplashScreen


func _on_visibility_changed() -> void:
	if visible == true:
		if video_player != null:
			if mute_sound:
				video_player.bus = MUTED_BUS
			video_player.play()
		if animation_player != null and animation_player.has_animation(SHOW):
			if mute_sound:
				for audio_stream_player in get_children():
					if audio_stream_player is AudioStreamPlayer:
						audio_stream_player.bus = MUTED_BUS
			animation_player.play(SHOW)
		await get_tree().create_timer(display_time).timeout
		splash_complete.emit()
