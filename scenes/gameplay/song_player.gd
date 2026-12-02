class_name SongPlayer extends AudioStreamPlayer

var _play_start_time: float = 0.0
var _anchor_position: float = 0.0
var _time_delay: float = 0.0


func play_song(from_position: float = 0.0) -> void:
	if playing:
		stop()

	_anchor_position = from_position
	_time_delay = AudioServer.get_time_to_next_mix() + AudioServer.get_output_latency()
	_play_start_time = Time.get_ticks_usec()
	play(from_position)


func pause_song() -> void:
	if not playing:
		return
	_anchor_position = get_position()

	stop()


func resume_song() -> void:
	if playing:
		return

	play_song(_anchor_position)


func stop_song() -> void:
	stop()

	_anchor_position = 0.0


func get_position() -> float:
	if not playing:
		return _anchor_position

	var now := Time.get_ticks_usec()
	var startup_end := _play_start_time + (_time_delay * 1_000_000.0)

	if now < startup_end:
		return _anchor_position
	var elapsed := (now - startup_end) / 1_000_000.0
	return _anchor_position + elapsed
