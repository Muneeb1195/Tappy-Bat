extends Node

class_name PlayGamesManager

## Google Play Games Services (GPGS v2) leaderboard manager using
## `addons/GodotPlayGameServices` v3.4.0.
## Safe offline & on desktop/web: automatically falls back when the Android
## singleton is unavailable (and previews sample entries in debug builds).

signal signed_in(success : bool)
signal global_scores_loaded(entries : Array[Dictionary])
signal global_scores_failed(reason : String)
signal player_score_loaded(entry : Dictionary)

const SPAN_DAILY : int = 0
const SPAN_WEEKLY : int = 1
const SPAN_ALL_TIME : int = 2
const COLLECTION_PUBLIC : int = 0

@export_group("Activation")
@export var gpgs_enabled : bool = true
@export var simulate_in_debug : bool = true

@export_group("Play Console IDs")
@export var leaderboard_id : String = "CgkIwNvQpfEZEAIQAg"
@export var achievement_ids : Dictionary = {
	"first_flight": "",
	"runs_10": "",
	"runs_50": "",
	"score_10": "",
	"score_25": "",
	"score_50": "",
	"score_100": "",
	"cliffs_100": "",
	"cliffs_500": "",
	"firefly_10": "",
	"firefly_25": "",
	"firefly_100": "",
	"streak_3": "",
	"streak_7": "",
	"skins_3": "",
}

var _is_signed_in : bool = false
var _signals_connected : bool = false
var _request_id : int = 0
var _current_player_id : String = ""
var _current_player_name : String = ""
var _pending_load_after_sign_in : bool = false
var _pending_span : int = SPAN_ALL_TIME
var _pending_max_results : int = 25
var _is_submitting : bool = false
var _in_flight_score : int = 0
var _pending_submit_score : int = 0
var _pending_load_after_submit : bool = false

func _ready() -> void:
	if gpgs_enabled and has_plugin():
		_init_plugin()
		sign_in()

func _notification(what : int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and gpgs_enabled and has_plugin():
		if _is_signed_in:
			_flush_pending_score()
		else:
			sign_in()

func has_plugin() -> bool:
	if OS.get_name() != "Android":
		return false
	return Engine.has_singleton("GodotPlayGameServices")

func is_signed_in() -> bool:
	return _is_signed_in

func _get_plugin() -> Object:
	var plugin_val : Variant = GodotPlayGameServices.get(&"android_plugin")
	if plugin_val is Object:
		return plugin_val
	return null

func _init_plugin() -> void:
	if not has_plugin():
		return
	GodotPlayGameServices.call(&"initialize")
	var plugin : Object = _get_plugin()
	if plugin == null or _signals_connected:
		return
	_signals_connected = true
	plugin.connect(&"userAuthenticated", _on_user_authenticated)
	plugin.connect(&"currentPlayerLoaded", _on_current_player_loaded)
	plugin.connect(&"topScoresLoaded", _on_top_scores_loaded)
	plugin.connect(&"scoreLoaded", _on_player_score_loaded)
	plugin.connect(&"scoreSubmitted", _on_score_submitted)

func sign_in() -> void:
	if not gpgs_enabled:
		signed_in.emit(false)
		return
	if not has_plugin():
		_is_signed_in = false
		signed_in.emit(false)
		return
	_init_plugin()
	var plugin : Object = _get_plugin()
	if plugin != null:
		plugin.call(&"signIn")

func submit_score(score : int) -> void:
	if score <= 0 or not gpgs_enabled or not has_plugin() or leaderboard_id.is_empty():
		return
	_pending_submit_score = maxi(_pending_submit_score, score)
	if GameManager is GM:
		var gm : GM = GameManager
		gm.queue_global_score(_pending_submit_score)
	_init_plugin()
	if not _is_signed_in:
		sign_in()
		return
	_flush_pending_score()

func _get_effective_pending_score() -> int:
	var best_pending : int = _pending_submit_score
	if GameManager is GM:
		var gm : GM = GameManager
		best_pending = maxi(best_pending, gm.get_unsynced_global_score())
	return best_pending

func _flush_pending_score() -> bool:
	if not _is_signed_in or not gpgs_enabled or not has_plugin() or leaderboard_id.is_empty():
		return false
	if _is_submitting:
		return true
	var score_to_send : int = _get_effective_pending_score()
	if score_to_send <= 0:
		return false
	var plugin : Object = _get_plugin()
	if plugin == null:
		return false
	_is_submitting = true
	_in_flight_score = score_to_send
	plugin.call(&"submitScore", leaderboard_id, score_to_send)
	return true

func load_top_scores(span : int = SPAN_ALL_TIME, max_results : int = 25) -> void:
	_request_id += 1
	var req_id : int = _request_id

	if not has_plugin():
		if simulate_in_debug and OS.is_debug_build():
			await get_tree().create_timer(0.2).timeout
			if req_id != _request_id:
				return
			var mock : Array[Dictionary] = _build_debug_preview_scores(span, max_results)
			global_scores_loaded.emit(mock)
			return
		global_scores_failed.emit("Play Games is only available on Android.")
		return

	if not gpgs_enabled or leaderboard_id.is_empty():
		global_scores_failed.emit("Global leaderboard unavailable.")
		return

	_init_plugin()
	var plugin : Object = _get_plugin()
	if plugin == null:
		global_scores_failed.emit("Play Games unavailable.\nCheck connection & try again.")
		return

	if not _is_signed_in:
		_pending_load_after_sign_in = true
		_pending_span = span
		_pending_max_results = max_results
		plugin.call(&"signIn")
		return

	_pending_span = span
	_pending_max_results = max_results
	if _flush_pending_score():
		_pending_load_after_submit = true
		return
	_fetch_scores_now(span, max_results)

func show_native_leaderboard() -> void:
	if not gpgs_enabled or not has_plugin() or leaderboard_id.is_empty():
		return
	_init_plugin()
	if not _is_signed_in:
		sign_in()
		return
	var plugin : Object = _get_plugin()
	if plugin != null:
		plugin.call(&"showLeaderboard", leaderboard_id)

func unlock_achievement_for_badge(badge_id : String) -> void:
	if not gpgs_enabled or not has_plugin() or not _is_signed_in:
		return
	var ach_id : String = str(achievement_ids.get(badge_id, ""))
	if ach_id.is_empty():
		return
	var plugin : Object = _get_plugin()
	if plugin != null:
		plugin.call(&"unlockAchievement", ach_id)

func sync_unlocked_badges() -> void:
	if not _is_signed_in or not (GameManager is GM):
		return
	var gm : GM = GameManager
	for badge_id : String in gm.badges:
		unlock_achievement_for_badge(badge_id)

func _fetch_scores_now(span : int, max_results : int) -> void:
	var plugin : Object = _get_plugin()
	if plugin == null:
		global_scores_failed.emit("Play Games unavailable.\nCheck connection & try again.")
		return
	plugin.call(&"loadTopScores", leaderboard_id, span, COLLECTION_PUBLIC, clampi(max_results, 1, 25), true)
	plugin.call(&"loadPlayerScore", leaderboard_id, span, COLLECTION_PUBLIC)

func _on_user_authenticated(is_auth : bool) -> void:
	_is_signed_in = is_auth
	signed_in.emit(is_auth)
	if is_auth:
		var plugin : Object = _get_plugin()
		if plugin != null:
			plugin.call(&"loadCurrentPlayer", false)
		sync_unlocked_badges()
		if _pending_load_after_sign_in:
			_pending_load_after_sign_in = false
			load_top_scores(_pending_span, _pending_max_results)
		else:
			_flush_pending_score()
	elif _pending_load_after_sign_in:
		_pending_load_after_sign_in = false
		global_scores_failed.emit("Sign in to Google Play Games\nto view Global Scores.")

func _on_current_player_loaded(player_json : String) -> void:
	var data : Dictionary = _parse_dict(player_json)
	_current_player_id = str(data.get("playerId", ""))
	_current_player_name = str(data.get("displayName", ""))

func _on_score_submitted(is_submitted : bool, _lb_id : String) -> void:
	var submitted_val : int = _in_flight_score
	_is_submitting = false
	_in_flight_score = 0
	if is_submitted:
		if _pending_submit_score <= submitted_val:
			_pending_submit_score = 0
		if GameManager is GM:
			var gm : GM = GameManager
			gm.mark_global_score_synced(submitted_val)
		if _get_effective_pending_score() > submitted_val:
			_flush_pending_score()
			return
	if _pending_load_after_submit:
		_pending_load_after_submit = false
		await get_tree().create_timer(0.35).timeout
		_fetch_scores_now(_pending_span, _pending_max_results)

func _on_player_score_loaded(_lb_id : String, json_data : String) -> void:
	var row : Dictionary = _parse_dict(json_data)
	var raw_score : int = _to_int(row.get("rawScore", 0))
	if raw_score <= 0:
		player_score_loaded.emit({})
		return
	var rank : int = _to_int(row.get("rank", 0))
	var fallback_name : String = _current_player_name if not _current_player_name.is_empty() else "YOU"
	var disp_name : String = str(row.get("scoreHolderDisplayName", fallback_name))
	player_score_loaded.emit({
		"rank": rank,
		"name": disp_name,
		"score": raw_score,
		"is_player": true,
	})

func _on_top_scores_loaded(_lb_id : String, json_data : String) -> void:
	var data : Dictionary = _parse_dict(json_data)
	var raw_scores : Variant = data.get("scores", [])
	if not (raw_scores is Array):
		global_scores_loaded.emit([])
		return
	var scores_arr : Array = raw_scores
	var entries : Array[Dictionary] = []
	for item : Variant in scores_arr:
		if not (item is Dictionary):
			continue
		var row : Dictionary = item
		var holder_id : String = ""
		var holder_val : Variant = row.get("scoreHolder", null)
		if holder_val is Dictionary:
			var holder : Dictionary = holder_val
			holder_id = str(holder.get("playerId", ""))
		var disp_name : String = str(row.get("scoreHolderDisplayName", "PLAYER"))
		var is_me : bool = false
		if not _current_player_id.is_empty() and holder_id == _current_player_id:
			is_me = true
		elif not _current_player_name.is_empty() and disp_name == _current_player_name:
			is_me = true
		entries.append({
			"rank": _to_int(row.get("rank", entries.size() + 1)),
			"name": disp_name,
			"score": _to_int(row.get("rawScore", 0)),
			"is_player": is_me,
		})
	global_scores_loaded.emit(entries)

func _to_int(value : Variant, fallback : int = 0) -> int:
	if value is int:
		var i : int = value
		return i
	if value is float:
		var f : float = value
		return int(f)
	return fallback

func _to_bool(value : Variant, fallback : bool = false) -> bool:
	if value is bool:
		var b : bool = value
		return b
	return fallback

func _parse_dict(json_str : String) -> Dictionary:
	if json_str.is_empty():
		return {}
	var parsed : Variant = JSON.parse_string(json_str)
	if parsed is Dictionary:
		var d : Dictionary = parsed
		return d
	return {}

func _build_debug_preview_scores(span : int, max_results : int) -> Array[Dictionary]:
	var offset : int = 0 if span == SPAN_ALL_TIME else (18 if span == SPAN_WEEKLY else 42)
	var base : Array[Dictionary] = [
		{"name": "NIGHTWING", "score": maxi(124 - offset, 12), "is_player": false},
		{"name": "ECHOFLIER", "score": maxi(98 - offset, 10), "is_player": false},
		{"name": "CAVEMASTER", "score": maxi(81 - offset, 8), "is_player": false},
		{"name": "DUSKBAT", "score": maxi(64 - offset, 7), "is_player": false},
		{"name": "AMETHYST", "score": maxi(52 - offset, 6), "is_player": false},
		{"name": "FROSTGLIDE", "score": maxi(41 - offset, 5), "is_player": false},
		{"name": "EMBERCLAW", "score": maxi(29 - offset, 4), "is_player": false},
		{"name": "STARLING", "score": maxi(19 - offset, 3), "is_player": false},
		{"name": "GLIMMER", "score": maxi(11 - offset, 2), "is_player": false},
	]
	var my_best : int = 0
	if GameManager is GM:
		var gm : GM = GameManager
		my_best = gm.get_best_score()
	if my_best > 0:
		base.append({"name": "YOU (PREVIEW)", "score": my_best, "is_player": true})
	base.sort_custom(func(a : Dictionary, b : Dictionary) -> bool:
		return _to_int(a.get("score", 0)) > _to_int(b.get("score", 0))
	)
	if base.size() > max_results:
		base.resize(max_results)
	var ranked : Array[Dictionary] = []
	for i : int in range(base.size()):
		var entry : Dictionary = base[i]
		ranked.append({
			"rank": i + 1,
			"name": str(entry.get("name", "PLAYER")),
			"score": _to_int(entry.get("score", 0)),
			"is_player": _to_bool(entry.get("is_player", false)),
		})
	return ranked
