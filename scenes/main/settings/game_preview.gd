extends PanelContainer

const BPM: float = 90

var diagonal: float

@onready var smooth_audio_stream_player: SmoothAudioStreamPlayer = $"../../../../SmoothAudioStreamPlayer"
@onready var diff_label: Label = %diff

var attempts_diff: PackedFloat64Array = []

var particle := Particle.new()
var note_dist: float

var note_visible: bool = true


func _ready() -> void:
	await get_tree().process_frame

	diagonal = GameplayDraw.get_diagonal(size)


func _draw() -> void:
	draw_set_transform(size * 0.5)
	# GameplayDraw.draw_target(self, Color.CYAN)

	var diff: float = get_note_diff()

	var note_position_y: float = diff * diagonal * 0.2
	var note_modulate := Color.WHITE
	var diff_sec: float = GameplayTools.to_seconds(diff, BPM, 4)

	if diff_sec > 0:
		var alpha: float = remap(diff_sec, 0, Game.WINDOW, 1, 0)
		note_modulate.a = alpha


	# GameplayDraw.draw_tap_note(self, note_position_y, note_modulate)

	particle.draw(self)


func get_note_diff() -> float:
	var latency: float = AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	var current_sec: float = smooth_audio_stream_player.get_playback_position() + latency

	current_sec -= SettingsManager.settings.offset_ms / 1000.0

	current_sec = maxf(current_sec, 0)

	var current_step: float = GameplayTools.to_steps(current_sec, BPM, 4)
	current_step = fmod(current_step, 8)

	var note_step: float = 4

	return current_step - note_step
