extends Button

signal switch_brush(texture : Texture, p_center : bool)

@export var center : bool = true


func _init() -> void:
	connect("pressed", on_pressed)
	add_to_group("brushbutton")

func on_pressed() -> void:
	get_tree().set_group("brushbutton", "disabled", false)
	switch_brush.emit(icon, center)
	disabled = true
