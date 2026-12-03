#  BankTracker

🇮🇹 Italiano | [🇬🇧 English](README.en.md)

BankTracker è un'app per Android e iPhone pensata per rispondere a una domanda semplice: quanti soldi posso davvero spendere oggi senza toccare affitto, bollette, rate o scadenze in arrivo?

Funziona completamente offline. Non richiede nessun account, non si collega al cloud e nella versione Android non chiede nemmeno il permesso di accedere a Internet: tutto quello che inserisci resta al sicuro sul tuo telefono, in un database locale.

---

## Anteprima

| Home | Fisse e Rate | Analisi | Spese per Categoria | Top Esercenti |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshot/home.jpeg" width="160" alt="Schermata Home con Saldo Spendibile Reale" /> | <img src="screenshot/fixed-installments.jpeg" width="160" alt="Spese fisse e piani a rate" /> | <img src="screenshot/analytics-overview.jpeg" width="160" alt="Analisi entrate e uscite" /> | <img src="screenshot/analytics-categories.jpeg" width="160" alt="Spese per categoria" /> | <img src="screenshot/analytics-merchants.jpeg" width="160" alt="Top esercenti del mese" /> |

---

## Scarica e installa

Non serve scaricare il codice né avere strumenti da sviluppatore. Qui sotto trovi direttamente il file pronto per il tuo telefono (oppure puoi sfogliare la pagina [Releases](https://github.com/Cossuluca1/BankTracker/releases/latest)).

| Dispositivo            | Download diretto                                                                                                                                   | Cosa cambia                                                                                        |
| :--------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------- |
| Android (consigliato)  | [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) | Versione completa: legge in locale le notifiche della banca per registrare le spese                |
| Android (senza avvisi) | [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk)     | Stessa app ma senza permesso notifiche (inserimento a mano o via CSV): zero avvisi di Play Protect |
| iPhone (iOS)           | [BankTracker-ios-unsigned.ipa](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa)                     | Installazione gratuita tramite Sideloadly, SideStore o AltStore                                    |

Le due versioni Android hanno un identificativo diverso (`com.lucacossu.banktracker.autobank` e `com.lucacossu.banktracker`), quindi scegli e installa solo quella che preferisci.

### Installazione su Android

#### Direttamente dal telefono

1. Scarica [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk).
2. Tocca il file appena scaricato, concedi l'autorizzazione per installare app da fonti sconosciute se te la chiede e premi Installa.
3. Se compare un avviso di Google Play Protect (succede spesso con app fuori dal Play Store che leggono le notifiche bancarie):
   - Tocca *Ulteriori dettagli → Installa comunque*, se l'opzione è presente.
   - Se invece Play Protect blocca l'installazione dal browser, il modo consigliato è installarla via cavo USB con `adb` qui sotto (oppure usare [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk), che si installa senza alcun avviso). Volendo, se non hai un PC a portata di mano, puoi anche disattivare temporaneamente la scansione Play Protect nelle impostazioni del Play Store solo per completare l'installazione e riattivarla subito dopo — scelta a tuo rischio, rimane comunque consigliata l'installazione tramite `adb`.

#### Via cavo USB con `adb` (evita i blocchi di Play Protect)

1. Sul telefono attiva le *Opzioni sviluppatore* (tocca 7 volte su *Numero build* dentro *Info telefono*) e abilita *Debug USB* (su Xiaomi/MIUI attiva anche *Installa tramite USB*).
2. Sul PC installa `adb` (`sudo apt install adb`, `sudo dnf install android-tools`, `brew install android-platform-tools` oppure [Platform-Tools per Windows](https://developer.android.com/tools/releases/platform-tools)).
3. Collega il telefono al PC, accetta il popup di autorizzazione sullo schermo del telefono ed esegui:
   ```bash
   adb install -r BankTracker-android-autobank-arm64.apk
   ```

   Il flag `-r` ti permette anche di aggiornare l'app in futuro senza perdere i dati.

#### Primo avvio (solo per `autobank`)

1. Alla prima apertura consenti le notifiche, così l'app potrà ricordarti le scadenze in arrivo.
2. Vai in *Impostazioni → Sync Notifiche Bancarie* e attiva *BankTracker Sync Notifiche Bancarie* nell'accesso alle notifiche di Android.
   - Su Android 13, 14 e 15+, se l'interruttore è grigio (*Impostazione con restrizioni*), vai in *Impostazioni Android → App → BankTracker → `⋮` in alto a destra → Consenti impostazioni con restrizioni*, poi torna indietro e attivalo.
   - Su Xiaomi, Samsung, Oppo e Huawei conviene abilitare *Avvio automatico* e impostare la batteria su *Nessuna restrizione* nelle info app, così il sistema non chiude il servizio in background.
3. Se ti fa comodo, puoi aggiungere anche il widget 4×1 sulla schermata Home (tieni premuto sullo sfondo → *Widget* → *BankTracker*) per vedere al volo il Saldo Spendibile, nascondere gli importi con l'occhio o aggiungere una spesa con `+`.

### Installazione gratuita su iPhone

1. Scarica [BankTracker-ios-unsigned.ipa](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa).
2. Installalo con il tuo Apple ID gratuito usando Sideloadly su Windows/macOS (trascina il file `.ipa`, inserisci il tuo Apple ID e premi Start) oppure direttamente da telefono con SideStore o AltStore (che rinnovano la firma in automatico ogni 7 giorni).
3. Su iPhone vai in *Impostazioni → Generali → VPN e gestione dispositivi*, tocca il tuo Apple ID e premi *Autorizza* (da iOS 16 in poi potrebbe chiederti di attivare anche la *Modalità sviluppatore* in *Privacy e sicurezza*).

#### Registrazione automatica su iPhone con Apple Pay (Comandi Rapidi)

Su iOS Apple non permette alle app di leggere le notifiche bancarie come fa Android, ma puoi comunque registrare in automatico e in background ogni pagamento fatto con Apple Pay (sia da iPhone sia da Apple Watch) usando l'app *Comandi Rapidi* di iOS 17+:

1. Apri *Comandi Rapidi* su iPhone, vai nella scheda *Automazione*, tocca `+` e scegli *Transazione*.
2. Seleziona le carte Apple Wallet che vuoi monitorare, scegli *Esegui immediatamente* (senza conferma) e tocca *Avanti*.
3. Scegli *Nuova automazione vuota*, cerca *BankTracker* e aggiungi l'azione *Registra spesa Apple Pay*.
4. Collega i 3 parametri all'input della transazione: *Importo* → *Importo*, *Esercente* → *Commerciante*, *Carta* → *Carta o biglietto*, poi salva con *Fine*.

Ogni volta che paghi con Apple Pay, BankTracker salva la spesa in silenzio senza nemmeno aprirsi: se il nome della carta corrisponde a uno dei tuoi conti (es. Revolut) seleziona quello in automatico, manda gli esercenti nuovi nell'Inbox *Da confermare* e registra da solo quelli già appresi. Trovi questa stessa guida in qualsiasi momento anche dentro *Impostazioni* su iPhone.

---

## Come funziona l'app

### Il tuo saldo reale e quello che puoi davvero spendere

Appena apri BankTracker, inserisci quanto hai oggi su ogni carta, conto o in contanti (dalla Home toccando il saldo, oppure da *Impostazioni → Conti / Carte*). Se sposti soldi da un conto all'altro puoi usare i Giroconti, così i trasferimenti interni non sballano né le spese né le statistiche.

Da lì l'app fa una distinzione che nella pratica cambia tutto: da una parte ti mostra il saldo reale presente oggi sulla carta, dall'altra il **Saldo Spendibile Reale**, cioè quello che ti resta davvero dopo aver messo da parte le spese già in programma.

### Spese fisse, bollette periodiche e rate

Nella scheda *Fisse* puoi inserire affitto, abbonamenti mensili, piani a rate (da 1 a 60 rate, scegliendo se accantonare subito tutte le rate rimaste o solo quella del mese) e scadenze periodiche come bollo, assicurazione o TARI (bimestrali, trimestrali, semestrali o annuali). Le spese fisse del mese vengono accantonate dallo Spendibile finché non le segni come pagate; per le scadenze periodiche e le spese future una-tantum l'app ti avvisa in anticipo e le riserva nello Spendibile quando mancano meno di 40 giorni, senza toccare il saldo reale di oggi.

### Movimenti automatici o manuali

Se usi l'edizione `autobank` su Android, l'app riconosce in locale le notifiche di oltre 38 banche e wallet (tra cui Intesa, BPER, UniCredit, Fineco, PostePay, Revolut, N26, BBVA, HYPE, Satispay, PayPal e Google Wallet), filtrando codici OTP e doppioni ravvicinati entro 60 secondi. Su iPhone puoi ottenere un flusso simile con l'automazione Apple Pay di Comandi Rapidi qui sopra, mentre su `public` (o per movimenti fuori da Apple Pay) puoi registrare le spese a mano con `+` oppure importarle da un file CSV. In tutti i casi automatici, quando paghi da un esercente nuovo la spesa finisce nell'Inbox *Da confermare*: scegli categoria e conto una volta sola, salvi la regola e dalla volta successiva fa tutto da sola.

### Budget, salvadanai e analisi

Per tenere d'occhio le spese di tutti i giorni puoi impostare un budget mensile su ogni categoria (conta solo le spese variabili, escludendo fisse e giroconti) con avvisi visivi chiari quando superi l'80% o il 100%. Nella scheda *Salvadanai* puoi invece mettere da parte risparmi separati con un obiettivo, senza sporcare i grafici delle spese, mentre in *Analisi* trovi il confronto con il mese scorso, l'andamento degli ultimi 6 o 12 mesi, i negozi dove spendi di più e la crescita del patrimonio totale.

### Lingue, privacy e backup

L'app parla cinque lingue (italiano, inglese, spagnolo, francese e tedesco), supporta Euro, Dollaro, Sterlina e Franco Svizzero e ha un pulsante "occhio" in alto per nascondere subito tutti gli importi quando sei in giro. Da *Impostazioni* puoi fare in qualsiasi momento un backup completo in JSON (e ripristinarlo su un nuovo telefono): ricordati di salvarne una copia prima di cambiare dispositivo o disinstallare l'app.

---

<details>
<summary>Per sviluppatori: compilazione da sorgente e rilascio</summary>

Per compilare in locale servono Flutter SDK (canale stable) e Android SDK (oppure Xcode su macOS per iOS):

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

Il workflow [`.github/workflows/release-mobile.yml`](.github/workflows/release-mobile.yml) compila automaticamente entrambi gli APK Android e l'IPA iOS e li pubblica su GitHub Releases a ogni tag `v*` (ad esempio `git tag v2.1.0 && git push origin v2.1.0`). Per firmare gli APK in CI con la tua chiave release definitiva imposta nei Repository Secrets `ANDROID_KEYSTORE_BASE64` (ottenuto con `base64 percorso/del/tuo.jks | tr -d '\n'`), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`; se mancano, il workflow usa la chiave debug come fallback.

</details>

---

## Licenza

BankTracker è distribuito con licenza [PolyForm Noncommercial 1.0.0](LICENSE): puoi usarlo gratis per uso personale, studiare il codice, modificarlo e proporre miglioramenti, ma l'uso commerciale e la rivendita sono vietati.
