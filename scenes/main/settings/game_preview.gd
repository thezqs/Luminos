extends PanelContainer

const BPM: float = 90

var diagonal: float

@onready var smooth_audio_stream_player: SmoothAudioStreamPlayer = $"../../../../SmoothAudioStreamPlayer"
@onready var diff_label: Label = %diff
@onready var tip_label: Label = %TipLabel

var attempts_diff: PackedFloat64Array = []

var particle := Particle.new()
var note_dist: float

var note_visible: bool = true


func _ready() -> void:
	await get_tree().process_frame

	diagonal = GameplayDraw.get_diagonal(size)


func _process(delta: float) -> void:
	if not visible:
		return

	if Input.is_action_just_pressed(&"cyan"):
		var dist_sec: float = GameplayTools.to_seconds(get_note_diff(), BPM, 4)

		if abs(dist_sec) < Game.PERFECT_WINDOW:
			particle.color = Color.CYAN
		elif abs(dist_sec) < Game.GOOD_WINDOW:
			particle.color = Color.GREEN
		else:
			return

		note_visible = false
		particle.reset()

		if SettingsManager.settings.enable_hit_sounds:
			SfxManager.play_sfx(SfxManager.SfxType.NOTE_TAP)

		var diff_ms: float = snappedi(GameplayTools.to_seconds(get_note_diff(), BPM, 4) * 1000.0, 1)
		diff_label.text = "diff: " + str(diff_ms) + " ms"
		attempts_diff.append(SettingsManager.settings.offset_ms + diff_ms)

		tip_label.text = "Offset recomendado: %s" % get_tip_diff()

		particle.position = size * 0.5

	particle.update(delta)

	queue_redraw()


func _draw() -> void:
	draw_set_transform(size * 0.5)
	GameplayDraw.draw_target(self, Color.CYAN)

	var diff: float = get_note_diff()

	var note_position_y: float = diff * diagonal * 0.2
	var note_modulate := Color.WHITE
	var diff_sec: float = GameplayTools.to_seconds(diff, BPM, 4)

	if diff_sec > 0:
		var alpha: float = remap(diff_sec, 0, Game.WINDOW, 1, 0)
		note_modulate.a = alpha


	GameplayDraw.draw_tap_note(self, note_position_y, note_modulate)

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


func get_tip_diff() -> float:
	if attempts_diff.is_empty():
		return 0.0

	var sorted := attempts_diff.duplicate()
	sorted.sort()

	var mid := sorted.size() >> 1
	if sorted.size() % 2 == 0:
		return snappedi((sorted[mid - 1] + sorted[mid]) * 0.5, 1)

	return snappedi(sorted[mid], 1)
