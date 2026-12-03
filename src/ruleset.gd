extends Node
class_name Ruleset

var index : int = -1
var app : Node2D

func on_load() -> void:
	pass

func on_export(p) -> void:
	pass

func format(p) -> void:
	pass

func new_province(p) -> void:
	pass

func merge(a : Dictionary, b : Dictionary) -> void:
	a.merge(b, true)
	print("Merge!")

func remove(id) -> void:
	app.remove_province(id)
