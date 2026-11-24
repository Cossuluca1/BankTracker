# BankTracker

Applicazione **Flutter 100% offline** per **Android**, **iOS** e **Linux Desktop** dedicata alla gestione del budget personale, del saldo realmente spendibile e alla sincronizzazione locale delle notifiche bancarie (Android).

---

## Funzionalità Principali

### 1. Saldo Spendibile Reale & Moltiplicatore Mesi Futuri
- **Conto principale continuo** su ciclo mese solare (1° – fine mese): il saldo del conto si trascina correttamente tra un mese e l'altro.
- **Spese Fisse Mensili (giorno 1–31)** con **moltiplicatore intero (`1x`, `2x`, `3x`, `4x`...)**:
  - `1x`: riserva solo il mese corrente finché non è pagato.
  - `2x`: riserva questo mese + il mese successivo nel **Saldo Spendibile Reale**. Una volta pagato il mese corrente, il saldo conto scende di `1x` e il mese successivo resta comunque protetto (nessun doppio conteggio).
  - `3x`: riserva questo mese + i 2 mesi successivi.
  - Le statistiche mensili contano sempre e solo l'importo reale (`1x`) speso nel mese.
- **Auto-inserimento intelligente**, deduplicazione con le notifiche bancarie e **promemoria locali schedulati in background**.

### 2. Sincronizzazione Universale Notifiche Bancarie (Android, 100% Offline)
- Servizio nativo Android (`BankNotificationListenerService`) che ascolta in locale le notifiche di **qualsiasi app bancaria o wallet** scelta dall'utente (BPER, Intesa Sanpaolo, UniCredit, Fineco, PostePay, Revolut, N26, BBVA, HYPE, Satispay, PayPal, Google Wallet, ecc., più qualsiasi altra app installata sul telefono).
- Riconosce sia **uscite** (pagamenti carta, addebiti, bonifici in uscita) sia **entrate** (bonifici ricevuti, accrediti, rimborsi) e filtra codici OTP / promozioni.
- **Modalità ibrida intelligente**: gli esercenti già appresi vengono registrati subito; i nuovi passano dall'**Inbox "Da confermare"** dove con 1 tocco confermi categoria e insegni la regola per le volte successive.
- Include un **Simulatore Parser** nelle Impostazioni per testare qualsiasi testo di notifica.

### 3. Salvadanai & Risparmi Separati
- Conti risparmio separati dal conto principale (es. Fondo Emergenze, Conto Deposito, Vacanze) con obiettivo opzionale.
- Versamenti e prelievi aggiornano automaticamente sia il salvadanaio sia il saldo del conto principale senza falsare le statistiche di spesa.

### 4. Analisi Approfondite, Categorie Custom & Backup Offline
- **5 tab responsive** (Bottom Bar su Android, NavigationRail su Linux Desktop): `Home`, `Fisse`, `Movimenti`, `Salvadanai`, `Analisi` + `Impostazioni`.
- **Analisi**: confronto col mese precedente (`+% / -%`), grafico Entrate vs Uscite (6M/12M), Fisse vs Variabili, ciambella categorie con media giornaliera e media 6 mesi, **Top Esercenti** e andamento **Patrimonio Totale**.
- **Categorie personalizzabili** (nome, icona, colore).
- **Modalità discreta** (icona occhio per oscurare gli importi in pubblico).
- **Importazione estratti conto CSV** con anti-duplicati, **Esportazione CSV** e **Backup/Ripristino JSON completo** per spostare i dati tra Android e PC Linux.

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
