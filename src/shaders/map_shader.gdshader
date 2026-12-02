shader_type canvas_item;

const int VERTICAL_CONSTANT = 1;
const float COLOR_CONSTANT = 255.f;

uniform sampler2D nation_schema : source_color, filter_nearest;
uniform vec4 empty_color;
uniform float a = 1.0f;
uniform float selected_alpha_mod = 2.0f;
uniform float highlighted_alpha_mod = 1.5f;


uniform int selected_province_id = -1;
uniform int highlighted_province_id = -1;


void fragment() {
	if (COLOR.a == 0.0) {
		COLOR = empty_color;
	}
	
	// get position on our province schema
	vec4 cur_color = texture(TEXTURE, UV);
	int r = int(round(cur_color.r * COLOR_CONSTANT));
	int g = int(round(cur_color.g * COLOR_CONSTANT));
	int b = int(round(cur_color.b * COLOR_CONSTANT));
	int province_id = r + (g << 8) + (b << 16);
	ivec2 schema_pos = ivec2(province_id, 1);
	
	ivec2 nation_schema_size = textureSize(nation_schema, 0);
	vec4 accurate_nation_schema_color = texelFetch(nation_schema, ivec2(province_id, 0), 0);
	vec4 nation_schema_color = texture(nation_schema, vec2(float(province_id) / float(nation_schema_size.x), 0.f));
	//vec4 nation_schema_color8 = nation_schema_color * COLOR_CONSTANT;
	//int nation_id = int(nation_schema_color8.r) + int(nation_schema_color8.g) << 8 + int(nation_schema_color8.b) << 16;
	if (province_id > 0)
	{
		COLOR.rgb = accurate_nation_schema_color.rgb;
	}
	//COLOR.rgb = color_schema[nation_id].rgb;
	//COLOR.r = float(nation_id) * 50.f;
	COLOR.a *= a;
	
	if (province_id == selected_province_id) 
	{
		COLOR *= selected_alpha_mod;
	}
	else if (province_id == highlighted_province_id)
	{
		COLOR *= highlighted_alpha_mod;
	}
}
