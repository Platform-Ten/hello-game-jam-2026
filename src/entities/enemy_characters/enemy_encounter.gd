extends Node3D

@export var enemies: Array[CharacterData] = []

var active_enemies: Array[CharacterData] = []

@onready var trigger_collision: CollisionShape3D = $EnemyTrigger/CollisionShape3D
@onready var sprite_nodes = [$EnemySpriteLeft, $EnemySpriteMiddle, $EnemySpriteRight]

func _ready() -> void:
	active_enemies = enemies.duplicate()
	
	for i in range(3):
			if i < enemies.size() and enemies[i] != null:
				if enemies[i].world_texture != null:
					sprite_nodes[i].texture = enemies[i].world_texture
				else:
					sprite_nodes[i].texture = enemies[i].sprite_texture
			else:
				sprite_nodes[i].hide()

## Funkcja wywoływana, gdy walka się zacznie (w teorii)
func disable_trigger() -> void:
	# Wyłączenie kolizji
	trigger_collision.set_deferred("disabled", true)

## Funkcja pomocnicza dla TestLevel, żeby wiedzieć, którego sprajta zmniejszyć przy śmierci
func get_sprite_for_enemy(enemy_data: CharacterData) -> Sprite3D:
	var index = enemies.find(enemy_data)
	if index != -1:
		return sprite_nodes[index]
	return null
