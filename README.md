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

### Guide di installazione

- 🤖 **[Installazione su Android](docs/install-android.md)** — installazione diretta dal telefono, Play Protect, `adb` via USB, primo avvio `autobank` e widget Home
- 🍎 **[Installazione gratuita su iPhone (iOS)](docs/install-ios.md)** — Sideloadly / SideStore / AltStore e automazione Apple Pay con Comandi Rapidi

---

## Come funziona l'app

### Il tuo saldo reale e quello che puoi davvero spendere

Appena apri BankTracker, inserisci quanto hai oggi su ogni carta, conto o in contanti (dalla Home toccando il saldo, oppure da *Impostazioni → Conti / Carte*). Se sposti soldi da un conto all'altro puoi usare i Giroconti, così i trasferimenti interni non sballano né le spese né le statistiche.

Da lì l'app fa una distinzione che nella pratica cambia tutto: da una parte ti mostra il saldo reale presente oggi sulla carta, dall'altra il **Saldo Spendibile Reale**, cioè quello che ti resta davvero dopo aver messo da parte le spese già in programma.

### Spese fisse, bollette periodiche e rate

Nella scheda *Fisse* puoi inserire affitto, abbonamenti mensili, piani a rate (da 1 a 60 rate, scegliendo se accantonare subito tutte le rate rimaste o solo quella del mese) e scadenze periodiche come bollo, assicurazione o TARI (bimestrali, trimestrali, semestrali o annuali). Le spese fisse del mese vengono accantonate dallo Spendibile finché non le segni come pagate; per le scadenze periodiche e le spese future una-tantum l'app ti avvisa in anticipo e le riserva nello Spendibile quando mancano meno di 40 giorni, senza toccare il saldo reale di oggi.

### Movimenti automatici o manuali

Se usi l'edizione `autobank` su Android, l'app riconosce in locale le notifiche di oltre 38 banche e wallet (tra cui Intesa, BPER, UniCredit, Fineco, PostePay, Revolut, N26, BBVA, HYPE, Satispay, PayPal e Google Wallet), filtrando codici OTP e doppioni ravvicinati entro 60 secondi. Su iPhone puoi ottenere un flusso simile con l'[automazione Apple Pay di Comandi Rapidi](docs/install-ios.md#2-registrazione-automatica-su-iphone-con-apple-pay-comandi-rapidi), mentre su `public` (o per movimenti fuori da Apple Pay) puoi registrare le spese a mano con `+` oppure importarle da un file CSV. Tutte le spese automatiche vengono salvate subito nei *Movimenti* con la categoria stimata (senza inbox di conferma); se ne correggi nome o categoria puoi salvare la regola esercente per le volte successive, e puoi modificare la categoria o eliminare qualsiasi regola in ogni momento da *Impostazioni → Regole esercenti apprese*.

### Budget mensile, salvadanai e analisi

Da *Impostazioni* puoi attivare un **Budget Mensile Massimo** opzionale valido su tutti i conti, scegliendo se conteggiare anche le spese fisse già pagate nel mese o solo quelle variabili (escludendo sempre spese future, entrate, salvadanai e giroconti). Quando è attivo compare una card dedicata direttamente in Home che mostra il **rimanente spendibile** dal budget (o lo sforamento), la barra di avanzamento colorata, la quota giornaliera residua sui giorni rimasti del mese e si rinnova da sola ogni mese; toccandola puoi modificarla o disattivarla, e puoi ricevere una notifica a comparsa + avviso in-app al superamento dell'80% e del 100%.

Puoi inoltre impostare budget mensili opzionali per singola categoria (solo spese variabili) con avvisi visivi all'80% e al 100%. Nella scheda *Salvadanai* puoi invece mettere da parte risparmi separati con un obiettivo, senza sporcare i grafici delle spese, mentre in *Analisi* trovi il confronto con il mese scorso, l'andamento degli ultimi 6 o 12 mesi, i negozi dove spendi di più e la crescita del patrimonio totale.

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
