extends Control

class_name InGameUI

@onready var pause: TextureButton = $VBox/Pause
@onready var points: Label = $VBox/Points
@onready var new_best_label: Label = $NewBestLabel

var _new_best_tween: Tween

func show_new_best() -> void:
	Audio.score_submit.play()
	if _new_best_tween != null and _new_best_tween.is_valid():
		_new_best_tween.kill()
	new_best_label.show()
	new_best_label.pivot_offset = new_best_label.size * 0.5
	new_best_label.modulate.a = 0.0
	new_best_label.scale = Vector2(0.7, 0.7)
	_new_best_tween = create_tween()
	_new_best_tween.set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_new_best_tween.tween_property(new_best_label, "scale", Vector2.ONE, 0.25)
	_new_best_tween.tween_property(new_best_label, "modulate:a", 1.0, 0.2)
	_new_best_tween.chain().tween_interval(1.1)
	_new_best_tween.tween_property(new_best_label, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_new_best_tween.tween_callback(new_best_label.hide)
