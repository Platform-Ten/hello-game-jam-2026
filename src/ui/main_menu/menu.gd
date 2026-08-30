extends Control

# Zmienimy ten węzeł w edytorze na zwykły AudioStreamPlayer
@onready var click_sound: AudioStreamPlayer = $ClickSound
@onready var button_container: HBoxContainer = $ButtonContainer

func _ready() -> void:
	# Upewniamy się, że przyciski są klikalne po wejściu do menu
	_set_buttons_disabled(false)

# Nowa funkcja chroniąca przed "spamowaniem" przycisków
func _set_buttons_disabled(is_disabled: bool) -> void:
	for button in button_container.get_children():
		if button is BaseButton:
			button.disabled = is_disabled

func _on_play_pressed() -> void:
	_set_buttons_disabled(true)
	click_sound.play()
	await click_sound.finished
	get_tree().change_scene_to_file("res://src/ui/intro.tscn") 

func _on_options_pressed() -> void:
	_set_buttons_disabled(true)
	click_sound.play()
	await click_sound.finished
	get_tree().change_scene_to_file("res://src/ui/options/options.tscn")

func _on_exit_pressed() -> void:
	_set_buttons_disabled(true)
	click_sound.play()
	await click_sound.finished
	get_tree().quit()
