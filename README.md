# BankTracker

🇮🇹 **Italiano** | [🇬🇧 English](README.en.md)

Applicazione **Flutter 100% offline** per **Android**, **iOS** e **Linux Desktop** dedicata alla gestione del budget personale, del **Saldo Spendibile Reale** e alla sincronizzazione locale delle notifiche bancarie (Android).

---

## Cos'è e cosa fa

BankTracker nasce per rispondere in ogni momento a una domanda semplice: **quanto puoi davvero spendere oggi senza intaccare affitto, bollette, rate o scadenze in arrivo?**  
Tutti i dati restano salvati **solo sul tuo dispositivo** (database SQLite locale): nessun account, nessun cloud, nessuna connessione richiesta alle banche.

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

## Guida passo-passo: Installazione su Android (via USB)

### Passo 1 — Scegli la versione (Flavor)

BankTracker per Android è disponibile in due edizioni:

| Flavor | Package ID | Sincronizzazione notifiche bancarie | Consigliato per |
| :--- | :--- | :---: | :--- |
| **`autobank`** | `com.lucacossu.banktracker.autobank` | Sì (servizio `NotificationListenerService`) | Uso completo personale con lettura automatica delle notifiche bancarie |
| **`public`** | `com.lucacossu.banktracker` | No | Chi preferisce inserire i movimenti manualmente / via CSV senza permesso notifiche |

> I due flavor hanno Package ID diversi e non si sovrascrivono a vicenda: installa solo quello che intendi usare.

---

### Passo 2 — Prerequisiti sul PC

- Un **cavo USB dati** (non solo ricarica).
- **ADB** (*Android Platform Tools*):
  - **Linux (Ubuntu/Debian/Fedora)**: `sudo apt install adb` oppure `sudo dnf install android-tools`
  - **macOS**: `brew install android-platform-tools`
  - **Windows**: scarica [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools) ed estrai lo `.zip`.
- *(Solo se compili l'APK dal codice sorgente)*: **Flutter SDK** e **Android SDK** configurati (`flutter doctor` senza errori su Android toolchain).

---

### Passo 3 — Prepara lo smartphone Android

1. Apri **Impostazioni → Informazioni sul telefono** (su Xiaomi/MIUI/HyperOS: *Info sistema*).
2. Tocca **7 volte** di seguito su **Numero build** (su Xiaomi: *Versione MIUI* / *Versione OS*) finché non compare il messaggio *"Ora sei uno sviluppatore"*.
3. Torna in **Impostazioni → Sistema → Opzioni sviluppatore** (su Xiaomi: *Impostazioni aggiuntive → Opzioni sviluppatore*).
4. Attiva **Debug USB**.
5. **Solo su Xiaomi / Redmi / POCO (MIUI / HyperOS)**: attiva anche **Installa tramite USB** (e, se richiesto, *Debug USB (Impostazioni sicurezza)*).
6. Collega il telefono al PC via USB, scegli modalità **Trasferimento file** e, quando compare il popup **"Consentire debug USB?"** sul telefono, spunta *Consenti sempre da questo computer* e tocca **Consenti**.

Verifica dal terminale del PC che il dispositivo sia riconosciuto:

```bash
adb devices
```

Dovresti vedere il codice del tuo telefono seguito da `device` (non `unauthorized`).

---

### Passo 4 — Ottieni o compila l'APK

Se hai già il file `.apk` pronto, vai direttamente al **Passo 5**.  
Se invece stai compilando dal repository:

```bash
git clone <url-del-repository>
cd Spese
flutter pub get

# Scegli UNO dei due comandi (android-arm64 copre tutti gli smartphone moderni e usa poca RAM):

# 1) Versione completa con Sync Notifiche Bancarie (consigliata)
flutter build apk --flavor autobank --release --target-platform android-arm64

# 2) Versione standard senza listener notifiche bancarie
flutter build apk --flavor public --release --target-platform android-arm64
```

*(Se hai un dispositivo 32-bit datato o vuoi un APK universale multi-architettura, ometti `--target-platform android-arm64`.)*

L'APK verrà generato in:
- `build/app/outputs/flutter-apk/app-autobank-release.apk`
- `build/app/outputs/flutter-apk/app-public-release.apk`

---

### Passo 5 — Installa su Android via USB

Esegui dal terminale del PC (il flag `-r` consente di aggiornare l'app mantenendo i dati esistenti):

```bash
# Per il flavor autobank
adb install -r build/app/outputs/flutter-apk/app-autobank-release.apk

# Oppure per il flavor public
adb install -r build/app/outputs/flutter-apk/app-public-release.apk
```

Quando vedi **`Success`**, l'app **BankTracker** è installata sul telefono.

> **Scorciatoia Flutter (compila + installa in un colpo solo via USB):**
> ```bash
> flutter install --flavor autobank --release
> ```

#### Alternativa senza `adb` (copia diretta dell'APK via USB)
1. Collega il telefono al PC in modalità **Trasferimento file (MTP)** e copia `app-autobank-release.apk` (o `app-public-release.apk`) nella cartella `Download` del telefono.
2. Apri il **File Manager** sul telefono, tocca il file `.apk` e concedi l'autorizzazione *Installa app sconosciute* se richiesta.
3. Tocca **Installa**.

---

### Passo 6 — Configurazione dopo l'installazione

1. **Permesso Notifiche**: alla prima apertura consenti le notifiche per ricevere i promemoria di scadenze e spese future.
2. **Solo per flavor `autobank` — Accesso alle notifiche bancarie**:
   - Apri **BankTracker → Impostazioni → Sync Notifiche Bancarie** e attiva l'interruttore per aprire le impostazioni di sistema **Accesso alle notifiche**.
   - Attiva **BankTracker Sync Notifiche Bancarie**.
   - **Su Android 13 / 14 / 15+ (se l'interruttore è grigio / "Impostazione con restrizioni")**:
     1. Vai in **Impostazioni di Android → App → BankTracker** (*Info app*).
     2. Tocca i **tre puntini (`⋮`)** in alto a destra → **Consenti impostazioni con restrizioni** (conferma con PIN/impronta).
     3. Torna in *Accesso alle notifiche* e abilita **BankTracker Sync Notifiche Bancarie**.
   - **Su Xiaomi (MIUI/HyperOS), Samsung, Oppo, Huawei**: nelle *Info app* di BankTracker attiva **Avvio automatico** e imposta **Batteria → Nessuna restrizione** per evitare che il sistema chiuda il servizio in background.
3. **Widget Home Screen 4×1 (opzionale)**: tieni premuto su uno spazio vuoto della schermata Home → **Widget** → cerca **BankTracker** e trascina il widget `4×1` sulla Home.

---

### Aggiornare l'app senza perdere i dati

- Prima di aggiornare è sempre buona norma salvare un backup da **Impostazioni → Esporta Backup JSON**.
- Se l'APK è firmato con la **stessa chiave** (stesso PC / stesso `android/key.properties`), basta eseguire:
  ```bash
  adb install -r build/app/outputs/flutter-apk/app-autobank-release.apk
  ```
  Tutti i conti, movimenti, spese fisse e impostazioni vengono preservati.
- Se invece ottieni l'errore `INSTALL_FAILED_UPDATE_INCOMPATIBLE` (firma diversa tra due PC), fai prima il **Backup JSON**, disinstalla la vecchia versione, installa la nuova e ripristina il JSON.

---

## Compilazione, Test & Linux Desktop

```bash
flutter pub get
flutter analyze
flutter test

# Esecuzione su Linux Desktop
flutter run -d linux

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
