extends Control

class_name HighScores

const TAB_LOCAL : int = 0
const TAB_GLOBAL : int = 1
const TAB_STATS : int = 2

@onready var title_label : Label = %TitleLabel
@onready var list_container : VBoxContainer = %ListContainer
@onready var back_button : Button = %BackButton
@onready var play_games_btn : Button = %PlayGamesBtn
@onready var local_tab : Button = %LocalTab
@onready var global_tab : Button = %GlobalTab
@onready var stats_tab : Button = %StatsTab
@onready var span_row : HBoxContainer = %SpanRow
@onready var all_time_btn : Button = %AllTimeBtn
@onready var weekly_btn : Button = %WeeklyBtn
@onready var daily_btn : Button = %DailyBtn

var _active_tab : int = TAB_LOCAL
var _active_span : int = PlayGamesManager.SPAN_ALL_TIME
var _last_global_entries : Array[Dictionary] = []
var _player_global_entry : Dictionary = {}
var _global_loaded_once : bool = false

func _ready() -> void:
	local_tab.pressed.connect(_select_tab.bind(TAB_LOCAL))
	global_tab.pressed.connect(_select_tab.bind(TAB_GLOBAL))
	stats_tab.pressed.connect(_select_tab.bind(TAB_STATS))
	all_time_btn.pressed.connect(_select_span.bind(PlayGamesManager.SPAN_ALL_TIME))
	weekly_btn.pressed.connect(_select_span.bind(PlayGamesManager.SPAN_WEEKLY))
	daily_btn.pressed.connect(_select_span.bind(PlayGamesManager.SPAN_DAILY))
	play_games_btn.pressed.connect(_on_play_games_pressed)
	if not PlayGames.global_scores_loaded.is_connected(_on_global_scores_loaded):
		PlayGames.global_scores_loaded.connect(_on_global_scores_loaded)
	if not PlayGames.global_scores_failed.is_connected(_on_global_scores_failed):
		PlayGames.global_scores_failed.connect(_on_global_scores_failed)
	if not PlayGames.player_score_loaded.is_connected(_on_player_score_loaded):
		PlayGames.player_score_loaded.connect(_on_player_score_loaded)
	_update_tab_styles()

func _select_tab(idx : int) -> void:
	Audio.play_tap()
	_active_tab = idx
	refresh()

func _select_span(span : int) -> void:
	Audio.play_tap()
	_active_span = span
	_update_span_styles()
	if _active_tab == TAB_GLOBAL:
		_load_global()

func _update_tab_styles() -> void:
	local_tab.modulate = Color.WHITE
	global_tab.modulate = Color.WHITE
	stats_tab.modulate = Color.WHITE
	local_tab.theme_type_variation = &"PrimaryButton" if _active_tab == TAB_LOCAL else &""
	global_tab.theme_type_variation = &"PrimaryButton" if _active_tab == TAB_GLOBAL else &""
	stats_tab.theme_type_variation = &"PrimaryButton" if _active_tab == TAB_STATS else &""
	span_row.visible = (_active_tab == TAB_GLOBAL)
	play_games_btn.visible = (_active_tab == TAB_GLOBAL and PlayGames.gpgs_enabled and (PlayGames.has_plugin() or OS.is_debug_build()))
	_update_span_styles()

func _on_play_games_pressed() -> void:
	Audio.play_tap()
	PlayGames.show_native_leaderboard()

func _update_span_styles() -> void:
	all_time_btn.modulate = Color.WHITE
	weekly_btn.modulate = Color.WHITE
	daily_btn.modulate = Color.WHITE
	all_time_btn.theme_type_variation = &"PrimaryButton" if _active_span == PlayGamesManager.SPAN_ALL_TIME else &""
	weekly_btn.theme_type_variation = &"PrimaryButton" if _active_span == PlayGamesManager.SPAN_WEEKLY else &""
	daily_btn.theme_type_variation = &"PrimaryButton" if _active_span == PlayGamesManager.SPAN_DAILY else &""

func _clear_list() -> void:
	for child : Node in list_container.get_children():
		child.queue_free()

func refresh() -> void:
	_update_tab_styles()
	_clear_list()

	if _active_tab == TAB_LOCAL:
		title_label.text = "LOCAL TOP 5"
		for i : int in range(GameManager.high_scores.size()):
			var h_s_arr : Array = GameManager.high_scores[i]
			_add_rank_row(i + 1, str(h_s_arr[0]).strip_edges(), GameManager.to_int(h_s_arr[1]), i == 0)
	elif _active_tab == TAB_GLOBAL:
		title_label.text = "GLOBAL SCORES"
		_load_global()
	else:
		title_label.text = "STATS & BADGES"
		_add_line("Best: %d   Flights: %d" % [GameManager.to_int(GameManager.stats.get("best_score", 0)), GameManager.to_int(GameManager.stats.get("total_runs", 0))], 28, Color.WHITE)
		_add_line("Cliffs: %d   Fireflies: %d" % [GameManager.to_int(GameManager.stats.get("total_cliffs", 0)), GameManager.to_int(GameManager.stats.get("total_fireflies", 0))], 28, Color.WHITE)
		_add_line("Best Streak: %dd" % GameManager.best_streak, 28, Color(0.968627, 0.843137, 0.592157, 1))
		_add_line("Badges (%d/%d):" % [GameManager.badges.size(), GameManager.BADGES.size()], 28, Color(0.968627, 0.843137, 0.592157, 1))
		for b : Dictionary in GameManager.BADGES:
			var b_id : String = str(b.get("id", ""))
			if GameManager.badges.has(b_id):
				_add_line("* %s" % str(b.get("title", "")), 26, Color(0.65, 0.96, 0.72, 1.0))
		for b : Dictionary in GameManager.BADGES:
			var b_id : String = str(b.get("id", ""))
			if not GameManager.badges.has(b_id):
				_add_line("[Locked] %s (%s)" % [str(b.get("title", "")), str(b.get("desc", ""))], 24, Color(0.82, 0.80, 0.86, 0.82))

func _load_global() -> void:
	_last_global_entries = []
	_player_global_entry = {}
	_global_loaded_once = false
	_clear_list()
	_add_line("Loading scores...", 26, Color(0.968627, 0.843137, 0.592157, 1))
	PlayGames.load_top_scores(_active_span, 25)

func _on_global_scores_loaded(entries : Array[Dictionary]) -> void:
	if _active_tab != TAB_GLOBAL:
		return
	_last_global_entries = entries
	_global_loaded_once = true
	_render_global_list()

func _on_player_score_loaded(entry : Dictionary) -> void:
	_player_global_entry = entry
	if _active_tab == TAB_GLOBAL and _global_loaded_once:
		_render_global_list()

func _render_global_list() -> void:
	_clear_list()
	if not PlayGames.gpgs_enabled and OS.is_debug_build():
		_add_line("(Preview — Play Games not linked yet)", 20, Color(0.968627, 0.843137, 0.592157, 0.8))
	if _last_global_entries.is_empty() and _player_global_entry.is_empty():
		_add_line("No scores yet. Be the first!", 26, Color.WHITE)
		return
	var player_in_list : bool = false
	for entry : Dictionary in _last_global_entries:
		var rank : int = GameManager.to_int(entry.get("rank", 0))
		var p_name : String = str(entry.get("name", "PLAYER"))
		var p_score : int = GameManager.to_int(entry.get("score", 0))
		var is_me : bool = GameManager.to_bool(entry.get("is_player", false))
		if is_me:
			player_in_list = true
		_add_rank_row(rank, p_name, p_score, is_me)
	if not player_in_list and not _player_global_entry.is_empty():
		_add_line("---", 20, Color(0.82, 0.80, 0.86, 0.55))
		_add_rank_row(
			GameManager.to_int(_player_global_entry.get("rank", 0)),
			str(_player_global_entry.get("name", "YOU")),
			GameManager.to_int(_player_global_entry.get("score", 0)),
			true
		)
		player_in_list = true
	if not player_in_list and PlayGames.is_signed_in() and GameManager.to_int(GameManager.stats.get("best_score", 0)) > 0:
		_add_line("Not listed? Set Play Games profile to Public.", 20, Color(0.968627, 0.843137, 0.592157, 0.85))

func _on_global_scores_failed(reason : String) -> void:
	if _active_tab != TAB_GLOBAL:
		return
	_clear_list()
	_add_line(reason, 26, Color(0.968627, 0.843137, 0.592157, 0.95))
	var retry_btn : Button = Button.new()
	retry_btn.text = "Retry"
	retry_btn.theme_type_variation = &"PrimaryButton"
	retry_btn.custom_minimum_size = Vector2(132, 46)
	retry_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	retry_btn.add_theme_font_size_override(&"font_size", 24)
	retry_btn.pressed.connect(_load_global)
	list_container.add_child(retry_btn)

func _add_rank_row(rank : int, player_name : String, score : int, highlight : bool) -> void:
	var row : HBoxContainer = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override(&"separation", 8)
	var col : Color = Color(1.0, 0.92, 0.55, 1.0) if highlight else Color.WHITE

	var rank_lbl : Label = Label.new()
	rank_lbl.custom_minimum_size = Vector2(48, 0)
	rank_lbl.add_theme_font_size_override(&"font_size", 28)
	rank_lbl.add_theme_color_override(&"font_color", col)
	rank_lbl.text = "#%d" % rank

	var name_lbl : Label = Label.new()
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.add_theme_font_size_override(&"font_size", 28)
	name_lbl.add_theme_color_override(&"font_color", col)
	name_lbl.text = player_name

	var score_lbl : Label = Label.new()
	score_lbl.custom_minimum_size = Vector2(68, 0)
	score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_lbl.add_theme_font_size_override(&"font_size", 28)
	score_lbl.add_theme_color_override(&"font_color", col)
	score_lbl.text = "%02d" % score

	row.add_child(rank_lbl)
	row.add_child(name_lbl)
	row.add_child(score_lbl)
	list_container.add_child(row)

func _add_line(text : String, font_size : int, color : Color) -> void:
	var label : Label = Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list_container.add_child(label)
