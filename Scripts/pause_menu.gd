extends Control

class_name PauseMenu

@onready var exit_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton
@onready var main_menu: TextureButton = $TextureRect/MarginContainer/HBoxContainer/MainMenu
@onready var resume: TextureButton = $TextureRect/MarginContainer/HBoxContainer/Restart
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider

func _ready() -> void:
	refresh_sliders()
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	music_slider.drag_ended.connect(_on_slider_drag_ended)
	sfx_slider.drag_ended.connect(_on_slider_drag_ended)
	music_slider.focus_exited.connect(_on_slider_focus_exited)
	sfx_slider.focus_exited.connect(_on_slider_focus_exited)

func refresh_sliders() -> void:
	music_slider.set_value_no_signal(Audio.get_bus_volume_linear(&"Music"))
	sfx_slider.set_value_no_signal(Audio.get_bus_volume_linear(&"SFX"))

func _on_music_volume_changed(value: float) -> void:
	Audio.set_bus_volume_linear(&"Music", value)

func _on_sfx_volume_changed(value: float) -> void:
	Audio.set_bus_volume_linear(&"SFX", value)

func _on_slider_drag_ended(_changed: bool) -> void:
	Audio.save_audio_settings()

func _on_slider_focus_exited() -> void:
	Audio.save_audio_settings()
