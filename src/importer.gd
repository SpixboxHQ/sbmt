extends Window


var file_dialog : FileDialog = null
var focus : int = -1


func _init() -> void:
	remove_from_group("exporter")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if Input.is_action_just_pressed("close_window"):
			close_requested()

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
	if focus == 0:
		file_dialog.filters = ["*.png"]
	else:
		file_dialog.filters = ["*.json"]
	add_child(file_dialog)
	file_dialog.popup_file_dialog()

func file_selected(path) -> void:
	if focus == 0:
		var img = Image.load_from_file(path)
		get_tree().set_group("app", "img", img)
		get_tree().call_group("app", "set_map_image")
		get_tree().call_group("app", "set_map_texture")
		Globals.saved_map_path = path
	else:
		var f = FileAccess.open(path, FileAccess.READ)
		var provinces = JSON.parse_string(f.get_as_text())
		f.close()
		parse_schema(provinces)
		Globals.saved_schema_path = path
		Globals.provinces = provinces.provinces
		get_tree().call_group("ui", "create_province_info")
		get_tree().call_group("app", "regenerate_color_image")

func parse_schema(data : Dictionary) -> void:
	var provinces : Array = data.provinces
	for province in provinces:
		var keys = province.keys()
		for key in keys:
			var type = typeof(province[key])
			if (type == Variant.Type.TYPE_DICTIONARY) or (type == Variant.Type.TYPE_ARRAY):
				var swap : String = str(province[key])
				swap = "#" + swap
				province[key] = swap

func close_dialog() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
		file_dialog = null
