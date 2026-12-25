extends Node

signal attack_resolved(result: Dictionary)
const T = CharacterData.Type

var synergies: Dictionary = {
	[T.ROCK, T.PAPER]: { "name": "KAMIEŃ + PAPIER" },
	[T.ROCK, T.SCISSORS]: { "name": "KAMIEŃ + NOŻYCE" },
	[T.ROCK, T.LIZARD]: { "name": "KAMIEŃ + JASZCZURKA" },
	[T.ROCK, T.SPOCK]: { "name": "KAMIEŃ + SPOCK" },
	[T.PAPER, T.SCISSORS]: { "name": "Ostrze Origami" },
	[T.PAPER, T.LIZARD]: { "name": "Kamuflaż" },
	[T.PAPER, T.SPOCK]: { "name": "Teza Naukowa" },
	[T.SCISSORS, T.LIZARD]: { "name": "Kły i Pazury" },
	[T.SCISSORS, T.SPOCK]: { "name": "Cyber-Chirurgia" },
	[T.LIZARD, T.SPOCK]: { "name": "Zmiennocieplność" }
}

func resolve_attack(char_a: CharacterData, char_b: CharacterData, enemy: CharacterData) -> void:
	var pair = [char_a.element, char_b.element]
	pair.sort()
	
	# Pobranie punktacji każdego z "elementów" przeciwko wrogowi
	var score_a = _get_matchup_score(char_a.element, enemy.element)
	var score_b = _get_matchup_score(char_b.element, enemy.element)
	# Wzór matematyczny
	var total_score = score_a + score_b
	
	## Efekt SYMBIOZY "skupienie"
	if GameManager.has_focus:
		total_score += 1
		GameManager.has_focus = false
	
	var is_success = false
	var triggered_effects: Array[CharacterData.SymbiosisEffect] = []
	var symbiosis_name = "Podwójny ATAK"
	
	if synergies.has(pair):
		symbiosis_name = synergies[pair]["name"]
	
	if total_score >= 0:
		is_success = true
		
		# Dodajemy efekty wspierające tylko przy udanym ataku
		if total_score > 0:
			if char_a.symbiosis_effect != CharacterData.SymbiosisEffect.NONE:
				triggered_effects.append(char_a.symbiosis_effect)
			if char_b.symbiosis_effect != CharacterData.SymbiosisEffect.NONE:
				triggered_effects.append(char_b.symbiosis_effect)
			
	var result = {
		"success": is_success,                     
		"symbiosis_name": symbiosis_name,         
		"effects": triggered_effects,             
		"involved_chars": [char_a, char_b],
		"target_enemy": enemy,
		"is_critical": (total_score > 0) # Przekazujemy dalej informację, czy było to gładkie zwycięstwo
	}
	
	attack_resolved.emit(result)

## Pomocnicza funkcja z klasycznymi zasadami Rock, Paper, Scissors, Lizard, Spock
# Zwraca: 1 (wygrywa), 0 (remis), -1 (przegrywa)
func _get_matchup_score(attacker: int, defender: int) -> int:
	if attacker == defender:
		return 0 # Ten sam żywioł = remis
		
	match attacker:
		T.ROCK:
			if defender in [T.SCISSORS, T.LIZARD]: return 1
		T.PAPER:
			if defender in [T.ROCK, T.SPOCK]: return 1
		T.SCISSORS:
			if defender in [T.PAPER, T.LIZARD]: return 1
		T.LIZARD:
			if defender in [T.PAPER, T.SPOCK]: return 1
		T.SPOCK:
			if defender in [T.ROCK, T.SCISSORS]: return 1
			
	# Jeśli to nie był remis i ani nie wygrywa- TO PRZEGRYWA!!!
	return -1

## Zwraca listę 2 typów, z którymi dany żywioł WYGRYWA (+1)
func get_beats(element: CharacterData.Type) -> Array[CharacterData.Type]:
	match element:
		T.ROCK: return [T.SCISSORS, T.LIZARD]
		T.PAPER: return [T.ROCK, T.SPOCK]
		T.SCISSORS: return [T.PAPER, T.LIZARD]
		T.LIZARD: return [T.PAPER, T.SPOCK]
		T.SPOCK: return [T.ROCK, T.SCISSORS]
	return []

## Zwraca listę 2 typów, z którymi dany żywioł PRZEGRYWA (-1)
func get_loses_to(element: CharacterData.Type) -> Array[CharacterData.Type]:
	match element:
		T.ROCK: return [T.PAPER, T.SPOCK]
		T.PAPER: return [T.SCISSORS, T.LIZARD]
		T.SCISSORS: return [T.ROCK, T.SPOCK]
		T.LIZARD: return [T.ROCK, T.SCISSORS]
		T.SPOCK: return [T.PAPER, T.LIZARD]
	return []

func get_type_name(element: CharacterData.Type) -> String:
	match element:
		T.ROCK: return tr("TYPE_ROCK")
		T.PAPER: return tr("TYPE_PAPER")
		T.SCISSORS: return tr("TYPE_SCISSORS")
		T.LIZARD: return tr("TYPE_LIZARD")
		T.SPOCK: return tr("TYPE_SPOCK")
	return ""

func get_effect_description(effect: CharacterData.SymbiosisEffect) -> String:
	match effect:
		CharacterData.SymbiosisEffect.HEAL: return tr("EFF_HEAL")
		CharacterData.SymbiosisEffect.SHIELD: return tr("EFF_SHIELD")
		CharacterData.SymbiosisEffect.POISON: return tr("EFF_POISON")
		CharacterData.SymbiosisEffect.REVIVE: return tr("EFF_REVIVE")
		CharacterData.SymbiosisEffect.FOCUS: return tr("EFF_FOCUS")
	return ""
