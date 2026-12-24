extends Node

const SAVE_PATH = "user://audio_settings.cfg"

# Domyślne wartości dla nowego gracza (skala 0 - 200, gdzie 100 to standard)
var volumes := {
	"Master": 100.0,
	"Music": 100.0,
	"SFX": 100.0
}

func _ready() -> void:
	# Odpala się w ułamku sekundy przy włączeniu gry
	load_settings()
	apply_all()

func apply_all() -> void:
	for bus_name in volumes:
		_apply_bus_volume(bus_name, volumes[bus_name])

func set_volume(bus_name: String, value: float) -> void:
	volumes[bus_name] = value
	_apply_bus_volume(bus_name, value)
	save_settings()

func get_volume(bus_name: String) -> float:
	return volumes.get(bus_name, 100.0)

func _apply_bus_volume(bus_name: String, value: float) -> void:
	var idx = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return

	if value <= 0.0:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		var linear = value / 100.0
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear))

func save_settings() -> void:
	var config = ConfigFile.new()
	for bus_name in volumes:
		config.set_value("audio", bus_name, volumes[bus_name])
	config.save(SAVE_PATH)

func load_settings() -> void:
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		for bus_name in volumes.keys():
			if config.has_section_key("audio", bus_name):
				volumes[bus_name] = float(config.get_value("audio", bus_name))
