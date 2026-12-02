# BankTracker

[🇮🇹 Italiano](README.md) | 🇬🇧 **English**

**100% offline** mobile app for **Android** and **iOS** focused on personal budgeting and your **Real Spendable Balance**: know how much you can safely spend today without touching rent, bills, installments, or upcoming due dates.

> **True privacy**: zero accounts, zero cloud, **zero Internet permission** in the Android release build. All data stays in a local SQLite database on your phone.

---

## Download & Install (1 file only — direct download)

You don't need to clone the repository or install Flutter: tap the link for your phone below *(or browse all [Releases](https://github.com/Cossuluca1/BankTracker/releases/latest))*.

| Device | Direct download | Notes |
| :--- | :--- | :--- |
| **Android (Recommended)** | [**Download `BankTracker-android-autobank-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) | Full edition with **automatic offline bank notification capture** |
| **Android (Zero warnings)** | [**Download `BankTracker-android-public-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) | Same app **without notification listener permission** (manual entry / CSV import): installs cleanly with no Play Protect alerts |
| **iPhone (iOS)** | [**Download `BankTracker-ios-unsigned.ipa`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa) | Free sideload via Sideloadly, SideStore, or AltStore |

> Both Android editions have separate Package IDs (`com.lucacossu.banktracker.autobank` and `com.lucacossu.banktracker`): install only the one you plan to use.

---

### Android Installation

#### Quick method (directly on your phone)
1. Download [**`BankTracker-android-autobank-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk).
2. Tap the downloaded `.apk`, allow *Install unknown apps* if prompted, and tap **Install**.
3. **If Google Play Protect shows a warning** (expected for sideloaded apps that read bank notifications):
   - Tap **More details → Install anyway** (if shown).
   - If Play Protect blocks browser installs on your device, use the **USB (`adb`) method** below — or, **if you want zero warnings and instant install**, download [**`BankTracker-android-public-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) instead.

#### Alternative via USB (`adb` — avoids Play Protect & Restricted Settings blocks)
1. On your phone enable **Developer options** (tap *Build number* 7 times in *About phone*) → enable **USB debugging** *(on Xiaomi/MIUI also enable Install via USB)*.
2. On your computer install `adb` (`sudo apt install adb` / `sudo dnf install android-tools` / `brew install android-platform-tools` / [Windows Platform-Tools](https://developer.android.com/tools/releases/platform-tools)).
3. Connect via USB, accept the pairing prompt on your phone, and run:
   ```bash
   adb install -r BankTracker-android-autobank-arm64.apk
   ```
   *(The `-r` flag updates the app while preserving all your data.)*

#### Post-install setup (`autobank` only)
1. On first launch allow **Notifications** (for due-date reminders).
2. Open **Settings → Bank Notification Sync** and enable **BankTracker Bank Notification Sync** in Android *Notification access*.
   - **Android 13 / 14 / 15+ (greyed-out toggle / "Restricted setting")**: go to *Android Settings → Apps → BankTracker → `⋮` (top right) → Allow restricted settings*, then return and enable the toggle.
   - **Xiaomi / Samsung / Oppo / Huawei**: in *App info* enable **Autostart** and set **Battery → No restrictions**.
3. *(Optional)* **4×1 Home Widget**: long-press your home screen → *Widgets* → add **BankTracker** (displays Real Spendable Balance, privacy eye toggle, and quick `+` button).

---

### Free iPhone Installation (iOS)

1. Download [**`BankTracker-ios-unsigned.ipa`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa).
2. Install it with your free Apple ID using:
   - **Sideloadly** (Windows / macOS over USB): drag the `.ipa`, enter your Apple ID, and click **Start**.
   - **SideStore / AltStore**: import the `.ipa` on-device (auto-refreshes signing every 7 days).
3. On iPhone go to **Settings → General → VPN & Device Management**, tap your Apple ID, and tap **Trust** *(on iOS 16+ also enable Developer Mode under Privacy & Security if prompted)*.

---

## Quick User Guide

1. **Set up your accounts & actual balance**  
   In **Home** tap your balance or open **Settings → Accounts / Cards** to set the real balance currently on your card/account. Add multiple accounts or cards and use **Transfers (Giroconti)** to move money between them without skewing expenses, income, or stats.

2. **Add Fixed, Periodic & Installment expenses (`Fixed` tab)**  
   - **Monthly recurring** (rent, subscriptions): reserved from your **Real Spendable Balance** until marked paid.
   - **Periodic bills** (bi-monthly, quarterly, semi-annual, annual — e.g. car tax, insurance): reminders up to 30 days ahead and reserved from Spendable within 40 days of the due date.
   - **Installment plans (1–60 installments)**: choose whether to reserve all remaining installments upfront or only the current month.
   - **Future one-off expenses**: planned expenses within 40 days are reserved from Spendable without altering today's actual card balance.

3. **Track transactions (`Transactions` tab or `+` button)**  
   - With **`autobank` (Android)**, notifications from **38+ banking/wallet apps** (Revolut, N26, BBVA, PayPal, Google Wallet, Intesa, UniCredit, BPER, PostePay, etc.) are parsed locally with ±60s cross-app deduplication: new merchants go to the **"To Confirm" Inbox**, and once you save a rule future payments are logged automatically.
   - With **`public` or iPhone**, add transactions manually or import a **CSV** file from **Settings**.

4. **Monitor Budgets, Savings Pots & Analytics (`Savings` & `Analytics`)**  
   - **Monthly Budgets**: set optional monthly caps per category on **variable expenses only** (green `< 80%`, amber `80–99%`, red `≥ 100%`).
   - **Savings Pots**: keep separate savings goals without distorting monthly expense charts.
   - **Analytics**: month-over-month delta, 6M/12M Income vs Expenses, Fixed vs Variable, Top Merchants, and Net Worth trend.

5. **Backup & Customization (`Settings`)**  
   - **5 languages** (IT, EN, ES, FR, DE), **4 currencies** (`€`, `$`, `£`, `CHF`), Light/Dark theme, and **Discreet mode** (eye icon in the top bar to hide amounts).
   - **Full JSON Backup** (*Export / Restore*) to back up or transfer all data between phones (always export before switching devices or uninstalling).

---

<details>
<summary><strong>For developers: build from source & automated releases</strong></summary>

### Local build
Requires **Flutter SDK** (stable) and **Android SDK** (or Xcode on macOS for iOS).

```bash
git clone https://github.com/Cossuluca1/BankTracker.git
cd BankTracker
flutter pub get
flutter analyze
flutter test --concurrency=1

# Android arm64 APK (autobank or public)
flutter build apk --flavor autobank --release --target-platform android-arm64
flutter build apk --flavor public --release --target-platform android-arm64

# Unsigned iOS IPA (on macOS)
flutter build ios --release --no-codesign
```

### Publish a new automated Release
[`.github/workflows/release-mobile.yml`](.github/workflows/release-mobile.yml) automatically builds both Android APKs (`autobank` + `public`) and the iOS IPA and attaches them to a **GitHub Release** on every `v*` tag:

```bash
git tag v2.0.0
git push origin v2.0.0
```

To sign release APKs in CI with your persistent release keystore (so users can update without uninstalling), add these **Repository Secrets** on GitHub:
- `ANDROID_KEYSTORE_BASE64` (`base64 -w 0 path/to/your.keystore`)
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

If the secrets are not set, the workflow automatically falls back to debug signing.

</details>
