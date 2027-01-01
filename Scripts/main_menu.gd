extends Control

class_name MainMenu

@onready var play: Button = $VBoxContainer/Play
@onready var title_label: Label = $Label
@onready var hub: Button = $VBoxContainer/GridContainer/Hub
@onready var high_scores: Button = $VBoxContainer/GridContainer/HighScores
@onready var settings: Button = $VBoxContainer/GridContainer/Settings
@onready var exit: Button = $VBoxContainer/GridContainer/Exit
@onready var status_label: Label = $StatusLabel

func _ready() -> void:
	refresh_status()

func refresh_status() -> void:
	if GameManager.daily_bonus_claimed_today > 0:
		status_label.text = "DAY %d STREAK! +%d FIREFLIES!" % [GameManager.streak_days, GameManager.daily_bonus_claimed_today]
		GameManager.daily_bonus_claimed_today = 0
	else:
		status_label.text = "Streak: %dd  |  Fireflies: %d" % [GameManager.streak_days, GameManager.fireflies]

	if GameManager.can_afford_any_locked_skin():
		hub.text = "Daily & Skins *"
		hub.add_theme_color_override(&"font_color", Color(1.0, 0.94, 0.58, 1.0))
	else:
		hub.text = "Daily & Skins"
		hub.remove_theme_color_override(&"font_color")

func apply_safe_top(top_px : int) -> void:
	if is_instance_valid(title_label):
		title_label.offset_top = float(top_px)
		title_label.offset_bottom = float(top_px + 84)
	if is_instance_valid(status_label):
		status_label.offset_top = float(top_px + 86)
		status_label.offset_bottom = float(top_px + 118)
