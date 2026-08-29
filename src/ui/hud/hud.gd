extends CanvasLayer

@onready var container: VBoxContainer = $VBoxContainer
@onready var label: Label = $VBoxContainer/MessageLabel
@onready var icon: TextureRect = $VBoxContainer/HandshakeIcon

func _ready() -> void:
	# Upewniamy się, że na start gry napis jest pusty
	container.modulate.a = 0.0
	label.text = ""

# Cała logika animacji żyje teraz tutaj!
func show_message(msg: String, color: Color, show_icon: bool = false) -> void:
	label.text = msg
	label.add_theme_color_override("font_color", color)
	
	icon.visible = show_icon
	
	container.scale = Vector2.ZERO
	container.modulate.a = 1.0 
	
	container.pivot_offset = container.size / 2.0
	
	var tween = create_tween().set_parallel(true)
	
	# Animujemy cały VBoxContainer (obrazek i tekst razem)
	tween.tween_property(container, "scale", Vector2.ONE, 0.4)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(container, "modulate:a", 0.0, 0.5)\
		.set_delay(1.0)
