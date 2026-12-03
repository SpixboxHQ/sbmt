extends Node2D

const ID_CONSTANT : int = 256
const DEF_PROVINCE : Dictionary = {
	"name": "",
	"owner": "",
	"center": "",
	"adjacencies": "",
	"fucking bullshit": ""
}

var img : Image = null
var color_img : Image
var current_color : Color = Color.BLACK
var erase_color : Color = Color(0.0, 0.0, 0.0, 0.0)
var erase_mode : bool = false
var mask_mode : bool = false

var accum : float = 0.0

func _init() -> void:
	add_to_group("app")
	color_img = Image.create_empty(10000, 1, false, Image.FORMAT_RGBA8)

func regenerate_color_image() -> void:
	for i in Globals.provinces.size():
		color_img.set_pixel(i, 0, new_color())
	$Map.material.set_shader_parameter("nation_schema", ImageTexture.create_from_image(color_img))

func set_map_image() -> void:
	if img != null:
		$WorldCamera.map_bounds_max = img.get_size()
		$Brush.map_boundary = img.get_size()

func set_map_texture() -> void:
	if img != null:
		$Map.texture = ImageTexture.create_from_image(img)

func flip_mask_mode() -> void:
	mask_mode = !mask_mode

func enable_erase() -> void:
	erase_mode = true
	$Brush.modulate = ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color")

func disable_erase() -> void:
	erase_mode = false
	$Brush.modulate = current_color


func _physics_process(d) -> void:
	if Input.is_action_just_pressed("new_province"):
		new_province()
	if Input.is_action_just_pressed("click") and Input.is_action_pressed("select_center") and $ToolSelect.enabled and !Globals.provinces.is_empty():
		var mouse_pos = get_global_mouse_position()
		mouse_pos.x = floor(mouse_pos.x)
		mouse_pos.y = floor(mouse_pos.y)
		var index = Globals.selected_province
		Globals.provinces[index].center = str(int(mouse_pos.x)) + ", " + str(int(mouse_pos.y))
		$UI.update_province()
	
	var pulse = (sin(accum * 5) / 1.5) + 2.0
	$Map.material.set_shader_parameter("selected_alpha_mod", pulse)
	accum += d

func new_province() -> void:
	Globals.provinces.push_back(DEF_PROVINCE.duplicate())
	$UI.page_rightmost()
	$UI.create_province_info()
	if !erase_mode:
		$UI.select_newest()
	
	color_img.set_pixel(Globals.provinces.size() - 1, 0, new_color())
	$Map.material.set_shader_parameter("nation_schema", ImageTexture.create_from_image(color_img))


func new_color() -> Color:
	var arr = [
		# i hate 0.0-1.0 rgb values so fucking much
		# "what if we lost all precision of rgb for absolutely no benefit? Wouldn't that be great?" ~ stupid retard somewhere
		randf_range(0.0, 0.5),
		randf_range(0.5, 1.0),
		randf_range(0.0, 0.25),
	]
	arr.shuffle()
	return Color(arr[0], arr[1], arr[2], 1.0)

func good_wrap(val : int, p_max : int) -> int:
	var ret = val
	if val > p_max:
		ret = val % p_max
	return ret

func id_to_color(id) -> Color:
	var ret = Color()
	ret.r8 = good_wrap(id, ID_CONSTANT)
	ret.g8 = id >> 8
	ret.b8 = id >> 16
	return ret

func color_to_id(color : Color) -> int:
	return color.r8 + (color.g8 << 8) + (color.b8 << 16)


func stamp(pos : Vector2, brush: Texture2D) -> void:
	if (Globals.selected_province == -1 or img == null) and !erase_mode:
		return
	var brush_image : Image = brush.get_image()
	var brush_size : Vector2i = brush_image.get_size()
	var h_brush_size : Vector2i = Vector2(brush_image.get_size()) / 2.0
	var is_centered : bool = $Brush.centered
	for y in brush_size.y:
		for x in brush_size.x:
			var m_x := x
			var m_y := y
			if is_centered:
				m_x -= h_brush_size.x
				m_y -= h_brush_size.y
			var brush_col := brush_image.get_pixel(x, y)
			if brush_col.a != 0.0:
				if erase_mode:
					@warning_ignore("narrowing_conversion")
					erase_img_pixel(pos.x + m_x, pos.y + m_y)
				else:
					set_img_pixel(pos.x + m_x, pos.y + m_y, current_color)
	
	$Map.texture.update(img)

func stamp_line(posa : Vector2i, posb : Vector2i, brush : Texture2D) -> void:
	if (Globals.selected_province == -1 or img == null) and !erase_mode:
		return
	var brush_image : Image = brush.get_image()
	var brush_size : Vector2i = brush_image.get_size()
	@warning_ignore("integer_division")
	var h_brush_size : Vector2i = brush_image.get_size() / 2
	var is_centered : bool = $Brush.centered
	for y in brush_size.y:
		for x in brush_size.x:
			var m_x := x
			var m_y := y
			if is_centered:
				m_x -= h_brush_size.x
				m_y -= h_brush_size.y
			var col = brush_image.get_pixel(x, y)
			if col.a > 0.0:
				var posi : Vector2i = Vector2i(m_x, m_y)
				var pixels = Geometry2D.bresenham_line(posa + posi, posb + posi)
				for pixel in pixels:
					if erase_mode:
						erase_img_pixelv(pixel)
					else:
						set_img_pixelv(pixel, current_color)
	$Map.texture.update(img)

func erase_img_pixel(posx, posy) -> void:
	var sz = img.get_size()
	if posx < 0 or posx >= sz.x:
		return
	if posy < 0 or posy >= sz.y:
		return
	if mask_mode:
		var cur_col = img.get_pixel(posx, posy)
		var cur_id = color_to_id(cur_col)
		if cur_id == Globals.selected_province:
			img.set_pixel(posx, posy, erase_color)
	else:
		img.set_pixel(posx, posy, erase_color)

func erase_img_pixelv(pos) -> void:
	var sz = img.get_size()
	if pos.x < 0 or pos.x >= sz.x:
		return
	if pos.y < 0 or pos.y >= sz.y:
		return
	if mask_mode:
		var cur_col = img.get_pixelv(pos)
		var cur_id = color_to_id(cur_col)
		if cur_id == Globals.selected_province:
			img.set_pixelv(pos, erase_color)
	else:
		img.set_pixelv(pos, erase_color)

func set_img_pixel(posx, posy, color) -> void:
	var sz = img.get_size()
	if posx < 0 or posx >= sz.x:
		return
	if posy < 0 or posy >= sz.y:
		return
	var is_transp = img.get_pixel(posx, posy).a < 0.1
	if is_transp:
		img.set_pixel(posx, posy, color)
	elif !mask_mode:
		img.set_pixel(posx, posy, color)

func set_img_pixelv(pos, color) -> void:
	var sz = img.get_size()
	if pos.x < 0 or pos.x >= sz.x:
		return
	if pos.y < 0 or pos.y >= sz.y:
		return
	var is_transp = img.get_pixel(pos.x, pos.y).a < 0.1
	if is_transp:
		img.set_pixel(pos.x, pos.y, color)
	elif !mask_mode:
		img.set_pixel(pos.x, pos.y, color)

func province_selected() -> void:
	current_color = id_to_color(Globals.selected_province)
	$Brush.modulate = current_color
	$Map.material.set_shader_parameter("selected_province_id", Globals.selected_province)


func export_map(path : String) -> void:
	img.save_png(path)

func export_schema(path : String) -> void:
	var dumper : Dumper = Dumper.new()
	dumper.dump(path)


func select_clicked(id: int) -> void:
	if id >= 0 and id < Globals.provinces.size():
		$UI.go_to_province(id)
