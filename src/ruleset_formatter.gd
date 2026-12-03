extends Window

const DEF_SCRIPT_SAVE_PATH : String = "user://rulesets/"
const DEF_SCRIPT_NAME : String = "ruleset.gd"


func _ready() -> void:
	$Bl/Code.text = Globals.saved_ruleset
	popup_centered()


func close() -> void:
	Globals.saved_ruleset = $Bl/Code.text
	get_tree().set_group("worldcamera", "can_move", true)
	get_tree().set_group("worldcamera", "can_zoom", true)
	queue_free()


func format() -> void:
	var index = Globals.provinces.size() - 1
	while index >= 0:
		Globals.ruleset.index = index
		Globals.ruleset.format(Globals.provinces[index])
		index -= 1
	get_tree().call_group("ui", "create_province_info")


func focus() -> void:
	get_tree().set_group("worldcamera", "can_move", false)
	get_tree().set_group("worldcamera", "can_zoom", false)


func unfocus() -> void:
	get_tree().set_group("worldcamera", "can_move", true)
	get_tree().set_group("worldcamera", "can_zoom", true)


func save_script() -> void:
	if Globals.ruleset_path == "":
		import_get_path()
	var text : String = $Bl/Code.text
	if !text.begins_with("extends Ruleset"):
		text = "extends Ruleset\n" + text
	var dir = DirAccess.open("user://")
	if !dir.dir_exists(DEF_SCRIPT_SAVE_PATH):
		dir.make_dir(DEF_SCRIPT_SAVE_PATH)
	
	
	var path : String = DEF_SCRIPT_SAVE_PATH + DEF_SCRIPT_NAME
	if Globals.ruleset_path != "":
		path = Globals.ruleset_path
	var f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	Globals.ruleset_path = path
	set_global_ruleset()

func set_global_ruleset() -> void:
	Globals.ruleset.script.take_over_path("") # force the resource loader to clean this reference
	Globals.ruleset.script = null
	var script = load(Globals.ruleset_path)
	
	Globals.ruleset.set_script(script)
	Globals.ruleset.app = get_tree().get_first_node_in_group("app")
	Globals.ruleset.on_load()

var file_dialog : FileDialog = null
func import() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.visible = false
	file_dialog.filters = ["*.gd"]
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.file_selected.connect(import_script)
	file_dialog.close_requested.connect(close_file_dialog)
	add_child(file_dialog)
	file_dialog.popup_centered()

func import_get_path() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
	file_dialog = FileDialog.new()
	file_dialog.use_native_dialog = true
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.visible = false
	file_dialog.filters = ["*.gd"]
	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.file_selected.connect(save_path)
	file_dialog.close_requested.connect(close_file_dialog)
	add_child(file_dialog)
	file_dialog.popup_centered()

func save_path(path) -> void:
	Globals.ruleset_path = path
	var f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("")
	f.close()

func close_file_dialog() -> void:
	if file_dialog != null:
		file_dialog.queue_free()
		file_dialog = null

func import_script(path) -> void:
	Globals.ruleset_path = path
	var f = FileAccess.open(path, FileAccess.READ_WRITE)
	var text = f.get_as_text()
	$Bl/Code.text = text
	if !text.begins_with("extends Ruleset"):
		text = "extends Ruleset\n\n" + text
		f.store_string(text)
	
	f.close()
	set_global_ruleset()
	close_file_dialog()
