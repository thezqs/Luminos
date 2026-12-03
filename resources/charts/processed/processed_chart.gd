class_name ProcessedChart extends RefCounted

@warning_ignore("unused_signal")
signal particles(position: Vector2, judgament: Game.Judgament)

var audio: AudioStream

var bpm: float
var steps_per_beat: int
var layers: Array[ProcessedLayer]

static var charts: int = 0

func _init() -> void:
	charts += 1
	print("chart iniciado. Contador de charts: ", charts)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		charts -= 1
		print("chart eliminado. Contador de charts: ", charts)

static func from_raw(raw_chart: Chart) -> ProcessedChart:
	var lane_props: PackedStringArray = []
	var final_lane_props: PackedStringArray = []


	var processed_chart := ProcessedChart.new()

	for data_layer: Layer in raw_chart.layers:
		if data_layer == null:
			continue

		var processed_layer := ProcessedLayer.new()

		for segment: Segment in data_layer.segments:
			if segment == null:
				continue

			var pattern: Pattern = segment.pattern

			if pattern == null:
				continue

			var total_repeat: int = segment.repeat
			var start_step: float = segment.start_step
			var pattern_length: float = pattern.length

			for lane: LaneData in pattern.lanes:
				if lane == null:
					continue

				# total_repeat es el numero de tepeticiones adicionales
				for repeat: int in range(total_repeat + 1):
					var final_lane := ProcessedLane.new()

					var init_step: float = start_step + (repeat * pattern_length)

					final_lane.position_array.append_array(_parse_track(lane.position, init_step))
					final_lane.rotation_array.append_array(_parse_track(lane.rotation, init_step))
					final_lane.target_alpha_array.append_array(_parse_track(lane.target_alpha, init_step))
					final_lane.track_color_array.append_array(_parse_track(lane.track_color, init_step))
					final_lane.scroll_velocity_array.append_array(_parse_track(lane.scroll_velocity, init_step))

					final_lane.notes.append_array(_parse_notes(lane.notes, init_step, final_lane))

					final_lane.start_step = init_step
					final_lane.end_step   = init_step + pattern_length

					# Para evitar que se haga una referencia fuerte que hace que
					# el carril nunca se elimine de la memoria,
					# usamos weakref y una funcion lamba.

					var chart_weak: WeakRef = weakref(processed_chart)

					final_lane.particles.connect(func(position: Vector2, judgment: Game.Judgament) -> void:
						var chart: ProcessedChart = chart_weak.get_ref()
						if chart:
							chart.particles.emit(position, judgment)
						)

					processed_layer.lanes.append(final_lane)

		processed_chart.layers.append(processed_layer)
		processed_layer.lanes.sort_custom(func(a: ProcessedLane, b: ProcessedLane) -> bool:
			return a.start_step < b.start_step
			)

	processed_chart.bpm = raw_chart.bpm
	processed_chart.steps_per_beat = raw_chart.steps_per_beat
	processed_chart.audio = raw_chart.audio

	return processed_chart

static func _parse_notes(notes: Array[NoteData], init_step: float, lane: ProcessedLane) -> Array[ProcessedNote]:
	var final_track: Array[ProcessedNote] = []

	for note: NoteData in notes:
		var processed: ProcessedNote

		match note.type:
			NoteData.Types.TAP:
				processed = ProcessedTap.new()
			NoteData.Types.CATCH:
				processed = ProcessedCatch.new()
			NoteData.Types.HOLD:
				processed = ProcessedHold.new()
				(processed as ProcessedHold).end_step = note.end_step + init_step
			_:
				push_error("Tipo de nota no soportado: %s" % note.type)
				continue

		processed.step = note.step + init_step

		processed.is_cosmetic = note.is_cosmetic
		processed.is_static = note.is_static

		final_track.append(processed)

		# Para evitar que se haga una referencia fuerte que hace que
		# el carril nunca se elimine de la memoria,
		# usamos weakref y una funcion lamba.

		var lane_weak: WeakRef = weakref(lane)

		processed.emit_particles.connect(func(judg: Game.Judgament) -> void:
			var target_lane: ProcessedLane = lane_weak.get_ref()
			if target_lane:
				target_lane.emit_particles(judg)
			)
	return final_track

static func _parse_track(track: Array[Keyframe], init_step: float) -> Array[Keyframe]:
	var final_track: Array[Keyframe] = []

	for time_item: Keyframe in track:
		var copy: Keyframe = time_item.duplicate()

		copy.step = time_item.step + init_step

		final_track.append(copy)

	return final_track
