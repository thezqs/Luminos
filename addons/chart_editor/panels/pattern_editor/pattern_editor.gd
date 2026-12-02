@tool class_name PatternEditor extends EditorDock

@onready var header: PatternEditorHeader = %Header
@onready var lanes: LaneContainer = %Lanes
@onready var pattern_time_line: PatternTimeLine = %PatternTimeLine
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

var init_audio_part: float = 0.0
var is_playing: bool = false
var velocity: float = 1.0


func _ready() -> void:
	ChartEditor.current_pattern_changed.connect(update)
	update()


func _process(delta: float) -> void:
	if not ChartEditor.current_chart or not ChartEditor.current_pattern:
		return

	if is_playing:
		var bpm: float = ChartEditor.current_chart.bpm
		var steps_per_beat: float = ChartEditor.current_chart.steps_per_beat
		ChartEditor.current_pattern_step += GameplayTools.to_steps(
			delta, bpm, steps_per_beat
		) * velocity

		if ChartEditor.current_pattern_step > ChartEditor.current_pattern.length:
			ChartEditor.current_pattern_step -= ChartEditor.current_pattern.length

			audio_stream_player.play(
				GameplayTools.to_seconds(
					ChartEditor.current_pattern_step + init_audio_part,
					ChartEditor.current_chart.bpm,
					ChartEditor.current_chart.steps_per_beat,
				)
			)

		pattern_time_line.scroll_horizontal = (
			ChartEditor.current_pattern_step * ChartEditor.PX_PER_STEP
		)
	else:
		var current_px: float = pattern_time_line.get_h_scroll_bar().value
		var current_step: float = current_px / ChartEditor.PX_PER_STEP

		ChartEditor.current_pattern_step = current_step


func update() -> void:
	if ChartEditor.current_pattern == null or ChartEditor.current_chart == null:
		return

	pattern_time_line.scroll_horizontal = 0
	var chart: Chart = ChartEditor.current_chart

	audio_stream_player.stream = chart.audio
	lanes.update()


func _on_play_button_toggled(toggled_on: bool) -> void:
	is_playing = toggled_on

	if toggled_on:
		audio_stream_player.play(
			GameplayTools.to_seconds(
				ChartEditor.current_pattern_step + init_audio_part,
				ChartEditor.current_chart.bpm,
				ChartEditor.current_chart.steps_per_beat,
			)
		)
	else:
		audio_stream_player.stop()


func _on_velocity_value_changed(value: float) -> void:
	audio_stream_player.pitch_scale = value
	velocity = value


func _on_audio_part_spin_box_value_changed(value: float) -> void:
	init_audio_part = value
