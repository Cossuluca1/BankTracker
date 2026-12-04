[← Torna al README](../README.md) · 🇮🇹 Italiano | [🇬🇧 English](install-android.en.md) · [Guida iPhone (iOS) →](install-ios.md)

# Installazione su Android

BankTracker per Android è disponibile in due edizioni (con identificativi separati `com.lucacossu.banktracker.autobank` e `com.lucacossu.banktracker`, quindi scegli e installa solo quella che preferisci):

| Edizione | Download diretto | Cosa cambia |
| :--- | :--- | :--- |
| **Android (consigliato)** | [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) | Versione completa: legge in locale le notifiche della banca per registrare le spese |
| **Android (senza avvisi)** | [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk) | Stessa app ma senza permesso notifiche (inserimento a mano o via CSV): zero avvisi di Play Protect |

---

## Opzione 1 — Direttamente dal telefono

1. Scarica [BankTracker-android-autobank-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-autobank-arm64.apk) (oppure [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk)).
2. Tocca il file appena scaricato, concedi l'autorizzazione per installare app da fonti sconosciute se te la chiede e premi **Installa**.
3. Se compare un avviso di **Google Play Protect** (succede spesso con app fuori dal Play Store che leggono le notifiche bancarie):
   - Tocca *Ulteriori dettagli → Installa comunque*, se l'opzione è presente.
   - Se invece Play Protect blocca l'installazione dal browser, il modo consigliato è installarla via cavo USB con `adb` qui sotto (oppure usare [BankTracker-android-public-arm64.apk](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-android-public-arm64.apk), che si installa senza alcun avviso). Volendo, se non hai un PC a portata di mano, puoi anche disattivare temporaneamente la scansione Play Protect nelle impostazioni del Play Store solo per completare l'installazione e riattivarla subito dopo — scelta a tuo rischio, rimane comunque consigliata l'installazione tramite `adb`.

---

## Opzione 2 — Via cavo USB con `adb` (evita i blocchi di Play Protect)

1. Sul telefono attiva le *Opzioni sviluppatore* (tocca 7 volte su *Numero build* dentro *Info telefono*) e abilita *Debug USB* (su Xiaomi/MIUI attiva anche *Installa tramite USB*).
2. Sul PC installa `adb` (`sudo apt install adb`, `sudo dnf install android-tools`, `brew install android-platform-tools` oppure [Platform-Tools per Windows](https://developer.android.com/tools/releases/platform-tools)).
3. Collega il telefono al PC, accetta il popup di autorizzazione sullo schermo del telefono ed esegui:
   ```bash
   adb install -r BankTracker-android-autobank-arm64.apk
   ```

   Il flag `-r` ti permette anche di aggiornare l'app in futuro senza perdere i dati.

---

## Primo avvio (solo per `autobank`)

1. Alla prima apertura consenti le notifiche, così l'app potrà ricordarti le scadenze in arrivo e gli avvisi del budget mensile.
2. Vai in *Impostazioni → Sync Notifiche Bancarie* e attiva *BankTracker Sync Notifiche Bancarie* nell'accesso alle notifiche di Android.
   - Su Android 13, 14 e 15+, se l'interruttore è grigio (*Impostazione con restrizioni*), vai in *Impostazioni Android → App → BankTracker → `⋮` in alto a destra → Consenti impostazioni con restrizioni*, poi torna indietro e attivalo.
   - Su Xiaomi, Samsung, Oppo e Huawei conviene abilitare *Avvio automatico* e impostare la batteria su *Nessuna restrizione* nelle info app, così il sistema non chiude il servizio in background.
3. Se ti fa comodo, puoi aggiungere anche il **widget 4×1** sulla schermata Home (tieni premuto sullo sfondo → *Widget* → *BankTracker*) per vedere al volo il Saldo Spendibile, nascondere gli importi con l'occhio o aggiungere una spesa con `+`.

---

[← Torna al README](../README.md) · [Guida iPhone (iOS) →](install-ios.md)
