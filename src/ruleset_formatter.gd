extends Window

func _ready() -> void:
	$Bl/Code.text = Globals.saved_ruleset
	popup_centered()


func close() -> void:
	Globals.saved_ruleset = $Bl/Code.text
	get_tree().set_group("worldcamera", "can_move", true)
	get_tree().set_group("worldcamera", "can_zoom", true)
	queue_free()


func format() -> void:
	var schema : Dictionary = {
		"provinces": Globals.provinces
	}
	var interpreter = RulesetInterpreter.new()
	interpreter.schema = schema
	interpreter.ruleset = $Bl/Code.text
	interpreter.format()
	get_tree().call_group("ui", "create_province_info")


func focus() -> void:
	get_tree().set_group("worldcamera", "can_move", false)
	get_tree().set_group("worldcamera", "can_zoom", false)


func unfocus() -> void:
	get_tree().set_group("worldcamera", "can_move", true)
	get_tree().set_group("worldcamera", "can_zoom", true)
