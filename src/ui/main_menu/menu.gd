extends Control

@onready var click_sound = $ClickSound

func _ready() -> void:
	pass

# 1. Przycisk GRAJ (Play)
func _on_play_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().change_scene_to_file("res://src/lobby.tscn") # lub ścieżka do Twojej sceny wyboru postaci

# 2. Przycisk OPCJE (Options)
func _on_options_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().change_scene_to_file("res://src/ui/options/options.tscn")

# 3. Przycisk WYJŚCIE (Exit)
func _on_exit_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().quit()
