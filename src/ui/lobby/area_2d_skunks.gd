extends Area2D

@onready var tabliczka = get_node("../TabliczkaSkunks") 

func _ready() -> void:
	if tabliczka:
		tabliczka.visible = false

func _input_event(_viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if tabliczka:
			tabliczka.visible = not tabliczka.visible
