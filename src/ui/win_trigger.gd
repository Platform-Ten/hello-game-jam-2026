extends Area3D

@export_file("*.tscn") var win_screen_path: String = "res://src/ui/winscreen/winscreen.tscn"

func _ready() -> void:
	print("--- WIN TRIGGER AKTYWNY I CZEKA NA GRACZA ---")
	# Automatyczne podpięcie sygnałów kolizji
	area_entered.connect(_on_any_area_entered)
	body_entered.connect(_on_any_body_entered)

func _on_any_area_entered(area: Area3D) -> void:
	print(">>> TRIGGER WYKRYŁ OBSZAR: ", area.name, " <<<")
	get_tree().change_scene_to_file(win_screen_path)

func _on_any_body_entered(body: Node3D) -> void:
	print(">>> TRIGGER WYKRYŁ CIAŁO: ", body.name, " <<<")
	get_tree().change_scene_to_file(win_screen_path)
