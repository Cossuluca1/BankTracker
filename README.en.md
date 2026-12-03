# <img src="assets/icon/banktracker_icon.png" width="38" height="38" align="absmiddle" alt="BankTracker logo" /> BankTracker

[🇮🇹 Italiano](README.md) | 🇬🇧 English

BankTracker is a mobile app for Android and iPhone built around one simple question: how much money can I actually spend today without touching rent, bills, installments, or upcoming due dates?

It works completely offline. There are no accounts, no cloud sync, and the Android release build doesn't even ask for Internet permission—everything stays in a local database on your phone.

---

## Screenshots

| Home | Fixed & Installments | Analytics | Spending by Category | Top Merchants |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshot/home.jpeg" width="160" alt="Home screen with Real Spendable Balance" /> | <img src="screenshot/fixed-installments.jpeg" width="160" alt="Fixed bills and installment plans" /> | <img src="screenshot/analytics-overview.jpeg" width="160" alt="Income vs Expenses analytics" /> | <img src="screenshot/analytics-categories.jpeg" width="160" alt="Spending by category breakdown" /> | <img src="screenshot/analytics-merchants.jpeg" width="160" alt="Top merchants of the month" /> |

---

## Download & install

You don't need to download the source code or install developer tools. Just tap the file for your phone below (or browse the [Releases](https://github.com/Cossuluca1/BankTracker/releases/latest) page).

| Device | Direct download | What's different |
| :--- | :--- | :--- |
| Android (recommended) | [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) | Full version: reads bank notifications locally to log transactions automatically |
| Android (no warnings) | [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) | Same app without notification permission (manual entry or CSV import): installs with zero Play Protect alerts |
| iPhone (iOS) | [BankTracker-ios-unsigned.ipa](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa) | Free sideload via Sideloadly, SideStore, or AltStore |

Both Android editions have separate Package IDs (`com.lucacossu.banktracker.autobank` and `com.lucacossu.banktracker`), so pick and install only the one you want to use.

### Android installation

#### Directly on your phone
1. Download [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk).
2. Tap the downloaded file, allow installing unknown apps if prompted, and tap Install.
3. If Google Play Protect shows a warning (common for sideloaded apps that read bank notifications):
   - Tap *More details → Install anyway*, if shown.
   - If Play Protect blocks browser installs on your device, the recommended way is the USB `adb` method below (or [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) for a warning-free install). If you don't have a computer handy, you can alternatively pause Play Protect scanning in the Play Store settings just while installing and turn it right back on afterward—at your own risk; installing via `adb` is still recommended.

#### Over USB with `adb` (skips Play Protect & Restricted Settings blocks)
1. On your phone enable *Developer options* (tap *Build number* 7 times in *About phone*) and turn on *USB debugging* (on Xiaomi/MIUI also enable *Install via USB*).
2. On your computer install `adb` (`sudo apt install adb`, `sudo dnf install android-tools`, `brew install android-platform-tools`, or [Windows Platform-Tools](https://developer.android.com/tools/releases/platform-tools)).
3. Plug in your phone, accept the authorization prompt on screen, and run:
   ```bash
   adb install -r BankTracker-android-autobank-arm64.apk
   ```
   The `-r` flag also lets you update the app later while keeping all your data.

#### First launch (`autobank` only)
1. Allow notifications on first launch so BankTracker can remind you about upcoming bills.
2. Open *Settings → Bank Notification Sync* and enable *BankTracker Bank Notification Sync* in Android's notification access screen.
   - On Android 13, 14, and 15+, if the toggle is greyed out (*Restricted setting*), open *Android Settings → Apps → BankTracker → `⋮` (top right) → Allow restricted settings*, then come back and enable it.
   - On Xiaomi, Samsung, Oppo, and Huawei devices, turn on *Autostart* and set battery usage to *No restrictions* in app info so the background service stays alive.
3. If you like, add the 4×1 Home widget (long-press your home screen → *Widgets* → *BankTracker*) to glance at your Real Spendable Balance, toggle privacy mode, or log a quick expense with `+`.

### Free iPhone installation

1. Download [BankTracker-ios-unsigned.ipa](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa).
2. Install it with your free Apple ID using Sideloadly on Windows/macOS (drag the `.ipa`, enter your Apple ID, and click Start) or on-device with SideStore or AltStore (which refresh signing automatically every 7 days).
3. On iPhone go to *Settings → General → VPN & Device Management*, tap your Apple ID, and tap *Trust* (on iOS 16+ you may also be prompted to enable *Developer Mode* under *Privacy & Security*).

#### Automatic tracking on iPhone with Apple Pay (Shortcuts)

iOS doesn't allow apps to read third-party bank notifications like Android does, but you can still log every Apple Pay purchase automatically in the background (from both iPhone and Apple Watch) using Apple's *Shortcuts* app on iOS 17+:

1. Open the *Shortcuts* app on your iPhone, go to the *Automation* tab, tap `+`, and choose *Transaction*.
2. Pick the Apple Wallet cards you want to track, select *Run Immediately* (no confirmation prompt), and tap *Next*.
3. Tap *New Blank Automation*, search for *BankTracker*, and add the *Registra spesa Apple Pay* action.
4. Connect the 3 fields to the Transaction input: *Importo* → *Amount*, *Esercente* → *Merchant*, *Carta* → *Card or Pass*, then tap *Done*.

Every time you pay with Apple Pay, BankTracker records the expense quietly in the background without even opening: if the card name matches one of your accounts (e.g. Revolut) it picks that account automatically, sends new merchants to your *To Confirm* inbox, and auto-logs learned ones. You can also view this guide anytime inside *Settings* on iPhone.

---

## How the app works

### Your actual balance vs. what you can really spend
When you first open BankTracker, enter how much money you currently have on each card, bank account, or in cash (tap the balance on Home, or go to *Settings → Accounts / Cards*). Moving money between your own accounts is handled with Transfers (*Giroconti*), so internal moves never distort your expenses or charts.

From there the app separates two numbers that make everyday budgeting much clearer: the actual balance sitting on your card today, and your **Real Spendable Balance**—what's genuinely left once upcoming bills and commitments are set aside.

### Fixed bills, periodic expenses & installments
In the *Fixed* tab you can add rent, monthly subscriptions, installment plans (1 to 60 installments, choosing whether to reserve all remaining payments upfront or just this month's), and periodic bills like car tax or insurance (bi-monthly, quarterly, semi-annual, or annual). Monthly fixed bills are held out of your Spendable balance until you mark them paid; periodic bills and future one-off expenses trigger early reminders and are reserved from Spendable once they fall within 40 days, without touching today's real card balance.

### Automatic or manual tracking
With the `autobank` edition on Android, BankTracker reads notifications locally from 38+ banks and wallets (including Revolut, N26, BBVA, PayPal, Google Wallet, Intesa, UniCredit, BPER, and PostePay), ignoring OTP codes and deduplicating overlapping alerts within 60 seconds. On iPhone, you can set up the Apple Pay Shortcuts automation above for hands-free tracking, while on `public` (or for non-Apple Pay moves) you can log expenses manually with `+` or import them from a CSV file. Whenever an automatic expense comes from a new merchant, it lands in your *To Confirm* inbox: pick a category and account once, save the rule, and next time it logs itself.

### Budgets, savings pots & analytics
To keep everyday spending in check, you can set optional monthly caps per category on variable expenses only (fixed bills and transfers don't count), with clear visual cues at 80% and 100%. The *Savings* tab lets you set money aside in separate pots with optional goals without skewing monthly spending charts, while *Analytics* shows month-over-month comparisons, 6- and 12-month trends, top merchants, and your net worth over time.

### Languages, privacy & backups
BankTracker supports five languages (Italian, English, Spanish, French, and German), four currencies (EUR, USD, GBP, CHF), light/dark themes, and a quick eye icon at the top to hide amounts whenever someone is nearby. From *Settings* you can export a full JSON backup anytime and restore it on a new phone—just make sure to grab a copy before switching devices or uninstalling.

---

<details>
<summary>For developers: building from source & automated releases</summary>

Local builds require the Flutter SDK (stable) and Android SDK (or Xcode on macOS for iOS):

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

[`.github/workflows/release-mobile.yml`](.github/workflows/release-mobile.yml) automatically builds both Android APKs and the iOS IPA and publishes them to GitHub Releases on every `v*` tag (e.g. `git tag v2.1.0 && git push origin v2.1.0`). To sign APKs in CI with your release keystore, add `ANDROID_KEYSTORE_BASE64` (`base64 path/to/your.jks | tr -d '\n'`), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD` to Repository Secrets; if unset, the workflow falls back to debug signing.

</details>

---

## License

BankTracker is released under the [PolyForm Noncommercial 1.0.0](LICENSE) license: free for personal use, studying, modifying, and contributing, while commercial use and resale are prohibited.
