class_name CharacterData
extends Resource # Kocham pliki .tres
## Customowy plik `Resource`, czyli `.tres` do przechowywania danych o grywalnych i wrogich postaciach.

enum Type { ROCK, PAPER, SCISSORS, LIZARD, SPOCK }
enum SymbiosisEffect { NONE, HEAL, SHIELD, POISON, REVIVE, FOCUS }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String = "" # Może być keywordem z tłumaczenia, np. "INFO_BEAR"

@export_group("Grafiki i audio")
## Grafika w walce
@export var sprite_texture: Texture2D
## Grafika w świecie 3D
@export var world_texture: Texture2D
## Karta postaci w lobby
@export var card_texture: Texture2D
## Główka postaci
@export var head_icon: Texture2D
## Symbol typu ataku (np. bear_attack_icon.png)
@export var attack_icon: Texture2D
## Dźwięk
@export var voice_sfx: AudioStream
@export var use_empty_card_bg: bool = false

@export_group("Statystyki")
@export var element: Type
@export var symbiosis_effect: SymbiosisEffect
@export var max_hp: int = 3
