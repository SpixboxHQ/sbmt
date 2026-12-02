extends CodeEdit

const DEF_KEYWORDS : PackedStringArray = [
	"name",
	"owner",
	"center",
	"adjacencies"
]
const COLOR_KEYWORD : Color = Color(1.0, 0.455, 0.388)
const COLOR_STRING : Color = Color(0.94, 0.371, 0.092, 1.0)
const COLOR_COMMENT : Color = Color(0.184, 0.184, 0.184, 1.0)


func ready() -> void:
	var test := CodeHighlighter.new()
	
	
	for keyword in DEF_KEYWORDS:
		syntax_highlighter.add_keyword_color(keyword, COLOR_KEYWORD)
	
	syntax_highlighter.add_color_region("//", ";", COLOR_COMMENT)
	
