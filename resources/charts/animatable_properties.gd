class_name AnimatableProperties extends Resource
## Clase para englobar todas las propiedades de los carriles.

static var _cache_properties: PackedStringArray = []

@export var position: Array[Keyframe] = []
@export var rotation: Array[Keyframe] = []

@export var path_color: Array[Keyframe] = []
@export var path_width: Array[Keyframe] = []

@export var target_color: Array[Keyframe] = []

@export var reaction_time: Array[Keyframe] = []
@export var notes_color: Array[Keyframe] = []


## Devuelve un Array con todos los keyframes de esa propiedad.
## Si la propiedad no existe o no es del tipo correcto, devuelve [param default]
func get_property(name: StringName, default: Variant) -> Variant:
	var prop: Variant = get(name)

	if prop == null or not prop is Array[Keyframe]:
		return default

	var array_prop: Array[Keyframe] = prop
	var final_value: Variant = AnimTools.get_value(array_prop, Game.current_step, Vector2.ZERO)

	if typeof(final_value) != typeof(default):
		return default

	return final_value


## Devuelve el nombre de todas las propiedades. [br]
## [b]Nota[/b]: Esta funcion cachea todas las propiedades por rendimiento.
## Si necesita actualizar la lista, pasa [param force_update] en [code]true[/code]
func get_all_properties(force_update: bool = false) -> PackedStringArray:
	if not _cache_properties.is_empty() and not force_update:
		return _cache_properties

	var all_properties: PackedStringArray = []

	for prop in get_property_list():
		var prop_name: String = prop["name"]
		var usage: int = prop["usage"]

		var is_script_var: bool = usage & PROPERTY_USAGE_SCRIPT_VARIABLE
		var is_exported: bool = usage & PROPERTY_USAGE_EDITOR

		if is_script_var and is_exported:
			all_properties.append(prop_name)

	return all_properties
