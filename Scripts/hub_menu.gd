extends Control

class_name HubMenu

@onready var back_button : TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton
@onready var header_label : Label = %HeaderLabel
@onready var missions_tab : TextureButton = %MissionsTab
@onready var skins_tab : TextureButton = %SkinsTab
@onready var audio_tab : TextureButton = %AudioTab
@onready var missions_scroll : ScrollContainer = %MissionsScroll
@onready var missions_panel : VBoxContainer = %MissionsPanel
@onready var skins_scroll : ScrollContainer = %SkinsScroll
@onready var skins_panel : VBoxContainer = %SkinsPanel
@onready var audio_panel : VBoxContainer = %AudioPanel
@onready var music_slider : HSlider = %HubMusicSlider
@onready var sfx_slider : HSlider = %HubSfxSlider
@onready var next_track_button : TextureButton = %NextTrackButton
@onready var haptics_button : TextureButton = %HapticsButton
@onready var haptics_label : Label = $TextureRect/MarginContainer/ContentVBox/AudioPanel/AudioButtonsRow/HapticsButton/Label

var _active_tab : int = 0

func _ready() -> void:
	missions_tab.pressed.connect(_select_tab.bind(0))
	skins_tab.pressed.connect(_select_tab.bind(1))
	audio_tab.pressed.connect(_select_tab.bind(2))

	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	music_slider.drag_ended.connect(_on_slider_drag_ended)
	sfx_slider.drag_ended.connect(_on_slider_drag_ended)
	music_slider.focus_exited.connect(_on_slider_focus_exited)
	sfx_slider.focus_exited.connect(_on_slider_focus_exited)
	next_track_button.pressed.connect(_on_next_track_pressed)
	haptics_button.pressed.connect(_on_haptics_pressed)
	refresh()

func refresh() -> void:
	header_label.text = "STREAK: %dd | FIREFLIES: %d" % [GameManager.streak_days, GameManager.fireflies]
	music_slider.set_value_no_signal(Audio.get_bus_volume_linear(&"Music"))
	sfx_slider.set_value_no_signal(Audio.get_bus_volume_linear(&"SFX"))
	haptics_label.text = "Vibe: ON" if Audio.haptics_enabled else "Vibe: OFF"
	_rebuild_missions()
	_rebuild_skins()
	_apply_tab_visibility()

func _select_tab(idx : int) -> void:
	Audio.play_tap()
	_active_tab = idx
	_apply_tab_visibility()

func _apply_tab_visibility() -> void:
	missions_scroll.visible = (_active_tab == 0)
	skins_scroll.visible = (_active_tab == 1)
	audio_panel.visible = (_active_tab == 2)
	missions_tab.modulate = Color(1.0, 0.9, 0.65, 1.0) if _active_tab == 0 else Color(0.8, 0.8, 0.8, 1.0)
	skins_tab.modulate = Color(1.0, 0.9, 0.65, 1.0) if _active_tab == 1 else Color(0.8, 0.8, 0.8, 1.0)
	audio_tab.modulate = Color(1.0, 0.9, 0.65, 1.0) if _active_tab == 2 else Color(0.8, 0.8, 0.8, 1.0)

func _rebuild_missions() -> void:
	for child : Node in missions_panel.get_children():
		child.queue_free()
	var title_lbl : Label = Label.new()
	title_lbl.text = "Daily Missions:"
	title_lbl.add_theme_font_size_override(&"font_size", 28)
	title_lbl.add_theme_color_override(&"font_color", Color(0.968627, 0.843137, 0.592157, 1))
	missions_panel.add_child(title_lbl)

	for m : Dictionary in GameManager.daily_missions:
		var m_title : String = str(m.get("title", ""))
		var prog : int = GameManager.to_int(m.get("progress", 0))
		var target : int = GameManager.to_int(m.get("target", 1))
		var reward : int = GameManager.to_int(m.get("reward", 5))
		var done : bool = GameManager.to_bool(m.get("completed", false))

		var row : HBoxContainer = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var desc : Label = Label.new()
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc.add_theme_font_size_override(&"font_size", 26)
		desc.text = "%s (%d/%d)" % [m_title, prog, target]

		var status_lbl : Label = Label.new()
		status_lbl.add_theme_font_size_override(&"font_size", 26)
		if done:
			status_lbl.text = "DONE"
			status_lbl.add_theme_color_override(&"font_color", Color(0.55, 0.95, 0.65, 1.0))
		else:
			status_lbl.text = "+%d" % reward
			status_lbl.add_theme_color_override(&"font_color", Color(1.0, 0.86, 0.42, 1.0))

		row.add_child(desc)
		row.add_child(status_lbl)
		missions_panel.add_child(row)

func _make_skin_btn_style(bg : Color, border : Color) -> StyleBoxFlat:
	var sb : StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	return sb

func _rebuild_skins() -> void:
	for child : Node in skins_panel.get_children():
		child.queue_free()

	var style_normal : StyleBoxFlat = _make_skin_btn_style(Color(0.784, 0.275, 0.196, 0.92), Color(0.969, 0.843, 0.592, 1.0))
	var style_hover : StyleBoxFlat = _make_skin_btn_style(Color(0.88, 0.35, 0.24, 1.0), Color(1.0, 0.92, 0.72, 1.0))
	var style_disabled : StyleBoxFlat = _make_skin_btn_style(Color(0.32, 0.20, 0.24, 0.65), Color(0.65, 0.55, 0.45, 0.6))

	for skin : Dictionary in GameManager.SKINS:
		var skin_id : String = str(skin.get("id", "classic"))
		var skin_name : String = str(skin.get("name", "Classic"))
		var cost : int = GameManager.to_int(skin.get("cost", 0))
		var unlocked : bool = GameManager.is_skin_unlocked(skin_id)
		var equipped : bool = (GameManager.selected_skin == skin_id)

		var row : HBoxContainer = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override(&"separation", 8)

		var preview : TextureRect = TextureRect.new()
		preview.custom_minimum_size = Vector2(44, 44)
		preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var bat_res : Resource = load(str(skin.get("bat_tex", "res://Assets/Player/Bat.png")))
		if bat_res is Texture2D:
			preview.texture = bat_res as Texture2D

		var name_lbl : Label = Label.new()
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		name_lbl.add_theme_font_size_override(&"font_size", 28)
		name_lbl.text = skin_name

		var btn : Button = Button.new()
		btn.custom_minimum_size = Vector2(104, 34)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.add_theme_font_size_override(&"font_size", 26)
		btn.add_theme_stylebox_override(&"normal", style_normal)
		btn.add_theme_stylebox_override(&"hover", style_hover)
		btn.add_theme_stylebox_override(&"pressed", style_hover)
		btn.add_theme_stylebox_override(&"disabled", style_disabled)
		if equipped:
			btn.text = "Equipped"
			btn.disabled = true
		elif unlocked:
			btn.text = "Equip"
		else:
			btn.text = "Buy %d" % cost
			btn.disabled = GameManager.fireflies < cost
		btn.pressed.connect(_on_skin_button_pressed.bind(skin_id))

		row.add_child(preview)
		row.add_child(name_lbl)
		row.add_child(btn)
		skins_panel.add_child(row)

func _on_skin_button_pressed(skin_id : String) -> void:
	if GameManager.unlock_or_select_skin(skin_id):
		Audio.play_record()
		refresh()
	else:
		Audio.play_tap()

func _on_music_changed(value : float) -> void:
	Audio.set_bus_volume_linear(&"Music", value)

func _on_sfx_changed(value : float) -> void:
	Audio.set_bus_volume_linear(&"SFX", value)

func _on_slider_drag_ended(_changed : bool) -> void:
	Audio.save_audio_settings()

func _on_slider_focus_exited() -> void:
	Audio.save_audio_settings()

func _on_next_track_pressed() -> void:
	Audio.play_tap()
	Audio.skip_to_next_track()

func _on_haptics_pressed() -> void:
	Audio.haptics_enabled = not Audio.haptics_enabled
	Audio.save_audio_settings()
	Audio.play_tap()
	if Audio.haptics_enabled:
		Audio.vibrate(20, 0.4)
	haptics_label.text = "Vibe: ON" if Audio.haptics_enabled else "Vibe: OFF"
