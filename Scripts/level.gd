extends Node2D

class_name Level

@onready var background: Node2D = $Background
@onready var fore_ground: Node2D = $ForeGround
@onready var ground: StaticBody2D = $Ground
@onready var player: Player = $Player
@onready var camera_2d: Camera2D = $Camera2D
@onready var cliff_spawner: CliffSpawner = $CliffSpawner
@onready var _light: DirectionalLight2D = $DirectionalLight2D
@onready var ui : GameUI = $UI
@onready var game_manager : GM = GameManager
@onready var _parallax_bg : Parallax2D = background.get_child(0)
@onready var _parallax_fg : Parallax2D = fore_ground.get_child(0)
@onready var _parallax_g : Parallax2D = ground.get_child(0)

var _base_bg_scroll : float = -20.0
var _base_fg_scroll : float = -35.0
var _base_g_scroll : float = -120.0
var _light_tween : Tween
var _initial_best_score : int = 0
var _beat_best_this_run : bool = false

var _points : int = 0
var points : int:
	get:
		return _points
	set(value):
		_points = maxi(value, 0)
		game_manager.level_points = _points
		ui._display_points(_points)
		_update_scroll_speeds()
		if not _beat_best_this_run and _points > _initial_best_score:
			_beat_best_this_run = true
			ui.in_game_ui.show_new_best()
		if _points > 0 and _points % 10 == 0 and _light.energy < 0.9:
			var target_energy : float = minf(_light.energy + 0.1, 0.9)
			if _light_tween != null and _light_tween.is_valid():
				_light_tween.kill()
			_light_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_light_tween.tween_property(_light, "energy", target_energy, 0.5)
			if is_instance_valid(player):
				_light_tween.parallel().tween_property(player.bat_light, "energy", target_energy * 0.85, 0.5)

func _ready() -> void:
	_initial_best_score = game_manager.get_best_score()
	_base_bg_scroll = _parallax_bg.autoscroll.x
	_base_fg_scroll = _parallax_fg.autoscroll.x
	_base_g_scroll = _parallax_g.autoscroll.x
	_update_camera_zoom()
	get_viewport().size_changed.connect(_update_camera_zoom)

func _update_camera_zoom() -> void:
	var viewport_height : float = get_viewport_rect().size.y
	if viewport_height <= 0.0:
		return
	var zoom_val : float = viewport_height / 480.0
	camera_2d.zoom = Vector2(zoom_val, zoom_val)

func _update_scroll_speeds() -> void:
	var speed_scale : float = cliff_spawner.get_current_speed() / cliff_spawner.cliff_speed if not is_zero_approx(cliff_spawner.cliff_speed) else 1.0
	_parallax_bg.autoscroll.x = _base_bg_scroll * speed_scale
	_parallax_fg.autoscroll.x = _base_fg_scroll * speed_scale
	_parallax_g.autoscroll.x = _base_g_scroll * speed_scale

func _on_game_started() -> void:
	cliff_spawner.start_spawning_cliffs()
	var tween : Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(camera_2d, "offset:x", 15, 1.0)

func _on_player_death() -> void:
	_stop_moving_objects()
	_shake_camera()
	Audio.death.play()
	ui._display_lose_screen()

func _shake_camera(intensity : float = 5.0) -> void:
	var base_offset : Vector2 = camera_2d.offset
	var shake_tween : Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for i : int in range(4):
		var decay : float = 1.0 - (float(i) / 4.0)
		var offset_delta : Vector2 = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)) * decay
		shake_tween.tween_property(camera_2d, "offset", base_offset + offset_delta, 0.04)
	shake_tween.tween_property(camera_2d, "offset", base_offset, 0.04)

func _stop_moving_objects() -> void:
	cliff_spawner.stop_spawning_cliffs()
	_parallax_bg.autoscroll = Vector2.ZERO
	_parallax_fg.autoscroll = Vector2.ZERO
	_parallax_g.autoscroll = Vector2.ZERO
