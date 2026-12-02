extends Node2D

var to: Vector2:
	set(new):
		to = new
		queue_redraw()

func _draw() -> void:
	if to != Vector2.INF:
		draw_line(Vector2.ZERO, to_local(to), Color.WHITE, 3, true)
