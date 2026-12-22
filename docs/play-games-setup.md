# Google Play Games Services (GPGS v2) Leaderboards Setup

Tappy Bat is wired with **`addons/GodotPlayGameServices` v3.4.0** and the `PlayGames` autoload (`Scripts/play_games_manager.gd`), powering the in-app **Local | Global | Stats** leaderboard screen (**All-Time / Weekly / Daily** filters).

## Configured IDs
- **Package Name:** `com.softwareworks.tappybat`
- **Play Games Project ID (App ID):** `889405582784` (in `export_presets.cfg` → `godot_play_game_services/game_id` and `.github/workflows/android_build.yml`)
- **Leaderboard ID:** `CgkIwNvQpfEZEAIQAg` (in `Globals/PlayGames_Manager/play_games_manager.tscn` and `Scripts/play_games_manager.gd`)
- **Permissions enabled:** `INTERNET`, `ACCESS_NETWORK_STATE`, `VIBRATE`

## Remaining Play Console Checklist
1. Under **Play Games Services → Setup and management → Configuration**, ensure your Google Cloud project is linked and both **App Signing SHA-1** and **Upload/CI Keystore SHA-1** OAuth Android credentials are added.
2. Under **Play Games Services → Setup and management → Testers → Release tracks**, add your testing track so all track testers automatically have Play Games access.
3. Update your **Data Safety** form in Play Console to reflect optional Google Play Games Services sign-in / leaderboard scores.
4. When you're ready for production, publish your Play Games Services configuration (and your updated `docs/privacy-policy.html`).
