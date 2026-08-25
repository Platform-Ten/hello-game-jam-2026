extends Node3D

@export var enemy_data: CharacterData
@onready var sprite_3d: Sprite3D = $Sprite3D
@onready var trigger_collision: CollisionShape3D = $EncounterTrigger/CollisionShape3D

func _ready() -> void:
	if enemy_data:
		sprite_3d.texture = enemy_data.sprite_texture

# Funkcja wywoływana, gdy walka się zacznie (w teorii)
func disable_trigger() -> void:
	# Wyłączenie kolizji
	trigger_collision.set_deferred("disabled", true)
