extends Node

class_name AdManager

## Decoupled AdMob backend scaffold (Interstitial + Rewarded).
## Feature-flagged OFF by default (`ads_enabled = false`) so the game stays
## 100% offline and ad-free until you install the Poing AdMob v5 plugin
## and flip `ads_enabled = true`.

signal initialized(success : bool)
signal interstitial_loaded()
signal interstitial_closed()
signal rewarded_loaded()
signal rewarded_earned(amount : int, reward_type : String)
signal rewarded_closed(earned : bool)
signal ad_failed(ad_type : String, message : String)

const TEST_ANDROID_INTERSTITIAL_ID : String = "ca-app-pub-3940256099942544/1033173712"
const TEST_ANDROID_REWARDED_ID : String = "ca-app-pub-3940256099942544/5224354917"

@export_group("Activation")
@export var ads_enabled : bool = false
@export var use_test_ads : bool = true
@export var simulate_ads_in_debug : bool = false

@export_group("Production Ad Unit IDs (Android)")
@export var android_interstitial_id : String = ""
@export var android_rewarded_id : String = ""

@export_group("Frequency Capping")
@export_range(1, 20, 1) var min_runs_between_interstitials : int = 3
@export_range(0.0, 600.0, 5.0) var min_seconds_between_interstitials : float = 90.0

var _is_initialized : bool = false
var _is_initializing : bool = false
var _interstitial_ready : bool = false
var _rewarded_ready : bool = false
var _runs_since_interstitial : int = 0
var _last_interstitial_msec : int = -1000000
var _prev_master_muted : bool = false
var _audio_muted_for_ad : bool = false
var _sim_layer : CanvasLayer = null
var _prev_paused_for_ad : bool = false

# Native plugin ad instances (typed as Object so the project compiles cleanly
# before `addons/admob` is installed).
var _interstitial_ad : Object = null
var _rewarded_ad : Object = null

func _ready() -> void:
	if ads_enabled:
		initialize()

func _exit_tree() -> void:
	_destroy_interstitial()
	_destroy_rewarded()

func has_admob_plugin() -> bool:
	if OS.get_name() != "Android":
		return false
	return Engine.has_singleton("PoingGodotAdMob") or ResourceLoader.exists("res://addons/admob/src/api/MobileAds.gd")

func initialize() -> void:
	if not ads_enabled or _is_initialized or _is_initializing:
		return
	_is_initializing = true

	if simulate_ads_in_debug and OS.is_debug_build() and not has_admob_plugin():
		_on_sdk_initialized(true)
		return

	if not has_admob_plugin():
		_is_initializing = false
		initialized.emit(false)
		return

	_request_consent_then_init()

func _request_consent_then_init() -> void:
	# UMP (GDPR/CCPA) consent hook: when enabling ads for EU/UK users,
	# run UserMessagingPlatform consent check here before initializing MobileAds.
	_init_mobile_ads_sdk()

func _init_mobile_ads_sdk() -> void:
	# Poing Godot AdMob v5+ requires async initialization via OnInitializationCompleteListener
	# before calling InterstitialAdLoader or RewardedAdLoader.
	#
	# When `addons/admob` is installed, replace the fallback below with:
	#   var init_listener := OnInitializationCompleteListener.new()
	#   init_listener.on_initialization_complete = func(_status: InitializationStatus) -> void:
	#       _on_sdk_initialized(true)
	#   MobileAds.initialize(init_listener)
	_on_sdk_initialized(false)

func _on_sdk_initialized(success : bool) -> void:
	_is_initializing = false
	_is_initialized = success
	initialized.emit(success)
	if success:
		load_interstitial()
		load_rewarded()

func get_interstitial_unit_id() -> String:
	if use_test_ads or OS.is_debug_build() or android_interstitial_id.is_empty():
		return TEST_ANDROID_INTERSTITIAL_ID
	return android_interstitial_id

func get_rewarded_unit_id() -> String:
	if use_test_ads or OS.is_debug_build() or android_rewarded_id.is_empty():
		return TEST_ANDROID_REWARDED_ID
	return android_rewarded_id

func record_run_completed() -> void:
	_runs_since_interstitial += 1

func can_show_interstitial() -> bool:
	if not ads_enabled or not _is_initialized or not _interstitial_ready:
		return false
	if _runs_since_interstitial < min_runs_between_interstitials:
		return false
	var elapsed_sec : float = float(Time.get_ticks_msec() - _last_interstitial_msec) / 1000.0
	return elapsed_sec >= min_seconds_between_interstitials

func is_interstitial_ready() -> bool:
	return ads_enabled and _is_initialized and _interstitial_ready

func is_rewarded_ready() -> bool:
	return ads_enabled and _is_initialized and _rewarded_ready

func load_interstitial() -> void:
	if not ads_enabled or not _is_initialized:
		return
	if simulate_ads_in_debug and OS.is_debug_build() and not has_admob_plugin():
		_interstitial_ready = true
		interstitial_loaded.emit()
		return
	if not has_admob_plugin():
		ad_failed.emit("interstitial", "AdMob plugin not installed.")
		return
	_destroy_interstitial()
	# Poing AdMob v5 load hook:
	#   var cb := InterstitialAdLoadCallback.new()
	#   cb.on_ad_loaded = func(ad: InterstitialAd) -> void:
	#       _interstitial_ad = ad
	#       _interstitial_ready = true
	#       interstitial_loaded.emit()
	#   cb.on_ad_failed_to_load = func(err: LoadAdError) -> void:
	#       _interstitial_ready = false
	#       ad_failed.emit("interstitial", err.message)
	#   InterstitialAdLoader.new().load(get_interstitial_unit_id(), AdRequest.new(), cb)

func show_interstitial() -> bool:
	if not can_show_interstitial():
		return false
	_interstitial_ready = false
	_runs_since_interstitial = 0
	_last_interstitial_msec = Time.get_ticks_msec()
	_mute_game_audio(true)

	if simulate_ads_in_debug and OS.is_debug_build() and not has_admob_plugin():
		_simulate_interstitial_flow()
		return true

	if _interstitial_ad != null and _interstitial_ad.has_method(&"show"):
		# Wire FullScreenContentCallback.on_ad_dismissed_full_screen_content -> _on_interstitial_dismissed()
		_interstitial_ad.call(&"show")
		return true

	_on_interstitial_dismissed()
	return false

func _simulate_interstitial_flow() -> void:
	_show_debug_ad_overlay(false)

func _on_interstitial_dismissed() -> void:
	_mute_game_audio(false)
	_destroy_interstitial()
	interstitial_closed.emit()
	load_interstitial()

func load_rewarded() -> void:
	if not ads_enabled or not _is_initialized:
		return
	if simulate_ads_in_debug and OS.is_debug_build() and not has_admob_plugin():
		_rewarded_ready = true
		rewarded_loaded.emit()
		return
	if not has_admob_plugin():
		ad_failed.emit("rewarded", "AdMob plugin not installed.")
		return
	_destroy_rewarded()
	# Poing AdMob v5 load hook:
	#   var cb := RewardedAdLoadCallback.new()
	#   cb.on_ad_loaded = func(ad: RewardedAd) -> void:
	#       _rewarded_ad = ad
	#       _rewarded_ready = true
	#       rewarded_loaded.emit()
	#   cb.on_ad_failed_to_load = func(err: LoadAdError) -> void:
	#       _rewarded_ready = false
	#       ad_failed.emit("rewarded", err.message)
	#   RewardedAdLoader.new().load(get_rewarded_unit_id(), AdRequest.new(), cb)

func show_rewarded() -> bool:
	if not is_rewarded_ready():
		return false
	_rewarded_ready = false
	_mute_game_audio(true)

	if simulate_ads_in_debug and OS.is_debug_build() and not has_admob_plugin():
		_simulate_rewarded_flow()
		return true

	if _rewarded_ad != null and _rewarded_ad.has_method(&"show"):
		# Poing AdMob v5 show hook:
		#   var listener := OnUserEarnedRewardListener.new()
		#   listener.on_user_earned_reward = func(item: RewardItem) -> void:
		#       rewarded_earned.emit(item.amount, item.type)
		#   _rewarded_ad.show(listener)
		_on_rewarded_dismissed(false)
		return true

	_on_rewarded_dismissed(false)
	return false

func _simulate_rewarded_flow() -> void:
	_show_debug_ad_overlay(true)

func debug_simulate_interstitial() -> void:
	if not OS.is_debug_build():
		return
	_mute_game_audio(true)
	_show_debug_ad_overlay(false)

func debug_simulate_rewarded() -> void:
	if not OS.is_debug_build():
		return
	_mute_game_audio(true)
	_show_debug_ad_overlay(true)

func _show_debug_ad_overlay(is_rewarded : bool) -> void:
	if not OS.is_debug_build() or _sim_layer != null:
		return
	_prev_paused_for_ad = get_tree().paused
	get_tree().paused = true

	var layer : CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_sim_layer = layer

	var bg : ColorRect = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.04, 0.08, 0.92)
	layer.add_child(bg)

	var vbox : VBoxContainer = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(360, 220)
	vbox.offset_left = -180.0
	vbox.offset_top = -110.0
	vbox.offset_right = 180.0
	vbox.offset_bottom = 110.0
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override(&"separation", 18)
	layer.add_child(vbox)

	var title : Label = Label.new()
	title.text = "DEBUG TEST REWARDED AD" if is_rewarded else "DEBUG TEST INTERSTITIAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override(&"font_size", 28)
	title.add_theme_color_override(&"font_color", Color(0.969, 0.843, 0.592, 1.0))
	vbox.add_child(title)

	var sub : Label = Label.new()
	sub.text = "Audio muted & game paused.\nChoose an outcome below:"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override(&"font_size", 20)
	vbox.add_child(sub)

	if is_rewarded:
		var claim_btn : Button = Button.new()
		claim_btn.text = "Claim Reward (+10 Fireflies)"
		claim_btn.custom_minimum_size = Vector2(260, 48)
		claim_btn.add_theme_font_size_override(&"font_size", 22)
		claim_btn.pressed.connect(func() -> void:
			_close_debug_ad_overlay()
			rewarded_earned.emit(10, "fireflies")
			_on_rewarded_dismissed(true)
		)
		vbox.add_child(claim_btn)

		var skip_btn : Button = Button.new()
		skip_btn.text = "Skip (No Reward)"
		skip_btn.custom_minimum_size = Vector2(260, 44)
		skip_btn.add_theme_font_size_override(&"font_size", 20)
		skip_btn.pressed.connect(func() -> void:
			_close_debug_ad_overlay()
			_on_rewarded_dismissed(false)
		)
		vbox.add_child(skip_btn)
	else:
		var close_btn : Button = Button.new()
		close_btn.text = "Close Ad"
		close_btn.custom_minimum_size = Vector2(220, 48)
		close_btn.add_theme_font_size_override(&"font_size", 22)
		close_btn.pressed.connect(func() -> void:
			_close_debug_ad_overlay()
			_on_interstitial_dismissed()
		)
		vbox.add_child(close_btn)

	add_child(layer)

func _close_debug_ad_overlay() -> void:
	if _sim_layer != null and is_instance_valid(_sim_layer):
		_sim_layer.queue_free()
	_sim_layer = null
	get_tree().paused = _prev_paused_for_ad

func _on_rewarded_dismissed(earned : bool) -> void:
	_mute_game_audio(false)
	_destroy_rewarded()
	rewarded_closed.emit(earned)
	load_rewarded()

func _destroy_interstitial() -> void:
	if _interstitial_ad != null and _interstitial_ad.has_method(&"destroy"):
		_interstitial_ad.call(&"destroy")
	_interstitial_ad = null
	_interstitial_ready = false

func _destroy_rewarded() -> void:
	if _rewarded_ad != null and _rewarded_ad.has_method(&"destroy"):
		_rewarded_ad.call(&"destroy")
	_rewarded_ad = null
	_rewarded_ready = false

func _mute_game_audio(muted : bool) -> void:
	if muted and not _audio_muted_for_ad:
		_prev_master_muted = AudioServer.is_bus_mute(0)
		_audio_muted_for_ad = true
		AudioServer.set_bus_mute(0, true)
	elif not muted and _audio_muted_for_ad:
		_audio_muted_for_ad = false
		AudioServer.set_bus_mute(0, _prev_master_muted)
