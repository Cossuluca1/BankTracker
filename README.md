# BankTracker

Applicazione **Flutter 100% offline** per **Android**, **iOS** e **Linux Desktop** dedicata alla gestione del budget personale, del saldo realmente spendibile e alla sincronizzazione locale delle notifiche bancarie (Android).

---

## Funzionalità Principali

### 1. Multi-Conto / Più Carte, Giroconti & Saldo Spendibile Reale
- **Multi-conto & Carte**: gestisci più conti bancari, carte prepagate o contanti (`Tutti i conti` o filtro per singolo conto direttamente dalla Home), con conto predefinito, icona e colore personalizzabili e **Giroconti** tra conti (esclusi da spese, entrate, statistiche e budget).
- **Saldo effettivo su carta (fino a oggi)**: ogni conto è un ledger continuo che mostra i soldi realmente presenti sulla carta oggi, senza scalare in anticipo spese fisse non pagate, rate future o spese programmate con data futura.
- **Spese Fisse, Periodiche & Piani a Rate (1–60 rate)** con riserva sul **Saldo Spendibile Reale**:
  - **Ricorrente mensile infinita**: riserva la rata del mese corrente finché non è confermata.
  - **Scadenze periodiche (Bimestrale, Trimestrale, Semestrale, Annuale)**: bollo auto, assicurazione, TARI, bollette bimestrali, con prossima data di scadenza, promemoria fino a 30 giorni prima (orizzonte 12 mesi), sezione dedicata in *Fisse* e riserva integrale sullo Spendibile solo nel mese di scadenza o entro i 40 giorni precedenti (con gestione pagamento anticipato).
  - **Piano a Rate finito (1–60 rate)**: con opzione per bloccare subito tutte le rate residue o solo il mese corrente, stepper rapido `− / +` su piani attivi e completati e `autoInsert` spento di default.
  - **Finestra spese future ≤ 40 giorni**: le spese una-tantum programmate entro i prossimi 40 giorni vengono accantonate dal Saldo Spendibile Reale senza alterare il saldo attuale della carta.
- **Widget Home Screen Android (Compatto 4×1)**: widget nativo Kotlin adattivo al tema Chiaro/Scuro di Android con **Saldo Spendibile Reale** (tutti i conti), icona occhio per toggle privacy istantaneo (`••••`, allineato alla Modalità discreta) e pulsante rapido **`+`** che apre direttamente *Nuova Spesa*.

### 2. Budget Mensili per Categoria (Solo Spese Variabili)
- Tetto mensile opzionale configurabile per ogni categoria di uscita (da **Analisi → Budget Mensili** o da **Impostazioni → Categorie**).
- Conta **esclusivamente le spese variabili** (`isExpense && !isFixed`) del mese su tutti i conti, escludendo spese fisse e giroconti.
- Soglie visive chiare senza notifiche push invasive: verde `< 80%`, ambra `80–99%`, rosso `≥ 100%`, con banner compatto in Home visibile solo quando almeno una categoria raggiunge l'80%.

### 3. Sincronizzazione Universale Notifiche Bancarie (Android, 100% Offline)
- Servizio nativo Android (`BankNotificationListenerService`, flavor `autobank`) con coda persistente e rebind automatico (incluso supporto Xiaomi/MIUI) che ascolta in locale le notifiche di **38 app bancarie/wallet preconfigurate** (BPER, Intesa Sanpaolo, UniCredit, Fineco, PostePay, Revolut, N26, BBVA, HYPE, Satispay, PayPal, Scalapay, Google Wallet, ecc.) più qualsiasi altra app installata sul telefono.
- Riconosce sia **uscite** sia **entrate**, filtra codici OTP / promozioni senza scartare pagamenti contactless e applica **deduplicazione cross-app entro ±60s** (es. Google Wallet + BPER sullo stesso pagamento) con arricchimento automatico dell'esercente in Inbox.
- **Modalità ibrida intelligente**: gli esercenti già appresi vengono registrati subito sul conto predefinito; i nuovi passano dall'**Inbox "Da confermare"** dove puoi scegliere conto, categoria e memorizzare la regola.
- Include un **Simulatore Parser** nelle Impostazioni per testare qualsiasi testo di notifica.

### 4. Salvadanai, Analisi Approfondite & Sync Wi-Fi LAN
- **Salvadanai & Risparmi Separati**: conti risparmio con obiettivo opzionale; versamenti e prelievi supportano la scelta del conto di origine/destinazione senza falsare le statistiche di spesa.
- **5 tab responsive** (Bottom Bar su mobile, NavigationRail su Linux Desktop): `Home`, `Fisse`, `Movimenti`, `Salvadanai`, `Analisi` + `Impostazioni`.
- **Analisi**: confronto col mese precedente (`+% / -%`), grafico Entrate vs Uscite (6M/12M), Fisse vs Variabili, **Budget Mensili (Spese Variabili)**, ciambella categorie con media giornaliera e media 6M, **Top Esercenti** e andamento **Patrimonio Totale**.
- **Categorie personalizzabili**, **5 lingue (Italiano, English, Español, Français, Deutsch)** con rilevamento lingua di sistema, **selettore valuta (€ / $ / £ / CHF)** locale al dispositivo, **Modalità discreta**, **Sync Wi-Fi Locale P2P** (con PIN a 6 cifre, zero cloud), **Import/Export CSV** e **Backup/Ripristino JSON completo** (inclusi conti multipli, scadenze periodiche e budget).

---

## Compilazione & Test

```bash
flutter pub get
flutter analyze
flutter test

# Esecuzione su Linux Desktop
flutter run -d linux

# Build APK Android release (singola architettura, bassa RAM)
flutter build apk --flavor public --release --target-platform android-arm64
flutter build apk --flavor autobank --release --target-platform android-arm64

# Build iOS IPA (su macOS / GitHub Actions workflow "Build iOS IPA (Unsigned)")
flutter build ios --release --no-codesign
```

---

## Installazione gratuita su iPhone (Sideload senza Apple Developer Account)

1. Scarica `BankTracker-ios-unsigned.ipa` dagli **Artifacts** del workflow GitHub Actions **Build iOS IPA (Unsigned)** (estrai lo `.zip`).
2. Installalo su iPhone usando una di queste app gratuite (col proprio Apple ID gratuito):
   - **Sideloadly** (Windows / macOS, via cavo USB): trascina `BankTracker-ios-unsigned.ipa`, inserisci il tuo Apple ID e premi **Start**.
   - **SideStore / AltStore**: importa `BankTracker-ios-unsigned.ipa` direttamente sul telefono (rinnovo automatico della firma ogni 7 giorni via Wi-Fi).
3. Su iPhone vai in **Impostazioni → Generali → VPN e gestione dispositivi**, tocca il tuo Apple ID e seleziona **Autorizza** (su iOS 16+ attiva anche *Modalità sviluppatore* in *Privacy e sicurezza* se richiesto).
4. Alla prima apertura accetta i permessi **Notifiche** (per i promemoria) e **Rete locale** (per la Sync Wi-Fi con PC/Android).
