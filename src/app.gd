extends Node2D

const WARNING_WINDOW : PackedScene = preload("res://scenes/warning_window.tscn")

const COLOR_MAP_WIDTH : int = 10000
const ID_CONSTANT : int = 256
const DEF_PROVINCE : Dictionary = {
	"name": "",
	"owner": "",
	"center": "",
	"adjacencies": ""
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
	Globals.ruleset = Node.new()
	Globals.ruleset.set_script(load("res://src/ruleset.gd"))
	color_img = Image.create_empty(COLOR_MAP_WIDTH, 1, false, Image.FORMAT_RGBA8)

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
	if Input.is_action_just_pressed("save"):
		save()
	
	var pulse = (sin(accum * 5) / 1.5) + 2.0
	$Map.material.set_shader_parameter("selected_alpha_mod", pulse)
	accum += d

func new_province() -> void:
	var new_dat = DEF_PROVINCE.duplicate()
	Globals.ruleset.index = Globals.provinces.size()
	Globals.ruleset.new_province(new_dat)
	Globals.provinces.push_back(new_dat)
	$UI.page_rightmost()
	$UI.create_province_info()
	if !erase_mode:
		$UI.select_newest()
	
	color_img.set_pixel(Globals.provinces.size() - 1, 0, new_color())
	$Map.material.set_shader_parameter("nation_schema", ImageTexture.create_from_image(color_img))
	changes_made()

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
	if img == null:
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

func shift_color_map_left(id : int) -> void:
	var src_rect = Rect2i(Vector2i(id + 1, 0), Vector2i(COLOR_MAP_WIDTH - id, 1))
	var dst = Vector2i(id, 0)
	
	color_img.blit_rect(color_img, src_rect, dst)

# unfortunately removing a province requires changing every color on the province map.
# we've got some tricks to make it more seamless, but there's no way around it
func remove_province(id : int) -> void:
	if img != null:
		
		var provinces = Globals.provinces
		var do_color_map_shift : bool = id <= (provinces.size())
		provinces.remove_at(id)
		# raw dogging the data is faster
		var raw = img.get_data()
		var sz := img.get_size()
		
		for i in range(0, raw.size(), 4):
			# raw[i] = r
			# raw[i+1] = g
			# raw[i+2] = b
			# raw[i+3] = a
			if raw[i+3] > 0:
				var color = Color8(raw[i], raw[i+1], raw[i+2], raw[i+3])
				var aff_id = color_to_id(color)
				if aff_id > id:
					var l_new_color = id_to_color(aff_id - 1)
					raw[i] =   l_new_color.r8
					raw[i+1] = l_new_color.g8
					raw[i+2] = l_new_color.b8
					raw[i+3] = l_new_color.a8
				elif aff_id == id:
					raw[i] =   erase_color.r8
					raw[i+1] = erase_color.g8
					raw[i+2] = erase_color.b8
					raw[i+3] = erase_color.a8
		
		img.set_data(sz.x, sz.y, img.has_mipmaps(), Image.FORMAT_RGBA8, raw)
		Globals.selected_province = -1
		province_selected()
		if do_color_map_shift:
			shift_color_map_left(id)
			$Map.material.set_shader_parameter("nation_schema", ImageTexture.create_from_image(color_img))
		$Map.texture.update(img)
		$UI.create_province_info()
		changes_made()

func stamp_line(posa : Vector2i, posb : Vector2i, brush : Texture2D) -> void:
	if (Globals.selected_province == -1 or img == null) and !erase_mode:
		return
	if img == null:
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
	if img == null:
		return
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
			changes_made()
	else:
		img.set_pixel(posx, posy, erase_color)
		changes_made()

func erase_img_pixelv(pos) -> void:
	if img == null:
		return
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
			changes_made()
	else:
		img.set_pixelv(pos, erase_color)
		changes_made()

func set_img_pixel(posx, posy, color) -> void:
	var sz = img.get_size()
	if posx < 0 or posx >= sz.x:
		return
	if posy < 0 or posy >= sz.y:
		return
	var is_transp = img.get_pixel(posx, posy).a < 0.1
	if is_transp:
		img.set_pixel(posx, posy, color)
		changes_made()
	elif !mask_mode:
		img.set_pixel(posx, posy, color)
		changes_made()

func set_img_pixelv(pos, color) -> void:
	var sz = img.get_size()
	if pos.x < 0 or pos.x >= sz.x:
		return
	if pos.y < 0 or pos.y >= sz.y:
		return
	var is_transp = img.get_pixel(pos.x, pos.y).a < 0.1
	if is_transp:
		img.set_pixel(pos.x, pos.y, color)
		changes_made()
	elif !mask_mode:
		img.set_pixel(pos.x, pos.y, color)
		changes_made()

func province_selected() -> void:
	current_color = id_to_color(Globals.selected_province)
	$Brush.modulate = current_color
	$Map.material.set_shader_parameter("selected_province_id", Globals.selected_province)


func save() -> void:
	var change_saved : bool = false
	var unsaved_change_exists : bool = false
	if Globals.saved_map_path != "":
		export_map(Globals.saved_map_path)
		change_saved = true
	else:
		unsaved_change_exists = true
	if Globals.saved_schema_path != "":
		export_schema(Globals.saved_schema_path)
		change_saved = true
	else:
		unsaved_change_exists = true
	if unsaved_change_exists:
		$UI.open_exporter()
	if change_saved:
		changes_saved()

func export_map(path : String) -> void:
	Globals.saved_map_path = path
	img.save_png(path)

func export_schema(path : String) -> void:
	Globals.saved_schema_path = path
	var dumper : Dumper = Dumper.new()
	dumper.dump(path)

func select_clicked(id: int) -> void:
	if id >= 0 and id < Globals.provinces.size():
		$UI.go_to_province(id)

func changes_made() -> void:
	get_tree().set_auto_accept_quit(false)
	get_window().set_title("SBMT (*)")

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		var warning = WARNING_WINDOW.instantiate()
		add_child(warning)

func changes_saved() -> void:
	get_tree().set_auto_accept_quit(true)
	get_window().set_title("SBMT")
