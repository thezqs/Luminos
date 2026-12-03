class_name SubParticle extends RefCounted

const VELOCITY: float = 250
var direction: Vector2
var position: Vector2

func _init() -> void:
	direction = Vector2.from_angle(randf() * TAU)

func update(delta: float) -> void:
	position += direction * (VELOCITY * delta)

func draw(canvas: CanvasItem, modulate: Color) -> void:
	pass # GameplayDraw.draw_sub_particle(canvas, position, modulate)

func reset() -> void:
	direction = Vector2.from_angle(randf() * TAU)
	position = Vector2.ZERO
