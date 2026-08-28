extends CanvasLayer

@onready var label: Label = $MessageLabel

func _ready() -> void:
	# Upewniamy się, że na start gry napis jest pusty
	label.text = ""

# Cała logika animacji żyje teraz tutaj!
func show_message(msg: String, color: Color) -> void:
	label.text = msg
	label.add_theme_color_override("font_color", color)
	
	label.scale = Vector2.ZERO
	label.modulate.a = 1.0 
	
	var tween = create_tween().set_parallel(true)
	
	tween.tween_property(label, "scale", Vector2.ONE, 0.4)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(label, "modulate:a", 0.0, 0.5)\
		.set_delay(1.0)
