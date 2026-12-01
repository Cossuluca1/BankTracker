# BankTracker

[🇮🇹 Italiano](README.md) | 🇬🇧 **English**

A **100% offline Flutter** app for **Android**, **iOS**, and **Linux Desktop** built for personal budgeting, tracking your **Real Spendable Balance**, and locally syncing banking notifications (Android).

---

## What It Is & What It Does

BankTracker is designed to answer one simple question at any time: **how much money can I actually spend today without touching rent, bills, installments, or upcoming due dates?**  
All data stays **exclusively on your device** (local SQLite database): no account, no cloud, and no direct bank logins required.

### 1. Multi-Account / Multiple Cards, Transfers & Real Spendable Balance
- **Multi-Account & Cards**: manage multiple bank accounts, prepaid cards, or cash (`All accounts` or filter by a single account right from Home), with default account, customizable icon and color, and **Transfers** between accounts (excluded from expenses, income, analytics, and budgets).
- **Actual Card Balance (up to today)**: each account is a continuous ledger showing the money actually on your card today, without prematurely deducting unpaid fixed expenses, future installments, or scheduled future expenses.
- **Fixed Expenses, Periodic Bills & Installment Plans (1–60 installments)** with reservation on your **Real Spendable Balance**:
  - **Infinite monthly recurring**: reserves the current month's amount until confirmed.
  - **Periodic bills (Bi-monthly, Quarterly, Semi-annual, Annual)**: car tax, insurance, utilities, with next due date, reminders up to 30 days in advance (12-month horizon), a dedicated section in *Fixed*, and full reservation on the Spendable Balance only during the due month or within 40 days prior (including early payment handling).
  - **Finite Installment Plan (1–60 installments)**: option to reserve all remaining installments immediately or only the current month, quick `− / +` stepper on active and completed plans, and `autoInsert` off by default.
  - **≤ 40-day future expense window**: one-off expenses scheduled within the next 40 days are set aside from your Real Spendable Balance without altering your actual card balance.
- **Android Home Screen Widget (Compact 4×1)**: native Kotlin widget adapting to Android Light/Dark theme showing your **Real Spendable Balance** (all accounts), an eye icon for instant privacy toggle (`••••`, synced with Discreet Mode), and a quick **`+`** button opening *New Expense* directly.

### 2. Monthly Category Budgets (Variable Expenses Only)
- Optional monthly cap configurable for every expense category (via **Analytics → Monthly Budgets** or **Settings → Categories**).
- Counts **only variable expenses** (`isExpense && !isFixed`) for the current month across all accounts, excluding fixed bills and transfers.
- Clear visual thresholds without intrusive push notifications: green `< 80%`, amber `80–99%`, red `≥ 100%`, with a compact Home banner shown only when at least one category reaches 80%.

### 3. Universal Bank Notification Sync (Android, 100% Offline)
- Native Android service (`BankNotificationListenerService`, `autobank` flavor) with persistent queue and automatic rebind (including Xiaomi/MIUI support) listening locally to notifications from **38 preconfigured banking/wallet apps** (BPER, Intesa Sanpaolo, UniCredit, Fineco, PostePay, Revolut, N26, BBVA, HYPE, Satispay, PayPal, Scalapay, Google Wallet, etc.) plus any other app installed on the device.
- Detects both **expenses** and **income**, filters OTP codes / promos without discarding contactless payments, and applies **cross-app deduplication within ±60s** (e.g., Google Wallet + bank app on the same payment) with automatic merchant enrichment in the Inbox.
- **Smart hybrid mode**: previously learned merchants are recorded automatically on the default account; new ones land in the **"To confirm" Inbox** where you pick account, category, and save the rule.
- Includes a built-in **Parser Simulator** in Settings to test any notification text.

### 4. Savings Pots, Deep Analytics & Local Wi-Fi Sync
- **Savings Pots & Separate Savings**: savings accounts with optional target goals; deposits and withdrawals support picking source/destination accounts without skewing spending analytics.
- **5 responsive tabs** (Bottom Bar on mobile, NavigationRail on Linux Desktop): `Home`, `Fixed`, `Transactions`, `Savings`, `Analytics` + `Settings`.
- **Analytics**: month-over-month comparison (`+% / -%`), Income vs Expenses chart (6M/12M), Fixed vs Variable breakdown, **Monthly Budgets (Variable Expenses)**, category donut chart with daily average and 6M average, **Top Merchants**, and **Total Net Worth** trend.
- **Customizable categories**, **5 languages (Italiano, English, Español, Français, Deutsch)** with system language detection, **local currency selector (€ / $ / £ / CHF)** per device, **Discreet Mode**, **Local P2P Wi-Fi Sync** (6-digit PIN, zero cloud), **CSV Import/Export**, and **Full JSON Backup/Restore** (including multi-accounts, periodic bills, and budgets).

---

## Step-by-Step Guide: Installing on Android (via USB)

### Step 1 — Choose Your Edition (Flavor)

BankTracker for Android comes in two flavors:

| Flavor | Package ID | Bank notification sync | Recommended for |
| :--- | :--- | :---: | :--- |
| **`autobank`** | `com.lucacossu.banktracker.autobank` | Yes (`NotificationListenerService`) | Full personal use with automatic offline reading of bank notifications |
| **`public`** | `com.lucacossu.banktracker` | No | Manual / CSV tracking without notification listener permission |

> Because the two flavors have different Package IDs, they do not overwrite each other — install only the one you intend to use.

---

### Step 2 — PC Prerequisites

- A **USB data cable** (not charge-only).
- **ADB** (*Android Platform Tools*):
  - **Linux (Ubuntu/Debian/Fedora)**: `sudo apt install adb` or `sudo dnf install android-tools`
  - **macOS**: `brew install android-platform-tools`
  - **Windows**: download [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools) and extract the `.zip`.
- *(Only if building the APK from source)*: **Flutter SDK** and **Android SDK** installed (`flutter doctor` clean for Android toolchain).

---

### Step 3 — Prepare Your Android Phone

1. Open **Settings → About phone** (on Xiaomi/MIUI/HyperOS: *About phone*).
2. Tap **Build number** (on Xiaomi: *MIUI version* / *OS version*) **7 times** in a row until you see *"You are now a developer!"*.
3. Go back to **Settings → System → Developer options** (on Xiaomi: *Additional settings → Developer options*).
4. Enable **USB debugging**.
5. **Xiaomi / Redmi / POCO (MIUI / HyperOS) only**: also enable **Install via USB** (and *USB debugging (Security settings)* if prompted).
6. Connect your phone to the PC via USB, select **File transfer** mode, and when the **"Allow USB debugging?"** dialog appears on your phone, check *Always allow from this computer* and tap **Allow**.

Verify on your PC terminal that the device is detected:

```bash
adb devices
```

You should see your device serial followed by `device` (not `unauthorized`).

---

### Step 4 — Get or Build the APK

If you already have the `.apk` file ready, skip straight to **Step 5**.  
If you are building from source:

```bash
git clone <repository-url>
cd Spese
flutter pub get

# Pick ONE of the two commands (android-arm64 covers all modern phones and uses low RAM):

# 1) Full edition with Bank Notification Sync (recommended)
flutter build apk --flavor autobank --release --target-platform android-arm64

# 2) Standard edition without bank notification listener
flutter build apk --flavor public --release --target-platform android-arm64
```

*(If you have an older 32-bit device or want a universal multi-ABI APK, omit `--target-platform android-arm64`.)*

The APK will be generated at:
- `build/app/outputs/flutter-apk/app-autobank-release.apk`
- `build/app/outputs/flutter-apk/app-public-release.apk`

---

### Step 5 — Install on Android via USB

Run from your PC terminal (the `-r` flag upgrades an existing installation while keeping all your data):

```bash
# For the autobank flavor
adb install -r build/app/outputs/flutter-apk/app-autobank-release.apk

# Or for the public flavor
adb install -r build/app/outputs/flutter-apk/app-public-release.apk
```

Once you see **`Success`**, **BankTracker** is installed on your phone.

> **Flutter shortcut (build + install over USB in one step):**
> ```bash
> flutter install --flavor autobank --release
> ```

#### Alternative without `adb` (Direct APK Copy via USB)
1. Connect the phone to your PC in **File Transfer (MTP)** mode and copy `app-autobank-release.apk` (or `app-public-release.apk`) to the phone's `Download` folder.
2. Open the **File Manager** on your phone, tap the `.apk` file, and allow *Install unknown apps* if prompted.
3. Tap **Install**.

---

### Step 6 — Post-Installation Setup on Android

1. **Notifications permission**: on first launch, allow notifications so scheduled reminders for bills and future expenses can fire.
2. **`autobank` flavor only — Bank Notification Access**:
   - Open **BankTracker → Settings → Bank Notification Sync** and tap the toggle to open Android's **Notification access** settings.
   - Enable **BankTracker Sync Notifiche Bancarie**.
   - **On Android 13 / 14 / 15+ (if the toggle is greyed out / "Restricted setting")**:
     1. Open **Android Settings → Apps → BankTracker** (*App info*).
     2. Tap the **three dots (`⋮`)** in the top-right corner → **Allow restricted settings** (confirm with PIN/biometrics).
     3. Go back to *Notification access* and enable **BankTracker Sync Notifiche Bancarie**.
   - **On Xiaomi (MIUI/HyperOS), Samsung, Oppo, Huawei**: in BankTracker's *App info*, enable **Autostart** and set **Battery → Unrestricted** so the OS does not kill the background listener.
3. **4×1 Home Screen Widget (optional)**: long-press an empty area of your Home screen → **Widgets** → find **BankTracker** and drag the `4×1` widget onto your Home screen.

---

### Updating Without Losing Data

- Before updating, it is always good practice to save a backup via **Settings → Export JSON Backup**.
- As long as the new APK is signed with the **same signing key** (same PC / same `android/key.properties`), simply run:
  ```bash
  adb install -r build/app/outputs/flutter-apk/app-autobank-release.apk
  ```
  All accounts, transactions, recurring bills, and settings will be preserved.
- If you encounter `INSTALL_FAILED_UPDATE_INCOMPATIBLE` (different signing key across machines), export a **JSON Backup** first, uninstall the old app, install the new APK, and restore the JSON backup.

---

## Build, Test & Linux Desktop

```bash
flutter pub get
flutter analyze
flutter test

# Run on Linux Desktop
flutter run -d linux

# Build iOS IPA (on macOS / GitHub Actions workflow "Build iOS IPA (Unsigned)")
flutter build ios --release --no-codesign
```

---

## Free Installation on iPhone (Sideload Without an Apple Developer Account)

1. Download `BankTracker-ios-unsigned.ipa` from the **Artifacts** of the GitHub Actions workflow **Build iOS IPA (Unsigned)** (extract the `.zip`).
2. Install it on your iPhone using one of these free tools (with your free Apple ID):
   - **Sideloadly** (Windows / macOS, via USB cable): drag and drop `BankTracker-ios-unsigned.ipa`, enter your Apple ID, and click **Start**.
   - **SideStore / AltStore**: import `BankTracker-ios-unsigned.ipa` directly on the phone (automatic 7-day signature refresh over Wi-Fi).
3. On your iPhone go to **Settings → General → VPN & Device Management**, tap your Apple ID, and choose **Trust** (on iOS 16+, also enable *Developer Mode* under *Privacy & Security* if prompted).
4. On first launch, allow **Notifications** (for bill reminders) and **Local Network** (for Wi-Fi Sync with PC/Android).
