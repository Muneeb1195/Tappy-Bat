extends Node2D

class_name CliffSpawner

const CLIFF_SCENE : PackedScene = preload("res://Scenes/Cliffs/cliffs.tscn")

@onready var spawn_timer : Timer = $SpawnTimer
@onready var level: Level = get_tree().get_first_node_in_group("Level")

@export_group("Difficulty")
@export_range(-400.0, -50.0, 5.0) var cliff_speed : float = -150.0
@export_range(-500.0, -100.0, 5.0) var max_cliff_speed : float = -210.0
@export_range(-50.0, 0.0, 1.0) var speed_step_per_5_points : float = -5.0

func _ready() -> void:
	spawn_timer.timeout.connect(spawn_cliffs)

func start_spawning_cliffs() -> void:
	spawn_timer.start()

func stop_spawning_cliffs() -> void:
	spawn_timer.stop()
	for child : Node in get_children():
		if child is CliffPair:
			(child as CliffPair)._set_speed(0.0)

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
	spawn_timer.wait_time = randf_range(1.5, 2.0) * speed_ratio
	var half_world_w : float = (get_viewport_rect().size.x / level.camera_2d.zoom.x) * 0.5
	cliffs.position.x = maxf(half_world_w + 80.0, 200.0)
	cliffs.position.y = randf_range(-160, 50)
	cliffs.configure(current_speed, difficulty)
	cliffs.point_scored.connect(_point_scored)
	add_child(cliffs)


func _point_scored() -> void:
	level.points += 1
