extends Node2D

class_name CliffPair

signal point_scored

@onready var top: StaticBody2D = $Top
@onready var bottom: StaticBody2D = $Bottom

var flip_top : bool
var flip_bottom : bool
var speed : float = 0.0
var gap_min : int = 35
var gap_max : int = 50

func _ready() -> void:
	_setup_top()
	_setup_bottom()

func configure(new_speed : float, difficulty : float) -> void:
	speed = new_speed
	gap_min = roundi(lerpf(35.0, 28.0, difficulty))
	gap_max = roundi(lerpf(50.0, 38.0, difficulty))

func _setup_top() -> void:
	flip_top = randi_range(0, 1) == 1
	if flip_top:
		top.scale.x = -1
	top.position.y = randi_range(-gap_max, -gap_min)

func _setup_bottom() -> void:
	flip_bottom = randi_range(0, 1) == 1
	if flip_bottom:
		bottom.scale.x = -1
	bottom.position.y = randi_range(gap_min, gap_max)

func _process(delta: float) -> void:
	position.x += speed * delta

func _set_speed(new_speed : float) -> void:
	speed = new_speed

func _on_point_scored(_body: CharacterBody2D) -> void:
	point_scored.emit()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
