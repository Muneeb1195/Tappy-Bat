extends CanvasLayer

class_name GameUI

var get_input : bool = false

@onready var level: Level = get_tree().get_first_node_in_group("Level")
@onready var margin_container : MarginContainer = $Control/MarginContainer
@onready var lose_screen: LoseScreen = $Control/MarginContainer/LoseScreen
@onready var main_menu: MainMenu = $Control/MarginContainer/MainMenu
@onready var pause_menu: PauseMenu = $Control/MarginContainer/PauseMenu
@onready var in_game_ui: InGameUI = $Control/MarginContainer/InGameUI
@onready var high_score: HighScores = $Control/MarginContainer/HighScore
@onready var hub_menu: HubMenu = $Control/MarginContainer/HubMenu
@onready var settings_menu: SettingsMenu = $Control/MarginContainer/SettingsMenu
@onready var points: Label = in_game_ui.points
@onready var game_manager : GM = GameManager

@onready var menus : Array[Control] = [main_menu, lose_screen, pause_menu, in_game_ui, high_score, hub_menu, settings_menu]

var _points_tween : Tween
var _menu_tween : Tween
var _settings_return_menu : Control = null

func _ready() -> void:
	get_tree().quit_on_go_back = false
	_apply_safe_area()
	call_deferred(&"_apply_safe_area")
	get_viewport().size_changed.connect(_apply_safe_area)
	if not Audio.graphics_settings_changed.is_connected(_on_graphics_settings_changed):
		Audio.graphics_settings_changed.connect(_on_graphics_settings_changed)
	if game_manager.auto_start_run:
		game_manager.auto_start_run = false
		_tween_menu(in_game_ui)
	else:
		_tween_menu(main_menu)

	# main menu buttons
	main_menu.play.pressed.connect(_display_in_game_ui)
	main_menu.hub.pressed.connect(_display_hub_menu)
	main_menu.high_scores.pressed.connect(_display_high_scores)
	main_menu.settings.pressed.connect(_display_settings_menu.bind(main_menu))
	main_menu.exit.pressed.connect(_fade_to._quit_game)

	# hub menu button
	hub_menu.back_button.pressed.connect(_display_main_menu)

	# settings menu button
	settings_menu.back_button.pressed.connect(_on_settings_back_pressed)

	# high score button
	high_score.back_button.pressed.connect(_display_main_menu)

	# in game ui buttons
	in_game_ui.pause.pressed.connect(_display_pause_menu)

	# pause menu buttons
	pause_menu.resume.pressed.connect(_display_in_game_ui)
	pause_menu.restart.pressed.connect(_on_quick_restart_pressed)
	pause_menu.settings.pressed.connect(_display_settings_menu.bind(pause_menu))
	pause_menu.exit_button.pressed.connect(_fade_to._quit_game)
	pause_menu.main_menu.pressed.connect(_on_home_pressed)

	# lose screen buttons
	lose_screen.exit_button.pressed.connect(_fade_to._quit_game)
	lose_screen.home_button.pressed.connect(_on_home_pressed)
	lose_screen.restart.pressed.connect(_on_quick_restart_pressed)

func _display_main_menu() -> void:
	Audio.play_tap()
	main_menu.refresh_status()
	_tween_menu(main_menu)

func _display_hub_menu() -> void:
	Audio.play_tap()
	hub_menu.refresh()
	_tween_menu(hub_menu)

func _display_high_scores() -> void:
	Audio.play_tap()
	high_score.refresh()
	_tween_menu(high_score)

func _display_settings_menu(return_to : Control) -> void:
	Audio.play_tap()
	_settings_return_menu = return_to
	settings_menu.refresh()
	_tween_menu(settings_menu)

func _on_settings_back_pressed() -> void:
	if _settings_return_menu == pause_menu:
		Audio.play_tap()
		_tween_menu(pause_menu)
	else:
		_display_main_menu()

func _display_in_game_ui() -> void:
	if pause_menu.visible:
		Audio.play_pause(false)
		if is_instance_valid(level) and is_instance_valid(level.player):
			level.player.apply_unpause_grace()
	else:
		Audio.play_tap()
	_tween_menu(in_game_ui)

func _display_pause_menu() -> void:
	Audio.play_pause(true)
	_tween_menu(pause_menu)

func _display_lose_screen() -> void:
	Audio.play_game_over()
	lose_screen.prepare_for_score(level.points, level.get_run_fireflies())
	_tween_menu(lose_screen)

func _on_quick_restart_pressed() -> void:
	game_manager.auto_start_run = true
	_on_restart_pressed()

func _on_home_pressed() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_hide()
	game_manager.auto_start_run = false
	_on_restart_pressed()

func _on_restart_pressed() -> void:
	Audio.play_tap()
	_fade_to._reload_level()
	game_manager.level_points = 0

func _display_points(value : int) -> void:
	points.text = "%1d" % [value]
	if value <= 0:
		return
	points.pivot_offset = points.size * 0.5
	if _points_tween != null and _points_tween.is_valid():
		_points_tween.kill()
	_points_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_points_tween.tween_property(points, "scale", Vector2.ONE, 0.18).from(Vector2(1.28, 1.28))

func _tween_menu(s_node : Control) -> void:
	for menu : Control in menus:
		if menu.visible:
			menu.hide()

	var keep_paused : bool = (s_node == settings_menu and _settings_return_menu == pause_menu)
	if s_node == pause_menu or keep_paused:
		_fade_to._pause_game()
	elif s_node == lose_screen:
		get_tree().paused = false
		_fade_to._black()
	elif s_node == hub_menu or s_node == high_score or s_node == settings_menu:
		get_tree().paused = false
		_fade_to._dim()
	else:
		_fade_to._unpause_game()
	Audio.set_music_ducked(s_node == pause_menu or keep_paused)

	if s_node == in_game_ui:
		get_input = true
	else:
		get_input = false

	var is_modal : bool = (s_node != main_menu and s_node != in_game_ui)
	if _menu_tween != null and _menu_tween.is_valid():
		_menu_tween.kill()
	_menu_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_menu_tween.tween_callback(s_node.show)
	_menu_tween.tween_callback(_focus_menu.bind(s_node))
	_menu_tween.tween_property(s_node, "modulate:a", 1.0, 0.22).from(0.0)
	if is_modal:
		s_node.pivot_offset = s_node.size * 0.5
		_menu_tween.parallel().tween_property(s_node, "scale", Vector2.ONE, 0.22).from(Vector2(0.94, 0.94))
	else:
		s_node.scale = Vector2.ONE

func _focus_menu(s_node : Control) -> void:
	if s_node == main_menu:
		main_menu.play.grab_focus()
	elif s_node == hub_menu:
		hub_menu.back_button.grab_focus()
	elif s_node == settings_menu:
		settings_menu.back_button.grab_focus()
	elif s_node == pause_menu:
		pause_menu.resume.grab_focus()
	elif s_node == high_score:
		high_score.back_button.grab_focus()
	elif s_node == lose_screen:
		lose_screen.restart.grab_focus()

func _on_graphics_settings_changed() -> void:
	call_deferred(&"_apply_safe_area")

func _apply_safe_area() -> void:
	var viewport_size : Vector2 = get_viewport().get_visible_rect().size
	var extra_x : int = maxi(0, roundi((viewport_size.x - 540.0) * 0.5))
	var extra_y : int = maxi(0, roundi((viewport_size.y - 1170.0) * 0.5))
	var inset_left : int = 0
	var inset_top : int = 0
	var inset_right : int = 0
	var inset_bottom : int = 0
	var scale_x : float = 1.0
	var scale_y : float = 1.0
	var safe_area : Rect2i = DisplayServer.get_display_safe_area()
	var window_size : Vector2i = DisplayServer.window_get_size()
	if window_size.x > 0 and window_size.y > 0 and safe_area.size.x > 0 and safe_area.size.y > 0:
		scale_x = viewport_size.x / float(window_size.x)
		scale_y = viewport_size.y / float(window_size.y)
		inset_left = roundi(float(safe_area.position.x) * scale_x)
		inset_top = roundi(float(safe_area.position.y) * scale_y)
		inset_right = roundi(float(window_size.x - safe_area.end.x) * scale_x)
		inset_bottom = roundi(float(window_size.y - safe_area.end.y) * scale_y)

	# Keep MarginContainer top at 0 so InGameUI sits inside the status-bar zone.
	var hud_w : float = maxf(320.0, viewport_size.x - float(extra_x * 2))
	var cutout_bottom : int = 0
	var top_cutouts : Array[Rect2] = []
	if window_size.x > 0 and window_size.y > 0:
		var cutouts : Array[Rect2] = DisplayServer.get_display_cutouts()
		for raw_c : Rect2 in cutouts:
			var c : Rect2 = Rect2(
				raw_c.position.x * scale_x - float(extra_x),
				raw_c.position.y * scale_y,
				raw_c.size.x * scale_x,
				raw_c.size.y * scale_y
			)
			if c.position.y < viewport_size.y * 0.15 and c.size.x > 0.0 and c.size.y > 0.0:
				top_cutouts.append(c)
				cutout_bottom = maxi(cutout_bottom, roundi(c.end.y))

	var status_bar_h : int = 64
	if OS.get_name() == "Android" and (inset_top > 0 or cutout_bottom > 0):
		status_bar_h = maxi(48, maxi(inset_top, cutout_bottom))

	if is_instance_valid(main_menu):
		var menu_top : int = 48
		if OS.get_name() == "Android" and (inset_top > 0 or cutout_bottom > 0):
			menu_top = maxi(48, status_bar_h + 24)
		main_menu.apply_safe_top(menu_top)

	var corner_x : int = 12
	if OS.get_name() == "Android" and inset_top > 0:
		corner_x = clampi(roundi(float(inset_top) * 0.35), 16, 28)

	var row_h : int = 72
	var row_top : int = 12
	if OS.get_name() == "Android" and (inset_top > 0 or cutout_bottom > 0):
		row_top = maxi(16, corner_x)
	var shadow_h : int = maxi(status_bar_h, row_top + row_h + 16)

	var left_pad : int = maxi(corner_x, inset_left)
	var right_pad : int = maxi(corner_x, inset_right)

	var pause_w : float = roundf(float(row_h - 2) * (32.0 / 17.0))
	var points_w : float = 92.0
	var ff_w : float = 112.0

	var pause_left : float = float(left_pad)
	var points_right : float = hud_w - float(right_pad)
	var ff_center_x : float = hud_w * 0.5

	# Shift HUD items horizontally to avoid top cutouts without pushing them down.
	for c : Rect2 in top_cutouts:
		var c_mid : float = c.position.x + c.size.x * 0.5
		if c_mid < hud_w * 0.33:
			pause_left = maxf(pause_left, c.end.x + 8.0)
		elif c_mid > hud_w * 0.67:
			points_right = minf(points_right, c.position.x - 8.0)
		else:
			var right_slot_left : float = c.end.x + 8.0
			var right_slot_right : float = points_right - points_w - 8.0
			if right_slot_right - right_slot_left >= 64.0:
				ff_center_x = maxf(right_slot_left + ff_w * 0.5, right_slot_right - ff_w * 0.5)
			else:
				var left_slot_left : float = pause_left + pause_w + 8.0
				var left_slot_right : float = c.position.x - 8.0
				ff_center_x = (left_slot_left + left_slot_right) * 0.5

	var ff_min_center : float = pause_left + pause_w + 6.0 + ff_w * 0.5
	var ff_max_center : float = points_right - points_w - 6.0 - ff_w * 0.5
	if ff_min_center <= ff_max_center:
		ff_center_x = clampf(ff_center_x, ff_min_center, ff_max_center)

	margin_container.add_theme_constant_override(&"margin_left", extra_x)
	margin_container.add_theme_constant_override(&"margin_top", 0)
	margin_container.add_theme_constant_override(&"margin_right", extra_x)
	margin_container.add_theme_constant_override(&"margin_bottom", maxi(corner_x + extra_y, inset_bottom))

	if is_instance_valid(in_game_ui):
		in_game_ui.apply_hud_layout(
			row_top,
			row_h,
			roundi(pause_left),
			roundi(pause_w),
			roundi(ff_center_x),
			roundi(ff_w),
			roundi(hud_w - points_right),
			roundi(points_w),
			shadow_h,
			extra_x
		)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			if in_game_ui.visible:
				_display_pause_menu()
		NOTIFICATION_APPLICATION_RESUMED:
			_apply_safe_area()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_handle_back_request()

func _handle_back_request() -> void:
	if in_game_ui.visible:
		_display_pause_menu()
	elif pause_menu.visible:
		_display_in_game_ui()
	elif hub_menu.visible:
		_display_main_menu()
	elif high_score.visible:
		_display_main_menu()
	elif settings_menu.visible:
		_on_settings_back_pressed()
	elif lose_screen.visible:
		_on_home_pressed()
	elif main_menu.visible:
		_fade_to._quit_game()
