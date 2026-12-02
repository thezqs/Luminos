extends Node

const MUSIC_BUS := &"Music"
const SFX_BUS := &"Sfx"

var settings: Settings

func _enter_tree() -> void:
	settings = Settings.load_settings()

	if settings == null:
		settings = Settings.new()

	settings.changed.connect(apply_settings)

	apply_settings()

func _exit_tree() -> void:
	settings.changed.disconnect(apply_settings)
	settings.save_settings()

func apply_settings() -> void:
	apply_bus_volume(&"Music", settings.music_volume)
	apply_bus_volume(&"Sfx", settings.sfx_volume)

func apply_bus_volume(bus: StringName, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus)
	if idx == -1:
		push_warning("Audio bus no encontrado: %s" % bus)
		return
	AudioServer.set_bus_volume_linear(idx, value / 100.0)
