extends Control

class_name PauseMenu

@onready var exit_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton
@onready var main_menu: TextureButton = $TextureRect/MarginContainer/HBoxContainer/MainMenu
@onready var resume: TextureButton = $TextureRect/MarginContainer/HBoxContainer/Restart
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var next_track_button: TextureButton = %NextTrackButton
@onready var haptics_button: TextureButton = %HapticsButton
@onready var haptics_label: Label = $TextureRect/MarginContainer/AudioControls/AudioButtonsRow/HapticsButton/Label

func _ready() -> void:
	refresh_sliders()
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	music_slider.drag_ended.connect(_on_slider_drag_ended)
	sfx_slider.drag_ended.connect(_on_slider_drag_ended)
	music_slider.focus_exited.connect(_on_slider_focus_exited)
	sfx_slider.focus_exited.connect(_on_slider_focus_exited)
	next_track_button.pressed.connect(_on_next_track_pressed)
	haptics_button.pressed.connect(_on_haptics_pressed)

func refresh_sliders() -> void:
	music_slider.set_value_no_signal(Audio.get_bus_volume_linear(&"Music"))
	sfx_slider.set_value_no_signal(Audio.get_bus_volume_linear(&"SFX"))
	haptics_label.text = "Vibe: ON" if Audio.haptics_enabled else "Vibe: OFF"

func _on_music_volume_changed(value: float) -> void:
	Audio.set_bus_volume_linear(&"Music", value)

func _on_sfx_volume_changed(value: float) -> void:
	Audio.set_bus_volume_linear(&"SFX", value)

func _on_slider_drag_ended(_changed: bool) -> void:
	Audio.save_audio_settings()

func _on_slider_focus_exited() -> void:
	Audio.save_audio_settings()

func _on_next_track_pressed() -> void:
	Audio.play_tap()
	Audio.skip_to_next_track()

func _on_haptics_pressed() -> void:
	Audio.haptics_enabled = not Audio.haptics_enabled
	Audio.save_audio_settings()
	Audio.play_tap()
	if Audio.haptics_enabled:
		Audio.vibrate(20, 0.4)
	haptics_label.text = "Vibe: ON" if Audio.haptics_enabled else "Vibe: OFF"
