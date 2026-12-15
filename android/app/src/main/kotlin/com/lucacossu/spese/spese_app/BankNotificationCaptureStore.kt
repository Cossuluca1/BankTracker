package com.lucacossu.spese.spese_app

data class CapturedNotificationRecord(
    val packageName: String,
    val appName: String,
    val title: String,
    val body: String,
    val postTimeMs: Long,
    val isOngoing: Boolean = false,
    val isGroupSummary: Boolean = false,
)

interface NotificationStateBacking {
    fun getBoolean(key: String, defaultValue: Boolean): Boolean
    fun getLong(key: String, defaultValue: Long): Long
    fun getString(key: String, defaultValue: String?): String?
    fun getStringSet(key: String): Set<String>?
    fun putBoolean(key: String, value: Boolean)
    fun putLong(key: String, value: Long)
    fun putString(key: String, value: String)
    fun putStringSet(key: String, value: Set<String>)
    fun remove(key: String)
}

class BankNotificationCaptureStore(
    private val backing: NotificationStateBacking,
) {
    companion object {
        const val KEY_ENABLED = "capture_enabled"
        const val KEY_PACKAGES = "monitored_packages"
        const val KEY_QUEUE = "pending_queue"
        const val KEY_RECENT_HASHES_LEGACY = "recent_hashes"
        const val KEY_RECENT_HASHES_ORDERED = "recent_hashes_ordered"
        const val KEY_ENABLED_SINCE_MS = "capture_enabled_since_ms"
        const val KEY_DIAGNOSTIC_LOG = "diagnostic_log"
        const val KEY_PROMPT_MISSING_AMOUNT = "prompt_missing_amount"
        const val KEY_LANGUAGE_CODE = "language_code"
        const val KEY_NEXT_PROMPT_ID = "next_quick_prompt_id"
        const val QUICK_PROMPT_ID_MIN = 41_000
        const val QUICK_PROMPT_ID_MAX = 49_999
        const val MAX_QUEUE_SIZE = 100
        const val MAX_RECENT_HASHES = 100
        const val MAX_DIAGNOSTIC_LOG = 25
        const val ACTIVE_CATCHUP_WINDOW_MS = 24L * 60L * 60L * 1000L

        private val BANK_LIKE_PKG_TOKENS = listOf(
            "poste", "bank", "banca", "pay", "wallet", "card", "carta",
            "spay", "nexi", "revolut", "satispay", "hype", "bbva", "fineco",
            "intesa", "bper", "unicredit", "mediolanum", "sella", "bnl", "ing",
        )
    }

    fun updateConfig(
        enabled: Boolean,
        monitoredPackages: Set<String>,
        nowMs: Long,
        promptWhenAmountMissing: Boolean = true,
        languageCode: String = "it",
    ) {
        val wasEnabled = backing.getBoolean(KEY_ENABLED, false)
        backing.putBoolean(KEY_ENABLED, enabled)
        backing.putStringSet(KEY_PACKAGES, monitoredPackages)
        backing.putBoolean(KEY_PROMPT_MISSING_AMOUNT, promptWhenAmountMissing)
        backing.putString(KEY_LANGUAGE_CODE, languageCode.ifBlank { "it" })
        if (!enabled) {
            backing.remove(KEY_ENABLED_SINCE_MS)
        } else if (!wasEnabled || backing.getLong(KEY_ENABLED_SINCE_MS, 0L) <= 0L) {
            backing.putLong(KEY_ENABLED_SINCE_MS, nowMs)
        }
    }

    fun isAmountlessPromptEnabled(): Boolean =
        backing.getBoolean(KEY_PROMPT_MISSING_AMOUNT, true)

    fun getLanguageCode(): String =
        backing.getString(KEY_LANGUAGE_CODE, "it") ?: "it"

    fun allocateQuickPromptNotificationId(): Int {
        val current = backing.getLong(KEY_NEXT_PROMPT_ID, QUICK_PROMPT_ID_MIN.toLong()).toInt()
        val id = if (current in QUICK_PROMPT_ID_MIN..QUICK_PROMPT_ID_MAX) current else QUICK_PROMPT_ID_MIN
        val next = if (id >= QUICK_PROMPT_ID_MAX) QUICK_PROMPT_ID_MIN else id + 1
        backing.putLong(KEY_NEXT_PROMPT_ID, next.toLong())
        return id
    }

    fun recordAmountlessPromptDiagnostic(record: CapturedNotificationRecord) {
        val log = getDiagnosticLog().toMutableList()
        val idx = log.indexOfFirst {
            it["packageName"] == record.packageName &&
                (it["timestamp"] as? Number)?.toLong() == record.postTimeMs
        }
        val entry = mapOf<String, Any>(
            "packageName" to record.packageName,
            "appName" to record.appName,
            "title" to record.title.trim().take(120),
            "body" to record.body.trim().take(240),
            "timestamp" to record.postTimeMs,
            "status" to "amountless_prompt",
        )
        if (idx >= 0) {
            log[idx] = entry
        } else {
            log.add(0, entry)
        }
        while (log.size > MAX_DIAGNOSTIC_LOG) {
            log.removeAt(log.lastIndex)
        }
        backing.putString(KEY_DIAGNOSTIC_LOG, encodeQueueJson(log))
    }

    fun enqueueQuickReplyTransaction(
        packageName: String,
        appName: String,
        merchant: String,
        amount: Double,
        isExpense: Boolean,
        originalText: String,
        timestampMs: Long,
    ): Map<String, Any> {
        val item = mapOf<String, Any>(
            "packageName" to packageName,
            "appName" to appName,
            "title" to merchant,
            "body" to originalText,
            "timestamp" to timestampMs,
            "structuredAmount" to amount,
            "structuredMerchant" to merchant,
            "structuredIsExpense" to isExpense,
        )
        val queue = loadQueue().toMutableList()
        queue.add(item)
        while (queue.size > MAX_QUEUE_SIZE) {
            queue.removeAt(0)
        }
        saveQueue(queue)
        return item
    }

    fun captureNotification(record: CapturedNotificationRecord): Boolean {
        val enabled = backing.getBoolean(KEY_ENABLED, true)
        val monitored = backing.getStringSet(KEY_PACKAGES)
        val isMonitored = monitored == null || monitored.contains(record.packageName)
        val shouldTrace = isMonitored || isBankLikePackage(record.packageName)

        if (!enabled) {
            if (shouldTrace) recordDiagnostic(record, "disabled")
            return false
        }
        if (record.isOngoing) {
            if (shouldTrace) recordDiagnostic(record, "ongoing")
            return false
        }
        if (record.isGroupSummary) {
            if (shouldTrace) recordDiagnostic(record, "group_summary")
            return false
        }
        if (!isMonitored) {
            if (shouldTrace) recordDiagnostic(record, "unmonitored")
            return false
        }

        val title = record.title.trim()
        val body = record.body.trim()
        if (title.isEmpty() && body.isEmpty()) {
            recordDiagnostic(record, "empty_text")
            return false
        }

        val minuteBucket = record.postTimeMs / 60_000L
        val dedupKey = "${record.packageName}|$title|$body|$minuteBucket"

        val recent = loadOrderedRecentHashes()
        if (recent.contains(dedupKey)) {
            return false
        }

        recent.add(dedupKey)
        while (recent.size > MAX_RECENT_HASHES) {
            recent.removeAt(0)
        }
        saveOrderedRecentHashes(recent)

        val queue = loadQueue().toMutableList()
        queue.add(
            mapOf(
                "packageName" to record.packageName,
                "appName" to record.appName,
                "title" to title,
                "body" to body,
                "timestamp" to record.postTimeMs,
            ),
        )
        while (queue.size > MAX_QUEUE_SIZE) {
            queue.removeAt(0)
        }
        saveQueue(queue)
        recordDiagnostic(record, if (looksRedacted(title, body)) "redacted" else "captured")
        return true
    }

    fun getDiagnosticLog(): List<Map<String, Any>> {
        val raw = backing.getString(KEY_DIAGNOSTIC_LOG, "[]") ?: "[]"
        return parseQueueJson(raw)
    }

    fun clearDiagnosticLog() {
        backing.putString(KEY_DIAGNOSTIC_LOG, "[]")
    }

    private fun isBankLikePackage(pkg: String): Boolean {
        val lower = pkg.lowercase()
        return BANK_LIKE_PKG_TOKENS.any { lower.contains(it) }
    }

    private fun looksRedacted(title: String, body: String): Boolean {
        val combined = "$title $body".lowercase()
        return combined.contains("contenuto sensibile nascosto") ||
            combined.contains("sensitive notification content hidden") ||
            combined.contains("contenuto nascosto") ||
            combined.contains("contents hidden")
    }

    private fun recordDiagnostic(record: CapturedNotificationRecord, status: String) {
        val log = getDiagnosticLog().toMutableList()
        log.add(
            0,
            mapOf(
                "packageName" to record.packageName,
                "appName" to record.appName,
                "title" to record.title.trim().take(120),
                "body" to record.body.trim().take(240),
                "timestamp" to record.postTimeMs,
                "status" to status,
            ),
        )
        while (log.size > MAX_DIAGNOSTIC_LOG) {
            log.removeAt(log.lastIndex)
        }
        backing.putString(KEY_DIAGNOSTIC_LOG, encodeQueueJson(log))
    }

    fun catchUpActiveNotifications(
        records: List<CapturedNotificationRecord>,
        nowMs: Long,
    ): Int {
        if (!backing.getBoolean(KEY_ENABLED, true)) return 0
        val windowStartMs = nowMs - ACTIVE_CATCHUP_WINDOW_MS
        val enabledSinceMs = backing.getLong(KEY_ENABLED_SINCE_MS, 0L)
        val minPostTimeMs = if (enabledSinceMs > 0L) {
            maxOf(windowStartMs, enabledSinceMs)
        } else {
            windowStartMs
        }
        var captured = 0
        for (record in records.sortedBy { it.postTimeMs }) {
            if (record.postTimeMs < minPostTimeMs) continue
            if (captureNotification(record)) {
                captured++
            }
        }
        return captured
    }

    fun drainQueue(): List<Map<String, Any>> {
        val drained = loadQueue()
        saveQueue(emptyList())
        return drained
    }

    private fun loadOrderedRecentHashes(): MutableList<String> {
        val raw = backing.getString(KEY_RECENT_HASHES_ORDERED, null)
        if (raw != null) {
            return parseStringList(raw).toMutableList()
        }
        val legacy = backing.getStringSet(KEY_RECENT_HASHES_LEGACY) ?: emptySet()
        return legacy.toMutableList()
    }

    private fun saveOrderedRecentHashes(list: List<String>) {
        backing.putString(KEY_RECENT_HASHES_ORDERED, encodeStringList(list))
    }

    private fun loadQueue(): List<Map<String, Any>> {
        val raw = backing.getString(KEY_QUEUE, "[]") ?: "[]"
        return parseQueueJson(raw)
    }

    private fun saveQueue(items: List<Map<String, Any>>) {
        backing.putString(KEY_QUEUE, encodeQueueJson(items))
    }

    private fun encodeStringList(items: List<String>): String {
        return items.joinToString(prefix = "[", postfix = "]", separator = ",") { quoteJson(it) }
    }

    private fun parseStringList(raw: String): List<String> {
        val trimmed = raw.trim()
        if (trimmed.length < 2 || trimmed.first() != '[' || trimmed.last() != ']') {
            return emptyList()
        }
        val out = mutableListOf<String>()
        var i = 1
        val end = trimmed.length - 1
        while (i < end) {
            while (i < end && (trimmed[i].isWhitespace() || trimmed[i] == ',')) i++
            if (i >= end) break
            if (trimmed[i] != '"') return emptyList()
            val (str, nextIdx) = readJsonString(trimmed, i) ?: return emptyList()
            out.add(str)
            i = nextIdx
        }
        return out
    }

    private fun encodeQueueJson(items: List<Map<String, Any>>): String {
        val sb = StringBuilder("[")
        items.forEachIndexed { idx, item ->
            if (idx > 0) sb.append(',')
            sb.append('{')
            sb.append("\"packageName\":").append(quoteJson(item["packageName"]?.toString() ?: ""))
            sb.append(",\"appName\":").append(quoteJson(item["appName"]?.toString() ?: ""))
            sb.append(",\"title\":").append(quoteJson(item["title"]?.toString() ?: ""))
            sb.append(",\"body\":").append(quoteJson(item["body"]?.toString() ?: ""))
            val ts = (item["timestamp"] as? Number)?.toLong() ?: 0L
            sb.append(",\"timestamp\":").append(ts)
            val status = item["status"]?.toString()
            if (status != null) {
                sb.append(",\"status\":").append(quoteJson(status))
            }
            val structuredAmount = (item["structuredAmount"] as? Number)?.toDouble()
            if (structuredAmount != null) {
                sb.append(",\"structuredAmount\":").append(structuredAmount)
            }
            val structuredMerchant = item["structuredMerchant"]?.toString()
            if (structuredMerchant != null) {
                sb.append(",\"structuredMerchant\":").append(quoteJson(structuredMerchant))
            }
            val structuredIsExpense = item["structuredIsExpense"] as? Boolean
            if (structuredIsExpense != null) {
                sb.append(",\"structuredIsExpense\":").append(structuredIsExpense)
            }
            sb.append('}')
        }
        sb.append(']')
        return sb.toString()
    }

    private fun parseQueueJson(raw: String): List<Map<String, Any>> {
        val trimmed = raw.trim()
        if (trimmed.length < 2 || trimmed.first() != '[' || trimmed.last() != ']') {
            return emptyList()
        }
        val out = mutableListOf<Map<String, Any>>()
        var i = 1
        val end = trimmed.length - 1
        while (i < end) {
            while (i < end && (trimmed[i].isWhitespace() || trimmed[i] == ',')) i++
            if (i >= end) break
            if (trimmed[i] != '{') return out
            i++
            val map = mutableMapOf<String, Any>(
                "packageName" to "",
                "appName" to "",
                "title" to "",
                "body" to "",
                "timestamp" to 0L,
            )
            while (i < end) {
                while (i < end && (trimmed[i].isWhitespace() || trimmed[i] == ',')) i++
                if (i >= end) break
                if (trimmed[i] == '}') {
                    i++
                    break
                }
                if (trimmed[i] != '"') return out
                val (key, afterKey) = readJsonString(trimmed, i) ?: return out
                i = afterKey
                while (i < end && (trimmed[i].isWhitespace() || trimmed[i] == ':')) i++
                if (i >= end) return out
                if (trimmed[i] == '"') {
                    val (value, afterVal) = readJsonString(trimmed, i) ?: return out
                    map[key] = value
                    i = afterVal
                } else if (trimmed.startsWith("true", i)) {
                    map[key] = true
                    i += 4
                } else if (trimmed.startsWith("false", i)) {
                    map[key] = false
                    i += 5
                } else {
                    val startNum = i
                    while (i < end && (trimmed[i].isDigit() || trimmed[i] == '-' || trimmed[i] == '.')) i++
                    val rawNum = trimmed.substring(startNum, i)
                    map[key] = if (rawNum.contains('.')) {
                        rawNum.toDoubleOrNull() ?: 0.0
                    } else {
                        rawNum.toLongOrNull() ?: 0L
                    }
                }
            }
            out.add(map)
        }
        return out
    }

    private fun quoteJson(value: String): String {
        val sb = StringBuilder(value.length + 2)
        sb.append('"')
        for (ch in value) {
            when (ch) {
                '"' -> sb.append("\\\"")
                '\\' -> sb.append("\\\\")
                '\n' -> sb.append("\\n")
                '\r' -> sb.append("\\r")
                '\t' -> sb.append("\\t")
                else -> {
                    if (ch.code < 0x20) {
                        sb.append(String.format("\\u%04x", ch.code))
                    } else {
                        sb.append(ch)
                    }
                }
            }
        }
        sb.append('"')
        return sb.toString()
    }

    private fun readJsonString(src: String, startQuote: Int): Pair<String, Int>? {
        val sb = StringBuilder()
        var i = startQuote + 1
        while (i < src.length) {
            val ch = src[i]
            if (ch == '"') {
                return sb.toString() to (i + 1)
            }
            if (ch == '\\') {
                i++
                if (i >= src.length) return null
                when (val esc = src[i]) {
                    '"' -> sb.append('"')
                    '\\' -> sb.append('\\')
                    '/' -> sb.append('/')
                    'n' -> sb.append('\n')
                    'r' -> sb.append('\r')
                    't' -> sb.append('\t')
                    'u' -> {
                        if (i + 4 >= src.length) return null
                        val hex = src.substring(i + 1, i + 5)
                        val code = hex.toIntOrNull(16) ?: return null
                        sb.append(code.toChar())
                        i += 4
                    }
                    else -> sb.append(esc)
                }
            } else {
                sb.append(ch)
            }
            i++
        }
        return null
    }
}
