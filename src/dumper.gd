class_name Dumper
extends Node

const SYMBOL_CT : String = "#"
const DEF_CT : String = "\"\""


var complex_type_tokens : Array = []
func dump(path : String) -> void:
	var f = FileAccess.open(path, FileAccess.WRITE)
	var to_dump : Dictionary = {
		"provinces": Globals.provinces.duplicate(true)
	}
	
	for province in to_dump.provinces:
		var keys = province.keys()
		for key in keys:
			var value : String = str(province[key])
			if value.begins_with(SYMBOL_CT):
				complex_type_tokens.push_back(value)
				value = SYMBOL_CT
				province[key] = value
			if value.contains(","):
				var parsed_values = value.split(",", false)
				province[key] = []
				for parsed_value in parsed_values:
					province[key].push_back(int(parsed_value))
	
	var dump_text = JSON.stringify(to_dump, " ")
	dump_text = process_complex_types(dump_text)
	
	f.store_string(dump_text)
	f.close()

func process_complex_types(text : String) -> String:
	while !complex_type_tokens.is_empty(): 
		var pos : int = text.find(SYMBOL_CT)
		var parsed_token : String = complex_type_tokens.pop_front()
		# parsed token is our raw data
		parsed_token = parsed_token.right(parsed_token.length() - 1)
		text = text.erase(pos - 1, 3)
		if parsed_token == "":
			parsed_token = DEF_CT
		text = text.insert(pos - 1, parsed_token)
	return text
