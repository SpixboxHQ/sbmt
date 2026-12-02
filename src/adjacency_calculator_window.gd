extends Window


func _ready() -> void:
	popup_centered()
	var app : Node2D = get_tree().get_first_node_in_group("app")
	$Accept.disabled = app.img == null

func cancel() -> void:
	queue_free()

func calculate() -> void:
	var calculator = AdjacencyCalculator.new()
	var dict : Dictionary = {
		"provinces" : Globals.provinces
	}
	var app : Node2D = get_tree().get_first_node_in_group("app")
	
	calculator.province_schema = dict
	calculator.province_map = app.img
	
	calculator.calculate()
	get_tree().call_group("ui", "create_province_info")
