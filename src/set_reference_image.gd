extends Window

var file_dialog : FileDialog = null

func _ready() -> void:
	popup_centered()

func done() -> void:
	var offset : Vector2 = Vector2($Offset/OffsetX.value, $Offset/OffsetY.value)
	get_tree().set_group("reference", "offset", offset)
	if $Source/Path.text == "":
		queue_free()
		return
	var image = Image.load_from_file($Source/Path.text)
	var texture : Texture = ImageTexture.create_from_image(image)
	get_tree().set_group("reference", "texture", texture)
	queue_free()


func opacity_changed(value: float) -> void:
	var color = Color(1.0, 1.0, 1.0, value)
	get_tree().set_group("reference", "modulate", color)
	$Expand/HSlider/Label.text = "Opacity (" + str(value) + ")"


func open_file() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.visible = false
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	add_child(file_dialog)
	file_dialog.popup_centered()
	file_dialog.file_selected.connect(file_selected)

func file_selected(path) -> void:
	$Source/Path.text = path

func close_requested() -> void:
	queue_free()
