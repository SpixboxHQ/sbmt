extends Window

var file_dialog : FileDialog = null

func _ready() -> void:
	popup_centered()

func open_file_dialog() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
	file_dialog = FileDialog.new()
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.filters = ["*.json"]
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.file_selected.connect(file_selected)
	file_dialog.use_native_dialog = true
	add_child(file_dialog)
	file_dialog.popup_file_dialog()

func file_selected(path) -> void:
	$Merge.disabled = false
	$LineEdit.text = path

func close() -> void:
	queue_free()

func merge() -> void:
	var path : String = $LineEdit.text
	var loaded_file = FileAccess.open(path, FileAccess.READ)
	var b_schema : Dictionary = JSON.parse_string(loaded_file.get_as_text())
	loaded_file.close()
	var provinces_a = Globals.provinces
	var provinces_b = b_schema.provinces
	var length = min(provinces_a.size(), provinces_b.size())
	for i in length:
		Globals.ruleset.merge(provinces_a[i], provinces_b[i])
	get_tree().call_group("app", "chages_made")
	get_tree().call_group("ui", "create_province_info")
	close()
