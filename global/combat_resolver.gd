extends Node

signal attack_resolved(result: Dictionary)

# Skrót dla czytelności kodu, żeby nie pisać wszędzie CharacterData.Type... Zabiłbym się >.<
const T = CharacterData.Type

# Ciekawostka: zawsze w słownik wpisujemy pary od mniejszej wartości enum do większej.
# `character_data.gd` enum Type { ROCK(0), PAPER(1), SCISSORS(2), LIZARD(3), SPOCK(4) }
## Słownik wszystkich kombinacji symbioz i wyników walk
var synergies: Dictionary = {
	# 1. KAMIEŃ
	[T.ROCK, T.PAPER]:      { "name": "KAMIEŃ PAPIER", "beats": [T.ROCK, T.SPOCK] },
	[T.ROCK, T.SCISSORS]:   { "name": "KAMIEŃ NOŻYCE", "beats": [T.PAPER, T.LIZARD] },
	[T.ROCK, T.LIZARD]:     { "name": "KAMIEŃ JASZCZURKA", "beats": [T.SCISSORS, T.SPOCK] },
	[T.ROCK, T.SPOCK]:      { "name": "KAMIEŃ SPOCK", "beats": [T.PAPER, T.SCISSORS] },
	
	# 2. PAPIER
	[T.PAPER, T.SCISSORS]:  { "name": "PAPIER NOŻYCE", "beats": [T.ROCK, T.LIZARD] },
	[T.PAPER, T.LIZARD]:    { "name": "PAPIER JASZCZURKA", "beats": [T.SPOCK, T.SCISSORS] },
	[T.PAPER, T.SPOCK]:     { "name": "PAPIER SPOCK", "beats": [T.ROCK, T.LIZARD] },
	
	# 3. NOŻYCE
	[T.SCISSORS, T.LIZARD]: { "name": "NOŻYCE JASZCZURKA", "beats": [T.PAPER, T.SPOCK] },
	[T.SCISSORS, T.SPOCK]:  { "name": "NOŻYCE SPOCK", "beats": [T.ROCK, T.PAPER] },
	
	# 4. JASZCZURKA
	[T.LIZARD, T.SPOCK]:    { "name": "JASCZURKA SPOCK", "beats": [T.SCISSORS, T.ROCK] }
}

## Funkcja odpowiadająca za rozwiązanie potyczki i sprawdzenie symbiozy
func resolve_attack(char_a: CharacterData, char_b: CharacterData, enemy: CharacterData) -> void:
	var pair = [char_a.element, char_b.element]
	pair.sort() # Zawsze ustawi mniejszy enum na indeksie 0, co pasuje do naszego słownika
	
	var is_success = false
	var symbiosis_name = ""
	var triggered_effects: Array[CharacterData.SymbiosisEffect] = []
	
	if synergies.has(pair):
		var synergy_data = synergies[pair]
		symbiosis_name = synergy_data["name"]
		
		if enemy.element in synergy_data["beats"]:
			is_success = true
			
			# "Jeśli" trafiliśmy krytycznie, zbieramy dodatkowe efekty z obu ziutków
			if char_a.symbiosis_effect != CharacterData.SymbiosisEffect.NONE:
				triggered_effects.append(char_a.symbiosis_effect)
			if char_b.symbiosis_effect != CharacterData.SymbiosisEffect.NONE:
				triggered_effects.append(char_b.symbiosis_effect)
	else:
		push_error("ERROR", pair)

	# Zmienne do odwoływania się gdzieś indziej
	var result = {
		"success": is_success,
		"symbioza": symbiosis_name,
		"efekt": triggered_effects,
		"postacie": [char_a.id, char_b.id],
		"target_enemy": enemy
	}
	
	attack_resolved.emit(result)
