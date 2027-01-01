extends Node2D

class_name Level

@onready var background: Node2D = $Background
@onready var fore_ground: Node2D = $ForeGround
@onready var ground: StaticBody2D = $Ground
@onready var ground_prop_spawner: GroundPropSpawner = $GroundPropSpawner
@onready var player: Player = $Player
@onready var camera_2d: Camera2D = $Camera2D
@onready var biome_particles: CPUParticles2D = $Camera2D/BiomeParticles
@onready var cliff_spawner: CliffSpawner = $CliffSpawner
@onready var _cave_darkness: CanvasModulate = $CaveDarkness
@onready var ui : GameUI = $UI
@onready var game_manager : GM = GameManager
@onready var _parallax_bg : Parallax2D = background.get_child(0)
@onready var _parallax_fg : Parallax2D = fore_ground.get_child(0)
@onready var _parallax_g : Parallax2D = ground.get_child(0)
@onready var _bg_sprite : Sprite2D = _parallax_bg.get_child(0) as Sprite2D
@onready var _fg_sprite : Sprite2D = _parallax_fg.get_child(0) as Sprite2D
@onready var _g_sprite : Sprite2D = _parallax_g.get_child(0) as Sprite2D

const POPUP_FONT : FontFile = preload("res://Assets/Fonts/Kenney Pixel.ttf")
const PIXEL_ART_AA_MAT : ShaderMaterial = preload("res://Assets/Shaders/pixel_art_aa.tres")
const SHIELD_BUBBLE_MAT : ShaderMaterial = preload("res://Assets/Shaders/shield_bubble.tres")
const BIOME_CROSSFADE_SHADER : Shader = preload("res://Assets/Shaders/biome_crossfade.gdshader")

const BIOMES : Array[Dictionary] = [
	{
		"name": "DUSK CAVERN",
		"bg": preload("res://Assets/Background/Background.png"),
		"fg": preload("res://Assets/Background/Foreground.png"),
		"ground": preload("res://Assets/Ground/Terrain.png"),
		"up": preload("res://Assets/Rocks/Ostacolo_Up.png"),
		"down": preload("res://Assets/Rocks/Obstacle_Down.png"),
		"p_color": Color(0.75, 0.85, 0.95, 0.30),
		"p_gravity": Vector2(-12, 4),
	},
	{
		"name": "AMETHYST GROTTO",
		"bg": preload("res://Assets/Biomes/amethyst_grotto/Background.png"),
		"fg": preload("res://Assets/Biomes/amethyst_grotto/Foreground.png"),
		"ground": preload("res://Assets/Biomes/amethyst_grotto/Terrain.png"),
		"up": preload("res://Assets/Biomes/amethyst_grotto/Ostacolo_Up.png"),
		"down": preload("res://Assets/Biomes/amethyst_grotto/Obstacle_Down.png"),
		"p_color": Color(0.85, 0.65, 1.0, 0.45),
		"p_gravity": Vector2(-10, -4),
	},
	{
		"name": "BIOLUMINESCENT HOLLOW",
		"bg": preload("res://Assets/Biomes/biolum_hollow/Background.png"),
		"fg": preload("res://Assets/Biomes/biolum_hollow/Foreground.png"),
		"ground": preload("res://Assets/Biomes/biolum_hollow/Terrain.png"),
		"up": preload("res://Assets/Biomes/biolum_hollow/Ostacolo_Up.png"),
		"down": preload("res://Assets/Biomes/biolum_hollow/Obstacle_Down.png"),
		"p_color": Color(0.45, 0.96, 0.82, 0.48),
		"p_gravity": Vector2(-8, -14),
	},
	{
		"name": "CRIMSON ABYSS",
		"bg": preload("res://Assets/Biomes/crimson_abyss/Background.png"),
		"fg": preload("res://Assets/Biomes/crimson_abyss/Foreground.png"),
		"ground": preload("res://Assets/Biomes/crimson_abyss/Terrain.png"),
		"up": preload("res://Assets/Biomes/crimson_abyss/Ostacolo_Up.png"),
		"down": preload("res://Assets/Biomes/crimson_abyss/Obstacle_Down.png"),
		"p_color": Color(1.0, 0.56, 0.24, 0.55),
		"p_gravity": Vector2(-14, -22),
	},
	{
		"name": "FROZEN CAVERN",
		"bg": preload("res://Assets/Biomes/frozen_cavern/Background.png"),
		"fg": preload("res://Assets/Biomes/frozen_cavern/Foreground.png"),
		"ground": preload("res://Assets/Biomes/frozen_cavern/Terrain.png"),
		"up": preload("res://Assets/Biomes/frozen_cavern/Ostacolo_Up.png"),
		"down": preload("res://Assets/Biomes/frozen_cavern/Obstacle_Down.png"),
		"p_color": Color(0.92, 0.98, 1.0, 0.65),
		"p_gravity": Vector2(-18, 22),
	},
	{
		"name": "GOLDEN CATACOMBS",
		"bg": preload("res://Assets/Biomes/golden_catacombs/Background.png"),
		"fg": preload("res://Assets/Biomes/golden_catacombs/Foreground.png"),
		"ground": preload("res://Assets/Biomes/golden_catacombs/Terrain.png"),
		"up": preload("res://Assets/Biomes/golden_catacombs/Ostacolo_Up.png"),
		"down": preload("res://Assets/Biomes/golden_catacombs/Obstacle_Down.png"),
		"p_color": Color(1.0, 0.88, 0.48, 0.45),
		"p_gravity": Vector2(-10, 6),
	},
]

static var _shaders_warmed_up : bool = false

var _base_bg_scroll : float = -20.0
var _base_fg_scroll : float = -35.0
var _base_g_scroll : float = -120.0
var _light_tween : Tween
var _initial_best_score : int = 0
var _beat_best_this_run : bool = false
var _run_fireflies : int = 0
var _current_biome_tier : int = 0
var _clean_streak : int = 0
var _last_light_step : int = 0
var _layer_mats : Dictionary = {}
var _layer_tweens : Dictionary = {}

var _points : int = 0
var points : int:
	get:
		return _points
	set(value):
		_points = maxi(value, 0)
		game_manager.level_points = _points
		ui._display_points(_points)
		_update_scroll_speeds()
		if _points > 0:
			Audio.play_score(_points)
			game_manager.record_cliff_passed(_points)
		if not _beat_best_this_run and _points > _initial_best_score:
			_beat_best_this_run = true
			ui.in_game_ui.show_new_best()
		var light_step : int = floori(float(_points) / 10.0)
		if light_step > _last_light_step:
			_last_light_step = light_step
			Audio.play_milestone()
			if is_instance_valid(player):
				player.emit_sonar_pulse(true)
			var target_energy : float = minf(float(light_step) * 0.06, 0.62)
			var shade : float = 1.0 - target_energy
			if _light_tween != null and _light_tween.is_valid():
				_light_tween.kill()
			_light_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_light_tween.tween_property(_cave_darkness, "color", Color(shade, shade, shade, 1.0), 0.5)
			if is_instance_valid(player):
				player.bat_light.visible = true
				_light_tween.parallel().tween_property(player.bat_light, "energy", minf(target_energy * 1.15, 0.78), 0.5)
		elif _points > 0 and _points % 5 == 0 and is_instance_valid(player):
			player.emit_sonar_pulse(false)
		if _points > 0:
			_update_biome_tint(_points)

func _ready() -> void:
	_initial_best_score = game_manager.get_best_score()
	_base_bg_scroll = _parallax_bg.autoscroll.x
	_base_fg_scroll = _parallax_fg.autoscroll.x
	_base_g_scroll = _parallax_g.autoscroll.x
	for p : Parallax2D in [_parallax_bg, _parallax_fg, _parallax_g]:
		var mat : ShaderMaterial = ShaderMaterial.new()
		mat.shader = BIOME_CROSSFADE_SHADER
		_layer_mats[p] = mat
	_apply_biome_particles(BIOMES[0])
	_update_camera_zoom()
	get_viewport().size_changed.connect(_update_camera_zoom)
	if not _shaders_warmed_up:
		call_deferred(&"_warmup_shaders")

func _warmup_shaders() -> void:
	_shaders_warmed_up = true
	var warmup : Node2D = Node2D.new()
	warmup.position = Vector2.ZERO
	warmup.z_index = -10
	add_child(warmup)

	var img : Image = Image.create_empty(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	var tex : ImageTexture = ImageTexture.create_from_image(img)

	var mats : Array[Material] = []
	var bg_mat_val : Variant = _layer_mats.get(_parallax_bg)
	if bg_mat_val is ShaderMaterial:
		var bg_mat : ShaderMaterial = bg_mat_val
		var next_tex : Texture2D = _get_tex(BIOMES[1], "bg")
		if next_tex != null:
			bg_mat.set_shader_parameter(&"next_tex", next_tex)
		bg_mat.set_shader_parameter(&"mix_amount", 0.5)
		mats.append(bg_mat)
	mats.append(SHIELD_BUBBLE_MAT)
	mats.append(PIXEL_ART_AA_MAT)
	var add_mat : CanvasItemMaterial = CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mats.append(add_mat)

	for m : Material in mats:
		var sp : Sprite2D = Sprite2D.new()
		sp.texture = tex
		sp.material = m
		sp.modulate = Color(1.0, 1.0, 1.0, 0.01)
		warmup.add_child(sp)

	await get_tree().process_frame
	if not is_inside_tree():
		return

	if is_instance_valid(player) and _last_light_step == 0:
		player.bat_light.visible = true
		player.bat_light.energy = 0.001
	await get_tree().process_frame
	if not is_inside_tree():
		return

	if is_instance_valid(player) and _last_light_step == 0:
		player.bat_light.energy = 0.0
		player.bat_light.visible = false
	if bg_mat_val is ShaderMaterial:
		var bg_mat_reset : ShaderMaterial = bg_mat_val
		bg_mat_reset.set_shader_parameter(&"mix_amount", 0.0)
	if is_instance_valid(warmup):
		warmup.queue_free()

func _exit_tree() -> void:
	Engine.time_scale = 1.0

func _apply_biome_particles(b : Dictionary) -> void:
	if biome_particles == null:
		return
	var col_val : Variant = b.get("p_color", Color(0.75, 0.85, 0.95, 0.30))
	var grav_val : Variant = b.get("p_gravity", Vector2(-12, 4))
	if col_val is Color:
		biome_particles.color = col_val
	if grav_val is Vector2:
		biome_particles.gravity = grav_val

func _crossfade_layer(parallax : Parallax2D, base_sprite : Sprite2D, new_tex : Texture2D, duration : float) -> void:
	if parallax == null or base_sprite == null or new_tex == null or base_sprite.texture == new_tex:
		return
	var mat_val : Variant = _layer_mats.get(parallax)
	if not (mat_val is ShaderMaterial):
		base_sprite.texture = new_tex
		return
	var mat : ShaderMaterial = mat_val

	var prev_tw : Variant = _layer_tweens.get(parallax)
	if prev_tw is Tween:
		var tw : Tween = prev_tw
		if tw.is_valid():
			tw.kill()

	if base_sprite.material == mat:
		var prev_next : Variant = mat.get_shader_parameter(&"next_tex")
		if prev_next is Texture2D:
			var prev_next_tex : Texture2D = prev_next
			base_sprite.texture = prev_next_tex

	mat.set_shader_parameter(&"next_tex", new_tex)
	mat.set_shader_parameter(&"mix_amount", 0.0)
	base_sprite.material = mat

	var fade_tw : Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_layer_tweens[parallax] = fade_tw
	fade_tw.tween_property(mat, "shader_parameter/mix_amount", 1.0, duration)
	fade_tw.tween_callback(func() -> void:
		if is_instance_valid(base_sprite):
			base_sprite.texture = new_tex
			base_sprite.material = PIXEL_ART_AA_MAT
		mat.set_shader_parameter(&"mix_amount", 0.0)
	)

func _get_tex(d : Dictionary, key : String) -> Texture2D:
	var val : Variant = d.get(key)
	if val is Texture2D:
		return val
	return null

func _update_biome_tint(score : int) -> void:
	var tier : int = posmod(floori(float(score) / 20.0), BIOMES.size())
	if tier == _current_biome_tier:
		return
	_current_biome_tier = tier
	var b : Dictionary = BIOMES[tier]
	var biome_name : String = str(b.get("name", ""))
	if not biome_name.is_empty():
		ui.in_game_ui.show_toast(biome_name)
	_apply_biome_particles(b)
	var bg_tex : Texture2D = _get_tex(b, "bg")
	var fg_tex : Texture2D = _get_tex(b, "fg")
	var g_tex : Texture2D = _get_tex(b, "ground")
	var up_tex : Texture2D = _get_tex(b, "up")
	var down_tex : Texture2D = _get_tex(b, "down")

	_crossfade_layer(_parallax_bg, _bg_sprite, bg_tex, 3.5)
	_crossfade_layer(_parallax_fg, _fg_sprite, fg_tex, 3.5)
	_crossfade_layer(_parallax_g, _g_sprite, g_tex, 3.5)
	cliff_spawner.set_biome_textures(up_tex, down_tex, false)
	ground_prop_spawner.set_biome(tier)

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
	ground_prop_spawner.set_scroll_speed(_parallax_g.autoscroll.x)
	cliff_spawner.update_active_cliff_speeds()

func _on_game_started() -> void:
	_run_fireflies = 0
	_clean_streak = 0
	ui.in_game_ui.set_fireflies(0)
	game_manager.record_run_start()
	cliff_spawner.start_spawning_cliffs()
	var tween : Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(camera_2d, "offset:x", 15, 1.0)

func on_cliff_scored(is_clean : bool) -> void:
	points += 1
	if not is_clean:
		_clean_streak = 0
		return
	_clean_streak += 1
	if _clean_streak % 3 == 0:
		_on_firefly_collected()
		if is_instance_valid(player):
			player.emit_sonar_pulse(false)
			_spawn_world_popup("+1 FIREFLY!", player.global_position + Vector2(0, -20), Color(1.0, 0.88, 0.42, 1.0))
	elif is_instance_valid(player):
		_spawn_world_popup("CLEAN!", player.global_position + Vector2(0, -18), Color(0.97, 0.84, 0.59, 1.0))

func _spawn_world_popup(text : String, world_pos : Vector2, color : Color) -> void:
	var lbl : Label = Label.new()
	lbl.text = text
	lbl.add_theme_font_override(&"font", POPUP_FONT)
	lbl.add_theme_font_size_override(&"font_size", 16)
	lbl.add_theme_color_override(&"font_color", color)
	lbl.add_theme_constant_override(&"outline_size", 3)
	lbl.add_theme_color_override(&"font_outline_color", Color(0.12, 0.08, 0.14, 1.0))
	lbl.position = world_pos + Vector2(-24.0, -8.0)
	lbl.z_index = 5
	add_child(lbl)
	var tw : Tween = lbl.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "position:y", lbl.position.y - 18.0, 0.65)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.65)
	tw.chain().tween_callback(lbl.queue_free)

func _on_firefly_collected() -> void:
	_run_fireflies += 1
	Audio.play_collect()
	game_manager.record_firefly_collected()
	ui.in_game_ui.set_fireflies(_run_fireflies)
	if is_instance_valid(player):
		player.pulse_light()

func player_has_shield() -> bool:
	return is_instance_valid(player) and player.has_shield

func _on_shield_collected() -> void:
	Audio.play_record()
	if is_instance_valid(player):
		player.grant_shield()
		_spawn_world_popup("SHIELD!", player.global_position + Vector2(0, -20), Color(0.55, 0.96, 1.0, 1.0))

func _on_shield_shattered() -> void:
	_shake_camera(3.5)
	if is_instance_valid(player):
		_spawn_world_popup("SAVED!", player.global_position + Vector2(0, -20), Color(0.55, 0.96, 1.0, 1.0))

func get_run_fireflies() -> int:
	return _run_fireflies

func get_current_biome_name() -> String:
	if _current_biome_tier >= 0 and _current_biome_tier < BIOMES.size():
		return str(BIOMES[_current_biome_tier].get("name", "gameplay"))
	return "gameplay"

func _on_player_hit() -> void:
	_stop_moving_objects()
	_shake_camera()
	Audio.play_death()
	_trigger_hit_stop(0.045)

func _trigger_hit_stop(duration : float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _on_player_death() -> void:
	game_manager.record_run_end(_points)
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
	ground_prop_spawner.set_scroll_speed(0.0)
