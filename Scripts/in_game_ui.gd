extends Control

class_name InGameUI

@onready var top_shadow : TextureRect = %TopShadow
@onready var pause : TextureButton = %Pause
@onready var firefly_box : HBoxContainer = %FireflyBox
@onready var fireflies_label : Label = %FirefliesLabel
@onready var points : Label = %Points
@onready var new_best_label : Label = $NewBestLabel
@onready var fps_label : Label = %FpsLabel

var _new_best_tween : Tween
var _toast_queue : Array[String] = []
var _is_showing_toast : bool = false

func _ready() -> void:
	if not GameManager.mission_completed.is_connected(_on_mission_completed):
		GameManager.mission_completed.connect(_on_mission_completed)
	if not GameManager.badge_unlocked.is_connected(_on_badge_unlocked):
		GameManager.badge_unlocked.connect(_on_badge_unlocked)
	if not Audio.graphics_settings_changed.is_connected(_refresh_fps_visibility):
		Audio.graphics_settings_changed.connect(_refresh_fps_visibility)
	_refresh_fps_visibility()

func _refresh_fps_visibility() -> void:
	fps_label.visible = Audio.show_fps_counter

func _process(_delta : float) -> void:
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()

func apply_hud_layout(
	row_top : int,
	row_h : int,
	pause_left : int,
	pause_w : int,
	ff_center_x : int,
	ff_w : int,
	points_right_pad : int,
	points_w : int,
	shadow_h : int,
	extra_x : int
) -> void:
	top_shadow.offset_left = float(-extra_x)
	top_shadow.offset_right = float(extra_x)
	top_shadow.offset_top = 0.0
	top_shadow.offset_bottom = float(shadow_h)

	var pause_h : int = pause_w
	var pause_top : int = row_top + roundi(float(row_h - pause_h) * 0.5)
	pause.custom_minimum_size = Vector2(float(pause_w), float(pause_h))
	pause.offset_left = float(pause_left)
	pause.offset_right = float(pause_left + pause_w)
	pause.offset_top = float(pause_top)
	pause.offset_bottom = float(pause_top + pause_h)

	var half_ff : int = roundi(float(ff_w) * 0.5)
	firefly_box.offset_left = float(ff_center_x - half_ff)
	firefly_box.offset_right = float(ff_center_x + half_ff)
	firefly_box.offset_top = float(row_top)
	firefly_box.offset_bottom = float(row_top + row_h)

	points.offset_right = float(-points_right_pad)
	points.offset_left = float(-points_right_pad - points_w)
	points.offset_top = float(row_top - 3)
	points.offset_bottom = float(row_top + row_h - 3)

	new_best_label.offset_top = float(shadow_h + 8)
	new_best_label.offset_bottom = float(shadow_h + 48)

	fps_label.offset_left = float(pause_left)
	fps_label.offset_right = float(pause_left + 130)

func set_fireflies(count : int) -> void:
	fireflies_label.text = "%d" % count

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
