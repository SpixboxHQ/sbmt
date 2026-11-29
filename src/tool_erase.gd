class_name ToolErase
extends Node2D

@export var mouse_cursor : Texture


func enable() -> void:
	get_tree().call_group("app", "enable_erase")
	get_tree().set_group("toolbrush", "enabled", true)
	get_tree().call_group("toolbrush", "show")
	Input.set_custom_mouse_cursor(mouse_cursor)

func disable() -> void:
	get_tree().call_group("app", "disable_erase")
	Input.set_custom_mouse_cursor(null)
