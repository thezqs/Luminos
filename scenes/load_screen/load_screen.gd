class_name LoadScreen extends CanvasLayer

static var chart_metadata: ChartMetadata


@onready var song_credits: Label = %Song
@onready var illustration_credits: Label = %Illustration
@onready var chart_credits: Label = %Chart

@onready var cover: TextureRect = %Cover
@onready var name_chart: Label = %NameChart

@onready var tip: Label = %Tip

func _ready() -> void:
	song_credits.text = chart_metadata.song_credits
	illustration_credits.text = chart_metadata.illustration_credits
	chart_credits.text = chart_metadata.chart_credits

	cover.texture = chart_metadata.cover
	name_chart.text = chart_metadata.name

	if not chart_metadata.charts_path.has(Game.current_difficulty):
		get_tree().change_scene_to_packed(LuminosCore.main)
		return

	var path: String = chart_metadata.charts_path[Game.current_difficulty]

	var chart: Chart = await ThreadTools.load_thread(path)
	var processed_chart: ProcessedChart = await ThreadTools.work_thread(ProcessedChart.from_raw.bind(chart))

	Game.chart = processed_chart
	Game.chart_metadata = chart_metadata

	await get_tree().create_timer(1).timeout

	var change_scene := LuminosCore.change_scene.bind(LuminosCore.game)
	await Effects.load_effect(true, change_scene)
