extends Window


var file_dialog : FileDialog = null
var focus : int = -1


func _init() -> void:
	remove_from_group("exporter")

func close_requested() -> void:
	queue_free()

func prompt_map() -> void:
	close_dialog()
	focus = 0
	open_file()

func prompt_schema() -> void:
	close_dialog()
	focus = 1
	open_file()

func open_file() -> void:
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.file_selected.connect(file_selected)
	file_dialog.close_requested.connect(close_dialog)
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	add_child(file_dialog)
	file_dialog.popup_file_dialog()

func file_selected(path) -> void:
	if focus == 0:
		var img = Image.load_from_file(path)
		get_tree().set_group("app", "img", img)
		get_tree().call_group("app", "set_map_image")
		get_tree().call_group("app", "set_map_texture")
	else:
		var f = FileAccess.open(path, FileAccess.READ)
		var provinces = JSON.parse_string(f.get_as_text())
		Globals.provinces = provinces.provinces
		get_tree().call_group("ui", "create_province_info")
		get_tree().call_group("app", "regenerate_color_image")

func close_dialog() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
		file_dialog = null
