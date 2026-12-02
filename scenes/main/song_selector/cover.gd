extends PanelContainer

var min_frequency: float = 0.0
var max_frequency: float = 200

var smoothing: float = 10

var _spectrum: AudioEffectSpectrumAnalyzerInstance

func _ready() -> void:
	var music_bus_index: int = AudioServer.get_bus_index("Music")
	_spectrum = AudioServer.get_bus_effect_instance(music_bus_index, 0) as AudioEffectSpectrumAnalyzerInstance

func _process(delta: float) -> void:
	if _spectrum == null:
		return

	var magnitude_vec: Vector2 = _spectrum.get_magnitude_for_frequency_range(min_frequency, max_frequency)
	var current_energy: float = magnitude_vec.length()

	var normalized_energy: float = clamp(current_energy * 3, 0.0, 1.0)
	var target_scale: Vector2 = lerp(Vector2(0.8, 0.8), Vector2.ONE, normalized_energy)

	offset_transform_scale = offset_transform_scale.lerp(target_scale, delta * smoothing)
