package com.lucacossu.spese.spese_app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

private class InMemoryNotificationStateBacking : NotificationStateBacking {
    private val booleans = mutableMapOf<String, Boolean>()
    private val longs = mutableMapOf<String, Long>()
    private val strings = mutableMapOf<String, String>()
    private val stringSets = mutableMapOf<String, Set<String>>()

    override fun getBoolean(key: String, defaultValue: Boolean): Boolean =
        booleans[key] ?: defaultValue

    override fun getLong(key: String, defaultValue: Long): Long =
        longs[key] ?: defaultValue

    override fun getString(key: String, defaultValue: String?): String? =
        strings[key] ?: defaultValue

    override fun getStringSet(key: String): Set<String>? =
        stringSets[key]?.toSet()

    override fun putBoolean(key: String, value: Boolean) {
        booleans[key] = value
    }

    override fun putLong(key: String, value: Long) {
        longs[key] = value
    }

    override fun putString(key: String, value: String) {
        strings[key] = value
    }

    override fun putStringSet(key: String, value: Set<String>) {
        stringSets[key] = value.toSet()
    }

    override fun remove(key: String) {
        booleans.remove(key)
        longs.remove(key)
        strings.remove(key)
        stringSets.remove(key)
    }
}

class BankNotificationCaptureStoreTest {
    private val bperPkg = "it.gruppobper.ams.android.bper"
    private val baseTimeMs = 1_796_410_000_000L

    @Test
    fun capturesMonitoredLiveNotificationOnceAndDeduplicatesSamePostTime() {
        val store = BankNotificationCaptureStore(InMemoryNotificationStateBacking())
        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf(bperPkg),
            nowMs = baseTimeMs,
        )

        val record = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento di 5,00 € presso Ayad Super Market",
            postTimeMs = baseTimeMs + 60_000L,
        )

        assertTrue(store.captureNotification(record))
        assertFalse(store.captureNotification(record))

        val drained = store.drainQueue()
        assertEquals(1, drained.size)
        assertEquals(bperPkg, drained[0]["packageName"])
        assertEquals("BPER Banca", drained[0]["appName"])
        assertEquals("BPER Banca", drained[0]["title"])
        assertEquals("Pagamento di 5,00 € presso Ayad Super Market", drained[0]["body"])
        assertEquals(baseTimeMs + 60_000L, drained[0]["timestamp"])
        assertTrue(store.drainQueue().isEmpty())
    }

    @Test
    fun catchUpRecoversMissedActiveNotificationWithoutDuplicatingAlreadySeenOne() {
        val store = BankNotificationCaptureStore(InMemoryNotificationStateBacking())
        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf(bperPkg),
            nowMs = baseTimeMs,
        )

        val seenLive = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento di 19,90 € presso Amazon",
            postTimeMs = baseTimeMs + 10 * 60_000L,
        )
        val missedWhileKilled = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento di 5,00 € presso Ayad Super Market",
            postTimeMs = baseTimeMs + 2 * 60_000L,
        )

        assertTrue(store.captureNotification(seenLive))
        assertEquals(1, store.drainQueue().size)

        // Later, listener reconnects or app opens while both notifications are still in the shade
        val recoveredCount = store.catchUpActiveNotifications(
            records = listOf(seenLive, missedWhileKilled),
            nowMs = baseTimeMs + 15 * 60_000L,
        )
        assertEquals(1, recoveredCount)

        // Calling catch-up again immediately while still in the shade adds nothing
        assertEquals(
            0,
            store.catchUpActiveNotifications(
                records = listOf(seenLive, missedWhileKilled),
                nowMs = baseTimeMs + 16 * 60_000L,
            ),
        )

        val drained = store.drainQueue()
        assertEquals(1, drained.size)
        assertEquals("Pagamento di 5,00 € presso Ayad Super Market", drained[0]["body"])
        assertEquals(baseTimeMs + 2 * 60_000L, drained[0]["timestamp"])
    }

    @Test
    fun catchUpIgnoresPreActivationAndOlderThan24hNotificationsWhilePreservingActivationTime() {
        val store = BankNotificationCaptureStore(InMemoryNotificationStateBacking())
        val activationMs = baseTimeMs
        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf(bperPkg),
            nowMs = activationMs,
        )

        // Subsequent app opens call updateConfig(enabled = true, ...) again; must NOT advance activationMs
        val nowMs = activationMs + 30L * 60L * 60L * 1000L // +30 hours later
        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf(bperPkg),
            nowMs = nowMs,
        )

        val beforeActivation = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento di 10,00 € prima dell'attivazione",
            postTimeMs = activationMs - 60_000L,
        )
        val olderThan24h = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento di 12,00 € oltre 24h fa",
            postTimeMs = activationMs + 60_000L, // 29h59m before nowMs
        )
        val validRecent = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento di 5,00 € recente",
            postTimeMs = nowMs - 2L * 60L * 60L * 1000L, // 2h ago
        )

        val count = store.catchUpActiveNotifications(
            records = listOf(beforeActivation, olderThan24h, validRecent),
            nowMs = nowMs,
        )
        assertEquals(1, count)
        val drained = store.drainQueue()
        assertEquals(1, drained.size)
        assertEquals("Pagamento di 5,00 € recente", drained[0]["body"])

        // Disabling sync and re-enabling later must NOT retroactively import notifications from while disabled
        val disableMs = nowMs + 60_000L
        store.updateConfig(enabled = false, monitoredPackages = setOf(bperPkg), nowMs = disableMs)
        val whileDisabled = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento di 7,00 € mentre spento",
            postTimeMs = disableMs + 60_000L,
        )
        val reEnableMs = disableMs + 5 * 60_000L
        store.updateConfig(enabled = true, monitoredPackages = setOf(bperPkg), nowMs = reEnableMs)
        assertEquals(
            0,
            store.catchUpActiveNotifications(
                records = listOf(whileDisabled),
                nowMs = reEnableMs + 60_000L,
            ),
        )
    }

    @Test
    fun evictsOldestDedupHashFifoAndRespectsMigratedLegacyHashes() {
        val backing = InMemoryNotificationStateBacking()
        val legacyPostTime = baseTimeMs + 60_000L
        val legacyBucket = legacyPostTime / 60_000L
        backing.putStringSet(
            BankNotificationCaptureStore.KEY_RECENT_HASHES_LEGACY,
            setOf("$bperPkg|BPER Banca|Pagamento legacy 9,00 €|$legacyBucket"),
        )

        val store = BankNotificationCaptureStore(backing)
        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf(bperPkg),
            nowMs = baseTimeMs,
        )

        // Legacy already-seen notification must NOT be re-captured on catch-up
        val legacyRecord = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Pagamento legacy 9,00 €",
            postTimeMs = legacyPostTime,
        )
        assertEquals(
            0,
            store.catchUpActiveNotifications(
                records = listOf(legacyRecord),
                nowMs = legacyPostTime + 60_000L,
            ),
        )

        // Fill ring buffer past MAX_RECENT_HASHES (100): oldest is evicted, newest stays protected
        val firstNew = CapturedNotificationRecord(
            packageName = bperPkg,
            appName = "BPER Banca",
            title = "BPER Banca",
            body = "Spesa #0 di 1,00 €",
            postTimeMs = baseTimeMs + 2 * 60_000L,
        )
        assertTrue(store.captureNotification(firstNew))

        var lastNew = firstNew
        for (i in 1..BankNotificationCaptureStore.MAX_RECENT_HASHES) {
            val rec = CapturedNotificationRecord(
                packageName = bperPkg,
                appName = "BPER Banca",
                title = "BPER Banca",
                body = "Spesa #$i di 2,00 €",
                postTimeMs = baseTimeMs + (i + 2) * 60_000L,
            )
            assertTrue(store.captureNotification(rec))
            lastNew = rec
        }

        // Most recent notification is STILL protected from re-capture
        assertFalse(store.captureNotification(lastNew))
        // Oldest notification (#0) was evicted deterministically after 100 newer items
        assertTrue(store.captureNotification(firstNew))
    }

    @Test
    fun filtersUnmonitoredOngoingGroupSummaryEmptyAndPreservesSpecialChars() {
        val store = BankNotificationCaptureStore(InMemoryNotificationStateBacking())
        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf(bperPkg),
            nowMs = baseTimeMs,
        )

        val t = baseTimeMs + 60_000L
        val candidates = listOf(
            CapturedNotificationRecord("com.other.app", "Other", "Title", "5,00 €", t),
            CapturedNotificationRecord(bperPkg, "BPER Banca", "BPER", "5,00 €", t, isOngoing = true),
            CapturedNotificationRecord(bperPkg, "BPER Banca", "BPER", "2 notifiche", t, isGroupSummary = true),
            CapturedNotificationRecord(bperPkg, "BPER Banca", "   ", "   ", t),
            CapturedNotificationRecord(
                bperPkg,
                "BPER Banca",
                "BPER \"Card\"",
                "Acquisto di -5,00 € presso \"Ayad Super Market\"\nPisa",
                t,
            ),
        )

        assertEquals(1, store.catchUpActiveNotifications(candidates, nowMs = t + 60_000L))
        val drained = store.drainQueue()
        assertEquals(1, drained.size)
        assertEquals("BPER \"Card\"", drained[0]["title"])
        assertEquals("Acquisto di -5,00 € presso \"Ayad Super Market\"\nPisa", drained[0]["body"])
    }

    @Test
    fun diagnosticLogTracesBankLikeUnmonitoredAndRedactedWithoutLoggingPersonalApps() {
        val store = BankNotificationCaptureStore(InMemoryNotificationStateBacking())
        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf(bperPkg),
            nowMs = baseTimeMs,
        )

        val t = baseTimeMs + 60_000L
        // 1. Personal chat app -> NOT logged in diagnostics at all
        assertFalse(
            store.captureNotification(
                CapturedNotificationRecord("com.whatsapp", "WhatsApp", "Luca", "Ciao!", t),
            ),
        )
        // 2. Unmonitored Poste Italiane app -> logged as "unmonitored"
        assertFalse(
            store.captureNotification(
                CapturedNotificationRecord(
                    "com.posteitaliane.spim",
                    "Poste Italiane",
                    "Poste Italiane",
                    "Pagamento di 10,00 €",
                    t + 1000L,
                ),
            ),
        )
        // 3. Monitored app redacted by Android 15 -> logged as "redacted"
        assertTrue(
            store.captureNotification(
                CapturedNotificationRecord(
                    bperPkg,
                    "BPER Banca",
                    "BPER Banca",
                    "Contenuto sensibile nascosto",
                    t + 2000L,
                ),
            ),
        )

        val log = store.getDiagnosticLog()
        assertEquals(2, log.size)
        assertEquals("redacted", log[0]["status"])
        assertEquals(bperPkg, log[0]["packageName"])
        assertEquals("unmonitored", log[1]["status"])
        assertEquals("com.posteitaliane.spim", log[1]["packageName"])

        store.clearDiagnosticLog()
        assertTrue(store.getDiagnosticLog().isEmpty())
    }

    @Test
    fun persistsAmountlessPromptConfigAllocatesUniqueIdsAndQueuesQuickReply() {
        val store = BankNotificationCaptureStore(InMemoryNotificationStateBacking())
        // Defaults to promptWhenAmountMissing = true and language = "it"
        assertTrue(store.isAmountlessPromptEnabled())
        assertEquals("it", store.getLanguageCode())

        store.updateConfig(
            enabled = true,
            monitoredPackages = setOf("com.posteitaliane.spim"),
            nowMs = baseTimeMs,
            promptWhenAmountMissing = false,
            languageCode = "en",
        )
        assertFalse(store.isAmountlessPromptEnabled())
        assertEquals("en", store.getLanguageCode())

        val id1 = store.allocateQuickPromptNotificationId()
        val id2 = store.allocateQuickPromptNotificationId()
        assertTrue(id1 in 41_000..49_999)
        assertTrue(id2 in 41_000..49_999)
        assertTrue(id1 != id2)

        store.enqueueQuickReplyTransaction(
            packageName = "com.posteitaliane.spim",
            appName = "PostePay",
            merchant = "Bar Roma",
            amount = 4.50,
            isExpense = true,
            originalText = "Hai effettuato un pagamento con la tua carta Postepay",
            timestampMs = baseTimeMs + 120_000L,
        )

        val drained = store.drainQueue()
        assertEquals(1, drained.size)
        assertEquals("com.posteitaliane.spim", drained[0]["packageName"])
        assertEquals("PostePay", drained[0]["appName"])
        assertEquals(4.50, (drained[0]["structuredAmount"] as Number).toDouble(), 0.001)
        assertEquals("Bar Roma", drained[0]["structuredMerchant"])
        assertEquals(true, drained[0]["structuredIsExpense"])
        assertEquals(baseTimeMs + 120_000L, drained[0]["timestamp"])
    }
}
