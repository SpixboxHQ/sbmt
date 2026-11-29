extends CanvasLayer

const INFO_PER_PAGE : int = 10
const PROVINCE_INFO : PackedScene = preload("res://scenes/province_info.tscn")
const EXPORTER : PackedScene = preload("res://scenes/exporter.tscn")


var page : int = 0

func _ready() -> void:
	for brush_button in $BrushControl/BrushContainer.get_children():
		brush_button.connect("switch_brush", switch_brush)


func switch_brush(texture) -> void:
	get_tree().set_group("toolbrush", "texture", texture)


func create_province_info() -> void:
	get_tree().call_group("provinceinfo", "queue_free")
	var max_info : int = clamp((page * INFO_PER_PAGE) + (INFO_PER_PAGE), 0, Globals.provinces.size())
	for i in range(page * INFO_PER_PAGE, max_info):
		var instance = PROVINCE_INFO.instantiate()
		instance.set_text(i, Globals.provinces[i].name)
		$MainPanel/ProvinceInfoContainer.add_child(instance)

func select_newest() -> void:
	var infos := $MainPanel/ProvinceInfoContainer.get_children()
	infos[infos.size() - 1].expand()

func change_page(p_page):
	var prev_page : int = page
	page = p_page
	clamp_page()
	$MainPanel/PageControl/HBoxContainer/TextEdit.text = str(page)
	if prev_page != page:
		create_province_info()

func page_increment() -> void:
	change_page(page + 1)

func page_decrement() -> void:
	change_page(page - 1)

func page_leftmost() -> void:
	change_page(0)

func page_rightmost() -> void:
	change_page(999)

func page_input(new_text: String) -> void:
	if !new_text.is_valid_int():
		$MainPanel/PageControl/HBoxContainer/TextEdit.text = str(int(new_text))
	change_page(int(new_text))

func clamp_page() -> void:
	page = clamp(page, 0, get_highest_page())

func go_to_province(id) -> void:
	var l_page = floor(float(id) / INFO_PER_PAGE)
	var l_id = (id % INFO_PER_PAGE)
	change_page(l_page)
	var infos = $MainPanel/ProvinceInfoContainer.get_children()
	get_tree().call_group("provinceinfo", "shrink")
	infos[l_id].expand()

func get_highest_page() -> int:
	return floori(float(Globals.provinces.size() - 1) / INFO_PER_PAGE)

func open_exporter() -> void:
	if get_tree().has_group("exporter"):
		return
	var instance : Window = EXPORTER.instantiate()
	instance.force_native = true
	add_child(instance)
	instance.show()

func file_tool_pressed(id: int) -> void:
	match id:
		0:
			pass
		1:
			pass
		2:
			open_exporter()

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
	get_tree().set_group("toolbrush", "enabled", true)
	get_tree().set_group("toolbrush", "visible", true)
	get_tree().set_group("toolerase", "enabled", false)
	get_tree().set_group("toolerase", "visible", false)
