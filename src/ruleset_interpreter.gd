class_name RulesetInterpreter
extends Node

const CLRF : String = "\r\n"
const SPACE : String = " "
const DELIMITER : String = ";"

var operations : Dictionary = {
	"->" : func (key : String, province : Dictionary, value : Variant) -> void:
	if province.has(key):
		var prev_val = province[key]
		province.erase(key)
		if value != null:
			province[value] = prev_val
			,
	"=" : func (key : String, province : Dictionary, value : Variant) -> void:
		province[key] = value
		,
	"+=" : func (key : String, province : Dictionary, value : Variant) -> void:
		province[key] += value
		,
	"-=" : func (key : String, province : Dictionary, value : Variant) -> void:
		province[key] -= value
		,
	"*=" : func (key : String, province : Dictionary, value : Variant) -> void:
		province[key] *= value
		,
	"/=" : func (key : String, province : Dictionary, value : Variant) -> void:
		province[key] /= value
}

var ruleset : String = ""
var rules : Array = []
var schema : Dictionary = {}
var do_skip : bool = false

var prov_id : int = 0


func format() -> void:
	parse_rules()
	format_provinces()

func parse_rules() -> void:
	ruleset = ruleset.strip_escapes()
	var parsed = ruleset.split(DELIMITER, false)
	for item in parsed:
		var split = item.split(SPACE, false)
		if split[0] != "//":
			rules.push_back(item.split(SPACE, false))

func format_provinces() -> void:
	prov_id = 0
	var provinces : Array = schema.provinces
	while prov_id < provinces.size():
		for rule in rules:
			if !do_skip:
				process(provinces[prov_id], rule)
			else:
				do_skip = false
		prov_id += 1

## converts a value string into useable data type
func parse_value(value : String) -> Variant:
	if value == "index":
		return prov_id
	if value.is_valid_int():
		return int(value)
	if value.is_valid_float():
		return float(value)
	if value == "true":
		return true
	if value == "false":
		return false
	return value

func process(province : Dictionary, rule : Array) -> void:
	var do_operate : bool = true
	var data : Variant
	if rule[0] == "if":
		do_skip = !do_logic(province, rule)
		do_operate = false
	elif rule[0] == "remove":
		do_operate = false
		schema.provinces.remove_at(prov_id)
		prov_id -= 1
	elif rule[0] == "repeat":
		do_operate = false
		prov_id -= 1
	elif rule.size() == 3:
		data = parse_value(rule[2])
	else:
		data = null
	
	if do_operate:
		operations[rule[1]].call(rule[0], province, data)


func do_logic(province : Dictionary, rule : Array) -> bool:
	var key = rule[1]
	if rule.size() == 2: # if name; (check whether the key exists)
		return province.has(key)
	var value = parse_value(rule[3])
	var condition : String = rule[2]
	match condition:
		"==":
			return province[key] == value
		"<":
			return province[key] < value
		">":
			return province[key] > value
		">=":
			return province[key] >= value
		"<=":
			return province[key] <= value
		"!=":
			return province[key] != value
	return false
