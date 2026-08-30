extends Control

func _ready() -> void:
	pass

func _on_btn_rematch_pressed() -> void:
	get_tree().change_scene_to_file("res://src/ui/lobby/lobby.tscn")

func _on_btn_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://src/ui/main_menu/menu.tscn")

func _on_btn_exit_pressed() -> void:
	get_tree().quit()
