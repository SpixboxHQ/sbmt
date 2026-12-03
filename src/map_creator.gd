extends Window

var app : Node2D

func _ready() -> void:
	app = get_tree().get_first_node_in_group("app")
	popup_centered()


func create_map_image() -> void:
	var w : int = int($ProvinceMap/Label/HBoxContainer/W.value)
	var h : int = int($ProvinceMap/Label/HBoxContainer/H.value)
	
	var img = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	get_tree().set_group("app", "img", img)
	get_tree().call_group("app", "changed_made")
	get_tree().call_group("app", "set_map_image")
	get_tree().call_group("app", "set_map_texture")

func create_province_schema() -> void:
	var amount : int = int($ProvinceSchema/Label/HBoxContainer/Amount.value)
	Globals.provinces.resize(amount)
	for i in amount:
		Globals.provinces[i] = app.DEF_PROVINCE.duplicate()
	get_tree().call_group("ui", "create_province_info")
	get_tree().call_group("app", "changed_made")
	get_tree().call_group("app", "regenerate_color_image")


func close() -> void:
	queue_free()
