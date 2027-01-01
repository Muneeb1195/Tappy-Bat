extends Node2D

class_name CliffSpawner

const CLIFF_SCENE : PackedScene = preload("res://Scenes/Cliffs/cliffs.tscn")
const FIREFLY_SCENE : PackedScene = preload("res://Scenes/Collectibles/firefly.tscn")
const SHIELD_SCENE : PackedScene = preload("res://Scenes/Collectibles/shield_orb.tscn")

@onready var spawn_timer : Timer = $SpawnTimer
@onready var level: Level = get_tree().get_first_node_in_group("Level")

@export_group("Difficulty")
@export_range(-400.0, -50.0, 5.0) var cliff_speed : float = -140.0
@export_range(-500.0, -100.0, 5.0) var max_cliff_speed : float = -185.0
@export_range(-50.0, 0.0, 0.5) var speed_step_per_5_points : float = -2.5

var _current_up_tex : Texture2D
var _current_down_tex : Texture2D
var _has_last_spawn_y : bool = false
var _last_spawn_y : float = -40.0

func _ready() -> void:
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(spawn_cliffs)

func start_spawning_cliffs() -> void:
	_has_last_spawn_y = false
	spawn_timer.start(1.1)

func stop_spawning_cliffs() -> void:
	spawn_timer.stop()
	for child : Node in get_children():
		if child is CliffPair:
			(child as CliffPair)._set_speed(0.0)
		elif child is Firefly:
			(child as Firefly)._set_speed(0.0)
		elif child is ShieldOrb:
			(child as ShieldOrb)._set_speed(0.0)

func set_biome_textures(up_tex : Texture2D, down_tex : Texture2D, update_existing : bool = false) -> void:
	_current_up_tex = up_tex
	_current_down_tex = down_tex
	if not update_existing:
		return
	for child : Node in get_children():
		if child is CliffPair:
			(child as CliffPair).set_rock_textures(up_tex, down_tex)

func update_active_cliff_speeds() -> void:
	var current_speed : float = get_current_speed()
	for child : Node in get_children():
		if child is CliffPair:
			(child as CliffPair)._set_speed(current_speed)
		elif child is Firefly:
			(child as Firefly)._set_speed(current_speed)
		elif child is ShieldOrb:
			(child as ShieldOrb)._set_speed(current_speed)

func get_current_speed() -> float:
	var steps : int = floori(float(level.points) / 5.0)
	return maxf(cliff_speed + float(steps) * speed_step_per_5_points, max_cliff_speed)

func spawn_cliffs() -> void:
	var cliffs : CliffPair = CLIFF_SCENE.instantiate()
	var current_speed : float = get_current_speed()
	var difficulty : float = 0.0
	if not is_equal_approx(max_cliff_speed, cliff_speed):
		difficulty = clampf((current_speed - cliff_speed) / (max_cliff_speed - cliff_speed), 0.0, 1.0)
	var speed_ratio : float = cliff_speed / current_speed if not is_zero_approx(current_speed) else 1.0
	spawn_timer.start(randf_range(1.65, 2.15) * speed_ratio)
	var half_world_w : float = (get_viewport_rect().size.x / level.camera_2d.zoom.x) * 0.5
	var spawn_x : float = maxf(half_world_w + 80.0, 200.0)

	var amp : float = 0.0
	var osc_speed : float = 0.0
	if level.points >= 60 and randf() < 0.40:
		amp = randf_range(12.0, 17.0)
		osc_speed = randf_range(1.1, 1.5)
	elif level.points >= 30 and randf() < 0.25:
		amp = randf_range(10.0, 14.0)
		osc_speed = randf_range(1.0, 1.3)

	var min_y : float = -145.0 + amp if amp > 0.0 else -160.0
	var max_y : float = 40.0 - amp if amp > 0.0 else 50.0
	var spawn_y : float
	if not _has_last_spawn_y:
		spawn_y = randf_range(maxf(min_y, -90.0), minf(max_y, 10.0))
	else:
		var clamped_min : float = maxf(min_y, _last_spawn_y - 110.0)
		var clamped_max : float = minf(max_y, _last_spawn_y + 110.0)
		spawn_y = randf_range(clamped_min, clamped_max)
	_last_spawn_y = spawn_y
	_has_last_spawn_y = true
	cliffs.position.x = spawn_x
	cliffs.position.y = spawn_y

	cliffs.configure(current_speed, difficulty, amp, osc_speed)
	cliffs.point_scored.connect(_point_scored)
	add_child(cliffs)
	if _current_up_tex != null or _current_down_tex != null:
		cliffs.set_rock_textures(_current_up_tex, _current_down_tex)

	var gap_center_y : float = cliffs.get_gap_center_y()
	if level.points >= 20 and not level.player_has_shield() and randf() < 0.015:
		var shield : ShieldOrb = SHIELD_SCENE.instantiate()
		var sy_range : float = 5.0 if amp > 0.0 else 10.0
		shield.position = Vector2(spawn_x + randf_range(-4.0, 12.0), gap_center_y + randf_range(-sy_range, sy_range))
		shield.configure(current_speed)
		shield.collected.connect(level._on_shield_collected)
		add_child(shield)
	elif randf() < 0.08:
		var firefly : Firefly = FIREFLY_SCENE.instantiate()
		var fy_range : float = 5.0 if amp > 0.0 else 12.0
		firefly.position = Vector2(spawn_x + randf_range(-4.0, 14.0), gap_center_y + randf_range(-fy_range, fy_range))
		firefly.configure(current_speed)
		firefly.collected.connect(level._on_firefly_collected)
		add_child(firefly)

func _point_scored(is_clean : bool) -> void:
	level.on_cliff_scored(is_clean)
