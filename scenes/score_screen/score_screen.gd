class_name ScoreScreen extends PanelContainer

@onready var accuracy_label: Label = %AccuracyLabel
@onready var song_name_label: Label = %SongNameLabel
@onready var artist_name_label: Label = %ArtistNameLabel

@onready var miss_label: Label = %MissLabel
@onready var bad_label: Label = %BadLabel
@onready var good_label: Label = %GoodLabel
@onready var perfect_label: Label = %PerfectLabel

func _ready() -> void:
	modulate = Color.TRANSPARENT
	offset_transform_position_ratio = Vector2(0, 0.5)

	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.set_parallel()

	tween.tween_property(self, ^"modulate", Color.WHITE, 0.5)
	tween.tween_property(self, ^"offset_transform_position_ratio", Vector2.ZERO, 0.5)

	var score_state := Game.score_state
	var chart_metadata := Game.chart_metadata

	var difficulty := Game.current_difficulty

	accuracy_label.text =  "%03d%%" % (score_state.accuracy() * 100)

	song_name_label.text = chart_metadata.name
	artist_name_label.text = chart_metadata.song_credits

	miss_label.text = "Miss: " + str(score_state.miss)
	bad_label.text = "Bad: " + str(score_state.bad)
	good_label.text = "Good: " + str(score_state.good)
	perfect_label.text = "Perfect: " + str(score_state.perfect)

	SaveManager.record_progress(chart_metadata.chart_id, difficulty, score_state)

func _on_next_pressed() -> void:
	var tween: Tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	var tween_modulate: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	tween_modulate.tween_property(self, ^"modulate", Color.TRANSPARENT, 0.5).from(Color.WHITE)
	tween.tween_property(self, ^"offset_transform_position_ratio", Vector2(0, 0.5), 0.5)

	await tween.finished

	get_tree().change_scene_to_packed(LuminosCore.main)
