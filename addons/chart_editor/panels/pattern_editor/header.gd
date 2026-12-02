@tool class_name PatternEditorHeader extends HBoxContainer

@onready var play_button: Button = %PlayButton
@onready var time: SpinBox = %Time
@onready var length_spin_box: SpinBox = %LengthSpinBox


func update() -> void:
	time.set_value_no_signal(ChartEditor.current_pattern_step)
	time.max_value = ChartEditor.current_pattern.length

	length_spin_box.set_value_no_signal(ChartEditor.current_pattern.length)


func _process(delta: float) -> void:
	time.set_value_no_signal(ChartEditor.current_pattern_step)


func _on_length_spin_box_value_changed(value: float) -> void:
	ChartEditor.current_pattern.length = value
