@tool class_name PatternList extends ItemList

func _get_drag_data(at_position: Vector2) -> Variant:
	if ChartEditor.current_chart == null:
		return

	var item_idx: int = get_item_at_position(at_position)
	var pattern: Pattern = ChartEditor.current_chart.patterns.get(item_idx)

	var drag_preview = Label.new()
	drag_preview.text = get_item_text(item_idx)
	set_drag_preview(drag_preview)

	return pattern
