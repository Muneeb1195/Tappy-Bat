extends Node

class_name AudioManager

signal graphics_settings_changed()

const AUDIO_SETTINGS_PATH : String = "user://audio_settings.cfg"
const INTER_TRACK_DELAY : float = 10.0
const PENTATONIC_RATIOS : Array[float] = [0.88, 0.94, 1.0, 1.06, 1.12]
const MUSIC_TRACK_GAIN_DB : Array[float] = [-2.3, -0.2, 0.2, -0.5, 0.8, -0.9, -0.7]
const MUSIC_LPF_OPEN_HZ : float = 16000.0
const MUSIC_LPF_DUCKED_HZ : float = 1400.0
const MUSIC_BASE_TRIM_DB : float = -3.0

const MUSIC_TRACK_PATHS : Array[String] = [
	"res://Assets/Music/Background Music.mp3",
	"res://Assets/Music/cave_track_01.mp3",
	"res://Assets/Music/cave_track_02.mp3",
	"res://Assets/Music/cave_track_03.mp3",
	"res://Assets/Music/cave_track_04.mp3",
	"res://Assets/Music/cave_track_05.mp3",
	"res://Assets/Music/cave_track_06.mp3",
]

@onready var bg_audio: AudioStreamPlayer = $BGAudio
@onready var tap: AudioStreamPlayer = $Tap
@onready var death: AudioStreamPlayer = $Death
@onready var fly: AudioStreamPlayer = $Fly
@onready var game_over: AudioStreamPlayer = $GameOver
@onready var score_submit: AudioStreamPlayer = $ScoreSubmit
@onready var score_sfx: AudioStreamPlayer = $Score
@onready var milestone_sfx: AudioStreamPlayer = $Milestone
@onready var pause_sfx: AudioStreamPlayer = $Pause
@onready var collect_sfx: AudioStreamPlayer = $Collect
@onready var timer: Timer = $Timer

var _duck_tween : Tween
var _fade_tween : Tween
var _music_duck_db : float = 0.0
var _music_fade_db : float = 0.0
var _track_queue : Array[int] = []
var _current_track_idx : int = -1
var _music_lpf : AudioEffectLowPassFilter
var _music_track_gain_db : float = 0.0
var haptics_enabled : bool = true
var high_res_enabled : bool = false
var target_fps : int = 60
var show_fps_counter : bool = false
var reminders_enabled : bool = true

func _ready() -> void:
	load_audio_settings()
	apply_graphics_settings()
	var music_bus_idx : int = AudioServer.get_bus_index(&"Music")
	if music_bus_idx != -1 and AudioServer.get_bus_effect_count(music_bus_idx) > 0:
		var eff : AudioEffect = AudioServer.get_bus_effect(music_bus_idx, 0)
		if eff is AudioEffectLowPassFilter:
			_music_lpf = eff as AudioEffectLowPassFilter
			_music_lpf.cutoff_hz = MUSIC_LPF_OPEN_HZ
	_start_next_track()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			AudioServer.set_bus_mute(0, true)
			if bg_audio != null:
				bg_audio.stream_paused = true
		NOTIFICATION_APPLICATION_RESUMED:
			if bg_audio != null:
				bg_audio.stream_paused = false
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

func _write_text_atomic(path : String, content : String) -> void:
	var tmp_path : String = path + ".tmp"
	var f : FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		var direct : FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if direct != null:
			direct.store_string(content)
			direct.flush()
			direct.close()
		return
	f.store_string(content)
	f.flush()
	f.close()
	var err : Error = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp_path),
		ProjectSettings.globalize_path(path)
	)
	if err != OK:
		var fallback : FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if fallback != null:
			fallback.store_string(content)
			fallback.flush()
			fallback.close()

func save_audio_settings() -> void:
	var config : ConfigFile = ConfigFile.new()
	config.set_value("audio", "music", get_bus_volume_linear(&"Music"))
	config.set_value("audio", "sfx", get_bus_volume_linear(&"SFX"))
	config.set_value("audio", "haptics", haptics_enabled)
	config.set_value("graphics", "high_res", high_res_enabled)
	config.set_value("graphics", "target_fps", target_fps)
	config.set_value("graphics", "show_fps", show_fps_counter)
	config.set_value("notifications", "daily_reminders", reminders_enabled)
	var tmp_cfg : String = AUDIO_SETTINGS_PATH + ".tmp"
	if config.save(tmp_cfg) == OK:
		DirAccess.rename_absolute(
			ProjectSettings.globalize_path(tmp_cfg),
			ProjectSettings.globalize_path(AUDIO_SETTINGS_PATH)
		)
	else:
		config.save(AUDIO_SETTINGS_PATH)
	_sync_android_flags()

func _sync_android_flags() -> void:
	_write_text_atomic("user://reminders_enabled.txt", "1" if reminders_enabled else "0")
	_write_text_atomic("user://target_fps.txt", str(target_fps))

func _apply_max_fps_for_screen() -> void:
	var screen_hz : float = DisplayServer.screen_get_refresh_rate()
	if target_fps <= 0 or (screen_hz > 0.0 and absf(screen_hz - float(target_fps)) <= 2.5):
		Engine.max_fps = 0
	else:
		Engine.max_fps = target_fps

func apply_graphics_settings() -> void:
	_sync_android_flags()
	_apply_max_fps_for_screen()
	var root_win : Window = get_tree().root
	if root_win != null:
		root_win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if high_res_enabled else Window.CONTENT_SCALE_MODE_VIEWPORT
	graphics_settings_changed.emit()
	get_tree().create_timer(0.25).timeout.connect(_apply_max_fps_for_screen)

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
	var haptics_val : Variant = config.get_value("audio", "haptics", true)
	if haptics_val is bool:
		haptics_enabled = haptics_val
	var high_res_val : Variant = config.get_value("graphics", "high_res", false)
	if high_res_val is bool:
		high_res_enabled = high_res_val
	var fps_val : Variant = config.get_value("graphics", "target_fps", 60)
	if fps_val is int:
		target_fps = fps_val
	elif fps_val is float:
		var f_fps : float = fps_val
		target_fps = int(f_fps)
	var show_fps_val : Variant = config.get_value("graphics", "show_fps", false)
	if show_fps_val is bool:
		show_fps_counter = show_fps_val
	var reminders_val : Variant = config.get_value("notifications", "daily_reminders", true)
	if reminders_val is bool:
		reminders_enabled = reminders_val
	_sync_android_flags()

func vibrate(duration_ms : int, amplitude : float) -> void:
	if haptics_enabled:
		Input.vibrate_handheld(duration_ms, amplitude)

func _apply_music_volume() -> void:
	bg_audio.volume_db = MUSIC_BASE_TRIM_DB + _music_track_gain_db + _music_fade_db + _music_duck_db

func set_music_ducked(ducked: bool) -> void:
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_duck_tween.tween_method(_set_duck_db, _music_duck_db, -10.0 if ducked else 0.0, 0.25)
	if _music_lpf != null:
		_duck_tween.tween_property(_music_lpf, "cutoff_hz", MUSIC_LPF_DUCKED_HZ if ducked else MUSIC_LPF_OPEN_HZ, 0.25)

func _set_duck_db(db : float) -> void:
	_music_duck_db = db
	_apply_music_volume()

func _set_fade_db(db : float) -> void:
	_music_fade_db = db
	_apply_music_volume()

func _refill_track_queue() -> void:
	_track_queue.clear()
	for i : int in range(MUSIC_TRACK_PATHS.size()):
		_track_queue.append(i)
	_track_queue.shuffle()
	if _track_queue.size() > 1 and _track_queue[0] == _current_track_idx:
		var swap_idx : int = _track_queue.size() - 1
		var tmp : int = _track_queue[0]
		_track_queue[0] = _track_queue[swap_idx]
		_track_queue[swap_idx] = tmp

func _start_next_track() -> void:
	if MUSIC_TRACK_PATHS.is_empty():
		return
	if _track_queue.is_empty():
		_refill_track_queue()
	_current_track_idx = _track_queue.pop_front()
	var track_res : Resource = load(MUSIC_TRACK_PATHS[_current_track_idx])
	if not (track_res is AudioStream):
		return
	bg_audio.stream = track_res as AudioStream
	_music_track_gain_db = MUSIC_TRACK_GAIN_DB[_current_track_idx] if _current_track_idx >= 0 and _current_track_idx < MUSIC_TRACK_GAIN_DB.size() else 0.0
	_music_fade_db = -24.0
	_apply_music_volume()
	bg_audio.play()
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_fade_tween.tween_method(_set_fade_db, _music_fade_db, 0.0, 1.5)

func skip_to_next_track() -> void:
	timer.stop()
	_start_next_track()

func get_current_track_number() -> int:
	return maxi(_current_track_idx + 1, 1)

func get_total_track_count() -> int:
	return MUSIC_TRACK_PATHS.size()

func _play_warm(player : AudioStreamPlayer, pitch_min : float, pitch_max : float) -> void:
	player.pitch_scale = randf_range(pitch_min, pitch_max)
	player.play()

func play_tap() -> void:
	_play_warm(tap, 0.84, 0.96)

func play_fly() -> void:
	_play_warm(fly, 0.82, 0.98)

func play_score(points : int = 1) -> void:
	var step_idx : int = posmod(points - 1, PENTATONIC_RATIOS.size())
	var base_pitch : float = PENTATONIC_RATIOS[step_idx]
	_play_warm(score_sfx, base_pitch * 0.97, base_pitch * 1.03)

func play_milestone() -> void:
	_play_warm(milestone_sfx, 0.94, 1.02)

func play_pause(pausing : bool) -> void:
	var p : float = 0.90 if pausing else 1.04
	_play_warm(pause_sfx, p * 0.98, p * 1.02)

func play_collect() -> void:
	_play_warm(collect_sfx, 0.92, 1.04)

func play_death() -> void:
	_play_warm(death, 0.88, 0.98)

func play_game_over() -> void:
	_play_warm(game_over, 0.95, 1.0)

func play_record() -> void:
	_play_warm(score_submit, 0.96, 1.02)

func _on_bg_audio_finished() -> void:
	timer.start(INTER_TRACK_DELAY)

func _on_timer_timeout() -> void:
	_start_next_track()

func _exit_tree() -> void:
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if timer != null:
		timer.stop()
	if bg_audio != null:
		bg_audio.stop()
		bg_audio.stream = null
