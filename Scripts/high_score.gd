extends Control

class_name HighScores

@onready var v_box: VBoxContainer = $TextureRect/MarginContainer/VBoxContainer
@onready var back_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton

func _ready() -> void:
	refresh()

func refresh() -> void:
	for child : Node in v_box.get_children():
		child.queue_free()
	for i : int in range(GameManager.high_scores.size()):
		var label : Label = Label.new()
		var h_s_arr : Array = GameManager.high_scores[i]
		label.text = "%d. %s - %02d" % [i + 1, str(h_s_arr[0]).strip_edges(), GameManager.to_int(h_s_arr[1])]
		label.label_settings = LabelSettings.new()
		label.label_settings.font_size = 32
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_FILL
		v_box.add_child(label)
