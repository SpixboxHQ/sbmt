class_name Globals
extends Node

static var provinces : Array = []
static var selected_province : int = -1
static var reference_image : Texture = null

static var ruleset_path : String = ""
static var saved_ruleset : String = "# type ruleset in here, or import one"
static var saved_map_path : String = ""
static var saved_schema_path : String = ""

static var ruleset : Node
