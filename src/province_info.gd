extends Panel

@export var id : int = 0
@export var m_name : String = ""
@export var expand_on_ready : bool = false

var expanded : bool = false

func _ready() -> void:
	set_text()
	fetch_info()
	
	for parameter in $VBoxContainer.get_children():
		parameter.connect("value_changed", value_changed)
	
	if expand_on_ready:
		expand()

func set_text(p_id : int = -1, p_name : String = "null") -> void:
	if p_id != -1:
		id = p_id
	if p_name != "null":
		m_name = p_name
	$Header/Text.text = "[" + str(id) + "] " + m_name

func pressed() -> void:
	if expanded:
		shrink()
		Globals.selected_province = -1
	else:
		get_tree().call_group("provinceinfo", "shrink")
		expand()

func fetch_info() -> void:
	var province : Dictionary = Globals.provinces[id]
	for key in province.keys():
		if $VBoxContainer.has_node(key):
			$VBoxContainer.get_node(key).set_value(str(province[key]))


func value_changed(key : String, value : String) -> void:
	var province : Dictionary = Globals.provinces[id]
	if province.has(key):
		print("[" + str(id) + "] " + key + " was set to " + value + "!")
		province[key] = value

func expand() -> void:
	Globals.selected_province = id
	get_tree().call_group("app", "province_selected")
	custom_minimum_size.y = 168
	$VBoxContainer.show()
	$Highlight.show()
	expanded = true


func shrink() -> void:
	custom_minimum_size.y = 32
	$VBoxContainer.hide()
	$Highlight.hide()
	expanded = false


func name_changed(_k : String, value: String) -> void:
	set_text(-1, value)
