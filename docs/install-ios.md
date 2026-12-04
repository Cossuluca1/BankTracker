[← Torna al README](../README.md) · 🇮🇹 Italiano | [🇬🇧 English](install-ios.en.md) · [Guida Android →](install-android.md)

# Installazione gratuita su iPhone (iOS)

## 1. Scarica e installa l'app

1. Scarica [BankTracker-ios-unsigned.ipa](https://github.com/Cossuluca1/BankTracker/releases/latest/download/BankTracker-ios-unsigned.ipa).
2. Installalo con il tuo Apple ID gratuito usando:
   - **Sideloadly** su Windows/macOS (trascina il file `.ipa`, inserisci il tuo Apple ID e premi *Start*), oppure
   - **SideStore** o **AltStore** direttamente da telefono (che rinnovano la firma in automatico ogni 7 giorni).
3. Su iPhone vai in *Impostazioni → Generali → VPN e gestione dispositivi*, tocca il tuo Apple ID e premi **Autorizza** (da iOS 16 in poi potrebbe chiederti di attivare anche la *Modalità sviluppatore* in *Privacy e sicurezza*).

---

## 2. Registrazione automatica su iPhone con Apple Pay (Comandi Rapidi)

Su iOS Apple non permette alle app di leggere le notifiche bancarie come fa Android, ma puoi comunque registrare in automatico e in background ogni pagamento fatto con Apple Pay (sia da iPhone sia da Apple Watch) usando l'app *Comandi Rapidi* di iOS 17+:

1. Apri *Comandi Rapidi* su iPhone, vai nella scheda *Automazione*, tocca `+` e scegli *Transazione*.
2. Seleziona le carte Apple Wallet che vuoi monitorare, scegli *Esegui immediatamente* (senza conferma) e tocca *Avanti*.
3. Scegli *Nuova automazione vuota*, cerca *BankTracker* e aggiungi l'azione *Registra spesa Apple Pay*.
4. Collega i 3 parametri all'input della transazione: *Importo* → *Importo*, *Esercente* → *Commerciante*, *Carta* → *Carta o biglietto*, poi salva con *Fine*.

Ogni volta che paghi con Apple Pay, BankTracker registra subito la spesa in silenzio senza nemmeno aprirsi: se il nome della carta corrisponde a uno dei tuoi conti (es. Revolut) seleziona quello in automatico e stima la categoria; se poi modifichi nome o categoria puoi salvare la regola per le volte successive. Trovi questa stessa guida in qualsiasi momento anche dentro *Impostazioni* su iPhone.

---

[← Torna al README](../README.md) · [Guida Android →](install-android.md)
