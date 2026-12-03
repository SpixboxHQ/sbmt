extends Window

func _ready() -> void:
	popup_centered()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if Input.is_action_just_pressed("close_window"):
			close()

func close() -> void:
	queue_free()

func quit() -> void:
	get_tree().quit()
