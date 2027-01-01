extends CanvasLayer

class_name Fade

@onready var color_rect: ColorRect = $ColorRect

var _fade_tween : Tween
var _is_reloading : bool = false

func _ready() -> void:
	color_rect.color.a = 0.0
	color_rect.visible = false

func _reset_fade_tween() -> Tween:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return _fade_tween

func _dim() -> void:
	color_rect.visible = true
	var tween : Tween = _reset_fade_tween()
	tween.tween_property(color_rect, "color:a", 0.55, 0.25).from_current()

func _black() -> void:
	color_rect.visible = true
	var tween : Tween = _reset_fade_tween()
	tween.tween_property(color_rect, "color:a", 0.9, 0.25).from_current()

func _normal() -> void:
	if not color_rect.visible and color_rect.color.a <= 0.001:
		return
	var tween : Tween = _reset_fade_tween()
	tween.tween_property(color_rect, "color:a", 0.0, 0.25).from_current()
	tween.tween_callback(color_rect.hide)

func _reload_level() -> void:
	if _is_reloading:
		return
	_is_reloading = true
	color_rect.visible = true
	var tween : Tween = _reset_fade_tween()
	tween.tween_property(color_rect, "color:a", 1.0, 0.15).from_current()
	tween.tween_callback(_finish_reload)
	tween.tween_property(color_rect, "color:a", 0.0, 0.15).from_current()
	tween.tween_callback(color_rect.hide)

func _finish_reload() -> void:
	_is_reloading = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/Level/level.tscn")

func _pause_game() -> void:
	get_tree().paused = true
	_black()

func _unpause_game() -> void:
	get_tree().paused = false
	_normal()

func _quit_game() -> void:
	get_tree().quit()
