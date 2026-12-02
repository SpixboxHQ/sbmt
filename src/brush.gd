extends Sprite2D

signal stamp(pos : Vector2, brush : Texture2D)
signal stamp_line(posa : Vector2, posb : Vector2, brush : Texture2D)
const BRUSHES : Dictionary = {
	"1x1": preload("res://resource/brushes/1x1.png"),
	"2x2": preload("res://resource/brushes/2x2.png"),
	"4x4": preload("res://resource/brushes/4x4.png"),
	"8x8": preload("res://resource/brushes/8x8.png")
}

var last_pos : Vector2 = Vector2.ZERO
var mouse_down : bool = false
var enabled : bool = true
var map_boundary : Vector2 = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed() and enabled:
			mouse_down = true
			stamp.emit(global_position, texture)


func _ready() -> void:
	global_position = get_global_mouse_position()
	last_pos = global_position

func _process(_d) -> void:
	if Input.is_action_just_released("click"):
		mouse_down = false
	global_position = get_global_mouse_position()
	if centered:
		global_position.x = round(global_position.x)
		global_position.y = round(global_position.y)
	else:
		global_position.x = floor(global_position.x)
		global_position.y = floor(global_position.y)
	global_position.x = clamp(global_position.x, 0, map_boundary.x - 1)
	global_position.y = clamp(global_position.y, 0, map_boundary.y - 1)
	if last_pos != global_position and mouse_down and enabled:
		stamp_line.emit(last_pos, global_position, texture)
	
	last_pos = global_position
