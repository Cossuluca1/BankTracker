# BankTracker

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

| Device                | Direct download                                                                                                                                    | What's different                                                                                              |
| :-------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------ |
| Android (recommended) | [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) | Full version: reads bank notifications locally to log transactions automatically                              |
| Android (no warnings) | [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk)     | Same app without notification permission (manual entry or CSV import): installs with zero Play Protect alerts |
| iPhone (iOS)          | [BankTracker-ios-unsigned.ipa](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa)                     | Free sideload via Sideloadly, SideStore, or AltStore                                                          |

Both Android editions have separate Package IDs (`com.lucacossu.banktracker.autobank` and `com.lucacossu.banktracker`), so pick and install only the one you want to use.

### Installation guides

- 🤖 **[Android installation guide](docs/install-android.en.md)** — direct phone install, Play Protect, USB `adb`, `autobank` first launch, and Home widget
- 🍎 **[Free iPhone (iOS) installation guide](docs/install-ios.en.md)** — Sideloadly / SideStore / AltStore and Apple Pay Shortcuts automation

---

## How the app works

### Your actual balance vs. what you can really spend

When you first open BankTracker, enter how much money you currently have on each card, bank account, or in cash (tap the balance on Home, or go to *Settings → Accounts / Cards*). Moving money between your own accounts is handled with Transfers (*Giroconti*), so internal moves never distort your expenses or charts.

From there the app separates two numbers that make everyday budgeting much clearer: the actual balance sitting on your card today, and your **Real Spendable Balance**—what's genuinely left once upcoming bills and commitments are set aside.

### Fixed bills, periodic expenses & installments

In the *Fixed* tab you can add rent, monthly subscriptions, installment plans (1 to 60 installments, choosing whether to reserve all remaining payments upfront or just this month's), and periodic bills like car tax or insurance (bi-monthly, quarterly, semi-annual, or annual). Monthly fixed bills are held out of your Spendable balance until you mark them paid; periodic bills and future one-off expenses trigger early reminders and are reserved from Spendable once they fall within 40 days, without touching today's real card balance.

### Automatic or manual tracking

With the `autobank` edition on Android, BankTracker reads notifications locally from 38+ banks and wallets (including Revolut, N26, BBVA, PayPal, Google Wallet, Intesa, UniCredit, BPER, and PostePay), ignoring OTP codes and deduplicating overlapping alerts within 60 seconds. On iPhone, you can set up the [Apple Pay Shortcuts automation](docs/install-ios.en.md#2-automatic-tracking-on-iphone-with-apple-pay-shortcuts) for hands-free tracking, while on `public` (or for non-Apple Pay moves) you can log expenses manually with `+` or import them from a CSV file. All automatic expenses are logged immediately into *Transactions* with a guessed category (no confirmation inbox needed); if you ever edit a merchant's name or category, you can save the rule for future payments, and you can edit any learned rule's category or remove it anytime under *Settings → Learned merchant rules*.

### Monthly budget, savings pots & analytics

From *Settings* you can set an optional global **Monthly Spending Budget** across all accounts, choosing whether to include fixed expenses paid this month or count variable expenses only (future-dated expenses, income, savings transfers, and account transfers are always excluded). When active, a dedicated card appears on Home showing your **remaining spendable budget** (or overspent amount), a color-coded progress bar, and your remaining daily allowance for the rest of the month; it resets automatically every month, can be edited or disabled with a tap, and can trigger both a heads-up system notification and an in-app alert once at 80% and 100%.

You can also set optional per-category monthly caps on variable expenses only, with clear visual cues at 80% and 100%. The *Savings* tab lets you set money aside in separate pots with optional goals without skewing monthly spending charts, while *Analytics* shows month-over-month comparisons, 6- and 12-month trends, top merchants, and your net worth over time.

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
