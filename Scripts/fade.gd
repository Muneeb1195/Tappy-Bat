extends CanvasLayer

class_name Fade

@onready var color_rect: ColorRect = $ColorRect

var _fade_tween : Tween

func _ready() -> void:
	color_rect.color.a = 0.0

func _reset_fade_tween() -> Tween:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return _fade_tween

func _black() -> void:
	var tween : Tween = _reset_fade_tween()
	tween.tween_property(color_rect, "color:a", 0.9, 0.25).from_current()

func _normal() -> void:
	var tween : Tween = _reset_fade_tween()
	tween.tween_property(color_rect, "color:a", 0.0, 0.25).from_current()

func _reload_level() -> void:
	var tween : Tween = _reset_fade_tween()
	tween.tween_property(color_rect, "color:a", 1.0, 0.25).from_current()
	tween.tween_callback(get_tree().change_scene_to_file.bind("res://Scenes/Level/level.tscn"))
	tween.tween_property(color_rect, "color:a", 0.0, 0.25).from_current()
	

func _pause_game() -> void:
	get_tree().paused = true
	_black()

func _unpause_game() -> void:
	get_tree().paused = false
	_normal()

func _quit_game() -> void:
	get_tree().quit()
