@tool class_name ChartMetadata extends Resource

@export_tool_button("assing_chart_id") var assing_chart_id: Callable = setup_chart_id

@export var name: String = ""
@export var song_link: String = ""

@export var position: Vector2
@export var cover: Texture2D

@export var previous: ChartMetadata

@export var song_credits: String = ""
@export var song_links_credits: PackedStringArray = []

@export var chart_credits: String = ""
@export var chart_links_credits: PackedStringArray = []

@export var illustration_credits: String = ""
@export var illustration_links_credits: PackedStringArray = []

@export var charts_path: Dictionary[Game.Difficulty, String] = {}
@export var charts_lvl: Dictionary[Game.Difficulty, int] = {}

@export_file("*.wav") var preview_audio_file: String = ""
@export var preview_start: float
@export var preview_end: float

@export var chart_id: String


func generate_chart_id() -> String:
	var bytes := Crypto.new().generate_random_bytes(32)
	return bytes.hex_encode()


func setup_chart_id(id: String = "") -> void:
	if not chart_id.is_empty() and is_valid_chart(chart_id):
		push_warning("El chart ya tiene ID")
		return

	if id.is_empty() or not is_valid_chart(id):
		id = generate_chart_id()

	chart_id = id
	emit_changed()

	if not resource_path.is_empty():
		var err := ResourceSaver.save(self, resource_path)
		if err != OK:
			push_error("No se pudo guardar el ChartMetadata: %s" % error_string(err))


static func is_valid_chart(id: String) -> bool:
	if id.length() != 64:
		return false

	for c in id:
		if not (c in "0123456789abcdef"):
			return false

	return true
