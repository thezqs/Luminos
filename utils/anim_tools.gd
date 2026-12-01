@abstract @tool class_name AnimTools extends Object
## Clase estatica de ayuda para las animaciones.


## Devuelve el valor de la pista de animación [param animation_track] en el tiempo [param step],
## interpolando entre los keyframes que lo rodean con la función de easing del keyframe superior. [br]
## [br]
## Si [param animation_track] está vacía, o si no se puede realizar la interpolación
## (porque algún valor es [code]null[/code] o el resultado es [code]null[/code]),
## se devuelve [param default]. [br]
## [br]
## [b]Nota:[/b] [param animation_track] debe estar ordenado por [code]step[/code] de menor a mayor.
static func get_value(animation_track: Array, step: float, default: Variant) -> Variant:
	if animation_track.is_empty():
		return default

	if step <= animation_track[0].time:
		if animation_track[0].value == null:
			return default
		return animation_track[0].value

	if step >= animation_track[-1].time:
		if animation_track[-1].value == null: # <-- AÑADIR
			return default
		return animation_track[-1].value

	var idx: int = get_interval_idx(animation_track, step)

	var k1: Keyframe = animation_track[idx - 1]
	var k2: Keyframe = animation_track[idx]

	if k2.value == null or k1.value == null:
		return default

	var value: Variant = anim_keys(k1, k2, step)

	return value if value != null else default


## Devuelve el valor de la pista de animación [param animation_track] en el tiempo [param step],
## interpolando entre los keyframes que lo rodean con la función de easing del keyframe superior. [br]
## [br]
## Si [param animation_track] está vacía, o si no se puede realizar la interpolación
## (porque algún valor es [code]null[/code] o el resultado es [code]null[/code]),
## se devuelve [param default]. [br]
## [br]
## [b]Nota:[/b] [param animation_track] debe estar ordenado por [code]step[/code] de menor a mayor.
static func get_value_loop(track: Array, step: float, default: Variant, length: float) -> Variant:
	var animation_track: Array[Keyframe] = track as Array[Keyframe]

	if animation_track.is_empty():
		return default

	if animation_track.size() > 1:
		if step <= animation_track[0].time:
			var k1: Keyframe = (animation_track[-1] as Keyframe).duplicate(true)
			var k2: Keyframe = (animation_track[0] as Keyframe).duplicate(true)

			if is_equal_approx(k2.time, step) or k1.value == k2.value:
				return k2.value

			var weight: float = ease(inverse_lerp(k1.time + length, k2.time, step), k2.curve)

			return lerp(k1.value, k2.value, weight)

		if step >= animation_track[-1].time:
			var k1: Keyframe = (animation_track[-1] as Keyframe).duplicate(true)
			var k2: Keyframe = (animation_track[0] as Keyframe).duplicate(true)

			if is_equal_approx(k2.time, step) or k1.value == k2.value:
				return k2.value

			var weight: float = ease(inverse_lerp(k1.time, k2.time + length, step), k2.curve)

			return lerp(k1.value, k2.value, weight)
	else:
		return animation_track[0].value

	var idx: int = get_interval_idx(animation_track, step)

	var key_1: Keyframe = animation_track[idx - 1]
	var key_2: Keyframe = animation_track[idx]

	if key_2.value == null or key_1.value == null:
		return default

	var value: Variant = anim_keys(key_1, key_2, step)
	return value if value != null else default


static func anim_keys(key_1: Keyframe, key_2: Keyframe, step: float) -> Variant:
	if is_equal_approx(key_2.time, step) or key_1.value == key_2.value:
		return key_2.value

	var weight: float = ease(inverse_lerp(key_1.time, key_2.time, step), key_2.curve)
	var value: Variant = lerp(key_1.value, key_2.value, weight)
	return value


## Devuelve el keyframe [b]mas cercano[/b] a [param step]. [br]
## El algoritmo utilizado para la busqueda es el de la
## [url=https://es.wikipedia.org/wiki/B%C3%BAsqueda_binaria]Búsqueda binaria[/url]
## [br][br][b]Nota[/b]: [param animation_track] tiene que estar ordenado en tiempo de menor a mayor.
## Si no es asi puede dar resultanos inesperados
static func get_nearest_idx(animation_track: Array, step: float) -> int:
	if animation_track.is_empty():
		return -1

	var left: int = 0
	var right: int = animation_track.size() - 1
	var nearest_idx: int = left

	while left <= right:
		var mid: int = (left + right) >> 1 # Equivale a (left + right) / 2
		var mid_step: float = animation_track[mid].time

		if is_equal_approx(mid_step, step):
			return mid

		if abs(mid_step - step) < abs(animation_track[nearest_idx].time - step):
			nearest_idx = mid

		if mid_step < step:
			left = mid + 1
		else:
			right = mid - 1

	return nearest_idx

## Similar a [method get_keyframe_idx].[br]
## Devuelve el keyframe que esta [b]despues[/b] de [param step].[br]
## El algoritmo utilizado para la busqueda es el de la
## [url=https://es.wikipedia.org/wiki/B%C3%BAsqueda_binaria]Búsqueda binaria[/url]
## [br][br][b]Nota[/b]: [param animation_track] tiene que estar ordenado en tiempo de menor a mayor.
## Si no es asi puede dar resultanos inesperados
static func get_interval_idx(animation_track: Array, step: float) -> int:
	var left: int = 0
	var right: int = animation_track.size()
	while left < right:
		var mid: int = (left + right) >> 1

		if animation_track[mid].time <step:
			left = mid + 1
		else:
			right = mid
	return left

## Funcion para evaluar si [param a] debe ir ordenado [b]antes[/b] de [param b]
static func evaluate(a: Keyframe, b: Keyframe) -> bool:
	return a.time < b.time
