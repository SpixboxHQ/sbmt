extends Window


var file_dialog : FileDialog = null
var focus : int = -1

func prompt_map() -> void:
	if file_dialog != null:
		return
	focus = 0
	open_file()

func prompt_schema() -> void:
	if file_dialog != null:
		return
	focus = 1
	open_file()


func open_file() -> void:
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.file_selected.connect(file_selected)
	file_dialog.close_requested.connect(close_dialog)
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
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
