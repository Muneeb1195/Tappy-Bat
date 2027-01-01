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

const SHIELD_MAT : ShaderMaterial = preload("res://Assets/Shaders/shield_bubble.tres")

static var _cached_shield_tex : ImageTexture = null
static var _cached_shield_mat : ShaderMaterial = null

var tween : Tween
var _pulse_tween : Tween
var _flap_scale_tween : Tween
var first_jump : bool = false
var _is_dying : bool = false
var _base_x : float = 0.0
var _base_y : float = 0.0
var has_shield : bool = false
var _invuln_timer : float = 0.0
var _shield_bubble : Sprite2D
var _applied_skin_id : String = "classic"
var debug_god_mode : bool = false
var debug_tiny_hitbox : bool = false

func _ready() -> void:
	_base_x = position.x
	_base_y = position.y
	_setup_shield_bubble()
	apply_skin(GameManager.get_skin_data())
	if not GameManager.skin_changed.is_connected(_on_skin_changed):
		GameManager.skin_changed.connect(_on_skin_changed)

func _setup_shield_bubble() -> void:
	if _cached_shield_tex == null:
		var img : Image = Image.create_empty(56, 56, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_cached_shield_tex = ImageTexture.create_from_image(img)
	if _cached_shield_mat == null:
		var mat : ShaderMaterial = SHIELD_MAT.duplicate() as ShaderMaterial
		mat.set_shader_parameter(&"pixel_steps", 40.0)
		mat.set_shader_parameter(&"inner_opacity", 0.14)
		mat.set_shader_parameter(&"rim_thickness", 0.12)
		_cached_shield_mat = mat
	_shield_bubble = Sprite2D.new()
	_shield_bubble.texture = _cached_shield_tex
	_shield_bubble.centered = true
	_shield_bubble.position = Vector2(-2.0, 0.0)
	_shield_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shield_bubble.material = _cached_shield_mat
	_shield_bubble.z_index = 1
	_shield_bubble.visible = false
	add_child(_shield_bubble)

func _process(_delta: float) -> void:
	_tap_animation()

func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey:
		var key_ev : InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo:
			_handle_debug_key(key_ev.keycode)
	var is_jump_tap : bool = event.is_action_pressed(&"Jump")
	if not is_jump_tap and event is InputEventScreenTouch:
		var touch_ev : InputEventScreenTouch = event as InputEventScreenTouch
		if touch_ev.pressed and touch_ev.index > 0:
			is_jump_tap = true
	if ui.get_input and state != States.DEATH and is_jump_tap:
		state = States.JUMP
		velocity.y = minf(velocity.y, 0.0)
		jump_timer.start()
		player_sprite.frame = 0
		player_sprite.play(&"Flying")
		if _flap_scale_tween != null and _flap_scale_tween.is_valid():
			_flap_scale_tween.kill()
		player_sprite.scale = Vector2(1.16, 0.86)
		_flap_scale_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_flap_scale_tween.tween_property(player_sprite, "scale", Vector2(0.94, 1.08), 0.06)
		_flap_scale_tween.tween_property(player_sprite, "scale", Vector2.ONE, 0.10)
		Audio.play_fly()
		flap_particles.restart()
		flap_particles.emitting = true
		Audio.vibrate(8, 0.18)

func _physics_process(delta: float) -> void:
	match state:
		States.JUMP:
			_jump(delta)
			if tween != null:
				tween.kill()
				tween = null
			if not first_jump:
				first_jump = true
				emit_sonar_pulse(false)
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
	if state != States.DEATH:
		velocity.x = 0.0
	move_and_slide()
	if state != States.DEATH:
		position.x = move_toward(position.x, _base_x, 260.0 * delta)
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		if position.y > 124.0:
			position.y = 124.0
			velocity.y = minf(velocity.y, -220.0)
		if _invuln_timer <= 0.0:
			_invuln_timer = 0.0
			player_sprite.modulate.a = 1.0
			set_collision_mask_value(1, true)
		else:
			player_sprite.modulate.a = 0.45 if fmod(_invuln_timer * 18.0, 2.0) < 1.0 else 1.0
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
			if debug_god_mode:
				velocity.x = 0.0
				if collision_info.get_normal().y < -0.3:
					velocity.y = -180.0
				return
			if _invuln_timer > 0.0:
				velocity.x = 0.0
				if collision_info.get_normal().y < -0.3:
					velocity.y = -220.0
				return
			if has_shield:
				has_shield = false
				if _shield_bubble != null:
					_shield_bubble.visible = false
				_invuln_timer = 0.85
				set_collision_mask_value(1, false)
				velocity.x = 0.0
				velocity.y = -220.0
				state = States.JUMP
				jump_timer.start()
				Audio.play_milestone()
				Audio.vibrate(45, 0.6)
				emit_sonar_pulse(true)
				if is_instance_valid(level):
					level._on_shield_shattered()
				return
			state = States.DEATH

func _jump(delta : float) -> void:
	if player_sprite.animation != &"Flying":
		player_sprite.play(&"Flying")
	rotation = rotate_toward(rotation, -(PI/4), 20 * delta)
	velocity.y = lerpf(velocity.y, jump_force, 1.0 - exp(-20.0 * delta))

func _fall_down(delta : float) -> void:
	if player_sprite.animation == &"Flying" and player_sprite.frame == 5:
		player_sprite.play(&"Idle")
	rotation = rotate_toward(rotation, (PI/3), 2 * delta)
	velocity.y = lerpf(velocity.y, gravity, 1.0 - exp(-1.5 * delta))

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
	Audio.vibrate(80, 0.8)
	if is_instance_valid(level):
		level._on_player_hit()
	var dis_tween : Tween = create_tween()
	dis_tween.tween_property(player_sprite, "modulate:a", 0.0, 0.3)
	dis_tween.parallel().tween_property(bat_light, "energy", 0.0, 0.3)
	await dis_tween.finished
	if is_instance_valid(level):
		level._on_player_death()
	queue_free()

func _on_skin_changed(_skin_id : String) -> void:
	apply_skin(GameManager.get_skin_data())

func apply_skin(skin_data : Dictionary) -> void:
	player_sprite.modulate = Color.WHITE
	var skin_id : String = str(skin_data.get("id", "classic"))
	if skin_id != _applied_skin_id and player_sprite.sprite_frames != null:
		var bat_path : String = str(skin_data.get("bat_tex", "res://Assets/Player/Bat.png"))
		var fly_path : String = str(skin_data.get("fly_tex", "res://Assets/Player/Fly.png"))
		var death_path : String = str(skin_data.get("death_tex", "res://Assets/Player/Death.png"))

		var bat_res : Resource = load(bat_path)
		var fly_res : Resource = load(fly_path)
		var death_res : Resource = load(death_path)

		var frames : SpriteFrames = player_sprite.sprite_frames.duplicate(true) as SpriteFrames
		if bat_res is Texture2D:
			frames.set_frame(&"Idle", 0, bat_res as Texture2D)
		if fly_res is Texture2D:
			var fly_tex : Texture2D = fly_res as Texture2D
			for i : int in range(frames.get_frame_count(&"Flying")):
				var frame_tex : Texture2D = frames.get_frame_texture(&"Flying", i)
				if frame_tex is AtlasTexture:
					(frame_tex as AtlasTexture).atlas = fly_tex
		if death_res is Texture2D:
			var death_tex : Texture2D = death_res as Texture2D
			for i : int in range(frames.get_frame_count(&"Death")):
				var frame_tex : Texture2D = frames.get_frame_texture(&"Death", i)
				if frame_tex is AtlasTexture:
					(frame_tex as AtlasTexture).atlas = death_tex
		var prev_anim : StringName = player_sprite.animation
		var prev_playing : bool = player_sprite.is_playing()
		player_sprite.sprite_frames = frames
		player_sprite.animation = prev_anim
		if prev_playing:
			player_sprite.play()
		_applied_skin_id = skin_id

	var light_val : Variant = skin_data.get("light", Color(1.0, 0.9, 0.75, 1.0))
	var flap_val : Variant = skin_data.get("flap", Color(0.95, 0.88, 0.75, 0.75))
	var death_val : Variant = skin_data.get("death", Color(0.862745, 0.313726, 0.435294, 1.0))
	if light_val is Color:
		bat_light.color = light_val
	if flap_val is Color:
		flap_particles.color = flap_val
	if death_val is Color:
		death_particles.color = death_val

func grant_shield() -> void:
	has_shield = true
	if _shield_bubble != null:
		_shield_bubble.visible = true
	pulse_light()

func emit_sonar_pulse(strong : bool = false) -> void:
	if not is_instance_valid(level):
		return
	var ring : Line2D = Line2D.new()
	ring.closed = true
	ring.width = 1.6
	ring.default_color = Color(bat_light.color.r, bat_light.color.g, bat_light.color.b, 0.55 if strong else 0.38)
	for i : int in range(24):
		var ang : float = (float(i) / 24.0) * TAU
		ring.add_point(Vector2(cos(ang), sin(ang)) * 12.0)
	ring.position = global_position
	ring.scale = Vector2(0.4, 0.4)
	level.add_child(ring)
	var target_scale : Vector2 = Vector2(5.2, 5.2) if strong else Vector2(3.6, 3.6)
	var tw : Tween = ring.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "scale", target_scale, 0.60)
	tw.tween_property(ring, "modulate:a", 0.0, 0.60)
	tw.chain().tween_callback(ring.queue_free)

func apply_unpause_grace() -> void:
	if state == States.FALL and velocity.y > 0.0:
		velocity.y = minf(velocity.y, 40.0)

func _handle_debug_key(keycode : Key) -> void:
	match keycode:
		KEY_F1:
			debug_god_mode = not debug_god_mode
			ui.in_game_ui.show_toast("DEBUG: GOD MODE ON" if debug_god_mode else "DEBUG: GOD MODE OFF")
		KEY_F2:
			debug_tiny_hitbox = not debug_tiny_hitbox
			if collision_shape_2d.shape is CircleShape2D:
				(collision_shape_2d.shape as CircleShape2D).radius = 4.0 if debug_tiny_hitbox else 11.0
			ui.in_game_ui.show_toast("DEBUG: TINY HITBOX ON" if debug_tiny_hitbox else "DEBUG: TINY HITBOX OFF")
		KEY_F3:
			if is_instance_valid(level):
				level.points += 10
		KEY_F4:
			GameManager.fireflies += 50
			GameManager.fireflies_changed.emit(GameManager.fireflies)
			ui.in_game_ui.show_toast("DEBUG: +50 FIREFLIES")
		KEY_F5:
			grant_shield()
			ui.in_game_ui.show_toast("DEBUG: SHIELD GRANTED")
		KEY_F6:
			Ads.debug_simulate_interstitial()
		KEY_F7:
			Ads.debug_simulate_rewarded()
			var earned : bool = await Ads.rewarded_closed
			if earned:
				GameManager.fireflies += 10
				GameManager.fireflies_changed.emit(GameManager.fireflies)
				ui.in_game_ui.show_toast("DEBUG AD: +10 FIREFLIES!")
			else:
				ui.in_game_ui.show_toast("DEBUG AD: SKIPPED")
		KEY_F12:
			_capture_debug_screenshot()

func _capture_debug_screenshot() -> void:
	await RenderingServer.frame_post_draw
	var img : Image = get_viewport().get_texture().get_image()
	if img == null:
		ui.in_game_ui.show_toast("SCREENSHOT FAILED")
		return
	var biome_slug : String = "gameplay"
	if is_instance_valid(level):
		biome_slug = level.get_current_biome_name().to_lower().replace(" ", "_")
	var stamp : String = Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace("T", "_")
	var file_name : String = "shot_%s_%s.png" % [biome_slug, stamp]
	var dir_path : String = ProjectSettings.globalize_path("res://store/play-store/screenshots") if OS.has_feature("editor") else ProjectSettings.globalize_path("user://screenshots")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var full_path : String = dir_path.path_join(file_name)
	var err : Error = img.save_png(full_path)
	if err == OK:
		print("Saved debug screenshot: %s" % full_path)
		ui.in_game_ui.show_toast("SAVED SCREENSHOT!")
	else:
		ui.in_game_ui.show_toast("SCREENSHOT FAILED")

func pulse_light() -> void:
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_property(bat_light, "texture_scale", 2.05, 0.16)
	_pulse_tween.tween_property(bat_light, "texture_scale", 1.65, 0.35)

func _float_up_down() -> void:
	tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", _base_y - 5.0, 0.45)
	tween.tween_property(self, "position:y", _base_y + 5.0, 0.45)


func _on_jump_timer_timeout() -> void:
	if state == States.JUMP:
		state = States.FALL
