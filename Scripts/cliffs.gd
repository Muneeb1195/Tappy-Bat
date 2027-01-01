extends Node2D

class_name CliffPair

signal point_scored(is_clean : bool)

@onready var top: StaticBody2D = $Top
@onready var bottom: StaticBody2D = $Bottom
@onready var top_sprite: Sprite2D = $Top/Dirt
@onready var bottom_sprite: Sprite2D = $Bottom/Dirt
@onready var point_area: Area2D = $Point

var flip_top : bool = false
var flip_bottom : bool = false
var speed : float = 0.0
var gap_min : int = 35
var gap_max : int = 50
var move_amplitude : float = 0.0
var move_speed : float = 0.0
var _move_time : float = 0.0
var _base_y : float = 0.0
var _scored : bool = false

func _ready() -> void:
	_base_y = position.y
	_setup_top()
	_setup_bottom()

func configure(new_speed : float, difficulty : float, amp : float = 0.0, osc_speed : float = 0.0) -> void:
	speed = new_speed
	gap_min = roundi(lerpf(38.0, 31.0, difficulty))
	gap_max = roundi(lerpf(52.0, 42.0, difficulty))
	move_amplitude = amp
	move_speed = osc_speed
	_move_time = randf_range(0.0, TAU)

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

func _physics_process(delta: float) -> void:
	position.x += speed * delta
	if position.x < -900.0:
		queue_free()
		return
	if move_amplitude > 0.0 and not is_zero_approx(speed):
		_move_time += delta * move_speed
		position.y = _base_y + sin(_move_time) * move_amplitude

func set_rock_textures(up_tex : Texture2D, down_tex : Texture2D) -> void:
	if up_tex != null:
		top_sprite.texture = up_tex
	if down_tex != null:
		bottom_sprite.texture = down_tex

func _set_speed(new_speed : float) -> void:
	speed = new_speed

func get_gap_center_y() -> float:
	return position.y + (top.position.y + bottom.position.y) * 0.5

func _on_point_scored(body: CharacterBody2D) -> void:
	if _scored:
		return
	_scored = true
	point_area.set_deferred(&"monitoring", false)
	var gap_center_y : float = global_position.y + (top.position.y + bottom.position.y) * 0.5
	var is_clean : bool = body != null and absf(body.global_position.y - gap_center_y) <= 14.0
	point_scored.emit(is_clean)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
