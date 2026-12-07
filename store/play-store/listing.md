# Google Play Store Listing — Tappy Bat

## 1. Store Listing Text

### App Name (max 30 chars — `9/30`)
```text
Tappy Bat
```

### Short Description (max 80 chars — `76/80`)
```text
Tap to fly through dark pixel-art cave cliffs! Offline arcade with no ads.
```

### Full Description (max 4,000 chars)
```text
Guide your bat through narrow, towering cave cliffs in Tappy Bat — a fast, crisp pixel-art arcade challenge built for quick sessions anywhere.

Tap to flap, thread the gap, and stay airborne as the cave pushes back. Every point speeds up the cavern and tightens the cliffs, while every 10 points plunges the cave deeper into darkness — leaving your bat's warm glow to light the path ahead.

FEATURES
• Pure One-Tap Arcade Controls: Instant, responsive tapping with crisp pixel-art visuals and haptic feedback.
• Dynamic Cave Lighting: Watch the cavern darken every 10 points as your bat's glow illuminates the cliffs.
• Progressive Challenge: Cliff speed and gap tightness ramp up smoothly as your score climbs.
• Mid-Run "NEW BEST!" Callouts: Beat the #1 high score live during your run for an instant celebration.
• Milestone Ranks: Climb from BRONZE (10+) and SILVER (25+) to GOLD (50+) and MASTER (100+).
• Local Top 5 Leaderboard: Save your initials on qualifying runs and compete against your best scores.
• Pause & Audio Controls: Adjust Music and SFX volume anytime right from the pause menu.
• 100% Offline & Ad-Free: No ads, no in-app purchases, no internet required, and zero data collection.

How far can you fly before the cave catches you?
```

### Release Notes — `v1.3.2` (max 500 chars)
```text
v1.3.2
• Crisp subpixel-antialiased pixel art across all moving cliffs, bat, and cave layers.
• Progressive speed, spawn cadence, and gap scaling as your score increases.
• Dynamic cave darkening with warm bat glow, flap/death particles, camera shake, and haptics.
• Mid-run "NEW BEST!" callout, milestone Ranks (Bronze/Silver/Gold/Master), and Top 5 leaderboard.
• Music & SFX volume sliders in the pause menu, safe-area support, and full-screen aspect scaling.
```

---

## 2. Play Console Metadata & Forms

- **Package Name:** `com.softwareworks.tappybat`
- **Category:** `Games` → `Arcade`
- **Tags:** `Arcade`, `Pixel Art`, `Casual`, `Offline`, `Single player`
- **Pricing:** Free (No Ads, No In-App Purchases)
- **Privacy Policy URL (GitHub Pages):**
  `https://muneeb1195.github.io/Tappy-Bat/privacy-policy.html`
- **Data Safety Form:**
  - *Does your app collect or share any of the required user data types?* → **No**
- **Content Rating (IARC):**
  - Cartoon/fantasy violence: **No**
  - User interaction / sharing: **No**
  - In-app purchases / ads: **No**
  - Expected rating: **Everyone / PEGI 3**

---

## 3. Visual Assets Checklist (`store/play-store/`)

| Play Console Field | Required Dimensions | File |
|---|---|---|
| **App Icon** | `512 × 512 px` (32-bit PNG, no alpha recommended) | `store/play-store/app-icon-512x512.png` |
| **Feature Graphic** | `1024 × 500 px` (PNG/JPEG, no alpha) | `store/play-store/feature-graphic-1024x500.png` |
| **Phone Screenshot 1** | `1080 × 1920 px` (9:16 portrait) | `store/play-store/screenshots/01_main_menu.png` |
| **Phone Screenshot 2** | `1080 × 1920 px` (9:16 portrait) | `store/play-store/screenshots/02_gameplay.png` |
| **Phone Screenshot 3** | `1080 × 1920 px` (9:16 portrait) | `store/play-store/screenshots/03_cave_glow_new_best.png` |
| **Phone Screenshot 4** | `1080 × 1920 px` (9:16 portrait) | `store/play-store/screenshots/04_ranks_leaderboard.png` |

---

## 4. Enabling GitHub Pages for the Privacy Policy

1. Push `main` to GitHub (`git push origin main --tags`).
2. Open **GitHub Repository → Settings → Pages**.
3. Under **Build and deployment → Source**, choose **Deploy from a branch**.
4. Select branch **`main`** and folder **`/docs`**, then click **Save**.
5. Within ~1 minute, your Privacy Policy will be live at:
   `https://muneeb1195.github.io/Tappy-Bat/privacy-policy.html`
