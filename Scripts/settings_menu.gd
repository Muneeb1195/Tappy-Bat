extends Control

class_name SettingsMenu

const FPS_CYCLE : Array[int] = [60, 90, 120, 0]

@onready var back_button : TextureButton = %BackButton
@onready var music_slider : HSlider = %MusicSlider
@onready var sfx_slider : HSlider = %SfxSlider
@onready var music_percent : Label = %MusicPercent
@onready var sfx_percent : Label = %SfxPercent
@onready var track_label : Label = %TrackLabel
@onready var next_track_button : TextureButton = %NextTrackButton
@onready var haptics_button : TextureButton = %HapticsButton
@onready var haptics_label : Label = %HapticsLabel
@onready var res_button : Button = %ResButton
@onready var fps_button : Button = %FpsButton
@onready var fps_hud_button : Button = %FpsHudButton
@onready var reminders_button : Button = %RemindersButton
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
	res_button.pressed.connect(_on_res_pressed)
	fps_button.pressed.connect(_on_fps_pressed)
	fps_hud_button.pressed.connect(_on_fps_hud_pressed)
	reminders_button.pressed.connect(_on_reminders_pressed)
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
	res_button.text = "Res: Native" if Audio.high_res_enabled else "Res: Perf"
	fps_button.text = "FPS: Max" if Audio.target_fps <= 0 else ("FPS: %d" % Audio.target_fps)
	fps_hud_button.text = "FPS HUD: ON" if Audio.show_fps_counter else "FPS HUD: OFF"
	reminders_button.text = "Alerts: ON" if Audio.reminders_enabled else "Alerts: OFF"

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

func _on_res_pressed() -> void:
	Audio.high_res_enabled = not Audio.high_res_enabled
	Audio.save_audio_settings()
	Audio.apply_graphics_settings()
	Audio.play_tap()
	refresh()

func _on_fps_pressed() -> void:
	var idx : int = FPS_CYCLE.find(Audio.target_fps)
	var next_idx : int = (idx + 1) % FPS_CYCLE.size()
	Audio.target_fps = FPS_CYCLE[next_idx]
	Audio.save_audio_settings()
	Audio.apply_graphics_settings()
	Audio.play_tap()
	refresh()

func _on_fps_hud_pressed() -> void:
	Audio.show_fps_counter = not Audio.show_fps_counter
	Audio.save_audio_settings()
	Audio.apply_graphics_settings()
	Audio.play_tap()
	refresh()

func _on_reminders_pressed() -> void:
	Audio.reminders_enabled = not Audio.reminders_enabled
	Audio.save_audio_settings()
	Audio.play_tap()
	refresh()
