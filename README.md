# VBR - 3D & 4D Prediction Analyst (Mobile Flutter App)

A 100% pixel-perfect Flutter mobile app matching the Figma UI specifications for **VBR - 3D & 4D Prediction Analyst**.

---

## 📱 Complete 19 Figma Screens Implemented

| # | Screen Name | Route | Highlights & Features |
|---|-------------|-------|-----------------------|
| 1 | **Splash Screen** | `/splash` | Golden VBR logo with 3D trending chart & neon blue luminous wave animations. |
| 2 | **Welcome Screen** | `/welcome` | Gold card, circular flags for Malaysia 🇲🇾, Singapore 🇸🇬, India 🇮🇳, big "3D & 4D" badge, and "LET'S GO! >>" button. |
| 3 | **Select Country** | `/select-country` | Country cards with real vector flags and large "Result Proof" golden trophy card. |
| 4 | **Country Home (Main Menu)** | `/country-home` | Malaysia flag pill, Magnum/Da Ma Cai/Sports Toto/MPT, Daily Draw (Grand Dragon / 9 Lotto), Sabah 88/Sarawak/Sandakan. |
| 5 | **MPT Screen** | `/mpt-screen` | 4D Base Numbers grid (`0875`, `9081`, `7806`...), VIP Number Watch button, Today Focus (`9087`), Monthly Follow button. |
| 6 | **3D/4D Pool Screen** | `/pool-screen` | Singapore Pools badge, 3D number (`087`), 4D Base Numbers grid, Today Focus (`7806`), VIP Watch button. |
| 7 | **India Home** | `/india-home` | India flag banner pill, golden ticket lottery card for "Kerala Dear Guessing". |
| 8 | **Kerala Dear Guessing** | `/kerala-guessing` | Laurel leaves banner, Date (`16 / 11 / 26`), ABC numbers (`192, 087, 614, 835`), 4D numbers (`5192, 9087, 3614, 8835`), VIP button. |
| 9 | **Results History (Latest)** | `/results-latest` | Segmented toggle on "Latest", Malaysia 4D, Singapore 4D, Kerala Lottery with 1st prize and "+" badges, "View More ->" button. |
| 10 | **Results History (All)** | `/results-all` | Segmented toggle on "All", horizontal filter chips (`All`, `Malaysia`, `Singapore`, `India`), categorized results list. |
| 11 | **VIP Number Watch** | `/vip-watch` | Large Golden VIP shield emblem, interactive country selections that reveal verified high-accuracy VIP target formulas. |
| 12 | **Monthly Follow Number** | `/monthly-follow` | Month picker (`< November 2026 >`), two-column date & follow number table (`01 Nov: 9087`, `02 Nov: 7806`...). |
| 13 | **Side Menu (Drawer)** | `/side-menu` | User profile header (`VBR User`, `+91 98765 42120`), Home highlighted in gold, navigation links with notification badge. |
| 14 | **Settings** | `/settings` | Notification switch toggle, Language selection dialog, Theme selector, Clear cache. |
| 15 | **Notifications** | `/notifications` | New Prediction Alert, VIP Number Alert (`9087`), Monthly Follow Update with timestamps. |
| 16 | **About Us** | `/about-us` | Center 3D VBR logo, company description, and `Version: 1.0.0` gold badge. |
| 17 | **Terms & Conditions** | `/terms` | Informational & entertainment clauses (1-4) in styled container. |
| 18 | **Privacy Policy** | `/privacy` | Privacy policy clauses and data usage assurance. |
| 19 | **Logout Confirmation** | `/logout` | Glowing power icon modal/screen with "Yes, Logout" (Gold) and "Cancel" buttons. |
| ★ | **Result Proof** | `/result-proof` | Verified winning proof cards certified by VBR Analyst. |

---

## 🎨 Design System

- **Color Palette**:
  - Background: Midnight Dark Blue Gradient (`#040A1E` to `#020612`)
  - Accent Gold: Metallic Gold Gradient (`#FFE57F`, `#FFC107`, `#D48B00`)
  - Cyber Glow: Electric Cyan Neon (`#00E5FF`, `#007BFF`)
  - Glassmorphic Cards: Deep Navy (`#0E1F42`, `#08142A`) with subtle border glows
- **Vector Flags**: Malaysia 🇲🇾, Singapore 🇸🇬, and India 🇮🇳 drawn in vector `CustomPainter` (resolution independent, offline, 0 missing assets).
- **Interactive Screen Navigator**: Tap the **"19 Screens"** button on the top-right of any screen to open the Figma Screen HUD and jump directly to any screen with a single tap!

---

## 🚀 How to Run the App

1. Ensure Flutter is installed.
2. In the terminal:
   ```bash
   flutter pub get
   flutter run
   ```
3. To run on iOS Simulator:
   ```bash
   flutter run -d ios
   ```
4. To run on Android Emulator / Device:
   ```bash
   flutter run -d android
   ```
5. Run tests:
   ```bash
   flutter test
   ```
