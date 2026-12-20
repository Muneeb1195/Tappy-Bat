extends Control

class_name SettingsMenu

@onready var back_button : TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton
@onready var music_slider : HSlider = %MusicSlider
@onready var sfx_slider : HSlider = %SfxSlider
@onready var music_percent : Label = %MusicPercent
@onready var sfx_percent : Label = %SfxPercent
@onready var track_label : Label = %TrackLabel
@onready var next_track_button : TextureButton = %NextTrackButton
@onready var haptics_button : TextureButton = %HapticsButton
@onready var haptics_label : Label = %HapticsLabel
@onready var version_label : Label = %VersionLabel

func _ready() -> void:
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	music_slider.drag_ended.connect(_on_slider_drag_ended)
	sfx_slider.drag_ended.connect(_on_slider_drag_ended)
	music_slider.focus_exited.connect(_on_slider_focus_exited)
	sfx_slider.focus_exited.connect(_on_slider_focus_exited)
	next_track_button.pressed.connect(_on_next_track_pressed)
	haptics_button.pressed.connect(_on_haptics_pressed)
	version_label.text = "v%s" % str(ProjectSettings.get_setting("application/config/version", "1.4.0"))
	refresh()

func refresh() -> void:
	var music_val : float = Audio.get_bus_volume_linear(&"Music")
	var sfx_val : float = Audio.get_bus_volume_linear(&"SFX")
	music_slider.set_value_no_signal(music_val)
	sfx_slider.set_value_no_signal(sfx_val)
	music_percent.text = "%d%%" % roundi(music_val * 100.0)
	sfx_percent.text = "%d%%" % roundi(sfx_val * 100.0)
	track_label.text = "Track %d / %d" % [Audio.get_current_track_number(), Audio.get_total_track_count()]
	haptics_label.text = "Vibe: ON" if Audio.haptics_enabled else "Vibe: OFF"

func _on_music_volume_changed(value : float) -> void:
	Audio.set_bus_volume_linear(&"Music", value)
	music_percent.text = "%d%%" % roundi(value * 100.0)

func _on_sfx_volume_changed(value : float) -> void:
	Audio.set_bus_volume_linear(&"SFX", value)
	sfx_percent.text = "%d%%" % roundi(value * 100.0)

func _on_slider_drag_ended(_changed : bool) -> void:
	Audio.save_audio_settings()

func _on_slider_focus_exited() -> void:
	Audio.save_audio_settings()

func _on_next_track_pressed() -> void:
	Audio.play_tap()
	Audio.skip_to_next_track()
	track_label.text = "Track %d / %d" % [Audio.get_current_track_number(), Audio.get_total_track_count()]

func _on_haptics_pressed() -> void:
	Audio.haptics_enabled = not Audio.haptics_enabled
	Audio.save_audio_settings()
	Audio.play_tap()
	if Audio.haptics_enabled:
		Audio.vibrate(20, 0.4)
	haptics_label.text = "Vibe: ON" if Audio.haptics_enabled else "Vibe: OFF"
