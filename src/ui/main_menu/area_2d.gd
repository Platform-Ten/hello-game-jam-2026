extends Area2D

# To jest do menu.tscn>

@export var focus_scale: Vector2 = Vector2(1.3, 1.3)
var default_scale: Vector2

func _ready() -> void:
	default_scale = scale

func _on_mouse_entered() -> void:

	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", focus_scale, 0.25)
	

func _on_mouse_exited() -> void:

	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", default_scale, 0.25)
	
