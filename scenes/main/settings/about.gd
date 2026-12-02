extends VBoxContainer

@onready var version: Label = %Version

func _ready() -> void:
	version.text = ProjectSettings.get_setting("application/config/version", "dev")


func _on_rich_text_label_meta_clicked(meta: Variant) -> void:
	var url_string: String = str(meta)
