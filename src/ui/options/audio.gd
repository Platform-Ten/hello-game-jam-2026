extends VBoxContainer

@onready var master_slider: HSlider = $HBoxContainer/Master
@onready var music_slider: HSlider = $HBoxContainer2/Music
@onready var sfx_slider: HSlider = $HBoxContainer3/SFX

func _ready() -> void:
	# Wczytujemy aktualną głośność z szyn silnika na suwaki
	_sync_slider("Master", master_slider)
	_sync_slider("Music", music_slider)
	_sync_slider("SFX", sfx_slider)

	# Podpinamy reakcję na ruch suwaka
	if master_slider:
		master_slider.value_changed.connect(func(val): _set_bus_volume("Master", val))
	if music_slider:
		music_slider.value_changed.connect(func(val): _set_bus_volume("Music", val))
	if sfx_slider:
		sfx_slider.value_changed.connect(func(val): _set_bus_volume("SFX", val))

func _sync_slider(bus_name: String, slider: HSlider) -> void:
	if not slider: return
	var idx = AudioServer.get_bus_index(bus_name)
	if idx != -1:
		if AudioServer.is_bus_mute(idx):
			slider.set_value_no_signal(0.0)
		else:
			var db = AudioServer.get_bus_volume_db(idx)
			slider.set_value_no_signal(db_to_linear(db) * 100.0)

func _set_bus_volume(bus_name: String, val: float) -> void:
	var idx = AudioServer.get_bus_index(bus_name)
	if idx == -1: return

	if val <= 0.0:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		# Przeliczamy 0-100 (lub 0-200) bezpośrednio na decybele
		var linear = val / 100.0
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear))
