extends Area2D

class_name ShieldOrb

signal collected

@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: Sprite2D = $Glow
@onready var burst: CPUParticles2D = $CollectBurst

var speed : float = 0.0
var _base_y : float = 0.0
var _bob_time : float = 0.0
var _collected : bool = false

func _ready() -> void:
	_base_y = position.y
	_bob_time = randf_range(0.0, TAU)

func configure(new_speed : float) -> void:
	speed = new_speed

func _set_speed(new_speed : float) -> void:
	speed = new_speed

func _physics_process(delta : float) -> void:
	position.x += speed * delta
	if position.x < -900.0:
		queue_free()
		return
	if not _collected and not is_zero_approx(speed):
		_bob_time += delta * 3.0
		position.y = _base_y + sin(_bob_time) * 6.0
		var pulse : float = 1.0 + sin(_bob_time * 1.6) * 0.12
		sprite.scale = Vector2(pulse, pulse)

func _on_body_entered(_body : Node2D) -> void:
	if _collected:
		return
	_collected = true
	set_deferred(&"monitoring", false)
	collected.emit()
	burst.restart()
	burst.emitting = true
	var tween : Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "scale", Vector2(1.6, 1.6), 0.16)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.18)
	tween.tween_property(glow, "modulate:a", 0.0, 0.22)
	tween.chain().tween_interval(0.12)
	tween.tween_callback(queue_free)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
