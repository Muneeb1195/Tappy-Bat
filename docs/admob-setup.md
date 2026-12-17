# AdMob Integration Guide — Tappy Bat

The AdMob backend (`Ads` autoload -> [ad_manager.gd](file:///home/muneeb/Projects/Tappy-Bat/Scripts/ad_manager.gd)) is pre-wired with **Interstitial** and **Rewarded** ad support, frequency capping, audio muting during ads, and test-mode safety. It is **disabled by default** (`ads_enabled = false`) so the game remains 100% offline and ad-free until you are ready to ship ads.

---

## 1. Install the Android AdMob Plugin
1. Download the latest **Poing Studios Godot AdMob Plugin (v5+)** matching your Godot version (`4.8`).
2. Extract `addons/admob/` into the project root and enable **AdMob** in **Project → Project Settings → Plugins**.
3. Ensure Android Gradle Build is enabled (`gradle_build/use_gradle_build=true`, already configured in [export_presets.cfg](file:///home/muneeb/Projects/Tappy-Bat/export_presets.cfg)).

---

## 2. Configure App ID, Ad Unit IDs & Permissions
1. **AdMob App ID**: Add your Google AdMob App ID (`ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`) inside the Android plugin/manifest configuration (`com.google.android.gms.ads.APPLICATION_ID`).
2. **Ad Unit IDs**: In [Globals/Ad_Manager/ad_manager.tscn](file:///home/muneeb/Projects/Tappy-Bat/Globals/Ad_Manager/ad_manager.tscn) (Inspector):
   - Set `android_interstitial_id` and `android_rewarded_id` to your production AdMob unit IDs.
   - Keep `use_test_ads = true` during testing; switch `use_test_ads = false` only for release builds.
   - Set `ads_enabled = true`.
3. **Android Permissions** in [export_presets.cfg](file:///home/muneeb/Projects/Tappy-Bat/export_presets.cfg) (Android presets `0, 1, 2, 3, 6`):
   - `permissions/internet=true`
   - `permissions/access_network_state=true`
4. **Activate the v5 Bridge**: Uncomment the `MobileAds.initialize`, `InterstitialAdLoader`, and `RewardedAdLoader` blocks in [Scripts/ad_manager.gd](file:///home/muneeb/Projects/Tappy-Bat/Scripts/ad_manager.gd).

---

## 3. Privacy Policy & Google Play Console Updates
Before publishing an ad-supported build to Google Play:
- **Privacy Policy** ([docs/privacy-policy.html](file:///home/muneeb/Projects/Tappy-Bat/docs/privacy-policy.html)): Disclose Google AdMob SDK usage, Advertising ID, and personalized/non-personalized ad choices.
- **UMP Consent (GDPR/CCPA)**: Wire Google's User Messaging Platform inside `_request_consent_then_init()` in `ad_manager.gd` for EU/UK users.
- **Google Play Console**: Update **App Content → Ads** (*"Yes, my app contains ads"*) and the **Data Safety** form, and update [store/play-store/listing.md](file:///home/muneeb/Projects/Tappy-Bat/store/play-store/listing.md) to remove *"no ads"* claims.

---

## 4. Future UI Wiring Examples

### Interstitial Between Runs (in `level.gd` / `ui.gd`)
```gdscript
Ads.record_run_completed()
if Ads.can_show_interstitial():
	Ads.show_interstitial()
	await Ads.interstitial_closed
```

### Rewarded Ad (e.g., "Watch Ad for +10 Fireflies" or "Revive Once")
```gdscript
if Ads.is_rewarded_ready():
	Ads.show_rewarded()
	var earned : bool = await Ads.rewarded_closed
	if earned:
		GameManager.fireflies += 10
```
