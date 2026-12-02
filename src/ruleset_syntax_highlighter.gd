## this godot code highlighter bullshit is genuinely fucking retarded
## whoever made this deserves being drawn and quatered
extends CodeHighlighter
class_name RulesetCodeHighlighter

const ARROW_COLOR : Color = Color(0.861, 0.859, 0.691, 1.0)
const ARROW : String = "->"
const DEF_COLOR : Color = Color(0.922, 0.5, 0.505, 1.0)


func _get_line_syntax_highlighting(line: int) -> Dictionary:
	var color_map = super.get_line_syntax_highlighting(line)
	color_map[0].color = DEF_COLOR
	var text : String = get_text_edit().get_line(line)
	
	if text.contains(ARROW):
		var index : int = text.find(ARROW)
		color_map[index].color = ARROW_COLOR
		color_map[index + 2].color = DEF_COLOR
	
	return color_map
