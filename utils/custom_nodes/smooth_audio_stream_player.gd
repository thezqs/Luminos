class_name SmoothAudioStreamPlayer extends AudioStreamPlayer

var tween: Tween
var real_volume_db: float = 0

func _ready() -> void:
	real_volume_db = volume_db
	volume_db = -80


func smooth_stop() -> void:
	if is_instance_valid(tween) and (tween.is_valid() or tween.is_running()):
		tween.kill()

	tween = create_tween()

	tween.tween_property(self, ^"volume_db", -80, 1)
	tween.tween_callback(stop)

	await tween.finished


func smooth_play(from: float = 0) -> void:
	if is_instance_valid(tween) and (tween.is_valid() or tween.is_running()):
		tween.kill()

	tween = create_tween()

	tween.tween_property(self, ^"volume_db", real_volume_db, 1)
	play(from)

	await tween.finished
