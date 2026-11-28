extends Panel

signal value_changed(key : String, value : String)


const ADDENDUM : String = " ..."

@export var key : String = ""


func _ready() -> void:
	$Label.text = key + ADDENDUM

func set_value(new_value : String) -> void:
	$LineEdit.text = new_value

func on_value_changed(new_text: String) -> void:
	value_changed.emit(key, new_text)
