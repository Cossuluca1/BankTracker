[← Back to README](../README.en.md) · [🇮🇹 Italiano](install-ios.md) | 🇬🇧 English · [Android Guide →](install-android.en.md)

# Free iPhone (iOS) installation

## 1. Download & install the app

1. Download [BankTracker-ios-unsigned.ipa](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa).
2. Install it with your free Apple ID using:
   - **Sideloadly** on Windows/macOS (drag the `.ipa`, enter your Apple ID, and click *Start*), or
   - **SideStore** or **AltStore** directly on-device (which refresh signing automatically every 7 days).
3. On iPhone go to *Settings → General → VPN & Device Management*, tap your Apple ID, and tap **Trust** (on iOS 16+ you may also be prompted to enable *Developer Mode* under *Privacy & Security*).

---

## 2. Automatic tracking on iPhone with Apple Pay (Shortcuts)

iOS doesn't allow apps to read third-party bank notifications like Android does, but you can still log every Apple Pay purchase automatically in the background (from both iPhone and Apple Watch) using Apple's *Shortcuts* app on iOS 17+:

1. Open the *Shortcuts* app on your iPhone, go to the *Automation* tab, tap `+`, and choose *Transaction*.
2. Pick the Apple Wallet cards you want to track, select *Run Immediately* (no confirmation prompt), and tap *Next*.
3. Tap *New Blank Automation*, search for *BankTracker*, and add the *Registra spesa Apple Pay* action.
4. Connect the 3 fields to the Transaction input: *Importo* → *Amount*, *Esercente* → *Merchant*, *Carta* → *Card or Pass*, then tap *Done*.

Every time you pay with Apple Pay, BankTracker records the expense immediately and quietly in the background without even opening: if the card name matches one of your accounts (e.g. Revolut) it picks that account automatically and guesses the category; if you later adjust the name or category you can save a merchant rule for next time. You can also view this guide anytime inside *Settings* on iPhone.

---

[← Back to README](../README.en.md) · [Android Guide →](install-android.en.md)
