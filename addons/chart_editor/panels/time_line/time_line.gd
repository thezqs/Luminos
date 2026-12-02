@tool class_name TimeLine extends EditorDock

enum NoteTypes {TAP, CATCH, HOLD, SPECIAL}

const LAYER = preload("uid://b8aqh730wa8i4")

@onready var scroll_container: ScrollContainer = $VBoxContainer/Control/ScrollContainer
@onready var layers: VBoxContainer = $VBoxContainer/Control/ScrollContainer/MarginContainer/Layers
@onready var margin_container: MarginContainer = $VBoxContainer/Control/ScrollContainer/MarginContainer
@onready var time: SpinBox = $VBoxContainer/PanelContainer/HBoxContainer/Time
@onready var play: Button = $VBoxContainer/PanelContainer/HBoxContainer/Play

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

@onready var save: Button = $VBoxContainer/PanelContainer/HBoxContainer/Save

func _ready() -> void:
	await get_tree().process_frame

	ChartEditor.current_chart_changed.connect(_on_chart_changed)
	margin_container.add_theme_constant_override(&"margin_left", size.x * 0.5)
	margin_container.add_theme_constant_override(&"margin_right", size.x * 0.5)

	scroll_container.get_h_scroll_bar().step = 0

	var shortcut := Shortcut.new()
	var ev := InputEventKey.new()
	ev.keycode = KEY_S
	ev.ctrl_pressed = true
	shortcut.events = [ev]

	save.shortcut = shortcut


func _process(delta: float) -> void:
	if audio_stream_player.playing:
		var seconds: float = audio_stream_player.get_playback_position()

		var bpm: float = ChartEditor.current_chart.bpm
		var steps_per_beat: int = ChartEditor.current_chart.steps_per_beat
		var current_step: float = GameplayTools.to_steps(seconds, bpm, steps_per_beat)

		scroll_container.scroll_horizontal = current_step * ChartEditor.PX_PER_STEP

		ChartEditor.current_global_step = current_step
		time.value = current_step
	else:
		var current_px: float = scroll_container.get_h_scroll_bar().value
		var current_step: float = current_px / ChartEditor.PX_PER_STEP

		ChartEditor.current_global_step = current_step
		time.value = current_step


func _on_chart_changed() -> void:
	var chart: Chart = ChartEditor.current_chart

	if chart == null or chart.audio == null:
		close()
		return

	if not visible:
		make_visible()
	var max_step: float = GameplayTools.to_steps(chart.audio.get_length(), chart.bpm, chart.steps_per_beat)
	time.max_value = max_step

	for child: Node in layers.get_children():
		child.queue_free()

	layers.custom_minimum_size.x = max_step * ChartEditor.PX_PER_STEP

	for layer: Layer in chart.layers:
		add_layer(layer)

	audio_stream_player.stream = chart.audio


func add_layer(layer: Layer = null) -> void:
	if layer == null:
		layer = Layer.new()
		ChartEditor.current_chart.layers.append(layer)

	var layer_panel: LayerPanel = LAYER.instantiate()
	layer_panel.data = layer
	layers.add_child(layer_panel)


func _on_add_layer_pressed() -> void:
	add_layer()

	await get_tree().process_frame
	scroll_container.scroll_vertical = scroll_container.get_v_scroll_bar().max_value


func _on_resized() -> void:
	if not margin_container:
		return

	margin_container.add_theme_constant_override(&"margin_left", size.x * 0.5)
	margin_container.add_theme_constant_override(&"margin_right", size.x * 0.5)


func _on_scroll_container_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_LEFT:
			scroll_container.scroll_horizontal -= ChartEditor.PX_PER_STEP
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
			scroll_container.scroll_horizontal += ChartEditor.PX_PER_STEP
			accept_event()


func _on_edit_chart_setting_pressed() -> void:
	EditorInterface.inspect_object(ChartEditor.current_chart)


func _on_play_toggled(toggled_on: bool) -> void:
	if toggled_on:
		var px: float = scroll_container.get_h_scroll_bar().value
		var steps: float = px / ChartEditor.PX_PER_STEP
		var bpm: float = ChartEditor.current_chart.bpm
		var steps_per_beat: int = ChartEditor.current_chart.steps_per_beat
		var seconds: float = GameplayTools.to_seconds(steps, bpm, steps_per_beat)

		audio_stream_player.play(seconds)
	else:
		audio_stream_player.stop()


func _on_save_pressed() -> void:
	var chart = get_node_or_null("/root/ChartEditor").current_chart
	if chart == null:
		return
	var err := ResourceSaver.save(chart, chart.resource_path)
	if err != OK:
		push_error("No se pudo guardar el Chart: %s" % err)
	else:
		EditorInterface.get_resource_filesystem().update_file(chart.resource_path)


func _on_velocity_value_changed(value: float) -> void:
	audio_stream_player.pitch_scale = value
