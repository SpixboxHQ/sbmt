class_name AdjacencyCalculator
extends Node


const INIT_ERROR : String = "Do not instantiate calculator"
const NO_DATA_ERROR : String = "Paths not given"
const DEF_ID : int = -1
const ADJACENTS_KEY : String = "adjacencies"


var include_null_province : bool = false

var province_map : Image = null
var province_schema : Dictionary
var provinces : Array

var previous_id : int = DEF_ID

func calculate() -> void:
	provinces = province_schema.provinces
	clear_prev_adjacencies()
	iterate()

func clear_prev_adjacencies() -> void:
	for province in provinces:
		if province.has(ADJACENTS_KEY):
			province[ADJACENTS_KEY] = []

func within(val, pmin, pmax) -> bool:
	return val >= pmin and val <= pmax

func iterate() -> void:
	var size : Vector2i = province_map.get_size()
	for y in size.y:
		for x in size.x:
			process_pixel(Vector2i(x, y))

func col_to_id(color : Color) -> int:
	return color.r8 + (color.g8 << 8) + (color.b8 << 16)

func process_pixel(pos : Vector2i) -> void:
	var current_col : Color = province_map.get_pixelv(pos)
	var current_id := col_to_id(current_col)
	if previous_id != DEF_ID:
		if current_id != previous_id:
			pixel_change_detected(pos, current_id)
	previous_id = current_id

func pixel_change_detected(pos : Vector2i, current_id : int) -> void:
	var neighbors : PackedVector2Array = [
		Vector2(pos.x - 1, pos.y), # left
		Vector2(pos.x, pos.y - 1), # up
		Vector2(pos.x + 1, pos.y), # right
		Vector2(pos.x, pos.y + 1), # down
		Vector2(pos.x - 1, pos.y -1), # up left
		Vector2(pos.x + 1, pos.y -1), # up right
		Vector2(pos.x + 1, pos.y + 1), # down right
		Vector2(pos.x - 1, pos.y + 1) # down left
	]
	var adjacents : PackedColorArray = []
	var sz : Vector2i = province_map.get_size()
	
	for neighbor in neighbors:
		if (neighbor.x > 0 and neighbor.x < sz.x) and (neighbor.y > 0 and neighbor.y < sz.y):
			adjacents.push_back(province_map.get_pixelv(neighbor))
	
	for edge in adjacents:
		var id = col_to_id(edge)
		if id != current_id:
			edge_detected(current_id, id)

func edge_detected(a, b) -> void:
	if !within(a, 0, provinces.size() - 1) or !within(b, 0, provinces.size() - 1):
		print("not within!")
		return
	if !include_null_province:
		if a == 0 or b == 0:
			return
	var province_a : Dictionary = provinces[a]
	var province_b : Dictionary = provinces[b]
	if !province_a.has(ADJACENTS_KEY):
		province_a[ADJACENTS_KEY] = []
	if !province_b.has(ADJACENTS_KEY):
		province_b[ADJACENTS_KEY] = []
	if !province_a[ADJACENTS_KEY].has(b):
		province_a[ADJACENTS_KEY].append(b)
	if !province_b[ADJACENTS_KEY].has(a):
		province_b[ADJACENTS_KEY].append(a)

func _ready() -> void:
	push_error(INIT_ERROR)
	queue_free()
