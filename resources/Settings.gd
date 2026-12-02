class_name Settings extends Resource

const PATH = "user://settings.tres"

@export var offset_ms: float = 0.0:
	set(new):
		offset_ms = new
		emit_changed()

@export var music_volume: float = 100.0:
	set(new):
		new = clampf(new, 0.0, 100.0)
		music_volume = new
		emit_changed()

@export var sfx_volume: float = 50:
	set(new):
		new = clampf(new, 0.0, 100.0)
		sfx_volume = new
		emit_changed()

@export var enable_hit_sounds: bool = true

func save_settings() -> void:
	ResourceSaver.save(self, PATH)


static func load_settings() -> Settings:
	return ResourceLoader.load(PATH)
