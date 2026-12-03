extends Window


var file_dialog : FileDialog = null
var focus : int = -1

func prompt_map() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
	focus = 0
	open_file()

func prompt_schema() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
	focus = 1
	open_file()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if Input.is_action_just_pressed("close_window"):
			close_requested()

func open_file() -> void:
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.file_selected.connect(file_selected)
	file_dialog.close_requested.connect(close_dialog)
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	if focus == 0:
		file_dialog.filters = ["*.png"]
	else:
		file_dialog.filters = ["*.json"]
	add_child(file_dialog)
	file_dialog.popup_file_dialog()

func file_selected(path : String):
	if focus == 0:
		$ProvinceMap/LineEdit.text = path
	else:
		$ProvinceSchema/LineEdit.text = path
	if file_dialog != null:
		file_dialog.queue_free()
		file_dialog = null

func close_dialog() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
		file_dialog = null

func close_requested() -> void:
	queue_free()

func export_map() -> void:
	get_tree().call_group("app", "export_map", $ProvinceMap/LineEdit.text)

func export_schema() -> void:
	get_tree().call_group("app", "export_schema", $ProvinceSchema/LineEdit.text)
