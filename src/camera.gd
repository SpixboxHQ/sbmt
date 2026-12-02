extends Camera2D

const ZOOM_MIN = 0.25
const ZOOM_MAX = 20.0
const ZOOM_CHANGE = 0.25

@export_range(200.0, 1000.0, 5.0) var camera_speed : float = 400.0

var map_drag_last_pos : Vector2 = Vector2.ZERO

var map_info : Node = null
var map_bounds_min : Vector2 = Vector2.ZERO
var map_bounds_max : Vector2 = Vector2.ZERO
var can_move : bool = true
var can_zoom : bool = true

var delta : float = 0.0

func _ready() -> void:
	if get_tree().has_group("mapinfo"):
		map_info = get_tree().get_first_node_in_group("mapinfo")
	if map_info != null:
		map_bounds_min = map_info.get("map_bounds_min")
		map_bounds_max = map_info.get("map_bounds_max")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if !can_zoom:
			return
		if Input.is_action_just_pressed("zoom_in"):
			zoom.x += ZOOM_CHANGE
			zoom.y += ZOOM_CHANGE
			get_viewport().set_input_as_handled()
		if Input.is_action_just_pressed("zoom_out"):
			zoom.x -= ZOOM_CHANGE
			zoom.y -= ZOOM_CHANGE
			get_viewport().set_input_as_handled()

func _process(p_d) -> void:
	delta = p_d
	if Input.is_action_just_pressed("map_drag"):
		map_drag_last_pos = get_global_mouse_position()
	if !Input.is_action_just_pressed("map_drag") and Input.is_action_pressed("map_drag"):
		var pos_dif : Vector2 = map_drag_last_pos - get_global_mouse_position()
		global_position += pos_dif
		map_drag_last_pos = get_global_mouse_position()
	if !can_move:
		return
	if Input.is_action_pressed("down"):
		position.y += camera_speed * delta
		get_viewport().set_input_as_handled()
	elif Input.is_action_pressed("up"):
		position.y -= camera_speed * delta
		get_viewport().set_input_as_handled()
	if Input.is_action_pressed("left"):
		position.x -= camera_speed * delta
		get_viewport().set_input_as_handled()
	elif Input.is_action_pressed("right"):
		position.x += camera_speed * delta
		get_viewport().set_input_as_handled()
	if Input.is_action_just_pressed("reset_zoom"):
		zoom = Vector2(1.0, 1.0)
		get_viewport().set_input_as_handled()
	_clamp_param()

func _clamp_param() -> void:
	zoom.x = clamp(zoom.x, ZOOM_MIN, ZOOM_MAX)
	zoom.y = clamp(zoom.y, ZOOM_MIN, ZOOM_MAX)
	if map_bounds_min != Vector2.ZERO || map_bounds_max != Vector2.ZERO:
		global_position.x = clamp(global_position.x, map_bounds_min.x, map_bounds_max.x)
		global_position.y = clamp(global_position.y, map_bounds_min.x, map_bounds_max.y)
