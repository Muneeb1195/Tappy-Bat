extends Node

class_name AudioManager

const AUDIO_SETTINGS_PATH : String = "user://audio_settings.cfg"

@onready var bg_audio: AudioStreamPlayer = $BGAudio
@onready var tap: AudioStreamPlayer = $Tap
@onready var death: AudioStreamPlayer = $Death
@onready var fly: AudioStreamPlayer = $Fly
@onready var game_over: AudioStreamPlayer = $GameOver
@onready var score_submit: AudioStreamPlayer = $ScoreSubmit
@onready var timer: Timer = $Timer

var _duck_tween : Tween

func _ready() -> void:
	load_audio_settings()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			AudioServer.set_bus_mute(0, true)
		NOTIFICATION_APPLICATION_RESUMED:
			AudioServer.set_bus_mute(0, false)

func set_bus_volume_linear(bus_name: StringName, linear: float) -> void:
	var bus_index : int = AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		return
	var clamped : float = clampf(linear, 0.0, 1.0)
	if clamped <= 0.001:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(clamped))

func get_bus_volume_linear(bus_name: StringName) -> float:
	var bus_index : int = AudioServer.get_bus_index(bus_name)
	if bus_index == -1 or AudioServer.is_bus_mute(bus_index):
		return 0.0
	return clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_index)), 0.0, 1.0)

func save_audio_settings() -> void:
	var config : ConfigFile = ConfigFile.new()
	config.set_value("audio", "music", get_bus_volume_linear(&"Music"))
	config.set_value("audio", "sfx", get_bus_volume_linear(&"SFX"))
	config.save(AUDIO_SETTINGS_PATH)

func _to_float(value: Variant, fallback: float) -> float:
	if value is float:
		var f : float = value
		return f
	if value is int:
		var i : int = value
		return float(i)
	return fallback

func load_audio_settings() -> void:
	var config : ConfigFile = ConfigFile.new()
	if config.load(AUDIO_SETTINGS_PATH) != OK:
		return
	var music_val : Variant = config.get_value("audio", "music", 1.0)
	var sfx_val : Variant = config.get_value("audio", "sfx", 1.0)
	var music_linear : float = _to_float(music_val, 1.0)
	var sfx_linear : float = _to_float(sfx_val, 1.0)
	set_bus_volume_linear(&"Music", music_linear)
	set_bus_volume_linear(&"SFX", sfx_linear)

func set_music_ducked(ducked: bool) -> void:
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_duck_tween.tween_property(bg_audio, "volume_db", -10.0 if ducked else 0.0, 0.25)

func play_tap() -> void:
	tap.pitch_scale = randf_range(0.85, 1.0)
	tap.play()

func play_fly() -> void:
	fly.pitch_scale = randf_range(0.85, 1.0)
	fly.play()


func _on_bg_audio_finished() -> void:
	timer.start(randi_range(10,30))


func _on_timer_timeout() -> void:
	bg_audio.play()
