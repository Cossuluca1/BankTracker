[← Back to README](../README.en.md) · [🇮🇹 Italiano](install-android.md) | 🇬🇧 English · [iPhone (iOS) Guide →](install-ios.en.md)

# Android installation

BankTracker for Android comes in two editions (with separate Package IDs `com.lucacossu.banktracker.autobank` and `com.lucacossu.banktracker`, so pick and install only the one you want to use):

| Edition | Direct download | What's different |
| :--- | :--- | :--- |
| **Android (recommended)** | [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) | Full version: reads bank notifications locally to log transactions automatically |
| **Android (no warnings)** | [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) | Same app without notification permission (manual entry or CSV import): installs with zero Play Protect alerts |

---

## Option 1 — Directly on your phone

1. Download [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) (or [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk)).
2. Tap the downloaded file, allow installing unknown apps if prompted, and tap **Install**.
3. If **Google Play Protect** shows a warning (common for sideloaded apps that read bank notifications):
   - Tap *More details → Install anyway*, if shown.
   - If Play Protect blocks browser installs on your device, the recommended way is the USB `adb` method below (or [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) for a warning-free install). If you don't have a computer handy, you can alternatively pause Play Protect scanning in the Play Store settings just while installing and turn it right back on afterward—at your own risk; installing via `adb` is still recommended.

---

## Option 2 — Over USB with `adb` (skips Play Protect & Restricted Settings blocks)

1. On your phone enable *Developer options* (tap *Build number* 7 times in *About phone*) and turn on *USB debugging* (on Xiaomi/MIUI also enable *Install via USB*).
2. On your computer install `adb` (`sudo apt install adb`, `sudo dnf install android-tools`, `brew install android-platform-tools`, or [Windows Platform-Tools](https://developer.android.com/tools/releases/platform-tools)).
3. Plug in your phone, accept the authorization prompt on screen, and run:

   ```bash
   adb install -r BankTracker-android-autobank-arm64.apk
   ```

   The `-r` flag also lets you update the app later while keeping all your data.

---

## First launch (`autobank` only)

1. Allow notifications on first launch so BankTracker can remind you about upcoming bills and monthly budget thresholds.
2. Open *Settings → Bank Notification Sync* and enable *BankTracker Bank Notification Sync* in Android's notification access screen.
   - On Android 13, 14, and 15+, if the toggle is greyed out (*Restricted setting*), open *Android Settings → Apps → BankTracker → `⋮` (top right) → Allow restricted settings*, then come back and enable it.
   - On Xiaomi, Samsung, Oppo, and Huawei devices, turn on *Autostart* and set battery usage to *No restrictions* in app info so the background service stays alive.
3. If you like, add the **4×1 Home widget** (long-press your home screen → *Widgets* → *BankTracker*) to glance at your Real Spendable Balance, toggle privacy mode, or log a quick expense with `+`.

---

[← Back to README](../README.en.md) · [iPhone (iOS) Guide →](install-ios.en.md)
