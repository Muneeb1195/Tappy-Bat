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
@onready var points: Label = in_game_ui.points
@onready var game_manager : GM = GameManager

@onready var menus : Array[Control] = [main_menu, lose_screen, pause_menu, in_game_ui, high_score]

var _points_tween : Tween
var _menu_tween : Tween

func _ready() -> void:
	get_tree().quit_on_go_back = false
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	_tween_menu(main_menu)
	
	# main menu buttons
	main_menu.play.pressed.connect(_display_in_game_ui)
	main_menu.high_scores.pressed.connect(_display_high_scores)
	main_menu.exit.pressed.connect(_fade_to._quit_game)
	
	#high Score button
	high_score.back_button.pressed.connect(_display_main_menu)
	
	# in game ui buttons
	in_game_ui.pause.pressed.connect(_display_pause_menu)
	
	# pause menu buttons
	pause_menu.resume.pressed.connect(_display_in_game_ui)
	pause_menu.exit_button.pressed.connect(_fade_to._quit_game)
	pause_menu.main_menu.pressed.connect(_on_restart_pressed)
	
	# lose screen buttons
	lose_screen.exit_button.pressed.connect(_fade_to._quit_game)
	lose_screen.restart.pressed.connect(_on_restart_pressed)

func _display_main_menu() -> void:
	Audio.play_tap()
	_tween_menu(main_menu)

func _display_high_scores() -> void:
	Audio.play_tap()
	high_score.refresh()
	_tween_menu(high_score)

func _display_in_game_ui() -> void:
	Audio.play_tap()
	_tween_menu(in_game_ui)

func _display_pause_menu() -> void:
	Audio.play_tap()
	_tween_menu(pause_menu)

func _display_lose_screen() -> void:
	Audio.game_over.play()
	lose_screen.prepare_for_score(level.points)
	_tween_menu(lose_screen)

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
	
	if s_node == pause_menu:
		_fade_to._pause_game()
	elif s_node == lose_screen:
		get_tree().paused = false
		_fade_to._black()
	else:
		_fade_to._unpause_game()
	Audio.set_music_ducked(s_node == pause_menu)
	
	if s_node == in_game_ui: 
		get_input = true
	else: 
		get_input = false
	
	if _menu_tween != null and _menu_tween.is_valid():
		_menu_tween.kill()
	_menu_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_menu_tween.tween_callback(s_node.show)
	_menu_tween.tween_callback(_focus_menu.bind(s_node))
	_menu_tween.tween_property(s_node, "modulate:a", 1.0, 0.25).from(0.0)

func _focus_menu(s_node : Control) -> void:
	if s_node == main_menu:
		main_menu.play.grab_focus()
	elif s_node == pause_menu:
		pause_menu.resume.grab_focus()
	elif s_node == high_score:
		high_score.back_button.grab_focus()
	elif s_node == lose_screen:
		lose_screen.restart.grab_focus()

func _apply_safe_area() -> void:
	var viewport_size : Vector2 = get_viewport().get_visible_rect().size
	var extra_x : int = maxi(0, roundi((viewport_size.x - 540.0) * 0.5))
	var extra_y : int = maxi(0, roundi((viewport_size.y - 1170.0) * 0.5))
	var inset_left : int = 0
	var inset_top : int = 0
	var inset_right : int = 0
	var inset_bottom : int = 0
	var safe_area : Rect2i = DisplayServer.get_display_safe_area()
	var window_size : Vector2i = DisplayServer.window_get_size()
	if window_size.x > 0 and window_size.y > 0 and safe_area.size.x > 0 and safe_area.size.y > 0:
		var scale_x : float = viewport_size.x / float(window_size.x)
		var scale_y : float = viewport_size.y / float(window_size.y)
		inset_left = roundi(float(safe_area.position.x) * scale_x)
		inset_top = roundi(float(safe_area.position.y) * scale_y)
		inset_right = roundi(float(window_size.x - safe_area.end.x) * scale_x)
		inset_bottom = roundi(float(window_size.y - safe_area.end.y) * scale_y)
	margin_container.add_theme_constant_override(&"margin_left", maxi(5 + extra_x, inset_left))
	margin_container.add_theme_constant_override(&"margin_top", maxi(16 + extra_y, inset_top))
	margin_container.add_theme_constant_override(&"margin_right", maxi(5 + extra_x, inset_right))
	margin_container.add_theme_constant_override(&"margin_bottom", maxi(5 + extra_y, inset_bottom))

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			if in_game_ui.visible:
				_display_pause_menu()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_handle_back_request()

func _handle_back_request() -> void:
	if in_game_ui.visible:
		_display_pause_menu()
	elif pause_menu.visible:
		_display_in_game_ui()
	elif high_score.visible:
		_display_main_menu()
	elif main_menu.visible:
		_fade_to._quit_game()
