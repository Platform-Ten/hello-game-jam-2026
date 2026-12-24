class_name CharacterData
extends Resource # Kocham pliki .tres
## Customowy plik `Resource`, czyli `.tres` do przechowywania danych o grywalnych i wrogich postaciach.

enum Type { ROCK, PAPER, SCISSORS, LIZARD, SPOCK }
enum SymbiosisEffect { NONE, HEAL, SHIELD, POISON, REVIVE, FOCUS }

@export var id: StringName
@export var display_name: String
@export var sprite_texture: Texture2D
@export var world_texture: Texture2D
@export var use_empty_card_bg: bool = false
@export var element: Type
@export var symbiosis_effect: SymbiosisEffect
@export var max_hp: int = 3
