extends Camera3D

@export_category("Camera Sway")
@export var max_sway_amount: float = 0.04 # Maksymalny kąt wychylenia (w radianach)
@export var sway_smoothness: float = 5.0  # Jak miękko kamera "pływa" (im mniej, tym wolniej)

var base_rotation: Vector3

func _ready() -> void:
	# Zapamiętujemy początkowy kąt kamery, żeby zawsze mieć punkt odniesienia (środek)
	base_rotation = rotation

func _process(delta: float) -> void:
	# Zakładając, że rodzicem kamery jest CameraRig, który posiada zmienną is_in_encounter
	var rig = get_parent()
	if "is_in_encounter" in rig and rig.is_in_encounter == true:
		# Zamiast śledzić mysz, płynnie wracamy do absolutnego środka
		rotation.y = lerpf(rotation.y, base_rotation.y, sway_smoothness * delta)
		rotation.x = lerpf(rotation.x, base_rotation.x, sway_smoothness * delta)
		return # Przerywamy funkcję, pomijając resztę kodu
		
	# (Tu reszta kodu śledzącego myszkę, z poprzedniego kroku...)
	# 1. Pobieramy rozmiar okna gry i aktualną pozycję kursora myszy
	var viewport_size = get_viewport().get_visible_rect().size
	var mouse_pos = get_viewport().get_mouse_position()
	
	# 2. Obliczamy pozycję myszy względem środka ekranu.
	# Zwróci nam to wartość od -1.0 (lewa/górna krawędź) do 1.0 (prawa/dolna krawędź)
	var offset_x = (mouse_pos.x - viewport_size.x / 2.0) / (viewport_size.x / 2.0)
	var offset_y = (mouse_pos.y - viewport_size.y / 2.0) / (viewport_size.y / 2.0)
	
	# 3. Obliczamy o ile chcemy obrócić kamerę. 
	# (Odwracamy znak dla X, by kursor po prawej obracał kamerę w prawo)
	var target_rotation_y = base_rotation.y - (offset_x * max_sway_amount)
	var target_rotation_x = base_rotation.x - (offset_y * max_sway_amount)
	
	# 4. Magia Płynności: Zamiast szarpać kamerą, płynnie "przepływamy" (lerp) 
	# z obecnej rotacji do rotacji docelowej
	rotation.y = lerpf(rotation.y, target_rotation_y, sway_smoothness * delta)
	rotation.x = lerpf(rotation.x, target_rotation_x, sway_smoothness * delta)
