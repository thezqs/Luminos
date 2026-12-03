class_name Particle extends RefCounted

signal delete(particle: Particle)

const MAX_DURATION: float = 0.25

var scale: Vector2 = Vector2.ONE
var alpha: float = 1
var remaining: float = MAX_DURATION
var color: Color
var position: Vector2

var sub_particles: Array[SubParticle] = []

func _init() -> void:
	var total: int = 3

	for i in total:
		sub_particles.append(SubParticle.new())

func update(delta: float) -> void:
	remaining -= delta
	alpha = remap(remaining, MAX_DURATION, 0, 1, 0)
	scale = Vector2.ONE * remap(remaining, MAX_DURATION, 0, 1, 2)

	for sub_particle: SubParticle in sub_particles:
		sub_particle.update(delta)

	if remaining <= 0:
		delete.emit(self)

func reset() -> void:
	remaining = MAX_DURATION

	for sub_particle: SubParticle in sub_particles:
		sub_particle.reset()

func draw(canvas: CanvasItem) -> void:
	canvas.draw_set_transform(position, 45, scale)

	color.a = alpha
	#GameplayDraw.draw_particle(canvas, color)

	for sub_particle: SubParticle in sub_particles:
		sub_particle.draw(canvas, color)
