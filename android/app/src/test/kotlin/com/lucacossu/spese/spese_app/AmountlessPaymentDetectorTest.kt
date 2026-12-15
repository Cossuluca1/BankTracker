package com.lucacossu.spese.spese_app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AmountlessPaymentDetectorTest {

    @Test
    fun detectsPostePayAmountlessExpenseAndExtractsMerchantWhenPresent() {
        val generic = AmountlessPaymentDetector.detect(
            packageName = "com.posteitaliane.spim",
            appName = "Poste Italiane",
            title = "PostePay",
            body = "Hai effettuato un pagamento con la tua carta Postepay",
        )
        assertNotNull(generic)
        assertTrue(generic!!.isExpense)
        assertEquals("PostePay", generic.suggestedMerchant)

        val withMerchant = AmountlessPaymentDetector.detect(
            packageName = "com.posteitaliane.spim",
            appName = "Poste Italiane",
            title = "Poste Italiane",
            body = "Pagamento autorizzato presso Bar Roma con la tua carta Postepay",
        )
        assertNotNull(withMerchant)
        assertTrue(withMerchant!!.isExpense)
        assertEquals("Bar Roma", withMerchant.suggestedMerchant)
    }

    @Test
    fun detectsAmountlessIncomeNotification() {
        val inc = AmountlessPaymentDetector.detect(
            packageName = "com.posteitaliane.spim",
            appName = "Poste Italiane",
            title = "PostePay",
            body = "Hai ricevuto un accredito sulla tua carta Postepay",
        )
        assertNotNull(inc)
        assertFalse(inc!!.isExpense)
    }

    @Test
    fun ignoresNotificationsThatAlreadyContainAValidAmount() {
        assertNull(
            AmountlessPaymentDetector.detect(
                packageName = "com.posteitaliane.spim",
                appName = "Poste Italiane",
                title = "PostePay",
                body = "Hai effettuato un pagamento di 12,50 € presso Conad",
            ),
        )
        assertNull(
            AmountlessPaymentDetector.detect(
                packageName = "it.gruppobper.ams.android.bper",
                appName = "BPER Banca",
                title = "BPER Banca",
                body = "Pagamento carta EUR 5.00 presso Bar",
            ),
        )
        assertNull(
            AmountlessPaymentDetector.detect(
                packageName = "com.posteitaliane.spim",
                appName = "Poste Italiane",
                title = "PostePay",
                body = "Addebito su carta importo 18,90 presso Bar Centrale",
            ),
        )
    }

    @Test
    fun ignoresOtpLoginPromoDeclinedRedactedAndGenericBachecaNoise() {
        val noiseCases = listOf(
            "Codice OTP" to "Il tuo codice temporaneo è 482910 per confermare il pagamento",
            "PostePay" to "Operazione negata per saldo insufficiente sulla tua carta",
            "Poste Italiane" to "Pagamento rifiutato con la tua carta Postepay",
            "Poste Italiane" to "Hai un nuovo messaggio in bacheca",
            "Poste Italiane" to "Nuovo accesso effettuato al tuo profilo",
            "PostePay" to "Scopri l'offerta cashback esclusiva per te",
            "PostePay" to "Contenuto sensibile nascosto",
            "PostePay" to "Sensitive notification content hidden",
        )
        for ((title, body) in noiseCases) {
            assertNull(
                "Expected noise to be ignored: $title / $body",
                AmountlessPaymentDetector.detect(
                    packageName = "com.posteitaliane.spim",
                    appName = "Poste Italiane",
                    title = title,
                    body = body,
                ),
            )
        }
    }

    @Test
    fun quickAmountReplyParserHandlesAmountOnlyAndAmountPlusMerchant() {
        val amountOnly = QuickAmountReplyParser.parse("12,50")
        assertNotNull(amountOnly)
        assertEquals(12.50, amountOnly!!.amount, 0.001)
        assertNull(amountOnly.merchantOverride)

        val amountThenMerchant = QuickAmountReplyParser.parse("12,50 Bar Roma")
        assertNotNull(amountThenMerchant)
        assertEquals(12.50, amountThenMerchant!!.amount, 0.001)
        assertEquals("Bar Roma", amountThenMerchant.merchantOverride)

        val merchantThenAmount = QuickAmountReplyParser.parse("Conad 34.90 €")
        assertNotNull(merchantThenAmount)
        assertEquals(34.90, merchantThenAmount!!.amount, 0.001)
        assertEquals("Conad", merchantThenAmount.merchantOverride)

        val integerAmount = QuickAmountReplyParser.parse("5 caffè")
        assertNotNull(integerAmount)
        assertEquals(5.0, integerAmount!!.amount, 0.001)
        assertEquals("caffè", integerAmount.merchantOverride)

        assertNull(QuickAmountReplyParser.parse(""))
        assertNull(QuickAmountReplyParser.parse("ciao"))
        assertNull(QuickAmountReplyParser.parse("0"))
        assertNull(QuickAmountReplyParser.parse("-10,50"))
    }
}
