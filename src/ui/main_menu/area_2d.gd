extends Area2D

# Pobieramy bezpośredniego rodzica (MalpaInfo)
@onready var malpa_info = $".."

func _input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if malpa_info and malpa_info.has_method("pokaz_goryla"):
			malpa_info.pokaz_goryla()
