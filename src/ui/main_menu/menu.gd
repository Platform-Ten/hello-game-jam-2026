extends Control

@onready var click_sound = $ClickSound

func _ready() -> void:
	pass


func _on_play_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().change_scene_to_file("res://src/ui/intro.tscn") 


func _on_options_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().change_scene_to_file("res://src/ui/options/options.tscn")


func _on_exit_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().quit()
