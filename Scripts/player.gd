extends CharacterBody2D

class_name Player

@export_group("Movement")
@export_range(100.0, 2000.0, 10.0) var gravity : float = 900.0
@export_range(-1000.0, -50.0, 10.0) var jump_force : float = -300.0

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var tap_animation: Node2D = $TapAnimation
@onready var state : States = States.IDLE
@onready var player_sprite: AnimatedSprite2D = $PlayerSprite
@onready var jump_timer: Timer = $JumpTimer
@onready var level : Level = get_tree().get_first_node_in_group("Level")
@onready var ui : GameUI = get_tree().get_first_node_in_group("UI")
@onready var bat_light : PointLight2D = $BatLight
@onready var flap_particles : CPUParticles2D = $FlapParticles
@onready var death_particles : CPUParticles2D = $DeathParticles

enum States {IDLE,JUMP,FALL,DEATH}

var tween : Tween
var first_jump : bool = false
var _is_dying : bool = false
var _base_y : float = 0.0

func _ready() -> void:
	_base_y = position.y

func _process(_delta: float) -> void:
	_tap_animation()

func _unhandled_input(event: InputEvent) -> void:
	if ui.get_input and state != States.DEATH and event.is_action_pressed(&"Jump"):
		state = States.JUMP
		Audio.play_fly()
		flap_particles.restart()
		flap_particles.emitting = true
		Input.vibrate_handheld(15, 0.3)

func _physics_process(delta: float) -> void:
	match state:
		States.JUMP:
			_jump(delta)
			if tween != null:
				tween.kill()
				tween = null
			if not first_jump:
				first_jump = true
				level._on_game_started()
		States.FALL:
			_fall_down(delta)
		States.IDLE:
			if tween == null:
				_float_up_down()
		States.DEATH:
			_death(delta)
		_:
			push_warning("Unknown player state: %s" % state)
	move_and_slide()
	if state != States.DEATH:
		_check_collision()

func _tap_animation() -> void:
	if not first_jump and ui.get_input and not tap_animation.visible:
		tap_animation.show()
	elif first_jump and tap_animation.visible:
		tap_animation.hide()

func _check_collision() -> void:
	var collision_info : KinematicCollision2D = get_last_slide_collision()
	if collision_info:
		var collider : Object = collision_info.get_collider()
		if collider is CollisionObject2D and ((collider as CollisionObject2D).collision_layer & 1) != 0 and state != States.DEATH:
			state = States.DEATH

func _jump(delta : float) -> void:
	player_sprite.play("Flying")
	rotation = rotate_toward(rotation, -(PI/4), 20 * delta)
	velocity.y = lerp(velocity.y, jump_force, 20 * delta)
	if not jump_timer.time_left and state != States.DEATH:
		jump_timer.start()

func _fall_down(delta : float) -> void:
	if player_sprite.animation == "Flying" and player_sprite.frame == 3:
		player_sprite.play("Idle")
	rotation = rotate_toward(rotation, (PI/3), 2 * delta)
	velocity.y = lerp(velocity.y, gravity, delta)

func _death(delta : float) -> void:
	velocity = Vector2(-0.25, 1.0) * 100.0
	rotation = rotate_toward(rotation, PI / 4.0, delta)
	if not _is_dying:
		_is_dying = true
		_start_death()

func _start_death() -> void:
	player_sprite.play(&"Death")
	collision_shape_2d.set_deferred(&"disabled", true)
	death_particles.restart()
	death_particles.emitting = true
	Input.vibrate_handheld(80, 0.8)
	var dis_tween : Tween = create_tween()
	dis_tween.tween_property(player_sprite, "modulate:a", 0.0, 0.3)
	dis_tween.parallel().tween_property(bat_light, "energy", 0.0, 0.3)
	await dis_tween.finished
	if is_instance_valid(level):
		level._on_player_death()
	queue_free()

func _float_up_down() -> void:
	tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", _base_y - 5.0, 0.45)
	tween.tween_property(self, "position:y", _base_y + 5.0, 0.45)


func _on_jump_timer_timeout() -> void:
	if state == States.JUMP:
		state = States.FALL
