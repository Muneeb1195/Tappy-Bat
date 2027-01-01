extends Node

class_name GM

signal mission_completed(title: String, reward: int)
signal badge_unlocked(title: String)
signal fireflies_changed(total: int)
signal skin_changed(skin_id: String)

const SKINS : Array[Dictionary] = [
	{
		"id": "classic",
		"name": "Cave Classic",
		"cost": 0,
		"bat_tex": "res://Assets/Player/Bat.png",
		"fly_tex": "res://Assets/Player/Fly.png",
		"death_tex": "res://Assets/Player/Death.png",
		"light": Color(1.0, 0.9, 0.75, 1.0),
		"flap": Color(0.95, 0.88, 0.75, 0.75),
		"death": Color(0.862745, 0.313726, 0.435294, 1.0),
	},
	{
		"id": "golden_dusk",
		"name": "Golden Dusk",
		"cost": 60,
		"bat_tex": "res://Assets/Player/Skins/golden_dusk/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/golden_dusk/Fly.png",
		"death_tex": "res://Assets/Player/Skins/golden_dusk/Death.png",
		"light": Color(1.0, 0.84, 0.42, 1.0),
		"flap": Color(1.0, 0.86, 0.45, 0.8),
		"death": Color(1.0, 0.75, 0.3, 1.0),
	},
	{
		"id": "amethyst",
		"name": "Amethyst",
		"cost": 150,
		"bat_tex": "res://Assets/Player/Skins/amethyst/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/amethyst/Fly.png",
		"death_tex": "res://Assets/Player/Skins/amethyst/Death.png",
		"light": Color(0.78, 0.6, 1.0, 1.0),
		"flap": Color(0.82, 0.65, 1.0, 0.8),
		"death": Color(0.74, 0.42, 0.95, 1.0),
	},
	{
		"id": "frost_wing",
		"name": "Frost Wing",
		"cost": 300,
		"bat_tex": "res://Assets/Player/Skins/frost_wing/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/frost_wing/Fly.png",
		"death_tex": "res://Assets/Player/Skins/frost_wing/Death.png",
		"light": Color(0.62, 0.9, 1.0, 1.0),
		"flap": Color(0.72, 0.94, 1.0, 0.8),
		"death": Color(0.48, 0.82, 0.98, 1.0),
	},
	{
		"id": "ember",
		"name": "Ember Bat",
		"cost": 500,
		"bat_tex": "res://Assets/Player/Skins/ember/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/ember/Fly.png",
		"death_tex": "res://Assets/Player/Skins/ember/Death.png",
		"light": Color(1.0, 0.55, 0.36, 1.0),
		"flap": Color(1.0, 0.58, 0.35, 0.8),
		"death": Color(0.95, 0.38, 0.28, 1.0),
	},
	{
		"id": "phantom",
		"name": "Phantom",
		"cost": 850,
		"bat_tex": "res://Assets/Player/Skins/phantom/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/phantom/Fly.png",
		"death_tex": "res://Assets/Player/Skins/phantom/Death.png",
		"light": Color(0.65, 1.0, 0.88, 1.0),
		"flap": Color(0.7, 1.0, 0.9, 0.75),
		"death": Color(0.55, 0.95, 0.82, 1.0),
	},
	{
		"id": "vampire_lord",
		"name": "Vampire Lord",
		"cost": 1250,
		"bat_tex": "res://Assets/Player/Skins/vampire_lord/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/vampire_lord/Fly.png",
		"death_tex": "res://Assets/Player/Skins/vampire_lord/Death.png",
		"light": Color(1.0, 0.32, 0.42, 1.0),
		"flap": Color(0.9, 0.22, 0.34, 0.8),
		"death": Color(0.85, 0.14, 0.28, 1.0),
	},
	{
		"id": "sakura_night",
		"name": "Sakura Night",
		"cost": 1800,
		"bat_tex": "res://Assets/Player/Skins/sakura_night/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/sakura_night/Fly.png",
		"death_tex": "res://Assets/Player/Skins/sakura_night/Death.png",
		"light": Color(1.0, 0.72, 0.86, 1.0),
		"flap": Color(0.98, 0.75, 0.86, 0.8),
		"death": Color(0.92, 0.52, 0.72, 1.0),
	},
	{
		"id": "cosmic_void",
		"name": "Cosmic Void",
		"cost": 2500,
		"bat_tex": "res://Assets/Player/Skins/cosmic_void/Bat.png",
		"fly_tex": "res://Assets/Player/Skins/cosmic_void/Fly.png",
		"death_tex": "res://Assets/Player/Skins/cosmic_void/Death.png",
		"light": Color(0.52, 0.88, 1.0, 1.0),
		"flap": Color(0.58, 0.72, 1.0, 0.8),
		"death": Color(0.42, 0.62, 1.0, 1.0),
	},
]

const BADGES : Array[Dictionary] = [
	{"id": "first_flight", "title": "First Flight", "desc": "Complete 1 run"},
	{"id": "runs_10", "title": "Frequent Flier", "desc": "Complete 10 runs"},
	{"id": "runs_50", "title": "Cave Veteran", "desc": "Complete 50 runs"},
	{"id": "score_10", "title": "Cave Explorer", "desc": "Score 10 in one run"},
	{"id": "score_25", "title": "Shadow Glider", "desc": "Score 25 in one run"},
	{"id": "score_50", "title": "Night Master", "desc": "Score 50 in one run"},
	{"id": "score_100", "title": "Abyssal Legend", "desc": "Score 100 in one run"},
	{"id": "cliffs_100", "title": "Cliff Dodger", "desc": "Pass 100 cliffs total"},
	{"id": "cliffs_500", "title": "Stalactite Ace", "desc": "Pass 500 cliffs total"},
	{"id": "firefly_10", "title": "Spark Seeker", "desc": "Collect 10 Fireflies total"},
	{"id": "firefly_25", "title": "Firefly Hunter", "desc": "Collect 25 Fireflies total"},
	{"id": "firefly_100", "title": "Lantern Keeper", "desc": "Collect 100 Fireflies total"},
	{"id": "streak_3", "title": "3-Day Streak", "desc": "Play 3 days in a row"},
	{"id": "streak_7", "title": "Dedicated Bat", "desc": "Play 7 days in a row"},
	{"id": "skins_3", "title": "Fashionable Bat", "desc": "Unlock 3 bat skins"},
]

const MISSION_POOL : Array[Dictionary] = [
	{"type": "cliffs", "title": "Pass 50 cliffs", "target": 50, "reward": 10},
	{"type": "cliffs", "title": "Pass 120 cliffs", "target": 120, "reward": 20},
	{"type": "best_run", "title": "Reach score 15", "target": 15, "reward": 10},
	{"type": "best_run", "title": "Reach score 35", "target": 35, "reward": 25},
	{"type": "fireflies", "title": "Collect 8 Fireflies", "target": 8, "reward": 12},
	{"type": "fireflies", "title": "Collect 20 Fireflies", "target": 20, "reward": 25},
	{"type": "runs", "title": "Complete 5 flights", "target": 5, "reward": 10},
	{"type": "runs", "title": "Complete 12 flights", "target": 12, "reward": 20},
]

var high_scores : Array[Array] = [["BOT 1", 10], ["BOT 2", 20], ["BOT 3", 30]]
var level_points : int = 0

var fireflies : int = 0
var unlocked_skins : Array[String] = ["classic"]
var selected_skin : String = "classic"
var streak_days : int = 0
var best_streak : int = 0
var last_play_date : String = ""
var daily_date : String = ""
var daily_missions : Array[Dictionary] = []
var stats : Dictionary = {
	"total_runs": 0,
	"total_cliffs": 0,
	"total_fireflies": 0,
	"best_score": 0,
}
var badges : Array[String] = []
const DAILY_ALL_CLEAR_BONUS : int = 25
const STREAK_REWARDS : Array[int] = [5, 8, 12, 15, 20, 25, 40]
const SAVE_PATH : String = "user://savegame.save"
const SAVE_TMP_PATH : String = "user://savegame.save.tmp"
const SAVE_BAK_PATH : String = "user://savegame.save.bak"

var daily_bonus_claimed_today : int = 0
var daily_all_clear_claimed : bool = false
var pending_global_score : int = 0
var synced_global_best : int = 0
var auto_start_run : bool = false

var _save_dirty : bool = false

func _ready() -> void:
	load_game()
	sort_high_score()
	_check_daily_refresh()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and _save_dirty:
		save_game()

func sort_high_score() -> void:
	high_scores.sort_custom(func (a : Array, b : Array) -> bool : return to_int(a[1]) > to_int(b[1]))
	if high_scores.size() > 5:
		high_scores.resize(5)

func to_int(value : Variant, fallback : int = 0) -> int:
	if value is int:
		var i : int = value
		return i
	if value is float:
		var f : float = value
		return int(f)
	return fallback

func to_bool(value : Variant, fallback : bool = false) -> bool:
	if value is bool:
		var b : bool = value
		return b
	return fallback

func get_best_score() -> int:
	if high_scores.is_empty():
		return 0
	return to_int(high_scores[0][1])

func qualifies_for_high_score(score : int) -> bool:
	if score <= 0:
		return false
	if high_scores.size() < 5:
		return true
	return score > to_int(high_scores[high_scores.size() - 1][1])

func get_skin_data(skin_id : String = "") -> Dictionary:
	var target_id : String = selected_skin if skin_id.is_empty() else skin_id
	for skin : Dictionary in SKINS:
		if str(skin.get("id", "")) == target_id:
			return skin
	return SKINS[0]

func is_skin_unlocked(skin_id : String) -> bool:
	return unlocked_skins.has(skin_id)

func can_afford_any_locked_skin() -> bool:
	for skin : Dictionary in SKINS:
		var skin_id : String = str(skin.get("id", "classic"))
		if is_skin_unlocked(skin_id):
			continue
		if fireflies >= to_int(skin.get("cost", 0)):
			return true
	return false

func unlock_or_select_skin(skin_id : String) -> bool:
	var skin : Dictionary = get_skin_data(skin_id)
	var resolved_id : String = str(skin.get("id", "classic"))
	if is_skin_unlocked(resolved_id):
		if selected_skin != resolved_id:
			selected_skin = resolved_id
			skin_changed.emit(selected_skin)
			save_game()
		return true
	var cost : int = to_int(skin.get("cost", 0))
	if fireflies < cost:
		return false
	fireflies -= cost
	unlocked_skins.append(resolved_id)
	selected_skin = resolved_id
	fireflies_changed.emit(fireflies)
	skin_changed.emit(selected_skin)
	if unlocked_skins.size() >= 3:
		_try_unlock_badge("skins_3")
	save_game()
	return true

func _check_daily_refresh() -> void:
	var today : String = Time.get_date_string_from_system()
	var changed : bool = false

	if last_play_date != today:
		if not last_play_date.is_empty() and _is_yesterday(last_play_date, today):
			streak_days += 1
		else:
			streak_days = 1
		best_streak = maxi(best_streak, streak_days)
		last_play_date = today
		var day_idx : int = posmod(streak_days - 1, STREAK_REWARDS.size())
		var bonus : int = STREAK_REWARDS[day_idx]
		fireflies += bonus
		daily_bonus_claimed_today = bonus
		fireflies_changed.emit(fireflies)
		changed = true

	if daily_date != today or daily_missions.size() != 3:
		daily_date = today
		daily_missions = _generate_daily_missions(today)
		daily_all_clear_claimed = false
		changed = true

	if streak_days >= 3:
		_try_unlock_badge("streak_3")
	if streak_days >= 7:
		_try_unlock_badge("streak_7")

	if changed:
		save_game()

func _is_yesterday(prev_date : String, current_date : String) -> bool:
	var prev_unix : int = Time.get_unix_time_from_datetime_string(prev_date + "T00:00:00")
	var curr_unix : int = Time.get_unix_time_from_datetime_string(current_date + "T00:00:00")
	if prev_unix <= 0 or curr_unix <= 0:
		return false
	var diff_days : int = roundi(float(curr_unix - prev_unix) / 86400.0)
	return diff_days == 1

func _generate_daily_missions(date_str : String) -> Array[Dictionary]:
	var rng : RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(date_str.hash())
	var indices : Array[int] = []
	for i : int in range(MISSION_POOL.size()):
		indices.append(i)
	for i : int in range(indices.size() - 1, 0, -1):
		var j : int = rng.randi_range(0, i)
		var tmp : int = indices[i]
		indices[i] = indices[j]
		indices[j] = tmp

	var picked : Array[Dictionary] = []
	var used_types : Array[String] = []
	for idx : int in indices:
		var template : Dictionary = MISSION_POOL[idx]
		var m_type : String = str(template.get("type", ""))
		if used_types.has(m_type):
			continue
		used_types.append(m_type)
		picked.append({
			"type": m_type,
			"title": str(template.get("title", "")),
			"target": to_int(template.get("target", 1)),
			"progress": 0,
			"reward": to_int(template.get("reward", 5)),
			"completed": false,
		})
		if picked.size() == 3:
			break
	return picked

func record_run_start() -> void:
	_check_daily_refresh()

func record_cliff_passed(run_score : int) -> void:
	var total_c : int = to_int(stats.get("total_cliffs", 0)) + 1
	stats["total_cliffs"] = total_c
	_advance_missions("cliffs", 1, false)
	_advance_missions("best_run", run_score, true)
	if run_score >= 10:
		_try_unlock_badge("score_10")
	if run_score >= 25:
		_try_unlock_badge("score_25")
	if run_score >= 50:
		_try_unlock_badge("score_50")
	if run_score >= 100:
		_try_unlock_badge("score_100")
	if total_c >= 100:
		_try_unlock_badge("cliffs_100")
	if total_c >= 500:
		_try_unlock_badge("cliffs_500")

func record_firefly_collected() -> void:
	fireflies += 1
	var total_f : int = to_int(stats.get("total_fireflies", 0)) + 1
	stats["total_fireflies"] = total_f
	fireflies_changed.emit(fireflies)
	_advance_missions("fireflies", 1, false)
	if total_f >= 10:
		_try_unlock_badge("firefly_10")
	if total_f >= 25:
		_try_unlock_badge("firefly_25")
	if total_f >= 100:
		_try_unlock_badge("firefly_100")

func queue_global_score(score : int) -> void:
	if score > pending_global_score:
		pending_global_score = score
		_save_dirty = true

func get_unsynced_global_score() -> int:
	var local_best : int = maxi(to_int(stats.get("best_score", 0)), pending_global_score)
	if pending_global_score > 0:
		return maxi(pending_global_score, local_best if local_best > synced_global_best else 0)
	if local_best > synced_global_best:
		return local_best
	return 0

func mark_global_score_synced(submitted_score : int) -> void:
	synced_global_best = maxi(synced_global_best, submitted_score)
	if pending_global_score <= submitted_score:
		pending_global_score = 0
	save_game()

func record_run_end(final_score : int) -> void:
	var total_r : int = to_int(stats.get("total_runs", 0)) + 1
	stats["total_runs"] = total_r
	stats["best_score"] = maxi(to_int(stats.get("best_score", 0)), final_score)
	_advance_missions("runs", 1, false)
	_try_unlock_badge("first_flight")
	if total_r >= 10:
		_try_unlock_badge("runs_10")
	if total_r >= 50:
		_try_unlock_badge("runs_50")
	if final_score > 0:
		queue_global_score(final_score)
		if PlayGames is PlayGamesManager:
			var pg : PlayGamesManager = PlayGames
			pg.submit_score(final_score)
	save_game()

func _advance_missions(m_type : String, amount : int, is_max_value : bool) -> void:
	for mission : Dictionary in daily_missions:
		if str(mission.get("type", "")) != m_type:
			continue
		if to_bool(mission.get("completed", false)):
			continue
		var target : int = to_int(mission.get("target", 1))
		var current : int = to_int(mission.get("progress", 0))
		var updated : int = maxi(current, amount) if is_max_value else (current + amount)
		mission["progress"] = mini(updated, target)
		if to_int(mission["progress"]) >= target:
			mission["completed"] = true
			var reward : int = to_int(mission.get("reward", 5))
			fireflies += reward
			fireflies_changed.emit(fireflies)
			mission_completed.emit(str(mission.get("title", "Mission")), reward)
			_save_dirty = true
			if not daily_all_clear_claimed and daily_missions.size() > 0 and get_completed_mission_count() >= daily_missions.size():
				daily_all_clear_claimed = true
				fireflies += DAILY_ALL_CLEAR_BONUS
				fireflies_changed.emit(fireflies)
				mission_completed.emit("ALL 3 MISSIONS CLEAR!", DAILY_ALL_CLEAR_BONUS)
				_save_dirty = true

func get_closest_mission_nudge() -> String:
	var best_ratio : float = -1.0
	var best_text : String = ""
	for mission : Dictionary in daily_missions:
		if to_bool(mission.get("completed", false)):
			continue
		var target : int = maxi(to_int(mission.get("target", 1)), 1)
		var progress : int = to_int(mission.get("progress", 0))
		var left : int = maxi(target - progress, 0)
		if left <= 0:
			continue
		var ratio : float = float(progress) / float(target)
		if ratio > best_ratio:
			best_ratio = ratio
			var reward : int = to_int(mission.get("reward", 5))
			var m_type : String = str(mission.get("type", ""))
			match m_type:
				"cliffs":
					best_text = "%d cliff%s from +%d Fireflies!" % [left, "" if left == 1 else "s", reward]
				"fireflies":
					best_text = "%d firefl%s from +%d bonus!" % [left, "y" if left == 1 else "ies", reward]
				"runs":
					best_text = "%d flight%s from +%d Fireflies!" % [left, "" if left == 1 else "s", reward]
				"best_run":
					best_text = "Reach %d for +%d Fireflies!" % [target, reward]
	return best_text

func _try_unlock_badge(badge_id : String) -> void:
	if badges.has(badge_id):
		return
	badges.append(badge_id)
	if PlayGames is PlayGamesManager:
		var pg : PlayGamesManager = PlayGames
		pg.unlock_achievement_for_badge(badge_id)
	for b : Dictionary in BADGES:
		if str(b.get("id", "")) == badge_id:
			badge_unlocked.emit(str(b.get("title", badge_id)))
			break
	_save_dirty = true

func get_completed_mission_count() -> int:
	var count : int = 0
	for mission : Dictionary in daily_missions:
		if to_bool(mission.get("completed", false)):
			count += 1
	return count

func save() -> Dictionary:
	var save_dict : Dictionary = {
		"High Scores": high_scores,
		"fireflies": fireflies,
		"unlocked_skins": unlocked_skins,
		"selected_skin": selected_skin,
		"streak_days": streak_days,
		"best_streak": best_streak,
		"last_play_date": last_play_date,
		"daily_date": daily_date,
		"daily_missions": daily_missions,
		"daily_all_clear_claimed": daily_all_clear_claimed,
		"stats": stats,
		"badges": badges,
		"pending_global_score": pending_global_score,
		"synced_global_best": synced_global_best,
	}
	return save_dict

func save_game() -> void:
	_save_dirty = false
	var json_string : String = JSON.stringify(save())
	var tmp_file : FileAccess = FileAccess.open(SAVE_TMP_PATH, FileAccess.WRITE)
	if tmp_file == null:
		var direct_file : FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if direct_file == null:
			push_error("Failed to open save file for writing.")
			return
		direct_file.store_line(json_string)
		direct_file.flush()
		direct_file.close()
		return
	tmp_file.store_line(json_string)
	tmp_file.flush()
	tmp_file.close()

	var save_abs : String = ProjectSettings.globalize_path(SAVE_PATH)
	var tmp_abs : String = ProjectSettings.globalize_path(SAVE_TMP_PATH)
	var bak_abs : String = ProjectSettings.globalize_path(SAVE_BAK_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.rename_absolute(save_abs, bak_abs)
	var rename_err : Error = DirAccess.rename_absolute(tmp_abs, save_abs)
	if rename_err != OK:
		var fallback_file : FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if fallback_file != null:
			fallback_file.store_line(json_string)
			fallback_file.flush()
			fallback_file.close()
		else:
			push_error("Failed to finalize atomic save rename: %s" % str(rename_err))

func _load_save_dict_from_file(path : String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var save_file : FileAccess = FileAccess.open(path, FileAccess.READ)
	if save_file == null:
		return {}
	var json_string : String = save_file.get_line()
	save_file.close()
	if json_string.is_empty():
		return {}
	var json : JSON = JSON.new()
	var parse_result : Error = json.parse(json_string)
	if parse_result != OK:
		print("JSON Parse Error: ", json.get_error_message(), " in ", path, " at line ", json.get_error_line())
		return {}
	var saved_data : Variant = json.get_data()
	if saved_data is Dictionary:
		var d : Dictionary = saved_data
		return d
	return {}

func load_game() -> void:
	var saved_dict : Dictionary = _load_save_dict_from_file(SAVE_PATH)
	if saved_dict.is_empty():
		saved_dict = _load_save_dict_from_file(SAVE_BAK_PATH)
		if saved_dict.is_empty():
			return

	var raw_scores : Variant = saved_dict.get("High Scores")
	if raw_scores is Array:
		var raw_list : Array = raw_scores
		var validated : Array[Array] = []
		for entry : Variant in raw_list:
			if entry is Array:
				var entry_arr : Array = entry
				if entry_arr.size() >= 2 and entry_arr[0] is String and (entry_arr[1] is int or entry_arr[1] is float):
					validated.append([entry_arr[0], to_int(entry_arr[1])])
		if not validated.is_empty():
			high_scores = validated

	fireflies = maxi(to_int(saved_dict.get("fireflies", 0)), 0)
	streak_days = maxi(to_int(saved_dict.get("streak_days", 0)), 0)
	best_streak = maxi(to_int(saved_dict.get("best_streak", 0)), 0)
	pending_global_score = maxi(to_int(saved_dict.get("pending_global_score", 0)), 0)
	synced_global_best = maxi(to_int(saved_dict.get("synced_global_best", 0)), 0)
	var raw_last : Variant = saved_dict.get("last_play_date")
	if raw_last is String:
		last_play_date = raw_last
	var raw_daily : Variant = saved_dict.get("daily_date")
	if raw_daily is String:
		daily_date = raw_daily
	daily_all_clear_claimed = to_bool(saved_dict.get("daily_all_clear_claimed", false))
	var raw_skin : Variant = saved_dict.get("selected_skin")
	if raw_skin is String:
		selected_skin = raw_skin

	var raw_unlocked : Variant = saved_dict.get("unlocked_skins")
	if raw_unlocked is Array:
		var skin_arr : Array = raw_unlocked
		var clean_skins : Array[String] = []
		for s : Variant in skin_arr:
			if s is String and not clean_skins.has(s):
				clean_skins.append(s)
		if not clean_skins.has("classic"):
			clean_skins.insert(0, "classic")
		unlocked_skins = clean_skins
	if not unlocked_skins.has(selected_skin):
		selected_skin = "classic"

	var raw_missions : Variant = saved_dict.get("daily_missions")
	if raw_missions is Array:
		var m_list : Array = raw_missions
		var clean_missions : Array[Dictionary] = []
		for m : Variant in m_list:
			if m is Dictionary:
				clean_missions.append(m)
		daily_missions = clean_missions

	var raw_stats : Variant = saved_dict.get("stats")
	if raw_stats is Dictionary:
		var s_dict : Dictionary = raw_stats
		stats["total_runs"] = maxi(to_int(s_dict.get("total_runs", 0)), 0)
		stats["total_cliffs"] = maxi(to_int(s_dict.get("total_cliffs", 0)), 0)
		stats["total_fireflies"] = maxi(to_int(s_dict.get("total_fireflies", 0)), 0)
		stats["best_score"] = maxi(to_int(s_dict.get("best_score", 0)), 0)

	var raw_badges : Variant = saved_dict.get("badges")
	if raw_badges is Array:
		var b_arr : Array = raw_badges
		var clean_badges : Array[String] = []
		for b : Variant in b_arr:
			if b is String and not clean_badges.has(b):
				clean_badges.append(b)
		badges = clean_badges
