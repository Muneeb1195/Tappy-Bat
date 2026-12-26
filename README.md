# Tappy Bat

A fast-paced, one-tap pixel-art arcade game built with Godot 4.8. Guide your bat through narrowing cave cliffs as the cavern shifts through 6 distinct biomes — how long can you survive?

[Play on itch.io](https://the1muneeb.itch.io/tappy-bat) · [Privacy Policy](https://muneeb1195.github.io/Tappy-Bat/privacy-policy.html)

## Features

- **Crisp One-Tap Pixel-Art Gameplay** — Smooth subpixel-antialiased (`pixel_art_aa`) world sprites, parallax cave layers, and responsive touch/keyboard controls.
- **Progressive Difficulty & Cave Lighting** — Cliff speed, spawn cadence, and gap tightness ramp up with your score while the cave darkens every 10 points and your bat's warm `PointLight2D` glow illuminates the way.
- **Arcade Juice & Feedback** — Wing-flap and impact `CPUParticles2D` bursts, death camera shake, haptic vibration feedback, and a mid-run `"NEW BEST!"` callout when you beat the top score.
- **6 Dynamic Cave Biomes & Moving Cliffs** — Transition through *Dusk Cavern*, *Amethyst Grotto*, *Bioluminescent Hollow*, *Crimson Abyss*, *Frozen Cavern*, and *Golden Catacombs* every 20 points, with moving cliffs past score 30, rare Shield Orbs past score 20, and Clean Swoop streaks for bonus Fireflies.
- **Daily Streaks, Missions, Fireflies & 9 Bat Skins** — Collect glowing Fireflies mid-flight, complete 3 rotating daily missions, maintain daily play streaks, unlock 15 milestone badges, and customize your bat with 9 pixel-art skins.
- **Warm, Zero-Latency Audio & Dark Cave Soundtrack** — Soft low-pass shaped SFX with dynamic pitch variation and 7 dark cave ambient tracks with 10-second spacing.
- **Ranks & Local Leaderboard** — Earn milestone ranks (`BRONZE` 10+, `SILVER` 25+, `GOLD` 50+, `MASTER` 100+) and save your Top 5 high scores locally.
- **Mobile-First Polish** — Music & SFX volume sliders in the pause menu (persisted locally), automatic pause on backgrounding, Android Back button navigation, virtual keyboard avoidance, safe-area/notch insets, and full-screen aspect-ratio scaling.

## Platforms

- **Android** (`arm64-v8a` APK, `armeabi-v7a` APK, and Google Play `.aab`)
- **Linux**
- **Web**

## Building from Source

### Requirements

- [Godot 4.8](https://godotengine.org/download) (GL Compatibility renderer)
- For Android builds: Android SDK/NDK (`ndk;29.0.14206865`) and Java 17

### Export

1. Clone the repository.
2. Open the project in Godot 4.8.
3. Use **Project > Export** to configure your target platform (`Android-arm64-v8a`, `Android-armeabi-v7a`, `Android-AAB`, `Web`, or `Linux`).
4. Build and run.

### GitHub Actions & Slim Custom Engine Build

Pushing a version tag (e.g. `v1.4.10`) triggers [android_build.yml](.github/workflows/android_build.yml):

1. **`build-templates` (cached):** Compiles slim 2D-only Godot `4.8-stable` Android release templates using [build/custom.py](build/custom.py), stripping 3D, Vulkan, Navigation, OpenXR, Multiplayer, Video, and unused modules (`optimize="size"`, `lto="full"`).
2. **`release`:** Exports and signs `arm64-v8a` APK, `armeabi-v7a` APK, and the Google Play `Android-AAB` (`.aab`), then publishes them to GitHub Releases.

```bash
git tag v1.4.10
git push origin main --tags
```

## Project Structure

```
Tappy-Bat/
├── Assets/          # Sprites, fonts, shaders, themes, music & SFX
├── Globals/         # Autoloaded singletons (GameManager, Audio, Fade)
├── Scenes/          # Level, Player, Cliffs, Background, Ground, UI screens
├── Scripts/         # Strictly-typed GDScript files
├── build/           # Slim 2D-only SCons build configuration (custom.py)
├── docs/            # GitHub Pages landing page & Privacy Policy
├── store/           # Google Play Store copy & visual assets
├── project.godot    # Godot project configuration
└── export_presets.cfg
```

## Privacy

Tappy Bat runs **100% offline** with **no ads, no analytics, and no data collection**. High scores and audio volume preferences are stored locally on your device only. Read the full [Privacy Policy](https://muneeb1195.github.io/Tappy-Bat/privacy-policy.html).

## Credits

- **Art & Sound** — [Demonstick Games](https://demonstick-games.itch.io/)
- **Fonts & Splash** — [Kenney](https://www.kenney.nl/)
- **Engine** — [Godot Engine](https://godotengine.org/)

## License

Code is available under the MIT license. Art assets are not licensed for redistribution or sale — feel free to use the code for learning.
