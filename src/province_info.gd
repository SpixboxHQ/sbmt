extends Panel

const PROVINCE_PARAMETER = preload("res://scenes/province_parameter.tscn")

@export var id : int = 0
@export var m_name : String = ""
@export var expand_on_ready : bool = false

var expanded : bool = false

func _ready() -> void:
	set_text()
	fetch_info()
	
	
	if expand_on_ready:
		expand()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if Input.is_action_just_pressed("delete") and expanded:
			delete()
			get_viewport().set_input_as_handled()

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
		get_tree().call_group("app", "province_selected")
	else:
		get_tree().call_group("provinceinfo", "shrink")
		expand()

func fetch_info() -> void:
	for child in $Container/VBoxContainer.get_children():
		child.queue_free()
	
	var province : Dictionary = Globals.provinces[id]
	for key in province.keys():
		var instance = PROVINCE_PARAMETER.instantiate()
		instance.key = key
		instance.set_value(str(province[key]))
		instance.connect("value_changed", value_changed)
		if instance.key == "name":
			instance.value_changed.connect(name_changed)
		$Container/VBoxContainer.add_child(instance)


func value_changed(key : String, value : String) -> void:
	var province : Dictionary = Globals.provinces[id]
	if province.has(key):
		province[key] = value
		get_tree().call_group("app", "changes_made")

func expand() -> void:
	Globals.selected_province = id
	get_tree().call_group("app", "province_selected")
	custom_minimum_size.y = 176
	$Container/VBoxContainer.show()
	$Highlight.show()
	expanded = true


func shrink() -> void:
	custom_minimum_size.y = 32
	$Container/VBoxContainer.hide()
	$Highlight.hide()
	expanded = false


func name_changed(_k : String, value: String) -> void:
	set_text(-1, value)


func delete() -> void:
	get_tree().call_group("app", "remove_province", id)
