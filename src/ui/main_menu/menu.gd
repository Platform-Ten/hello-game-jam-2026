extends Control

# Zabezpieczenie, odkryłem je przy refactoringu 2026-12-24, pozwala z poziomu inspektora na wybranie odpowiedniej sceny, bez stresu, że się zepsuje znowu jakimiś porządkami...
@export_file("*.tscn") var intro_scene_path: String = "res://ui/screens/intro.tscn"
@export_file("*.tscn") var options_scene_path: String = "res://ui/options/options.tscn"

# Zmienimy ten węzeł w edytorze na zwykły AudioStreamPlayer
@onready var click_sound: AudioStreamPlayer = $ClickSound
@onready var button_container: HBoxContainer = $ButtonContainer

func _ready() -> void:
	## Upewniamy się, że przyciski są klikalne po wejściu do menu
	_set_buttons_disabled(false)

## Nowa funkcja chroniąca przed "spamowaniem" przycisków. Nie sądziłem, że to ważne...
func _set_buttons_disabled(is_disabled: bool) -> void:
	for button in button_container.get_children():
		if button is BaseButton:
			button.disabled = is_disabled

func _play_click_and_wait() -> void:
	if click_sound and click_sound.stream:
		click_sound.play()
		await click_sound.finished

func _go_to_scene(scene_path: String) -> void:
	_set_buttons_disabled(true)
	await _play_click_and_wait()

	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		push_error("Brak sceny pod ścieżką: " + scene_path)
		_set_buttons_disabled(false)
		return

	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("Nie udało się otworzyć sceny %s (kod błędu: %d)" % [scene_path, err])
		_set_buttons_disabled(false)

func _on_play_pressed() -> void:
	_go_to_scene(intro_scene_path)

func _on_options_pressed() -> void:
	_go_to_scene(options_scene_path)

func _on_exit_pressed() -> void:
	_set_buttons_disabled(true)
	await _play_click_and_wait()
	get_tree().quit()
