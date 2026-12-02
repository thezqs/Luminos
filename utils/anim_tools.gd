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
static func get_value(animation_track: Array[Keyframe], step: float, default: Variant) -> Variant:
	if animation_track.is_empty():
		return default

	var type: int = typeof(default)

	if step <= animation_track[0].time:
		if animation_track[0].value == null or typeof(animation_track[0].value) != type:
			return default

		return animation_track[0].value

	if step >= animation_track[-1].time:
		if animation_track[-1].value == null or typeof(animation_track[1].value) != type:
			return default

		return animation_track[-1].value

	var idx: int = get_interval_idx(animation_track, step)

	var k1: Keyframe = animation_track[idx - 1]
	var k2: Keyframe = animation_track[idx]

	if k2.value == null or k1.value == null:
		return default

	if typeof(k2.value) != typeof(k1.value):
		return default

	if typeof(k1.value) != type:
		return default

	if type == Variant.Type.TYPE_BOOL:
		return k1.value

	var value: Variant = anim_keys(k1, k2, step)

	return value


## Anima fotogramas clave de forma suave
static func anim_keys(key_1: Keyframe, key_2: Keyframe, step: float) -> Variant:
	if is_equal_approx(key_2.time, step) or key_1.value == key_2.value:
		return key_2.value

	var weight: float = ease(inverse_lerp(key_1.time, key_2.time, step), key_2.curve)
	var value: Variant = lerp(key_1.value, key_2.value, weight)
	return value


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
