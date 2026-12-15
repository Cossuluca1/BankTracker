package com.lucacossu.spese.spese_app

import android.app.Notification
import android.content.ComponentName
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

private class SharedPreferencesNotificationBacking(
    private val prefs: SharedPreferences,
) : NotificationStateBacking {
    override fun getBoolean(key: String, defaultValue: Boolean): Boolean =
        prefs.getBoolean(key, defaultValue)

    override fun getLong(key: String, defaultValue: Long): Long =
        prefs.getLong(key, defaultValue)

    override fun getString(key: String, defaultValue: String?): String? =
        prefs.getString(key, defaultValue)

    override fun getStringSet(key: String): Set<String>? =
        prefs.getStringSet(key, null)?.toSet()

    override fun putBoolean(key: String, value: Boolean) {
        prefs.edit().putBoolean(key, value).apply()
    }

    override fun putLong(key: String, value: Long) {
        prefs.edit().putLong(key, value).apply()
    }

    override fun putString(key: String, value: String) {
        prefs.edit().putString(key, value).apply()
    }

    override fun putStringSet(key: String, value: Set<String>) {
        prefs.edit().putStringSet(key, value.toSet()).apply()
    }

    override fun remove(key: String) {
        prefs.edit().remove(key).apply()
    }
}

class BankNotificationListenerService : NotificationListenerService() {

    companion object {
        const val PREFS_NAME = "banktracker_notification_prefs"
        private val queueLock = Any()

        @Volatile
        var isConnected: Boolean = false

        @Volatile
        private var activeInstance: BankNotificationListenerService? = null

        @Volatile
        var liveCallback: ((Map<String, Any>) -> Unit)? = null

        private fun createStore(context: Context): BankNotificationCaptureStore {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            return BankNotificationCaptureStore(SharedPreferencesNotificationBacking(prefs))
        }

        fun updateConfig(
            context: Context,
            enabled: Boolean,
            monitoredPackages: Set<String>,
            promptWhenAmountMissing: Boolean = true,
            languageCode: String = "it",
        ) {
            synchronized(queueLock) {
                createStore(context).updateConfig(
                    enabled = enabled,
                    monitoredPackages = monitoredPackages,
                    nowMs = System.currentTimeMillis(),
                    promptWhenAmountMissing = promptWhenAmountMissing,
                    languageCode = languageCode,
                )
            }
        }

        fun getLanguageCode(context: Context): String {
            synchronized(queueLock) {
                return createStore(context).getLanguageCode()
            }
        }

        fun enqueueQuickReplyAndNotifyLive(
            context: Context,
            packageName: String,
            appName: String,
            merchant: String,
            amount: Double,
            isExpense: Boolean,
            originalText: String,
            timestampMs: Long,
        ) {
            val payload = synchronized(queueLock) {
                createStore(context).enqueueQuickReplyTransaction(
                    packageName = packageName,
                    appName = appName,
                    merchant = merchant,
                    amount = amount,
                    isExpense = isExpense,
                    originalText = originalText,
                    timestampMs = timestampMs,
                )
            }
            val callback = liveCallback
            if (callback != null) {
                Handler(Looper.getMainLooper()).post {
                    try {
                        callback(payload)
                    } catch (_: Exception) {
                    }
                }
            }
        }

        fun drainQueue(context: Context): List<Map<String, Any>> {
            activeInstance?.catchUpFromActiveNotifications()
            synchronized(queueLock) {
                return createStore(context).drainQueue()
            }
        }

        fun getDiagnosticLog(context: Context): List<Map<String, Any>> {
            synchronized(queueLock) {
                return createStore(context).getDiagnosticLog()
            }
        }

        fun clearDiagnosticLog(context: Context) {
            synchronized(queueLock) {
                createStore(context).clearDiagnosticLog()
            }
        }
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onListenerConnected() {
        super.onListenerConnected()
        isConnected = true
        activeInstance = this
        val recovered = catchUpFromActiveNotifications()
        if (recovered > 0) {
            val callback = liveCallback
            if (callback != null) {
                mainHandler.post {
                    try {
                        callback(
                            mapOf(
                                "packageName" to "",
                                "appName" to "",
                                "title" to "",
                                "body" to "",
                                "timestamp" to System.currentTimeMillis(),
                            ),
                        )
                    } catch (_: Exception) {
                    }
                }
            }
        }
    }

    override fun onListenerDisconnected() {
        isConnected = false
        if (activeInstance === this) {
            activeInstance = null
        }
        super.onListenerDisconnected()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                requestRebind(ComponentName(this, BankNotificationListenerService::class.java))
            } catch (_: Exception) {
            }
        }
    }

    override fun onDestroy() {
        if (activeInstance === this) {
            activeInstance = null
        }
        super.onDestroy()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        isConnected = true
        activeInstance = this
        val record = try {
            extractRecord(sbn)
        } catch (_: Exception) {
            null
        } ?: return
        val captured = synchronized(queueLock) {
            createStore(this).captureNotification(record)
        }
        if (!captured) return

        // If the bank notification indicates a payment/credit WITHOUT an amount (e.g. PostePay),
        // fire an immediate heads-up prompt with RemoteInput + tap-to-open prefill.
        val amountlessMatch = AmountlessPaymentDetector.detect(
            packageName = record.packageName,
            appName = record.appName,
            title = record.title,
            body = record.body,
        )
        if (amountlessMatch != null) {
            var shouldPrompt = false
            var notificationId = 41_000
            var languageCode = "it"
            synchronized(queueLock) {
                val store = createStore(this)
                if (store.isAmountlessPromptEnabled()) {
                    shouldPrompt = true
                    notificationId = store.allocateQuickPromptNotificationId()
                    languageCode = store.getLanguageCode()
                    store.recordAmountlessPromptDiagnostic(record)
                }
            }
            if (shouldPrompt) {
                val originalText = listOf(record.title, record.body)
                    .filter { it.isNotBlank() }
                    .joinToString(" — ")
                AmountlessPromptNotifier.showPrompt(
                    context = this,
                    notificationId = notificationId,
                    packageName = record.packageName,
                    sourceApp = amountlessMatch.sourceApp,
                    suggestedMerchant = amountlessMatch.suggestedMerchant,
                    isExpense = amountlessMatch.isExpense,
                    originalText = originalText,
                    timestampMs = record.postTimeMs,
                    languageCode = languageCode,
                )
            }
        }

        val payload = mapOf<String, Any>(
            "packageName" to record.packageName,
            "appName" to record.appName,
            "title" to record.title,
            "body" to record.body,
            "timestamp" to record.postTimeMs,
        )

        val callback = liveCallback
        if (callback != null) {
            mainHandler.post {
                try {
                    callback(payload)
                } catch (_: Exception) {
                }
            }
        }
    }

    private fun catchUpFromActiveNotifications(): Int {
        if (!isConnected) return 0
        val active = try {
            activeNotifications
        } catch (_: Exception) {
            null
        } ?: return 0

        val records = active.mapNotNull {
            try {
                extractRecord(it)
            } catch (_: Exception) {
                null
            }
        }
        if (records.isEmpty()) return 0

        return synchronized(queueLock) {
            createStore(this).catchUpActiveNotifications(
                records = records,
                nowMs = System.currentTimeMillis(),
            )
        }
    }

    private fun extractRecord(sbn: StatusBarNotification?): CapturedNotificationRecord? {
        if (sbn == null) return null
        val pkg = sbn.packageName ?: return null
        // Ignore our own notifications
        if (pkg == applicationContext.packageName) return null

        val notification = sbn.notification ?: return null
        val isOngoing = (notification.flags and Notification.FLAG_ONGOING_EVENT) != 0
        val isGroupSummary = (notification.flags and Notification.FLAG_GROUP_SUMMARY) != 0

        val extras = notification.extras
        val titleRegular = extras?.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim() ?: ""
        val titleBig = extras?.getCharSequence(Notification.EXTRA_TITLE_BIG)?.toString()?.trim() ?: ""
        val title = mergeDistinctParts(listOf(titleRegular, titleBig), " — ")

        val text = extras?.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim() ?: ""
        val bigText = extras?.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.trim() ?: ""
        val subText = extras?.getCharSequence(Notification.EXTRA_SUB_TEXT)?.toString()?.trim() ?: ""
        val infoText = extras?.getCharSequence(Notification.EXTRA_INFO_TEXT)?.toString()?.trim() ?: ""
        val summaryText = extras?.getCharSequence(Notification.EXTRA_SUMMARY_TEXT)?.toString()?.trim() ?: ""
        val ticker = notification.tickerText?.toString()?.trim() ?: ""

        val textLines = extras?.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)
            ?.mapNotNull { it?.toString()?.trim() }
            ?.filter { it.isNotEmpty() }
            ?: emptyList()

        val messagingTexts = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && extras != null) {
            try {
                @Suppress("DEPRECATION")
                val rawMessages = extras.getParcelableArray(Notification.EXTRA_MESSAGES)
                if (rawMessages != null) {
                    for (parcelable in rawMessages) {
                        val bundle = parcelable as? android.os.Bundle ?: continue
                        val msgText = bundle.getCharSequence("text")?.toString()?.trim()
                        if (!msgText.isNullOrEmpty()) {
                            messagingTexts.add(msgText)
                        }
                    }
                }
            } catch (_: Exception) {
            }
        }

        val bodyCandidates = buildList {
            add(bigText)
            add(text)
            addAll(textLines)
            addAll(messagingTexts)
            add(subText)
            add(infoText)
            add(summaryText)
            add(ticker)
        }
        val body = mergeDistinctParts(bodyCandidates, " — ")

        return CapturedNotificationRecord(
            packageName = pkg,
            appName = resolveAppLabel(pkg),
            title = title,
            body = body,
            postTimeMs = sbn.postTime,
            isOngoing = isOngoing,
            isGroupSummary = isGroupSummary,
        )
    }

    private fun mergeDistinctParts(parts: List<String>, separator: String): String {
        val kept = mutableListOf<String>()
        for (raw in parts) {
            val cleaned = raw.trim()
            if (cleaned.isEmpty()) continue
            val lower = cleaned.lowercase()
            if (kept.any { it.lowercase().contains(lower) }) continue
            kept.removeAll { lower.contains(it.lowercase()) }
            kept.add(cleaned)
        }
        return kept.joinToString(separator)
    }

    private fun resolveAppLabel(packageName: String): String {
        return try {
            val info = packageManager.getApplicationInfo(packageName, 0)
            packageManager.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            packageName
        }
    }
}
