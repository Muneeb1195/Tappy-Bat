extends Node2D

class_name GroundPropSpawner

const PROP_ATLAS : Texture2D = preload("res://Assets/Biomes/biome_props.png")
const PIXEL_ART_AA_MAT : ShaderMaterial = preload("res://Assets/Shaders/pixel_art_aa.tres")
const CELL_SIZE : float = 24.0
const BIOME_COUNT : int = 6
const COLS_PER_BIOME : int = 8
const SURFACE_COLS : int = 4

const BIOME_GLOW_COLORS : Array[Color] = [
	Color(0.0, 0.0, 0.0, 0.0),      # 0: Dusk Cavern
	Color(0.76, 0.42, 1.0, 1.0),    # 1: Amethyst Grotto
	Color(0.28, 0.96, 0.80, 1.0),   # 2: Bioluminescent Hollow
	Color(1.0, 0.44, 0.16, 1.0),    # 3: Crimson Abyss
	Color(0.55, 0.90, 1.0, 1.0),    # 4: Frozen Cavern
	Color(1.0, 0.82, 0.34, 1.0),    # 5: Golden Catacombs
]

static var _cached_glow_tex : ImageTexture = null
static var _cached_glow_mat : CanvasItemMaterial = null

@onready var level : Level = get_parent() as Level

var scroll_speed : float = -120.0
var _biome_tier : int = 0
var _next_surface_dist : float = 48.0
var _next_bedrock_dist : float = 64.0
var _surface_bag : Array[int] = []
var _bedrock_bag : Array[int] = []
var _last_surface_col : int = -1
var _last_bedrock_col : int = -1
var _bedrock_band_idx : int = 0
var _atlas_cache : Array[AtlasTexture] = []

var _prop_sprites : Array[Sprite2D] = []
var _prop_glows : Array[Sprite2D] = []
var _prop_base_alpha : Array[float] = []
var _prop_glow_base_alpha : Array[float] = []
var _prop_phase : Array[float] = []
var _prop_shimmer_amp : Array[float] = []
var _anim_time : float = 0.0

static func _ensure_glow_resources() -> void:
	if _cached_glow_tex == null:
		var img : Image = Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
		var center : Vector2 = Vector2(11.5, 11.5)
		for y : int in range(24):
			for x : int in range(24):
				var dist : float = center.distance_to(Vector2(float(x), float(y)))
				var t : float = clampf(1.0 - dist / 11.5, 0.0, 1.0)
				var a : float = t * t
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_cached_glow_tex = ImageTexture.create_from_image(img)
	if _cached_glow_mat == null:
		var mat : CanvasItemMaterial = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_cached_glow_mat = mat

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_ensure_glow_resources()
	for row : int in range(BIOME_COUNT):
		for col : int in range(COLS_PER_BIOME):
			var at : AtlasTexture = AtlasTexture.new()
			at.atlas = PROP_ATLAS
			at.region = Rect2(float(col) * CELL_SIZE, float(row) * CELL_SIZE, CELL_SIZE, CELL_SIZE)
			_atlas_cache.append(at)
	call_deferred(&"_prepopulate")

func set_biome(tier : int) -> void:
	var new_tier : int = posmod(tier, BIOME_COUNT)
	if new_tier != _biome_tier:
		_biome_tier = new_tier
		_surface_bag.clear()
		_bedrock_bag.clear()
		_last_surface_col = -1
		_last_bedrock_col = -1

func set_scroll_speed(new_speed : float) -> void:
	scroll_speed = new_speed

func _process(delta : float) -> void:
	_anim_time += delta
	var cam_x : float = _get_camera_center_x()
	var half_w : float = _get_half_world_width()
	var moving : bool = not is_zero_approx(scroll_speed)
	var dx : float = scroll_speed * delta if moving else 0.0
	var cull_x : float = cam_x - half_w - 64.0
	for i : int in range(_prop_sprites.size() - 1, -1, -1):
		var sp : Sprite2D = _prop_sprites[i]
		if not is_instance_valid(sp):
			_remove_prop_at(i)
			continue
		if moving:
			sp.position.x += dx
			if sp.position.x < cull_x:
				sp.queue_free()
				_remove_prop_at(i)
				continue
		var amp : float = _prop_shimmer_amp[i]
		if amp > 0.0:
			var wave : float = sin(_anim_time * 2.4 + _prop_phase[i])
			sp.modulate.a = clampf(_prop_base_alpha[i] + wave * amp, 0.45, 1.0)
			var glow : Sprite2D = _prop_glows[i]
			if glow != null and is_instance_valid(glow):
				glow.modulate.a = clampf(_prop_glow_base_alpha[i] + wave * 0.06, 0.04, 0.36)

	if moving:
		var step : float = absf(dx)
		_next_surface_dist -= step
		if _next_surface_dist <= 0.0:
			_spawn_surface_prop(cam_x + half_w + 36.0)
			_next_surface_dist = randf_range(48.0, 124.0)

		_next_bedrock_dist -= step
		if _next_bedrock_dist <= 0.0:
			_spawn_bedrock_prop(cam_x + half_w + 36.0)
			_next_bedrock_dist = randf_range(50.0, 122.0)

func _remove_prop_at(i : int) -> void:
	_prop_sprites.remove_at(i)
	_prop_glows.remove_at(i)
	_prop_base_alpha.remove_at(i)
	_prop_glow_base_alpha.remove_at(i)
	_prop_phase.remove_at(i)
	_prop_shimmer_amp.remove_at(i)

func _pop_from_bag(bag : Array[int], min_col : int, max_col : int, last_col : int) -> int:
	if bag.is_empty():
		for c : int in range(min_col, max_col + 1):
			bag.append(c)
		bag.shuffle()
		if bag.size() > 1 and bag[bag.size() - 1] == last_col:
			var tmp : int = bag[0]
			bag[0] = bag[bag.size() - 1]
			bag[bag.size() - 1] = tmp
	return bag.pop_back()

func _prepopulate() -> void:
	var cam_x : float = _get_camera_center_x()
	var half_w : float = _get_half_world_width()
	var start_x : float = cam_x - half_w - 24.0
	var end_x : float = cam_x + half_w + 48.0

	var sx : float = start_x + randf_range(0.0, 42.0)
	while sx < end_x:
		_spawn_surface_prop(sx)
		sx += randf_range(48.0, 124.0)
	_next_surface_dist = randf_range(40.0, 100.0)

	var bx : float = start_x + randf_range(0.0, 48.0)
	while bx < end_x:
		_spawn_bedrock_prop(bx)
		bx += randf_range(50.0, 122.0)
	_next_bedrock_dist = randf_range(42.0, 108.0)

func _spawn_surface_prop(x_pos : float) -> void:
	var col : int = _pop_from_bag(_surface_bag, 0, SURFACE_COLS - 1, _last_surface_col)
	_last_surface_col = col
	var shimmer : float = 0.06 if _biome_tier > 0 else 0.0
	var glow_alpha : float = 0.22 if _biome_tier > 0 else 0.0
	_create_prop(col, x_pos, randf_range(139.0, 142.0), 1.0, shimmer, glow_alpha)

func _spawn_bedrock_prop(x_pos : float) -> void:
	var col : int = _pop_from_bag(_bedrock_bag, SURFACE_COLS, COLS_PER_BIOME - 1, _last_bedrock_col)
	_last_bedrock_col = col
	var y_pos : float
	if col == SURFACE_COLS:
		# Upper overhang props (hanging roots, ice fringes, lava drips, upper cracks)
		y_pos = randf_range(165.0, 175.0)
	else:
		match _bedrock_band_idx:
			0:
				y_pos = randf_range(166.0, 178.0)
			1:
				y_pos = randf_range(180.0, 206.0)
			_:
				y_pos = randf_range(208.0, 230.0)
		_bedrock_band_idx = (_bedrock_band_idx + 1) % 3
	var alpha : float = randf_range(0.58, 0.78) if y_pos >= 210.0 else randf_range(0.80, 0.98)
	var shimmer : float = 0.08 if _biome_tier > 0 else 0.0
	var glow_alpha : float = 0.0
	if _biome_tier > 0:
		glow_alpha = 0.12 if y_pos >= 210.0 else 0.18
	_create_prop(col, x_pos, y_pos, alpha, shimmer, glow_alpha)

func _create_prop(col : int, x_pos : float, y_pos : float, alpha : float, shimmer_amp : float, glow_alpha : float = 0.0) -> void:
	var idx : int = _biome_tier * COLS_PER_BIOME + col
	if idx < 0 or idx >= _atlas_cache.size():
		return
	var sp : Sprite2D = Sprite2D.new()
	sp.texture = _atlas_cache[idx]
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sp.material = PIXEL_ART_AA_MAT
	sp.flip_h = randi_range(0, 1) == 1
	sp.modulate.a = alpha
	sp.position = Vector2(x_pos, y_pos)
	var glow : Sprite2D = null
	if glow_alpha > 0.0 and _biome_tier > 0 and _biome_tier < BIOME_GLOW_COLORS.size() and _cached_glow_tex != null:
		glow = Sprite2D.new()
		glow.texture = _cached_glow_tex
		glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		glow.material = _cached_glow_mat
		glow.show_behind_parent = true
		glow.scale = Vector2(1.35, 1.35)
		var c : Color = BIOME_GLOW_COLORS[_biome_tier]
		glow.modulate = Color(c.r, c.g, c.b, glow_alpha)
		sp.add_child(glow)
	add_child(sp)
	_prop_sprites.append(sp)
	_prop_glows.append(glow)
	_prop_base_alpha.append(alpha)
	_prop_glow_base_alpha.append(glow_alpha)
	_prop_phase.append(randf_range(0.0, TAU))
	_prop_shimmer_amp.append(shimmer_amp)

func _get_camera_center_x() -> float:
	if is_instance_valid(level) and is_instance_valid(level.camera_2d):
		return level.camera_2d.position.x + level.camera_2d.offset.x
	return 0.0

func _get_half_world_width() -> float:
	if is_instance_valid(level) and is_instance_valid(level.camera_2d) and level.camera_2d.zoom.x > 0.0:
		return maxf((get_viewport_rect().size.x / level.camera_2d.zoom.x) * 0.5, 220.0)
	return 220.0
