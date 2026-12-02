extends Node2D

const SONG_NODE_SCENE: PackedScene = preload("uid://bogbhdr73k7in")
const DEFAULT_PACK_PATH = "uid://bhregpghlovcc"

static var last_pack: Pack
static var last_song: ChartMetadata


@onready var pack_container: Node2D = $PackContainer
@onready var camera_map: CameraMap = %CameraMap
@onready var song_selector: SongSelector = $CanvasLayer/UI/SongSelector
@onready var color_rect: ColorRect = $CanvasLayer/ColorRect
@onready var main_panel: PanelContaineprint(1)r = $CanvasLayer/UI/MainPanel
@onready var audio_stream_background: SmoothAudioStreamPlayer = $AudioStreamBackground
@onready var audio_stream_background_2: SmoothAudioStreamPlayer = $AudioStreamBackground2
@onready var preview_audio_player: PreviewAudioPlayer = $PreviewAudioPlayer


func _init() -> void:
	if last_pack:
		modulate = Color.TRANSPARENT


func _ready() -> void:
	# audio_stream_background.stream = AMBIENT_MAIN

	if last_pack:
		pass
	elif not SaveManager.progress.last_pack.is_empty():
		last_pack = load(SaveManager.progress.last_pack)

	if last_pack == null:
		last_pack = load(DEFAULT_PACK_PATH)

	camera_map.position = SaveManager.progress.last_position

	resume()


func _on_poweroff_pressed() -> void:
	color_rect.show()

	var final_color := Color.WHITE.lerp(ThemeManager.principal_color, 0.2)

	var tween := create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(color_rect, ^"color", final_color, 1)

	await tween.finished
	color_rect.color = Color.BLACK

	if last_pack:
		SaveManager.progress.last_pack = last_pack.resource_path

	SaveManager.progress.last_position = camera_map.position

	get_tree().quit()


func _on_song_selector_exit() -> void:
	await preview_audio_player.stop_preview()
	audio_stream_background.smooth_play()


func _on_settings_toggled(toggled_on: bool) -> void:
	if toggled_on:
		if song_selector.visible:
			await preview_audio_player.stop_preview()
			preview_audio_player.stop()

		audio_stream_background.smooth_stop()
	else:
		if song_selector.visible:
			preview_audio_player.play_preview(last_song.preview_start, last_song.preview_end)
		else:
			audio_stream_background.smooth_play()


## Funcion para reaundar el paquete anterior y seleccionar la ultima cancion seleccionada.
## Tambien coloca la camara en la ultima posicion.
func resume() -> void:
	ThemeManager.principal_color = last_pack.color

	if last_pack.ambient_music:
		audio_stream_background.stream = last_pack.ambient_music

	# Hacer la animación de reanudar
	main_panel.modulate = Color.TRANSPARENT
	main_panel.offset_transform_position_ratio = Vector2(0, 0.5)

	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.set_parallel()

	tween.tween_property(main_panel, ^"modulate", Color.WHITE, 0.5).from(Color.TRANSPARENT)
	tween.tween_property(main_panel, ^"offset_transform_position_ratio", Vector2.ZERO, 0.5)

	tween.tween_property(self, ^"modulate", Color.WHITE, 1)

	append_songs(last_pack.songs)

	# Si habia una cancion seleccinada la seleccionamos.
	# Claramente debe haber una canción seleccinada porque volvemos del menu principal.
	# Pero no esta de mas verificar.
	if last_song:
		select_song(last_song)
	else:
		audio_stream_background.smooth_play()

## Funcion para cambiar de paquete
func change_package_to(pack: Pack) -> void:
	camera_map.position = Vector2.ZERO

	if song_selector.visible:
		song_selector._on_exit_pressed()

	Effects.load_effect(false,
		func() -> void:
			clear()
			append_songs(pack.songs)

			if pack.ambient_music:
				var transition: Callable

				match pack.ambient_transition_mode:
					Pack.TransitionMode.CUT:
						transition = Pack.transition_cut
					Pack.TransitionMode.CROSSFADE:
						transition = Pack.transition_crossfade
					_:
						breakpoint

				if not transition.is_null() and transition.is_valid():
					transition.call(audio_stream_background, audio_stream_background_2, pack)

			ThemeManager.principal_color = pack.color
			last_pack = pack
	)


## Funcion para limpiar todas las canciones.
func clear() -> void:
	for child: Node in pack_container.get_children():
		child.queue_free()


## Agrega todas las canciones que contiene [code]songs[/code]
func append_songs(songs: Array[ChartMetadata]) -> void:
	for chart_metadata: ChartMetadata in songs:
		var song_node: SongNode = SONG_NODE_SCENE.instantiate()
		song_node.metadata = chart_metadata
		pack_container.add_child(song_node)
		song_node.pressed.connect(select_song)


## Selecciona una cancion
func select_song(chart: ChartMetadata) -> void:
	camera_map.position = chart.position
	camera_map.target_zoom = Vector2.ONE

	song_selector.select(chart)
	last_song = chart

	var audio: AudioStream = await ThreadTools.load_thread(chart.preview_audio_file)

	if not audio:
		return

	preview_audio_player.stream = audio
	preview_audio_player.play_preview(last_song.preview_start, last_song.preview_end)
	audio_stream_background.smooth_stop()
