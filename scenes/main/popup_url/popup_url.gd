class_name PopupURL extends SmoothPanel

@onready var rich_text_label: RichTextLabel = $StylePanel/VBoxContainer/RichTextLabel

var current_url: String

func popup_url(url: String) -> void:
	current_url = url

	var web: String = get_domain_from_url(url)

	rich_text_label.text = \
	"Seras redirigido a [b]%s[/b]. Asegurate de que sea una web de confianza." % web

	smooth_show()


func _on_yes_pressed() -> void:
	if current_url.begins_with("http://") or current_url.begins_with("https://"):
		OS.shell_open(current_url)

	smooth_hide()


func _on_no_pressed() -> void:
	smooth_hide()

func get_domain_from_url(url: String) -> String:
	var regex := RegEx.new()

	regex.compile("^(?:[a-zA-Z][a-zA-Z0-9+.-]*:\\/\\/)?(?:www\\.)?([^\\/:?#\\s]+)")

	var result := regex.search(url)
	if result:
		return result.get_string(1)
	return ""
