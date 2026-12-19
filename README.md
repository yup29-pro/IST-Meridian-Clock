<div align="center">

# 🕰️ Seasonal World Clock

**A minimalist, pure-black Flutter clock app featuring dynamic 4-season analog themes and an interactive 3D dot-matrix world globe—with zero login, zero ads, and zero external map APIs.**

<p>
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/UI-Pure%20Black%20(%23000000)-000000?style=for-the-badge" alt="Pure Black UI" />
  <img src="https://img.shields.io/badge/Font-Inter-111111?style=for-the-badge" alt="Inter Font" />
  <img src="https://img.shields.io/badge/Rendering-CustomPainter%2060fps-FF5252?style=for-the-badge" alt="CustomPainter" />
  <img src="https://img.shields.io/badge/Auth-No%20Login%20Required-2E7D32?style=for-the-badge" alt="No Login" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge" alt="MIT License" /></a>
  <a href="https://drive.google.com/file/d/1wnn0L9Ff2AxN9SHnF2RGnbozRLPp6Zp8/view?usp=drivesdk"><img src="https://img.shields.io/badge/Live%20Demo-Watch%20Video-FF5252?style=for-the-badge&logo=googledrive&logoColor=white" alt="Watch Demo" /></a>
</p>

</div>

---

## 📋 Table of Contents
1. [Why This App?](#-why-this-app)
2. [Key Features](#-key-features)
3. [Architecture & Core Components](#-architecture--core-components)
4. [How the 3D Dot-Matrix Globe Works](#-how-the-3d-dot-matrix-globe-works)
5. [Visuals & Demo](#-visuals--demo)
6. [Tech Stack & Packages](#-tech-stack--packages)
7. [Getting Started](#-getting-started)
8. [Code & Widget Reference](#-code--widget-reference)

---

## ✨ Why This App?

Most world clock apps are cluttered with ads, sign-up prompts, or heavy WebGL/map-tile dependencies that drain battery and break offline. **Seasonal World Clock** keeps everything lightweight, local, and visually expressive:

| Feature / Approach | Typical Clock Apps | Seasonal World Clock |
| :--- | :--- | :--- |
| **Account / Onboarding** | Requires sign-in or cloud sync | Zero login, zero sign-up—opens straight to the clock |
| **World Map Rendering** | Heavy WebViews, Google Maps API keys, or raster tiles | Pure Dart `CustomPainter` 3D dot-matrix sphere (works 100% offline) |
| **Clock Aesthetics** | Static dial with no atmosphere | 4 animated seasonal themes (Winter, Summer, Spring, Rain) |
| **Theme & Display** | Bright or generic dark grey | Pure AMOLED black (`#000000`) with `Colors.redAccent` highlights |
| **Timezone Lookup** | Manual search screens | Instant alphabetical list of IANA time zones synced to the globe |

---

## 🚀 Key Features

* **Page 1 — IST Analog & Digital Clock (`IstClockPage`)**
  * High-contrast pure black dial with visible `1–12` numerals, hour/minute tick marks, **white hour & minute hands**, and **deep bright red second hand**.
  * Live digital time readout (`hh:mm:ss a`), `IST` region label, and `India Standard Time • UTC+5:30` subtitle.
  * **4 Dynamic Seasonal Themes** selectable via top pill chips:
    * **Winter:** Pitched hut/cabin roof with chimney sitting snugly on the clock bezel, branching 6-point falling snowflakes, and a **5-minute snow buildup + 25s eased slide-off cycle**.
    * **Summer:** Rotating radial sunburst ticks around the outer bezel with warm amber/gold floating motes.
    * **Spring:** Soft green and blush-white petal hour markers with gently swaying falling leaves/petals.
    * **Rain:** Concentric water-ripple rings expanding from the bezel with falling teardrop droplets.
* **Page 2 — Interactive World Globe & Time Zones (`WorldZonesPage`)**
  * **360° See-Through Dot-Matrix Globe** rendered natively on Flutter `Canvas`—no Three.js or WebView required.
  * **Touch-to-rotate** gesture control (`GestureDetector`) with customizable drag speed.
  * **Glowing red location pin** defaulting to India (`Asia/Kolkata`) that automatically focuses when you tap any timezone.
  * **Alphabetical Time Zone Stack** displaying live local times and UTC offsets below the globe.
* **Smooth 2-Page Navigation**
  * Swipe horizontally via `PageView` or tap the minimal bottom navigation bar (`IST` and `World`).

---

## 🏗️ Architecture & Core Components

The entire app is structured cleanly inside `lib/main.dart` with zero bloated boilerplate:

```text
WorldClockApp (MaterialApp, pure black ThemeData, Inter typography)
 └── ClockHomeShell (StatefulWidget: PageView + BottomNavigationBar)
      ├── Page 1: IstClockPage
      │    ├── _SeasonBackgroundPainter (CustomPainter: 60fps seasonal particles)
      │    └── AnalogClockPainter (CustomPainter: seasonal frame + dial + hands)
      └── Page 2: WorldZonesPage
           ├── Selected Zone Header (zone name, date, UTC offset, live red clock)
           ├── DotMatrixGlobe (StatefulWidget: GestureDetector + 3D projection)
           │    └── _DotGlobePainter (CustomPainter: back/front hemisphere dots + pin)
           └── ListView.separated (alphabetical IANA time zone list)
```

---

## 🌍 How the 3D Dot-Matrix Globe Works

Instead of importing Three.js or heavy map tile libraries, `DotMatrixGlobe` implements **real-time spherical 3D projection** directly in Dart:

1. **Equirectangular Land Mask (`_worldMask`):** A compact 72×24 binary bitmap (`1` = land, `0` = ocean) converts latitude/longitude points into 3D coordinates on startup (`_buildLandPoints()`), thinning dots near the poles so they never bunch into horizontal rings.
2. **3D Axis Rotation (`rotationX`, `rotationY`):** Every frame applies standard trigonometric rotation matrices to each land dot and the selected timezone marker.
3. **Depth Layering (360° See-Through Effect):**
   * **Back Hemisphere (`z <= 0.0`):** Drawn first as smaller, faint ghosted dots (`4%–14%` opacity) so you see through the sphere.
   * **Front Hemisphere (`z > 0.0`):** Drawn brighter and larger based on depth (`z`) for a crisp 3D dot-matrix look.
4. **Interactive Dragging & Auto-Focus:** Dragging updates `_rotationY` and `_rotationX` directly, while tapping a row in the alphabetical list calls `_focusZone()` to center the glowing red pin on that region's coordinates.

---

## 🎬 Visuals & Demo

### Screen Recording
> **Watch the full app in action** (4-season animations, Winter snow slide-off, and 360° dot-matrix globe rotation):
>
> **[▶️ Watch Screen Recording on Google Drive](https://drive.google.com/file/d/1wnn0L9Ff2AxN9SHnF2RGnbozRLPp6Zp8/view?usp=drivesdk)**

### Seasonal IST Clocks (Page 1)

| Winter (Hut & Snow) | Summer (Sunburst) | Spring (Petals) | Rain (Droplets) |
| :---: | :---: | :---: | :---: |
| <img src="visuals/winter.png" width="210" alt="Winter Theme" /> | <img src="visuals/summer.png" width="210" alt="Summer Theme" /> | <img src="visuals/spring.png" width="210" alt="Spring Theme" /> | <img src="visuals/rain.png" width="210" alt="Rain Theme" /> |

### Interactive 3D Dot-Matrix World Globe (Page 2)

<div align="center">
  <img src="visuals/world_globe.png" width="260" alt="World Globe Page" />
</div>

---

## 🛠️ Tech Stack & Packages

| Package | Version | Purpose |
| :--- | :--- | :--- |
| `flutter` | SDK | Core UI framework and `CustomPainter` canvas rendering |
| `timezone` | `^0.11.2` | Complete IANA time zone database (`tz.TZDateTime`) |
| `flutter_timezone` | `^5.1.1` | Device local timezone detection helper |
| `intl` | `^0.20.3` | Clean date and digital time formatting (`DateFormat`) |
| `google_fonts` | `^6.2.1` | Crisp `Inter` typography across dark AMOLED screens |

---

## ⚡ Getting Started

### Prerequisites
* Flutter SDK installed (`flutter doctor`)
* Android Studio, VS Code, or Antigravity with an emulator or physical device

### Installation & Run
```bash
# 1. Clone this repository
git clone https://github.com/yup29-pro/IST-Meridian-Clock.git
cd IST-Meridian-Clock

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

---

## 📚 Code & Widget Reference

| Class / Widget | Type | Responsibility |
| :--- | :--- | :--- |
| `WorldClockApp` | `StatelessWidget` | Root app configuration, pure black theme, and `Inter` text theme |
| `ClockHomeShell` | `StatefulWidget` | Hosts the `PageView` and `BottomNavigationBar` (`IST` / `World`) |
| `IstClockPage` | `StatefulWidget` | Manages the 1-second IST `Timer`, 60fps `AnimationController`, and season state |
| `_SeasonBackgroundPainter` | `CustomPainter` | Renders falling snowflakes, summer motes, spring petals, and rain droplets |
| `AnalogClockPainter` | `CustomPainter` | Draws seasonal clock frames (hut roof + snow cycle, sun rays, ripples) and hands |
| `WorldZonesPage` | `StatefulWidget` | Displays the live header, scales `DotMatrixGlobe`, and lists sorted time zones |
| `DotMatrixGlobe` | `StatefulWidget` | Handles touch-drag rotation, coordinate lookup, and land-point generation |
| `_DotGlobePainter` | `CustomPainter` | Projects back/front 3D dots and the glowing red active location pin |

---

## 👤 Author

**Yashwanth R** (`@yup29-pro`)
* GitHub: [@yup29-pro](https://github.com/yup29-pro)

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

<div align="center">
  Made with ❤️ by Yashwanth R using Flutter & Dart
</div>
