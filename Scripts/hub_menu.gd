extends Control

class_name HubMenu

const FLY_PING_PONG : Array[int] = [0, 1, 2, 3, 2, 1]
const PREVIEW_FPS : float = 12.0

@onready var back_button : Button = %BackButton
@onready var header_label : Label = %HeaderLabel
@onready var missions_tab : Button = %MissionsTab
@onready var skins_tab : Button = %SkinsTab
@onready var skins_preview_card : PanelContainer = %SkinsPreviewCard
@onready var preview_glow : TextureRect = %PreviewGlow
@onready var preview_bat : TextureRect = %PreviewBat
@onready var preview_name_label : Label = %PreviewNameLabel
@onready var preview_status_label : Label = %PreviewStatusLabel
@onready var preview_action_btn : Button = %PreviewActionBtn
@onready var missions_scroll : ScrollContainer = %MissionsScroll
@onready var missions_panel : VBoxContainer = %MissionsPanel
@onready var skins_scroll : ScrollContainer = %SkinsScroll
@onready var skins_panel : VBoxContainer = %SkinsPanel

var _active_tab : int = 0
var _preview_skin_id : String = "classic"
var _preview_atlas : AtlasTexture = null
var _preview_anim_time : float = 0.0
var _preview_base_y : float = 2.0

func _ready() -> void:
	missions_tab.pressed.connect(_select_tab.bind(0))
	skins_tab.pressed.connect(_select_tab.bind(1))
	preview_action_btn.pressed.connect(_on_preview_action_pressed)
	_preview_base_y = preview_bat.position.y
	_preview_atlas = AtlasTexture.new()
	_preview_atlas.region = Rect2(0.0, 0.0, 64.0, 64.0)
	preview_bat.texture = _preview_atlas
	_apply_tab_visibility()

func _process(delta : float) -> void:
	if not visible or _active_tab != 1 or _preview_atlas == null:
		return
	_preview_anim_time += delta
	var step : int = int(floor(_preview_anim_time * PREVIEW_FPS)) % FLY_PING_PONG.size()
	_preview_atlas.region = Rect2(float(FLY_PING_PONG[step] * 64), 0.0, 64.0, 64.0)
	preview_bat.position.y = _preview_base_y + sin(_preview_anim_time * 4.5) * 4.0
	preview_glow.modulate.a = 0.38 + sin(_preview_anim_time * 3.2) * 0.12

func refresh() -> void:
	header_label.text = "STREAK: %dd | FIREFLIES: %d" % [GameManager.streak_days, GameManager.fireflies]
	if _preview_skin_id.is_empty():
		_preview_skin_id = GameManager.selected_skin
	_rebuild_missions()
	_rebuild_skins()
	_apply_tab_visibility()
	_update_skin_preview()

func _select_tab(idx : int) -> void:
	Audio.play_tap()
	_active_tab = idx
	_apply_tab_visibility()

func _apply_tab_visibility() -> void:
	missions_scroll.visible = (_active_tab == 0)
	skins_scroll.visible = (_active_tab == 1)
	skins_preview_card.visible = (_active_tab == 1)
	missions_tab.modulate = Color.WHITE
	skins_tab.modulate = Color.WHITE
	missions_tab.theme_type_variation = &"PrimaryButton" if _active_tab == 0 else &""
	skins_tab.theme_type_variation = &"PrimaryButton" if _active_tab == 1 else &""
	if _active_tab == 1:
		_update_skin_preview()

func _select_preview_skin(skin_id : String) -> void:
	Audio.play_tap()
	_preview_skin_id = skin_id
	_preview_anim_time = 0.0
	_update_skin_preview()
	_rebuild_skins()

func _update_skin_preview() -> void:
	if _preview_atlas == null:
		return
	var skin : Dictionary = GameManager.get_skin_data(_preview_skin_id)
	var resolved_id : String = str(skin.get("id", "classic"))
	_preview_skin_id = resolved_id
	var fly_res : Resource = load(str(skin.get("fly_tex", "res://Assets/Player/Fly.png")))
	if fly_res is Texture2D:
		_preview_atlas.atlas = fly_res as Texture2D
	var light_val : Variant = skin.get("light", Color(1.0, 0.9, 0.75, 1.0))
	if light_val is Color:
		var lc : Color = light_val
		preview_glow.modulate = Color(lc.r, lc.g, lc.b, 0.42)
	preview_name_label.text = str(skin.get("name", "Cave Classic"))

	var cost : int = GameManager.to_int(skin.get("cost", 0))
	var unlocked : bool = GameManager.is_skin_unlocked(resolved_id)
	var equipped : bool = (GameManager.selected_skin == resolved_id)

	if equipped:
		preview_status_label.text = "Equipped"
		preview_status_label.add_theme_color_override(&"font_color", Color(0.55, 0.95, 0.65, 1.0))
		preview_action_btn.text = "Equipped"
		preview_action_btn.disabled = true
		preview_action_btn.theme_type_variation = &""
	elif unlocked:
		preview_status_label.text = "Owned"
		preview_status_label.add_theme_color_override(&"font_color", Color(0.96, 0.92, 0.82, 1.0))
		preview_action_btn.text = "Equip"
		preview_action_btn.disabled = false
		preview_action_btn.theme_type_variation = &"PrimaryButton"
	elif GameManager.fireflies >= cost:
		preview_status_label.text = "Ready to unlock! (%d)" % cost
		preview_status_label.add_theme_color_override(&"font_color", Color(1.0, 0.86, 0.42, 1.0))
		preview_action_btn.text = "Buy %d" % cost
		preview_action_btn.disabled = false
		preview_action_btn.theme_type_variation = &"PrimaryButton"
	else:
		preview_status_label.text = "Need %d more Fireflies" % (cost - GameManager.fireflies)
		preview_status_label.add_theme_color_override(&"font_color", Color(0.72, 0.68, 0.80, 1.0))
		preview_action_btn.text = "Buy %d" % cost
		preview_action_btn.disabled = true
		preview_action_btn.theme_type_variation = &""

func _on_preview_action_pressed() -> void:
	if GameManager.unlock_or_select_skin(_preview_skin_id):
		Audio.play_record()
		refresh()
	else:
		Audio.play_tap()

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
		row.add_theme_constant_override(&"separation", 8)

		var desc : Label = Label.new()
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override(&"font_size", 24)
		desc.text = "%s (%d/%d)" % [m_title, prog, target]

		var status_lbl : Label = Label.new()
		status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		status_lbl.add_theme_font_size_override(&"font_size", 24)
		if done:
			status_lbl.text = "DONE"
			status_lbl.add_theme_color_override(&"font_color", Color(0.55, 0.95, 0.65, 1.0))
		else:
			status_lbl.text = "+%d" % reward
			status_lbl.add_theme_color_override(&"font_color", Color(1.0, 0.86, 0.42, 1.0))

		row.add_child(desc)
		row.add_child(status_lbl)
		missions_panel.add_child(row)

func _rebuild_skins() -> void:
	for child : Node in skins_panel.get_children():
		child.queue_free()

	for skin : Dictionary in GameManager.SKINS:
		var skin_id : String = str(skin.get("id", "classic"))
		var skin_name : String = str(skin.get("name", "Classic"))
		var cost : int = GameManager.to_int(skin.get("cost", 0))
		var unlocked : bool = GameManager.is_skin_unlocked(skin_id)
		var equipped : bool = (GameManager.selected_skin == skin_id)
		var viewing : bool = (skin_id == _preview_skin_id)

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

		var info_box : VBoxContainer = VBoxContainer.new()
		info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info_box.add_theme_constant_override(&"separation", 0)

		var name_lbl : Label = Label.new()
		name_lbl.clip_text = true
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_lbl.add_theme_font_size_override(&"font_size", 24)
		name_lbl.text = skin_name

		var sub_lbl : Label = Label.new()
		sub_lbl.clip_text = true
		sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sub_lbl.add_theme_font_size_override(&"font_size", 18)
		if equipped:
			sub_lbl.text = "Equipped"
			sub_lbl.add_theme_color_override(&"font_color", Color(1.0, 0.85, 0.40, 1.0))
		elif unlocked:
			sub_lbl.text = "Owned"
			sub_lbl.add_theme_color_override(&"font_color", Color(0.55, 0.95, 0.65, 1.0))
		else:
			sub_lbl.text = "%d Fireflies" % cost
			sub_lbl.add_theme_color_override(
				&"font_color",
				Color(0.968627, 0.843137, 0.592157, 1.0) if GameManager.fireflies >= cost else Color(0.69, 0.65, 0.75, 1.0)
			)

		info_box.add_child(name_lbl)
		info_box.add_child(sub_lbl)

		var btn : Button = Button.new()
		btn.custom_minimum_size = Vector2(106, 42)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.add_theme_font_size_override(&"font_size", 22)
		btn.text = "Viewing" if viewing else "Preview"
		btn.theme_type_variation = &"PrimaryButton" if viewing else &""
		btn.pressed.connect(_select_preview_skin.bind(skin_id))

		row.add_child(preview)
		row.add_child(info_box)
		row.add_child(btn)
		skins_panel.add_child(row)
