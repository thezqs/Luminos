class_name SettingsPanel extends SmoothPanel

const TEST_DRUM_LOOP = preload("uid://26sknllouvsl")

@onready var offset_slider: HSlider = %OffsetSlider
@onready var music_volume_slider: HSlider = %MusicVolumeSlider
@onready var sfx_volume_slider: HSlider = %SfxVolumeSlider
@onready var smooth_audio_stream_player: SmoothAudioStreamPlayer = %SmoothAudioStreamPlayer
@onready var offset_label: Label = %OffsetLabel
@onready var default_offset: Button = %DefaultOffset
@onready var game_preview: PanelContainer = %GamePreview
@onready var enable_hit_sounds: CheckButton = %EnableHitSounds


func _ready() -> void:
	offset_slider.set_value_no_signal(SettingsManager.settings.offset_ms)
	offset_label.text = "Audio Offset: " + str(SettingsManager.settings.offset_ms) + " ms"
	default_offset.visible = not is_zero_approx(SettingsManager.settings.offset_ms)

	music_volume_slider.set_value_no_signal(SettingsManager.settings.music_volume)
	sfx_volume_slider.set_value_no_signal(SettingsManager.settings.sfx_volume)

	enable_hit_sounds.button_pressed = SettingsManager.settings.enable_hit_sounds


func _on_offset_slider_value_changed(value: float) -> void:
	SettingsManager.settings.offset_ms = value
	default_offset.visible = not is_zero_approx(value)
	offset_label.text = "Audio Offset: " + str(value) + " ms"


func _on_music_volume_slider_value_changed(value: float) -> void:
	SettingsManager.settings.music_volume = value


func _on_fx_volume_slider_value_changed(value: float) -> void:
	SettingsManager.settings.sfx_volume = value


func _on_visibility_changed() -> void:
	if not smooth_audio_stream_player:
		print(1)
		return

	if visible:
		print(3)
		smooth_audio_stream_player.smooth_play()
	else:
		print(2)
		smooth_audio_stream_player.smooth_stop()


func _on_default_offset_pressed() -> void:
	SettingsManager.settings.offset_ms = 0
	offset_slider.set_value_no_signal(SettingsManager.settings.offset_ms)
	offset_label.text = "Audio Offset: " + str(0) + " ms"
	default_offset.hide()


func _on_enable_hit_sounds_toggled(toggled_on: bool) -> void:	SettingsManager.settings.enable_hit_sounds = toggled_on
