extends Camera2D

const ZOOM_MIN = 0.3
const ZOOM_MAX = 20.0
const ZOOM_CHANGE = 0.25

@export_range(200.0, 1000.0, 5.0) var camera_speed : float = 400.0

var map_drag_last_pos : Vector2 = Vector2.ZERO

var map_info : Node = null
var map_bounds_min : Vector2 = Vector2.ZERO
var map_bounds_max : Vector2 = Vector2.ZERO
var can_move : bool = true
var can_zoom : bool = true

var is_dragging : bool = false
var drag_origin : Vector2 = Vector2.ZERO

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
			change_zoom(ZOOM_CHANGE)
			get_viewport().set_input_as_handled()
		if Input.is_action_just_pressed("zoom_out"):
			change_zoom(-ZOOM_CHANGE)
			get_viewport().set_input_as_handled()

func change_zoom(amount : float) -> void:
	var bfr : Vector2 = get_global_mouse_position()
	
	zoom.x += amount
	zoom.y += amount
	zoom.x = clamp(zoom.x, ZOOM_MIN, ZOOM_MAX)
	zoom.y = clamp(zoom.y, ZOOM_MIN, ZOOM_MAX)
	
	var aftr : Vector2 = get_global_mouse_position()
	
	
	global_position += bfr - aftr

func _process(p_d) -> void:
	delta = p_d
	if Input.is_action_just_pressed("map_drag"):
		is_dragging = true
		drag_origin = get_global_mouse_position()
	elif Input.is_action_just_released("map_drag"):
		is_dragging = false

	if is_dragging:
		var current_world_pos := get_global_mouse_position()
		global_position += drag_origin - current_world_pos
	if !can_move:
		return
	if Input.is_action_pressed("down") and !Input.is_action_pressed("ctrl"):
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
	if map_bounds_min != Vector2.ZERO || map_bounds_max != Vector2.ZERO:
		global_position.x = clamp(global_position.x, map_bounds_min.x, map_bounds_max.x)
		global_position.y = clamp(global_position.y, map_bounds_min.x, map_bounds_max.y)
