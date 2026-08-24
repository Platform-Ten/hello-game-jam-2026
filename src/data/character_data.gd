class_name CharacterData
extends Resource # Kocham pliki .tres

enum ElementType { Q, W, E, R, T }
enum BuffEffect { HEAL, SHIELD, PIERCE, POISON, NONE }

@export var id: StringName
@export var display_name: String
@export var sprite_texture: Texture2D
@export var element: ElementType
@export var unique_effect: BuffEffect
@export var max_hp: int = 3
