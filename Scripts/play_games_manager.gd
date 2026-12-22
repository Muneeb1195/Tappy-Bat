extends Node

class_name PlayGamesManager

## Google Play Games Services (GPGS v2) leaderboard manager using
## `addons/GodotPlayGameServices` v3.4.0.
## Safe offline & on desktop/web: automatically falls back when the Android
## singleton is unavailable (and previews sample entries in debug builds).

signal signed_in(success : bool)
signal global_scores_loaded(entries : Array[Dictionary])
signal global_scores_failed(reason : String)

const SPAN_DAILY : int = 0
const SPAN_WEEKLY : int = 1
const SPAN_ALL_TIME : int = 2
const COLLECTION_PUBLIC : int = 0

@export_group("Activation")
@export var gpgs_enabled : bool = true
@export var simulate_in_debug : bool = true

@export_group("Play Console IDs")
@export var leaderboard_id : String = "CgkIwNvQpfEZEAIQAg"

var _is_signed_in : bool = false
var _signals_connected : bool = false
var _request_id : int = 0
var _current_player_id : String = ""
var _current_player_name : String = ""
var _pending_load_after_sign_in : bool = false
var _pending_span : int = SPAN_ALL_TIME
var _pending_max_results : int = 15

func _ready() -> void:
	if gpgs_enabled and has_plugin():
		_init_plugin()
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
	_init_plugin()
	var plugin : Object = _get_plugin()
	if plugin != null:
		plugin.call(&"submitScore", leaderboard_id, score)

func load_top_scores(span : int = SPAN_ALL_TIME, max_results : int = 15) -> void:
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

	plugin.call(&"loadTopScores", leaderboard_id, span, COLLECTION_PUBLIC, clampi(max_results, 1, 25), true)

func _on_user_authenticated(is_auth : bool) -> void:
	_is_signed_in = is_auth
	signed_in.emit(is_auth)
	if is_auth:
		var plugin : Object = _get_plugin()
		if plugin != null:
			plugin.call(&"loadCurrentPlayer", false)
		if _pending_load_after_sign_in:
			_pending_load_after_sign_in = false
			load_top_scores(_pending_span, _pending_max_results)
	elif _pending_load_after_sign_in:
		_pending_load_after_sign_in = false
		global_scores_failed.emit("Sign in to Google Play Games\nto view Global Scores.")

func _on_current_player_loaded(player_json : String) -> void:
	var data : Dictionary = _parse_dict(player_json)
	_current_player_id = str(data.get("playerId", ""))
	_current_player_name = str(data.get("displayName", ""))

func _on_score_submitted(_is_submitted : bool, _lb_id : String) -> void:
	pass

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
