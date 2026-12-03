class_name ToolSelect
extends Node2D

signal clicked(id : int)


@export var enabled : bool = false
@export_node_path("Node2D") var app_path
@export var mouse_cursor : Texture
var app : Node2D


func _ready() -> void:
	app = get_node(app_path)
	add_to_group("toolselect")

func col_to_id(color : Color) -> int:
	return color.r8 + (color.g8 << 8) + (color.b8 << 16)


func _unhandled_input(event: InputEvent) -> void:
	if !enabled:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed() and app.img != null:
			var pos = get_global_mouse_position()
			var sz = app.img.get_size()
			if pos.x < 0 or pos.x > sz.x:
				clicked.emit(-1)
				return
			if pos.y < 0 or pos.y > sz.y:
				clicked.emit(-1)
				return
			var color = app.img.get_pixel(pos.x, pos.y)
			clicked.emit(col_to_id(color))


func enable() -> void:
	enabled = true
	Input.set_custom_mouse_cursor(mouse_cursor, 0, Vector2(8, 8))

func disable() -> void:
	enabled = false
	Input.set_custom_mouse_cursor(null)
