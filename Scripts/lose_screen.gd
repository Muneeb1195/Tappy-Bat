extends Control

class_name LoseScreen

@onready var current_score: Label = %CurrentScore
@onready var rank_label: Label = %RankLabel
@onready var run_rewards_label: Label = %RunRewardsLabel
@onready var name_row: VBoxContainer = $TextureRect/MarginContainer/VBoxContainer/NameRow
@onready var player_name: LineEdit = %PlayerName
@onready var submit_button: TextureButton = %SubmitButton
@onready var exit_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton
@onready var home_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/MainMenu
@onready var restart: TextureButton = $TextureRect/MarginContainer/HBoxContainer/Restart
@onready var dialog_box : TextureRect = $TextureRect
@onready var game_manager : GM = GameManager

var _submitted : bool = false
var _base_offset_top : float = 0.0
var _base_offset_bottom : float = 0.0
var _current_kb_shift : float = 0.0

func _ready() -> void:
	_base_offset_top = dialog_box.offset_top
	_base_offset_bottom = dialog_box.offset_bottom

func prepare_for_score(score : int, run_fireflies : int = 0) -> void:
	_submitted = false
	player_name.editable = true
	player_name.text = ""
	player_name.placeholder_text = "Enter Name..."
	player_name.modulate = Color.WHITE
	submit_button.disabled = false

	var prev_best : int = game_manager.get_best_score()
	var best_score : int = maxi(prev_best, score)
	current_score.text = "Score: %02d  Best: %02d" % [score, best_score]
	var rewards_text : String = "Fireflies: +%d  |  Missions: %d/3" % [run_fireflies, game_manager.get_completed_mission_count()]
	var nudge : String = ""
	if score > 0 and prev_best > score and (prev_best - score) <= 5:
		nudge = "Only %d away from your Best!" % (prev_best - score)
	elif game_manager.get_completed_mission_count() < game_manager.daily_missions.size():
		nudge = game_manager.get_closest_mission_nudge()
	if not nudge.is_empty():
		rewards_text += "\n" + nudge
	run_rewards_label.text = rewards_text

	if score >= 100:
		rank_label.text = "RANK: MASTER"
		rank_label.modulate = Color(0.95, 0.45, 0.85, 1.0)
		rank_label.show()
	elif score >= 50:
		rank_label.text = "RANK: GOLD"
		rank_label.modulate = Color(1.0, 0.82, 0.4, 1.0)
		rank_label.show()
	elif score >= 25:
		rank_label.text = "RANK: SILVER"
		rank_label.modulate = Color(0.85, 0.87, 0.91, 1.0)
		rank_label.show()
	elif score >= 10:
		rank_label.text = "RANK: BRONZE"
		rank_label.modulate = Color(0.88, 0.56, 0.35, 1.0)
		rank_label.show()
	else:
		rank_label.hide()

	name_row.visible = game_manager.qualifies_for_high_score(score)

func _process(delta: float) -> void:
	if not visible or not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return
	var kb_height_px : int = DisplayServer.virtual_keyboard_get_height()
	var target_shift : float = 0.0
	if kb_height_px > 0:
		var window_height : int = DisplayServer.window_get_size().y
		if window_height > 0:
			var viewport_height : float = get_viewport().get_visible_rect().size.y
			var kb_height_vp : float = float(kb_height_px) * (viewport_height / float(window_height))
			target_shift = minf(kb_height_vp * 0.5, 220.0)
	if not is_equal_approx(_current_kb_shift, target_shift):
		_current_kb_shift = lerpf(_current_kb_shift, target_shift, minf(12.0 * delta, 1.0))
		dialog_box.offset_top = _base_offset_top - _current_kb_shift
		dialog_box.offset_bottom = _base_offset_bottom - _current_kb_shift

func _on_line_edit_text_submitted(new_text: String) -> void:
	_submit_score(new_text)

func _on_submit_pressed() -> void:
	_submit_score(player_name.text)

func _submit_score(raw_name: String) -> void:
	if _submitted:
		return
	var cleaned_name : String = raw_name.strip_edges().to_upper()
	if cleaned_name.is_empty():
		player_name.placeholder_text = "Enter Name!!!"
		player_name.modulate = Color.INDIAN_RED
	else:
		_submitted = true
		Audio.play_record()
		game_manager.high_scores.append([cleaned_name, game_manager.level_points])
		game_manager.sort_high_score()
		game_manager.save_game()
		player_name.editable = false
		player_name.modulate = Color.WHITE
		submit_button.disabled = true
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
			DisplayServer.virtual_keyboard_hide()
