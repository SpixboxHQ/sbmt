extends Node2D

const W = 5000
const H = 4000
const ID_CONSTANT : int = 255
const DEF_PROVINCE : Dictionary = {
	"name": "",
	"owner": "",
	"center": "",
	"adjacencies": "",
}

var img : Image
var color_img : Image
var current_color : Color = Color.BLACK


func _init() -> void:
	add_to_group("app")
	img = Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	color_img = Image.create_empty(2000, 1, false, Image.FORMAT_RGBA8)

func _ready() -> void:
	$Map.texture = ImageTexture.create_from_image(img)

func _physics_process(_d) -> void:
	if Input.is_action_just_pressed("new_province"):
		new_province()

func new_province() -> void:
	Globals.provinces.push_back(DEF_PROVINCE.duplicate())
	$UI.page_rightmost()
	$UI.create_province_info()
	$UI.select_newest()
	
	color_img.set_pixel(Globals.provinces.size() - 1, 0, new_color())
	$Map.material.set_shader_parameter("nation_schema", ImageTexture.create_from_image(color_img))


func new_color() -> Color:
	var arr = [
		# i hate 0.0-1.0 rgb values so fucking much
		# "what if we lost all precision of rgb for absolutely no benefit? Wouldn't that be great?" ~ stupid retard somewhere
		randf_range(0.0, 0.5),
		randf_range(0.0, 1.0),
		randf_range(0.0, 0.25),
	]
	arr.shuffle()
	return Color(arr[0], arr[1], arr[2], 1.0)

func id_to_color(id) -> Color:
	var ret : Color = Color.BLACK
	ret.r8 = (id % ID_CONSTANT)
	ret.g8 = clamp(id >> 8, 0, 255)
	ret.b8 = clamp(id >> 16, 0, 255)
	return ret

func color_to_id(color : Color) -> int:
	return color.r8 + (color.g8 << 8) + (color.b8 << 16)


func stamp(pos : Vector2, brush: Texture2D) -> void:
	if Globals.selected_province == -1:
		return
	var brush_image : Image = brush.get_image()
	var brush_size : Vector2i = brush_image.get_size()
	var is_centered : bool = $Brush.centered
	for y in brush_size.y:
		for x in brush_size.x:
			var brush_col := brush_image.get_pixel(x, y)
			if brush_col.a != 0.0:
				img.set_pixel(pos.x + x, pos.y + y, current_color)
	
	$Map.texture.update(img)

func stamp_line(posa : Vector2i, posb : Vector2i, brush : Texture2D) -> void:
	if Globals.selected_province == -1:
		return
	var brush_image : Image = brush.get_image()
	var brush_size : Vector2i = brush_image.get_size()
	for y in brush_size.y:
		for x in brush_size.x:
			var col = brush_image.get_pixel(x, y)
			if col.a > 0.0:
				var posi : Vector2i = Vector2i(x, y)
				var pixels = Geometry2D.bresenham_line(posa + posi, posb + posi)
				for pixel in pixels:
					img.set_pixelv(pixel, current_color)
	$Map.texture.update(img)


func province_selected() -> void:
	current_color = id_to_color(Globals.selected_province)
	$Brush.modulate = current_color


func export_map(path : String) -> void:
	img.save_png(path)


func export_schema(path : String) -> void:
	
	var f = FileAccess.open(path, FileAccess.WRITE)
	var dump : Dictionary = {
		"provinces": Globals.provinces
	}
	for province in dump.provinces:
		var keys = province.keys()
		for key in keys:
			var value : String = province[key]
			if value.contains(","):
				var parsed_values = value.split(",", false)
				province[key] = []
				for parsed_value in parsed_values:
					province[key].push_back(int(parsed_value))
	f.store_string(JSON.stringify(dump, " "))
	f.close()


func select_clicked(id: int) -> void:
	if id >= 0 and id < Globals.provinces.size():
		$UI.go_to_province(id)
