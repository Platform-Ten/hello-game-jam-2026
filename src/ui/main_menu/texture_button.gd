extends TextureButton

@export var swing_angle: float = 7.0 # Kąt maksymalnego wychylenia w stopniach

var swing_tween: Tween
var initial_y: float

func _ready() -> void:
	# Ustawienie punktu obrotu dokładnie na górnym środku deski
	pivot_offset = Vector2(size.x / 2.0, 0.0)
	initial_y = position.y
	
	mouse_entered.connect(_on_mouse_entered)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)

func _on_mouse_entered() -> void:
	# Anulujemy poprzednią animację, jeśli gracz szybko najechał ponownie
	if swing_tween and swing_tween.is_valid():
		swing_tween.kill()

	# Efekt tłumionego wahadła: prawo -> lewo -> prawo -> stop
	swing_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	swing_tween.tween_property(self, "rotation_degrees", swing_angle, 0.1)
	swing_tween.tween_property(self, "rotation_degrees", -swing_angle * 0.7, 0.14)
	swing_tween.tween_property(self, "rotation_degrees", swing_angle * 0.35, 0.16)
	swing_tween.tween_property(self, "rotation_degrees", 0.0, 0.2)

func _on_button_down() -> void:
	# Lekkie pociągnięcie w dół pod ciężarem kliknięcia
	position.y = initial_y + 4.0

func _on_button_up() -> void:
	# Sprężysty powrót na miejsce
	var bounce_tween = create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	bounce_tween.tween_property(self, "position:y", initial_y, 0.15)
