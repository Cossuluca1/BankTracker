# BankTracker

🇮🇹 **Italiano** | [🇬🇧 English](README.en.md)

App mobile **100% offline** per **Android** e **iOS** dedicata al budget personale e al **Saldo Spendibile Reale**: ti mostra quanto puoi spendere oggi senza intaccare affitto, bollette, rate o scadenze in arrivo.

> **Privacy reale**: zero account, zero cloud, **zero permesso Internet** nella build Android release. Tutti i dati restano in un database SQLite locale sul tuo telefono.

---

## Scarica e Installa (1 solo file, download diretto)

Non serve clonare la repository né installare Flutter: tocca direttamente il link per il tuo telefono qui sotto *(oppure apri la pagina [Releases](https://github.com/Cossuluca1/BankTracker/releases/latest))*.

| Dispositivo | Download diretto | Note |
| :--- | :--- | :--- |
| **Android (Consigliato)** | [**Scarica `BankTracker-android-autobank-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) | Versione completa con **lettura automatica offline delle notifiche bancarie** |
| **Android (Senza avvisi)** | [**Scarica `BankTracker-android-public-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) | Stessa app **senza permesso notifiche** (inserimento manuale / import CSV): zero blocchi Play Protect |
| **iPhone (iOS)** | [**Scarica `BankTracker-ios-unsigned.ipa`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa) | Installazione gratuita tramite Sideloadly, SideStore o AltStore |

> Le due edizioni Android hanno Package ID diversi (`com.lucacossu.banktracker.autobank` e `com.lucacossu.banktracker`): installa solo quella che vuoi usare.

---

### Installazione su Android

#### Metodo rapido (direttamente dal telefono)

1. Scarica [**`BankTracker-android-autobank-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk).
2. Tocca il file `.apk` scaricato, consenti *Installa app sconosciute* se richiesto e premi **Installa**.
3. **Se Google Play Protect mostra un avviso** (normale per app fuori dal Play Store che leggono le notifiche bancarie):
   - Tocca **Ulteriori dettagli → Installa comunque** (se disponibile).
   - Se invece Play Protect blocca l'installazione dal browser, usa il **Metodo USB (`adb`)** qui sotto — oppure, **se preferisci zero avvisi e installazione immediata**, scarica [**`BankTracker-android-public-arm64.apk`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk).

#### Metodo alternativo via USB (`adb` — evita blocchi Play Protect e Impostazioni con restrizioni)

1. Sul telefono attiva **Opzioni sviluppatore** (tocca 7 volte *Numero build* in *Info telefono*) → attiva **Debug USB** *(su Xiaomi/MIUI attiva anche Installa tramite USB)*.
2. Sul PC installa `adb` (`sudo apt install adb` / `sudo dnf install android-tools` / `brew install android-platform-tools` / [Platform-Tools Windows](https://developer.android.com/tools/releases/platform-tools)).
3. Collega il telefono via USB, autorizza il PC sul popup e lancia:
   ```bash
   adb install -r BankTracker-android-autobank-arm64.apk
   ```

   *(Il flag `-r` aggiorna l'app mantenendo tutti i dati.)*

#### Configurazione dopo l'installazione (solo per `autobank`)

1. Alla prima apertura consenti le **Notifiche** (per i promemoria scadenze).
2. Vai in **Impostazioni → Sync Notifiche Bancarie** e attiva **BankTracker Sync Notifiche Bancarie** nell'*Accesso alle notifiche* di Android.
   - **Android 13 / 14 / 15+ (interruttore grigio / "Impostazione con restrizioni")**: apri *Impostazioni Android → App → BankTracker → `⋮` (in alto a destra) → Consenti impostazioni con restrizioni*, poi torna ad attivare l'interruttore.
   - **Xiaomi / Samsung / Oppo / Huawei**: in *Info app* attiva **Avvio automatico** e imposta **Batteria → Nessuna restrizione**.
3. *(Opzionale)* **Widget Home 4×1**: tieni premuto sulla Home → *Widget* → aggiungi **BankTracker** (mostra Saldo Spendibile, toggle privacy e tasto rapido `+`).

---

### Installazione gratuita su iPhone (iOS)

1. Scarica [**`BankTracker-ios-unsigned.ipa`**](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa).
2. Installalo con il tuo Apple ID gratuito tramite:
   - **Sideloadly** (Windows / macOS via USB): trascina il file `.ipa`, inserisci il tuo Apple ID e clicca **Start**.
   - **SideStore / AltStore**: importa il file `.ipa` sul telefono (rinnovo automatico della firma ogni 7 giorni).
3. Su iPhone vai in **Impostazioni → Generali → VPN e gestione dispositivi**, tocca il tuo Apple ID e premi **Autorizza** *(su iOS 16+ abilita anche Modalità sviluppatore in Privacy e sicurezza se richiesto)*.

---

## Guida rapida all'uso

1. **Imposta i conti e il saldo reale**In **Home** tocca il saldo o apri **Impostazioni → Conti / Carte** per inserire il saldo effettivo presente oggi sulla tua carta/conto. Puoi aggiungere più conti o carte e usare i **Giroconti** per spostare denaro tra conti senza falsare spese, entrate o statistiche.
2. **Aggiungi Spese Fisse, Periodiche e Rate (tab `Fisse`)**

   - **Ricorrenti mensili** (es. affitto, abbonamenti): vengono accantonate dal **Saldo Spendibile Reale** finché non le segni come pagate.
   - **Scadenze periodiche** (bimestrali, trimestrali, semestrali, annuali — es. bollo, assicurazione, TARI): promemoria fino a 30 giorni prima e riserva sullo Spendibile nei 40 giorni precedenti la scadenza.
   - **Piani a rate (1–60 rate)**: scegli se bloccare subito tutte le rate residue o solo quella del mese.
   - **Spese future una-tantum**: quelle entro 40 giorni vengono già riservate nello Spendibile senza cambiare il saldo reale di oggi.
3. **Registra i movimenti (tab `Movimenti` o tasto `+`)**

   - Con **`autobank` (Android)** le notifiche di oltre **38 app bancarie/wallet** (BPER, Intesa, UniCredit, Fineco, PostePay, Revolut, N26, BBVA, HYPE, Satispay, PayPal, Google Wallet, ecc.) vengono catturate in locale con deduplicazione entro ±60s: gli esercenti nuovi finiscono nell'**Inbox "Da confermare"**; una volta salvata la regola, i pagamenti futuri vengono registrati in automatico.
   - Con **`public` o iPhone** inserisci i movimenti manualmente o importi un file **CSV** da **Impostazioni**.
4. **Controlla Budget, Salvadanai e Analisi (`Salvadanai` & `Analisi`)**

   - **Budget Mensili**: imposta un tetto mensile opzionale per categoria sulle **sole spese variabili** (verde `< 80%`, ambra `80–99%`, rosso `≥ 100%`).
   - **Salvadanai**: metti da parte risparmi separati con obiettivo opzionale senza alterare le spese del mese.
   - **Analisi**: confronto col mese precedente, grafici 6M/12M Entrate vs Uscite, Fisse vs Variabili, Top Esercenti e andamento Patrimonio Totale.
5. **Backup e Personalizzazione (`Impostazioni`)**

   - **5 lingue** (IT, EN, ES, FR, DE), **4 valute** (`€`, `$`, `£`, `CHF`), tema Chiaro/Scuro e **Modalità discreta** (icona occhio in alto per nascondere gli importi).
   - **Backup JSON completo** (*Esporta / Ripristina*) per salvare o trasferire tutti i dati tra telefoni (eseguilo sempre prima di cambiare dispositivo o disinstallare l'app).

---

<details>
<summary><strong>Per sviluppatori: compilazione da sorgente e rilascio</strong></summary>

### Compilazione locale

Richiede **Flutter SDK** (canale stable) e **Android SDK** (o Xcode su macOS per iOS).

```bash
git clone https://github.com/Cossuluca1/BankTracker.git
cd BankTracker
flutter pub get
flutter analyze
flutter test --concurrency=1

# Android APK arm64 (autobank oppure public)
flutter build apk --flavor autobank --release --target-platform android-arm64
flutter build apk --flavor public --release --target-platform android-arm64

# iOS IPA unsigned (su macOS)
flutter build ios --release --no-codesign
```

### Pubblicare una nuova Release automatica

Il workflow [`.github/workflows/release-mobile.yml`](.github/workflows/release-mobile.yml) compila automaticamente entrambi gli APK Android (`autobank` + `public`) e l'IPA iOS e li pubblica su **GitHub Releases** a ogni tag `v*`:

```bash
git tag v2.0.0
git push origin v2.0.0
```

Per firmare gli APK in CI con la tua chiave release definitiva (così gli aggiornamenti non richiedono disinstallazione), imposta nei **Repository Secrets** di GitHub:

- `ANDROID_KEYSTORE_BASE64` (`base64 -w 0 percorso/del/tuo.keystore`)
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Se i Secrets non sono ancora configurati, il workflow usa automaticamente la chiave debug come fallback.

</details>
