class_name PreviewAudioPlayer extends AudioStreamPlayer

var tween_audio: Tween


func stop_preview() -> void:
	if is_instance_valid(tween_audio) and tween_audio.is_valid():
		tween_audio.kill()

	tween_audio = create_tween()

	tween_audio.tween_property(self, ^"volume_db", -80.0, 1)
	await tween_audio.finished
	stop()


func play_preview(start: float, end: float) -> void:
	if is_instance_valid(tween_audio) and tween_audio.is_valid():
		tween_audio.kill()

	tween_audio = create_tween()
	var fade_duration: = 1.0

	var duration := end - start - fade_duration

	play(start)
	volume_db = -80

	tween_audio.tween_property(self, ^"volume_db", 0.0, fade_duration)
	tween_audio.tween_interval(duration)
	tween_audio.tween_property(self, ^"volume_db", -80.0, fade_duration)

	await tween_audio.finished

	if not is_zero_approx(volume_db):
		play_preview(start, end)
	else:
		stop()
