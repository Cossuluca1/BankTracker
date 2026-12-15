package com.lucacossu.spese.spese_app

data class AmountlessPaymentMatch(
    val isExpense: Boolean,
    val suggestedMerchant: String,
    val sourceApp: String,
)

data class QuickAmountReplyResult(
    val amount: Double,
    val merchantOverride: String?,
)

/**
 * Pure Kotlin detector mirroring BankNotificationParser's rules so the Android background
 * NotificationListenerService can prompt the user immediately when a monitored banking/wallet
 * notification reports a payment/credit WITHOUT any monetary amount (e.g. PostePay generic push).
 */
object AmountlessPaymentDetector {
    private val noiseKeywords = listOf(
        "codice otp",
        "codice di sicurezza",
        "codice temporaneo",
        "codice verifica",
        "codice pin",
        "pin temporaneo",
        "il tuo pin",
        "nuovo pin",
        "reset pin",
        "verification code",
        "security code",
        "conferma l'accesso",
        "accesso effettuato",
        "nuovo accesso",
        "estratto conto disponibile",
        "documento disponibile",
        "messaggio in bacheca",
        "notifica in bacheca",
        "scopri l'offerta",
        "promozione",
        "invita un amico",
        "password",
        "non è andata a buon fine",
        "non andata a buon fine",
        "operazione negata",
        "pagamento negato",
        "transazione negata",
        "operazione rifiutata",
        "pagamento rifiutato",
        "transazione rifiutata",
        "saldo insufficiente",
        "non autorizzata",
        "non autorizzato",
        "contenuto sensibile nascosto",
        "sensitive notification content hidden",
        "contenuto nascosto",
        "contents hidden",
    )

    private val otpWordRegex = Regex("""\botp\b""", RegexOption.IGNORE_CASE)

    private val incomeKeywords = listOf(
        "accredito",
        "accreditato",
        "accreditati",
        "bonifico ricevuto",
        "hai ricevuto",
        "ricevuto un",
        "ricevuto da",
        "rimborso",
        "storno",
        "cashback",
        "entrata",
        "stipendio",
        "versamento ricevuto",
        "received",
        "refund",
        "credited",
        "deposit from",
        "ti ha inviato",
    )

    private val expenseKeywords = listOf(
        "pagamento",
        "pagato",
        "hai speso",
        "speso",
        "spesa di",
        "addebito",
        "addebitato",
        "acquisto",
        "acquistato",
        "autorizzazione",
        "autorizzato",
        "transazione",
        "operazione carta",
        "operazione con",
        "operazione su",
        "nuova operazione",
        "prelievo",
        "bonifico disposto",
        "bonifico inviato",
        "hai inviato",
        "hai pagato",
        "paid",
        "spent",
        "purchase",
        "charged",
        "sent to",
        "payment",
        "pos ",
    )

    // Same 3 amount patterns as BankNotificationParser.extractAmount
    private val amountBeforeCurrency = Regex(
        """(?<![A-Za-z0-9])([+-]?\s?\d{1,3}(?:[.\s]\d{3})*(?:,\d{1,2})|[+-]?\s?\d{1,3}(?:,\d{3})*(?:\.\d{1,2})|[+-]?\s?\d+(?:[.,]\d{1,2})?)\s*(?:€|eur\b|euro\b|\$|usd\b|£|gbp\b|chf\b)""",
        RegexOption.IGNORE_CASE,
    )
    private val amountAfterCurrency = Regex(
        """(?:€|eur\b|euro\b|\$|usd\b|£|gbp\b|chf\b)\s*([+-]?\s?\d{1,3}(?:[.\s]\d{3})*(?:,\d{1,2})|[+-]?\s?\d{1,3}(?:,\d{3})*(?:\.\d{1,2})|[+-]?\s?\d+(?:[.,]\d{1,2})?)""",
        RegexOption.IGNORE_CASE,
    )
    private val amountAfterVerbNoCurrency = Regex(
        """(?:pagamento|pagato|speso|spesa|addebito|addebitato|acquisto|acquistato|importo|prelievo|bonifico|accredito|accreditato|rimborso|ricevuto|inviato|autorizzat[oa]|transazione)\s+(?:di\s+|pari\s+a\s+|per\s+|:?\s*)(\d{1,3}(?:[.\s]\d{3})*,\d{2}|\d{1,3}(?:,\d{3})*\.\d{2}|\d+[.,]\d{2})(?!\d)""",
        RegexOption.IGNORE_CASE,
    )

    private val merchantPatterns = listOf(
        Regex("""\b(?:presso|at|a favore di|verso)\s+([A-Za-zÀ-ÿ0-9&'.\- ]{2,42})""", RegexOption.IGNORE_CASE),
        Regex("""\b(?:da|per|to)\s+(?!(?:la\s+|il\s+|lo\s+|un\s+|una\s+|confermare|autorizzare|carta|postepay|bancoposta|conto)\b)([A-Za-zÀ-ÿ0-9&'.\- ]{2,42})""", RegexOption.IGNORE_CASE),
        Regex("""\bsu\s+(?!(?:carta|postepay|bancoposta|conto|circuito|mastercard|visa|apple\s*pay|google\s*pay|samsung\s*pay|wallet)\b)([A-Za-zÀ-ÿ0-9&'.\- ]{2,42})""", RegexOption.IGNORE_CASE),
    )

    private val trailingNoise = Regex(
        """\s*(?:con\s+la\s+tua\s+carta|con\s+carta|con\s+postepay|con\s+bancoposta|carta\s*\*+|card\s*\*+|il\s+\d{1,2}[/\-.]\d{1,2}|effettuat[oa]\s+il|in\s+data|alle\s+ore|\bon\s+\d|del\s+\d|ore\s+\d|saldo\s+disponibile|saldo).*$""",
        RegexOption.IGNORE_CASE,
    )

    private val genericNames = setOf(
        "notifica", "pagamento", "addebito", "accredito", "bonifico", "acquisto",
        "transazione", "operazione", "movimento", "banca", "carta", "wallet",
        "google wallet", "google pay", "samsung wallet", "samsung pay",
        "bper", "bper banca", "intesa", "intesa sanpaolo", "unicredit",
        "revolut", "paypal", "satispay", "postepay", "poste italiane", "poste",
        "bancoposta", "fineco", "hype", "bbva", "n26", "nexi", "ing", "bnl",
    )

    fun hasValidAmount(text: String): Boolean {
        val m1 = amountBeforeCurrency.find(text)
        if (m1 != null && parseNumber(m1.groupValues[1]) != null) return true
        val m2 = amountAfterCurrency.find(text)
        if (m2 != null && parseNumber(m2.groupValues[1]) != null) return true
        val m3 = amountAfterVerbNoCurrency.find(text)
        if (m3 != null && parseNumber(m3.groupValues[1]) != null) return true
        return false
    }

    fun detect(
        packageName: String,
        appName: String,
        title: String,
        body: String,
    ): AmountlessPaymentMatch? {
        val combined = "$title — $body".trim()
        if (combined.isEmpty()) return null
        val lower = combined.lowercase()

        // 1. Exclude noise, OTP, declined/failed, redacted Android 15 notifications
        if (otpWordRegex.containsMatchIn(lower)) return null
        if (noiseKeywords.any { lower.contains(it) }) return null

        // 2. Only trigger when NO valid monetary amount is present
        if (hasValidAmount(combined)) return null

        // 3. Require an explicit payment/movement/income keyword
        val hasIncome = incomeKeywords.any { lower.contains(it) }
        val hasExpense = expenseKeywords.any { lower.contains(it) }
        if (!hasIncome && !hasExpense) return null

        val isExpense = !(hasIncome && !hasExpense)
        val sourceApp = resolveSourceAppName(packageName, appName, title)
        val merchant = extractSuggestedMerchant(title, body, sourceApp)

        return AmountlessPaymentMatch(
            isExpense = isExpense,
            suggestedMerchant = merchant,
            sourceApp = sourceApp,
        )
    }

    private fun resolveSourceAppName(packageName: String, appName: String, title: String): String {
        val lowerPkg = packageName.lowercase()
        return when {
            lowerPkg.contains("postepay") -> "PostePay"
            lowerPkg == "com.posteitaliane.spim" -> if (title.lowercase().contains("postepay")) "PostePay" else "Poste Italiane"
            lowerPkg.contains("bper") -> "BPER Banca"
            lowerPkg.contains("sanpaolo") || lowerPkg.contains("intesasanpaolo") -> "Intesa Sanpaolo"
            lowerPkg.contains("unicredit") -> "UniCredit"
            lowerPkg.contains("revolut") -> "Revolut"
            lowerPkg.contains("satispay") -> "Satispay"
            lowerPkg.contains("paypal") -> "PayPal"
            lowerPkg.contains("samsung.android.spay") -> "Samsung Wallet"
            lowerPkg.contains("walletnfcrel") -> "Google Wallet"
            appName.isNotBlank() && appName != packageName -> appName.trim()
            title.isNotBlank() -> title.trim()
            else -> "Banca"
        }
    }

    private fun extractSuggestedMerchant(title: String, body: String, sourceApp: String): String {
        for (regex in merchantPatterns) {
            val match = regex.find(body)
            if (match != null) {
                val cleaned = match.groupValues[1]
                    .replace(trailingNoise, "")
                    .trim()
                    .trim('.', ',', ';', ':', '-', '—', ' ')
                if (cleaned.length >= 2 && !genericNames.contains(cleaned.lowercase())) {
                    return cleaned
                }
            }
        }
        val cleanTitle = title.trim()
        if (cleanTitle.length >= 2 && !genericNames.contains(cleanTitle.lowercase())) {
            return cleanTitle
        }
        return sourceApp
    }

    internal fun parseNumber(raw: String): Double? {
        var s = raw.replace(" ", "").trim()
        if (s.startsWith("+") || s.startsWith("-")) {
            s = s.substring(1)
        }
        if (s.isEmpty()) return null
        val normalized = when {
            s.contains(',') && s.contains('.') -> {
                if (s.lastIndexOf(',') > s.lastIndexOf('.')) {
                    s.replace(".", "").replace(',', '.')
                } else {
                    s.replace(",", "")
                }
            }
            s.contains(',') -> s.replace(',', '.')
            else -> s
        }
        val value = normalized.toDoubleOrNull() ?: return null
        if (!value.isFinite() || value <= 0.0 || value > 1_000_000.0) return null
        return value
    }
}

/**
 * Parses user inline replies from the Android RemoteInput notification action:
 *   - "12,50" -> amount=12.50, merchantOverride=null
 *   - "12,50 Bar Roma" -> amount=12.50, merchantOverride="Bar Roma"
 *   - "Conad 34.90 €" -> amount=34.90, merchantOverride="Conad"
 */
object QuickAmountReplyParser {
    private val signedNumberRegex = Regex(
        """(?<![A-Za-z0-9])([+-]?\d{1,3}(?:[.\s]\d{3})*,\d{1,2}|[+-]?\d{1,3}(?:,\d{3})*\.\d{1,2}|[+-]?\d+(?:[.,]\d{1,2})?)(?![A-Za-z0-9])""",
    )
    private val currencyTokensRegex = Regex("""(?:€|\$|£|\b(?:eur|euro|usd|gbp|chf)\b)""", RegexOption.IGNORE_CASE)

    fun parse(rawInput: String): QuickAmountReplyResult? {
        val trimmed = rawInput.trim()
        if (trimmed.isEmpty()) return null

        val match = signedNumberRegex.find(trimmed) ?: return null
        val rawNum = match.groupValues[1]
        if (rawNum.startsWith("-")) return null
        val amount = AmountlessPaymentDetector.parseNumber(rawNum) ?: return null

        val before = trimmed.substring(0, match.range.first)
        val after = trimmed.substring(match.range.last + 1)
        val remainder = "$before $after"
            .replace(currencyTokensRegex, " ")
            .replace(Regex("""\s+"""), " ")
            .trim()
            .trim('-', '—', ':', ';', ',', '.')
            .trim()

        return QuickAmountReplyResult(
            amount = amount,
            merchantOverride = if (remainder.length >= 2) remainder else null,
        )
    }
}
