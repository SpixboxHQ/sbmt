extends CanvasLayer

const INFO_PER_PAGE : int = 10
const PROVINCE_INFO : PackedScene = preload("res://scenes/province_info.tscn")
const EXPORTER : PackedScene = preload("res://scenes/exporter.tscn")
const IMPORTER : PackedScene = preload("res://scenes/importer.tscn")
const MAP_CREATOR : PackedScene = preload("res://scenes/map_creator.tscn")
const RULESET_FORMATTER : PackedScene = preload("res://scenes/ruleset_formatter.tscn")
const REFERENCE_SETTINGS : PackedScene = preload("res://scenes/set_reference_image.tscn")
const ADJACENCY_CALCULATOR : PackedScene = preload("res://scenes/adjacency_calculator.tscn")
const DICT_MERGER : PackedScene = preload("res://scenes/schema_merger.tscn")


var page : int = 0

func _ready() -> void:
	for brush_button in $BrushControl/BrushContainer.get_children():
		brush_button.connect("switch_brush", switch_brush)


func switch_brush(texture : Texture, center : bool) -> void:
	get_tree().set_group("toolbrush", "texture", texture)
	get_tree().set_group("toolbrush", "centered", center)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if Input.is_action_just_pressed("tool_brush"):
			tool_brush()
		elif Input.is_action_just_pressed("tool_erase"):
			tool_erase()
		elif Input.is_action_just_pressed("tool_select"):
			tool_select()
		if Input.is_action_just_released("hotkey_mask"):
			tools_tool_pressed(3)
		if Input.is_action_just_pressed("next_province"):
			shift_province(1)
		elif Input.is_action_just_pressed("previous_province"):
			shift_province(-1)
		if Input.is_action_just_pressed("open"):
			open_importer()
		if Input.is_action_just_pressed("new"):
			open_map_creator()
		get_viewport().set_input_as_handled()

func shift_province(amount) -> void:
	var seek : int = Globals.selected_province + amount
	seek = clamp(seek, 0, Globals.provinces.size() - 1)
	go_to_province(seek)

func create_province_info() -> void:
	get_tree().call_group("provinceinfo", "queue_free")
	var max_info : int = clamp((page * INFO_PER_PAGE) + (INFO_PER_PAGE), 0, Globals.provinces.size())
	for i in range(page * INFO_PER_PAGE, max_info):
		var instance = PROVINCE_INFO.instantiate()
		var nm : String = "null"
		if Globals.provinces[i].has("name"):
			nm = Globals.provinces[i].name
		instance.set_text(i, nm)
		$MainPanel/ProvinceInfoContainer.add_child(instance)

func select_newest() -> void:
	var infos := $MainPanel/ProvinceInfoContainer.get_children()
	infos[infos.size() - 1].pressed()

func change_page(p_page):
	var prev_page : int = page
	page = p_page
	clamp_page()
	$MainPanel/PageControl/HBoxContainer/TextEdit.text = str(page)
	if prev_page != page and !Globals.provinces.is_empty():
		create_province_info()

func page_increment() -> void:
	change_page(page + 1)

func page_decrement() -> void:
	change_page(page - 1)

func page_leftmost() -> void:
	change_page(0)

func page_rightmost() -> void:
	change_page(9999)

func page_input(new_text: String) -> void:
	if !new_text.is_valid_int():
		$MainPanel/PageControl/HBoxContainer/TextEdit.text = str(int(new_text))
	change_page(int(new_text))

func clamp_page() -> void:
	page = clamp(page, 0, get_highest_page())

func go_to_province(id) -> void:
	var l_page = floor(float(id) / INFO_PER_PAGE)
	change_page(l_page)
	choose_province(id)

func choose_province(id) -> void:
	var infos = $MainPanel/ProvinceInfoContainer.get_children()
	get_tree().call_group("provinceinfo", "shrink")
	for info in infos:
		if info.id == id:
			info.pressed()

func update_province() -> void:
	get_tree().call_group("provinceinfo", "fetch_info")

func get_highest_page() -> int:
	return floori(float(Globals.provinces.size() - 1) / INFO_PER_PAGE)

func open_exporter() -> void:
	if get_tree().has_group("exporter"):
		get_tree().call_group("exporter", "queue_free")
	var instance : Window = EXPORTER.instantiate()
	instance.force_native = true
	add_child(instance)
	instance.popup_centered()

func open_importer() -> void:
	get_tree().call_group("importer", "queue_free")
	var instance : Window = IMPORTER.instantiate()
	add_child(instance)
	instance.popup_centered()

func open_map_creator() -> void:
	get_tree().call_group("mapcreator", "queue_free")
	var instance : Window = MAP_CREATOR.instantiate()
	add_child(instance)

func open_ruleset() -> void:
	get_tree().call_group("rulesetformatter", "queue_free")
	var instance = RULESET_FORMATTER.instantiate()
	add_child(instance)

func open_reference_settings() -> void:
	get_tree().call_group("referencesettings", "queue_free")
	add_child(REFERENCE_SETTINGS.instantiate())

func open_calculator() -> void:
	get_tree().call_group("adjacencycalculator", "queue_free")
	add_child(ADJACENCY_CALCULATOR.instantiate())

func open_merger() -> void:
	get_tree().call_group("dictmerger", "queue_free")
	add_child(DICT_MERGER.instantiate())

func file_tool_pressed(id: int) -> void:
	match id:
		0:
			open_map_creator()
		1:
			open_exporter()
		2:
			open_importer()
		3:
			get_tree().call_group("app", "save")


func tools_tool_pressed(id : int) -> void:
	match id:
		0:
			# sbac
			open_calculator()
		1:
			# sbrf
			open_ruleset()
		2:
			# reference image
			open_reference_settings()
		3:
			# mask mode
			$Panel/MenuBar/PopupTools.set("item_3/checked", !$Panel/MenuBar/PopupTools.get("item_3/checked"))
			get_tree().call_group("app", "flip_mask_mode")
		4:
			open_merger()

func tool_select() -> void:
	$Tools/ToolContainer/Select.disabled = true
	$Tools/ToolContainer/Draw.disabled = false
	$Tools/ToolContainer/Erase.disabled = false
	get_tree().call_group("toolselect", "enable")
	get_tree().set_group("toolbrush", "enabled", false)
	get_tree().set_group("toolbrush", "visible", false)
	get_tree().set_group("toolerase", "enabled", false)
	get_tree().set_group("toolerase", "visible", false)

func tool_brush() -> void:
	$Tools/ToolContainer/Select.disabled = false
	$Tools/ToolContainer/Draw.disabled = true
	$Tools/ToolContainer/Erase.disabled = false
	get_tree().call_group("toolselect", "disable")
	get_tree().call_group("toolerase", "disable")
	get_tree().set_group("toolbrush", "enabled", true)
	get_tree().set_group("toolbrush", "visible", true)

func tool_erase() -> void:
	$Tools/ToolContainer/Select.disabled = false
	$Tools/ToolContainer/Draw.disabled = false
	$Tools/ToolContainer/Erase.disabled = true
	get_tree().call_group("toolerase", "enable")
	get_tree().call_group("toolselect", "disable")


func lock_zoom() -> void:
	pass

func unlock_zoom() -> void:
	pass
