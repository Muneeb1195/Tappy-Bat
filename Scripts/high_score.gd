extends Control

class_name HighScores

@onready var title_label: Label = $TextureRect/MarginContainer/TitleLabel
@onready var v_box: VBoxContainer = %VBoxContainer
@onready var back_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton
@onready var toggle_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/MainMenu
@onready var toggle_label: Label = $TextureRect/MarginContainer/HBoxContainer/MainMenu/Label

var _showing_stats : bool = false

func _ready() -> void:
	toggle_button.pressed.connect(_on_toggle_pressed)
	refresh()

func _on_toggle_pressed() -> void:
	Audio.play_tap()
	_showing_stats = not _showing_stats
	refresh()

func refresh() -> void:
	for child : Node in v_box.get_children():
		child.queue_free()

	if _showing_stats:
		title_label.text = "Stats & Badges"
		toggle_label.text = "Scores"
		_add_line("Best: %d   Flights: %d" % [GameManager.to_int(GameManager.stats.get("best_score", 0)), GameManager.to_int(GameManager.stats.get("total_runs", 0))], 28, Color.WHITE)
		_add_line("Cliffs: %d   Fireflies: %d" % [GameManager.to_int(GameManager.stats.get("total_cliffs", 0)), GameManager.to_int(GameManager.stats.get("total_fireflies", 0))], 28, Color.WHITE)
		_add_line("Best Streak: %dd" % GameManager.best_streak, 28, Color(0.968627, 0.843137, 0.592157, 1))
		_add_line("Badges (%d/%d):" % [GameManager.badges.size(), GameManager.BADGES.size()], 28, Color(0.792157, 0.129412, 0.427451, 1))
		for b : Dictionary in GameManager.BADGES:
			var b_id : String = str(b.get("id", ""))
			if GameManager.badges.has(b_id):
				_add_line("* %s" % str(b.get("title", "")), 26, Color(0.88, 0.92, 1.0, 1.0))
		for b : Dictionary in GameManager.BADGES:
			var b_id : String = str(b.get("id", ""))
			if not GameManager.badges.has(b_id):
				_add_line("[Locked] %s (%s)" % [str(b.get("title", "")), str(b.get("desc", ""))], 26, Color(0.72, 0.70, 0.78, 0.85))
	else:
		title_label.text = "High Score:"
		toggle_label.text = "Stats"
		for i : int in range(GameManager.high_scores.size()):
			var h_s_arr : Array = GameManager.high_scores[i]
			var text : String = "%d. %s - %02d" % [i + 1, str(h_s_arr[0]).strip_edges(), GameManager.to_int(h_s_arr[1])]
			_add_line(text, 28, Color.WHITE)

func _add_line(text : String, font_size : int, color : Color) -> void:
	var label : Label = Label.new()
	label.text = text
	label.label_settings = LabelSettings.new()
	label.label_settings.font_size = font_size
	label.label_settings.font_color = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v_box.add_child(label)
