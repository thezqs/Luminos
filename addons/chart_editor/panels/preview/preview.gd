@tool class_name Preview extends PanelContainer

@onready var chart_preview: ChartPreview = %ChartPreview
@onready var pattern_preview: PatternPreview = %PatternPreview
@onready var color_rect: ColorRect = $ColorRect

func _on_tab_bar_tab_changed(tab: int) -> void:
	chart_preview.visible = tab == 0
	pattern_preview.visible = tab == 1

func _process(delta: float) -> void:
	if not ChartEditor.current_chart:
		return

	color_rect.color = AnimTools.get_value(ChartEditor.current_chart.background_color, \
		ChartEditor.current_global_step, Color.DARK_CYAN)
