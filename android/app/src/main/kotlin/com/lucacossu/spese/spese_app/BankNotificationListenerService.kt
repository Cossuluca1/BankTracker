package com.lucacossu.spese.spese_app

import android.app.Notification
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

class BankNotificationListenerService : NotificationListenerService() {

    companion object {
        const val PREFS_NAME = "banktracker_notification_prefs"
        const val KEY_ENABLED = "capture_enabled"
        const val KEY_PACKAGES = "monitored_packages"
        const val KEY_QUEUE = "pending_queue"
        const val KEY_RECENT_HASHES = "recent_hashes"
        private const val MAX_QUEUE_SIZE = 100
        private val queueLock = Any()

        @Volatile
        var isConnected: Boolean = false

        @Volatile
        var liveCallback: ((Map<String, Any>) -> Unit)? = null

        fun drainQueue(context: Context): List<Map<String, Any>> {
            synchronized(queueLock) {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val raw = prefs.getString(KEY_QUEUE, "[]") ?: "[]"
                val list = mutableListOf<Map<String, Any>>()
                try {
                    val arr = JSONArray(raw)
                    for (i in 0 until arr.length()) {
                        val obj = arr.getJSONObject(i)
                        list.add(
                            mapOf(
                                "packageName" to obj.optString("packageName", ""),
                                "appName" to obj.optString("appName", ""),
                                "title" to obj.optString("title", ""),
                                "body" to obj.optString("body", ""),
                                "timestamp" to obj.optLong("timestamp", System.currentTimeMillis()),
                            )
                        )
                    }
                } catch (_: Exception) {
                }
                prefs.edit().putString(KEY_QUEUE, "[]").apply()
                return list
            }
        }
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onListenerConnected() {
        super.onListenerConnected()
        isConnected = true
    }

    override fun onListenerDisconnected() {
        isConnected = false
        super.onListenerDisconnected()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                requestRebind(ComponentName(this, BankNotificationListenerService::class.java))
            } catch (_: Exception) {
            }
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return
        val pkg = sbn.packageName ?: return
        // Ignore our own notifications
        if (pkg == applicationContext.packageName) return

        val notification = sbn.notification ?: return
        // Skip ongoing or group summary notifications
        if ((notification.flags and Notification.FLAG_ONGOING_EVENT) != 0) return
        if ((notification.flags and Notification.FLAG_GROUP_SUMMARY) != 0) return

        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean(KEY_ENABLED, true)
        if (!enabled) return

        val monitored = prefs.getStringSet(KEY_PACKAGES, null)
        if (monitored != null && !monitored.contains(pkg)) return

        val extras = notification.extras ?: return
        val titleBig = extras.getCharSequence(Notification.EXTRA_TITLE_BIG)?.toString()?.trim() ?: ""
        val titleRegular = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim() ?: ""
        val title = titleBig.ifEmpty { titleRegular }
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim() ?: ""
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.trim() ?: ""
        val subText = extras.getCharSequence(Notification.EXTRA_SUB_TEXT)?.toString()?.trim() ?: ""
        val textLines = extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)
            ?.mapNotNull { it?.toString()?.trim() }
            ?.filter { it.isNotEmpty() }
            ?.joinToString(" — ")
            ?: ""

        val primaryBody = bigText.ifEmpty { text }.ifEmpty { textLines }
        val bodyParts = listOf(primaryBody, subText).filter { it.isNotEmpty() }
        val body = bodyParts.joinToString(" — ")
        if (title.isEmpty() && body.isEmpty()) return

        val timestamp = sbn.postTime
        val minuteBucket = timestamp / 60000L
        val dedupKey = "$pkg|$title|$body|$minuteBucket"

        val appName = resolveAppLabel(pkg)
        val payload = mapOf<String, Any>(
            "packageName" to pkg,
            "appName" to appName,
            "title" to title,
            "body" to body,
            "timestamp" to timestamp,
        )

        synchronized(queueLock) {
            val recent = prefs.getStringSet(KEY_RECENT_HASHES, emptySet())?.toMutableSet() ?: mutableSetOf()
            if (recent.contains(dedupKey)) return
            recent.add(dedupKey)
            val updatedRecent = if (recent.size > 40) {
                recent.toList().takeLast(30).toSet()
            } else {
                recent
            }
            prefs.edit().putStringSet(KEY_RECENT_HASHES, updatedRecent).apply()
            // Always persist to queue first so nothing is lost when Activity is backgrounded/frozen
            enqueueLocked(prefs, payload)
        }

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

    private fun resolveAppLabel(packageName: String): String {
        return try {
            val info = packageManager.getApplicationInfo(packageName, 0)
            packageManager.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            packageName
        }
    }

    private fun enqueueLocked(prefs: android.content.SharedPreferences, payload: Map<String, Any>) {
        val raw = prefs.getString(KEY_QUEUE, "[]") ?: "[]"
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            JSONArray()
        }
        val obj = JSONObject().apply {
            put("packageName", payload["packageName"])
            put("appName", payload["appName"])
            put("title", payload["title"])
            put("body", payload["body"])
            put("timestamp", payload["timestamp"])
        }
        arr.put(obj)

        // Cap queue size to prevent unbounded growth
        val finalArr = if (arr.length() > MAX_QUEUE_SIZE) {
            val trimmed = JSONArray()
            for (i in (arr.length() - MAX_QUEUE_SIZE) until arr.length()) {
                trimmed.put(arr.get(i))
            }
            trimmed
        } else {
            arr
        }

        prefs.edit().putString(KEY_QUEUE, finalArr.toString()).apply()
    }
}
