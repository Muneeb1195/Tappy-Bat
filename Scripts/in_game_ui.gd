extends Control

class_name InGameUI

@onready var pause: TextureButton = $VBox/Pause
@onready var fireflies_label: Label = $VBox/FirefliesLabel
@onready var points: Label = $VBox/Points
@onready var new_best_label: Label = $NewBestLabel

var _new_best_tween: Tween
var _toast_queue : Array[String] = []
var _is_showing_toast : bool = false

func _ready() -> void:
	if not GameManager.mission_completed.is_connected(_on_mission_completed):
		GameManager.mission_completed.connect(_on_mission_completed)
	if not GameManager.badge_unlocked.is_connected(_on_badge_unlocked):
		GameManager.badge_unlocked.connect(_on_badge_unlocked)

func set_fireflies(count : int) -> void:
	fireflies_label.text = "Fireflies: %d" % count

func show_new_best() -> void:
	Audio.play_record()
	show_toast("NEW BEST!")

func _on_mission_completed(title : String, reward : int) -> void:
	Audio.play_record()
	show_toast("%s +%d!" % [title, reward])

func _on_badge_unlocked(title : String) -> void:
	show_toast("BADGE: %s!" % title)

func show_toast(message : String) -> void:
	if message.is_empty():
		return
	if _toast_queue.has(message):
		return
	_toast_queue.append(message)
	if not _is_showing_toast:
		_play_next_toast()

func _play_next_toast() -> void:
	if _toast_queue.is_empty():
		_is_showing_toast = false
		new_best_label.hide()
		return
	_is_showing_toast = true
	var message : String = _toast_queue.pop_front()
	if _new_best_tween != null and _new_best_tween.is_valid():
		_new_best_tween.kill()
	new_best_label.text = message
	new_best_label.show()
	new_best_label.pivot_offset = new_best_label.size * 0.5
	new_best_label.modulate.a = 0.0
	new_best_label.scale = Vector2(0.75, 0.75)
	var hold_sec : float = 2.6 if message.length() > 16 else 2.2
	_new_best_tween = create_tween()
	_new_best_tween.tween_property(new_best_label, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_new_best_tween.parallel().tween_property(new_best_label, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_new_best_tween.tween_interval(hold_sec)
	_new_best_tween.tween_property(new_best_label, "modulate:a", 0.0, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_new_best_tween.tween_interval(0.25)
	_new_best_tween.tween_callback(_play_next_toast)
