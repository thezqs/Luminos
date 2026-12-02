@tool class_name SizeContainer extends Container

func _get_minimum_size() -> Vector2:
	var min_size = Vector2.ZERO
	for child in get_children():
		if child is Control:
			min_size = min_size.max(child.get_combined_minimum_size())
	return min_size
