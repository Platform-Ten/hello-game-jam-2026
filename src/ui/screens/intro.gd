extends Control

@onready var intro_text: Label = $IntroText
@onready var skip_hint: Label = $SkipHint

# Prędkość pisania liter w sekundach
@export var typing_speed: float = 0.05

# Ścieżka do ekranu wyboru postaci
@export_file("*.tscn") var next_scene_path: String = "res://src/ui/lobby/lobby.tscn"

var is_typing: bool = false
var is_finished: bool = false
var is_changing_scene: bool = false

func _ready() -> void:
	# Wczytanie przetłumaczonych tekstów
	intro_text.text = tr("INTRO_TEXT")
	skip_hint.text = tr("HINT_CONTINUE")

	# Ukrycie tekstu i hinta na starcie
	intro_text.visible_characters = 0
	skip_hint.modulate.a = 0.0

	# Rozpoczęcie animacji pisania
	_start_typing()

func _start_typing() -> void:
	is_typing = true
	var total_chars = intro_text.text.length()
	
	for i in range(total_chars):
		if not is_typing:
			break
			
		intro_text.visible_characters = i + 1
		await get_tree().create_timer(typing_speed).timeout
		
	if is_typing:
		_finish_typing()

func _finish_typing() -> void:
	if is_finished:
		return
		
	is_typing = false
	is_finished = true
	intro_text.visible_characters = -1
	
	var tween := create_tween()
	# Płynne wyświetlenie podpowiedzi na dole
	tween.tween_property(skip_hint, "modulate:a", 1.0, 0.4)

func _input(event: InputEvent) -> void:
	var is_action = event.is_action_pressed("ui_accept")
	var is_click = event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT
	
	if is_action or is_click:
		if not is_finished:
			# Pierwsze (1) kliknięcie = natychmiast odsłania cały tekst
			_finish_typing()
		else:
			# Drugie (2) kliknięcie = przejście do wyboru postaci
			_go_to_next_scene()

func _go_to_next_scene() -> void:
	if is_changing_scene:
		return
		
	if next_scene_path.is_empty() or not ResourceLoader.exists(next_scene_path):
		push_error("Brak sceny pod ścieżką: " + next_scene_path)
		return
		
	is_changing_scene = true
	get_tree().change_scene_to_file(next_scene_path)
