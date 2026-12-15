package com.lucacossu.spese.spese_app

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.service.notification.NotificationListenerService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.io.InputStreamReader

class MainActivity : FlutterActivity() {
    companion object {
        private const val METHOD_CHANNEL = "com.lucacossu.banktracker/native"
        private const val EVENT_CHANNEL = "com.lucacossu.banktracker/notifications"
        private const val WIDGET_EVENT_CHANNEL = "com.lucacossu.banktracker/widget_actions"
        private const val REQ_PICK_FILE = 9001
        private const val REQ_SAVE_FILE = 9002
    }

    private var pendingFileResult: MethodChannel.Result? = null
    private var pendingSaveContent: String? = null
    private var pendingWidgetAction: String? = null
    private var widgetActionSink: EventChannel.EventSink? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val action = intent.getStringExtra(BankTrackerWidgetProvider.EXTRA_WIDGET_ACTION)
        if (!action.isNullOrBlank()) {
            intent.removeExtra(BankTrackerWidgetProvider.EXTRA_WIDGET_ACTION)
            val sink = widgetActionSink
            if (sink != null) {
                sink.success(action)
            } else {
                pendingWidgetAction = action
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val launchAction = intent?.getStringExtra(BankTrackerWidgetProvider.EXTRA_WIDGET_ACTION)
        if (!launchAction.isNullOrBlank()) {
            pendingWidgetAction = launchAction
            intent?.removeExtra(BankTrackerWidgetProvider.EXTRA_WIDGET_ACTION)
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    BankNotificationListenerService.liveCallback = { payload ->
                        events?.success(payload)
                    }
                }

                override fun onCancel(arguments: Any?) {
                    BankNotificationListenerService.liveCallback = null
                }
            })

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    widgetActionSink = events
                }

                override fun onCancel(arguments: Any?) {
                    widgetActionSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasNotificationListenerFeature" -> {
                        result.success(hasNotificationServiceDeclared())
                    }
                    "isNotificationListenerEnabled" -> {
                        result.success(isNotificationServiceEnabled())
                    }
                    "isNotificationListenerConnected" -> {
                        result.success(BankNotificationListenerService.isConnected)
                    }
                    "requestNotificationListenerRebind" -> {
                        result.success(requestNotificationRebind())
                    }
                    "openNotificationListenerSettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SETTINGS_ERROR", e.message, null)
                        }
                    }
                    "openAutostartOrAppSettings" -> {
                        openAutostartOrAppSettings()
                        result.success(true)
                    }
                    "setNotificationConfig" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: true
                        val packages = call.argument<List<String>>("packages") ?: emptyList()
                        val promptWhenAmountMissing =
                            call.argument<Boolean>("promptWhenAmountMissing") ?: true
                        val languageCode = call.argument<String>("languageCode") ?: "it"
                        BankNotificationListenerService.updateConfig(
                            context = this,
                            enabled = enabled,
                            monitoredPackages = packages.toSet(),
                            promptWhenAmountMissing = promptWhenAmountMissing,
                            languageCode = languageCode,
                        )
                        result.success(true)
                    }
                    "drainPendingNotifications" -> {
                        val drained = BankNotificationListenerService.drainQueue(this)
                        result.success(drained)
                    }
                    "getNotificationDiagnosticLog" -> {
                        val log = BankNotificationListenerService.getDiagnosticLog(this)
                        result.success(log)
                    }
                    "clearNotificationDiagnosticLog" -> {
                        BankNotificationListenerService.clearDiagnosticLog(this)
                        result.success(true)
                    }
                    "getInstalledApps" -> {
                        result.success(loadLaunchableApps())
                    }
                    "pickTextFile" -> {
                        if (pendingFileResult != null) {
                            result.error("BUSY", "Another file operation is active", null)
                            return@setMethodCallHandler
                        }
                        pendingFileResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                            putExtra(
                                Intent.EXTRA_MIME_TYPES,
                                arrayOf("text/csv", "text/comma-separated-values", "text/plain", "application/json", "application/octet-stream")
                            )
                        }
                        startActivityForResult(intent, REQ_PICK_FILE)
                    }
                    "saveTextFile" -> {
                        if (pendingFileResult != null) {
                            result.error("BUSY", "Another file operation is active", null)
                            return@setMethodCallHandler
                        }
                        val fileName = call.argument<String>("fileName") ?: "banktracker_export.txt"
                        val mimeType = call.argument<String>("mimeType") ?: "text/plain"
                        val content = call.argument<String>("content") ?: ""
                        pendingFileResult = result
                        pendingSaveContent = content
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = mimeType
                            putExtra(Intent.EXTRA_TITLE, fileName)
                        }
                        startActivityForResult(intent, REQ_SAVE_FILE)
                    }
                    "updateHomeWidget" -> {
                        val spendableFormatted =
                            call.argument<String>("spendableFormatted") ?: "€ 0,00"
                        val isNegative = call.argument<Boolean>("isNegative") ?: false
                        val discreetMode = call.argument<Boolean>("discreetMode") ?: false
                        val forceSyncHidden = call.argument<Boolean>("forceSyncHidden") ?: false
                        val subtitle =
                            call.argument<String>("subtitle") ?: "Spendibile Reale"
                        BankTrackerWidgetProvider.saveAndUpdate(
                            context = this,
                            spendableFormatted = spendableFormatted,
                            isNegative = isNegative,
                            discreetMode = discreetMode,
                            forceSyncHidden = forceSyncHidden,
                            subtitle = subtitle
                        )
                        result.success(true)
                    }
                    "consumeInitialWidgetAction" -> {
                        val action = pendingWidgetAction
                        pendingWidgetAction = null
                        result.success(action)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasNotificationServiceDeclared(): Boolean {
        return try {
            val cn = ComponentName(this, BankNotificationListenerService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getServiceInfo(cn, PackageManager.ComponentInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getServiceInfo(cn, 0)
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    override fun onDestroy() {
        BankNotificationListenerService.liveCallback = null
        super.onDestroy()
    }

    private fun isNotificationServiceEnabled(): Boolean {
        val cn = ComponentName(this, BankNotificationListenerService::class.java)
        val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners")
            ?: return false
        return flat.split(":").any { entry ->
            val parsed = ComponentName.unflattenFromString(entry)
            parsed == cn || entry == cn.flattenToString()
        }
    }

    private fun requestNotificationRebind(): Boolean {
        if (!hasNotificationServiceDeclared() || !isNotificationServiceEnabled()) {
            return false
        }
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                val cn = ComponentName(this, BankNotificationListenerService::class.java)
                NotificationListenerService.requestRebind(cn)
                true
            } catch (_: Exception) {
                false
            }
        } else {
            false
        }
    }

    private fun openAutostartOrAppSettings() {
        val candidates = listOf(
            Intent().setComponent(
                ComponentName(
                    "com.miui.securitycenter",
                    "com.miui.permcenter.autostart.AutoStartManagementActivity"
                )
            ),
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.fromParts("package", packageName, null)
            }
        )
        for (intent in candidates) {
            try {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return
            } catch (_: Exception) {
            }
        }
    }

    private fun loadLaunchableApps(): List<Map<String, String>> {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val resolveList = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }

        val seen = mutableSetOf<String>()
        val apps = mutableListOf<Map<String, String>>()
        for (ri in resolveList) {
            val pkg = ri.activityInfo?.packageName ?: continue
            if (pkg == packageName || !seen.add(pkg)) continue
            val label = ri.loadLabel(pm)?.toString()?.trim() ?: pkg
            apps.add(mapOf("packageName" to pkg, "appName" to label))
        }
        apps.sortBy { it["appName"]?.lowercase() }
        return apps
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val result = pendingFileResult ?: return
        pendingFileResult = null

        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            pendingSaveContent = null
            result.success(null)
            return
        }

        val uri = data.data!!
        when (requestCode) {
            REQ_PICK_FILE -> {
                try {
                    val content = contentResolver.openInputStream(uri)?.use { stream ->
                        BufferedReader(InputStreamReader(stream, Charsets.UTF_8)).readText()
                    }
                    result.success(content)
                } catch (e: Exception) {
                    result.error("READ_ERROR", e.message, null)
                }
            }
            REQ_SAVE_FILE -> {
                val content = pendingSaveContent ?: ""
                pendingSaveContent = null
                try {
                    contentResolver.openOutputStream(uri)?.use { stream ->
                        stream.write(content.toByteArray(Charsets.UTF_8))
                        stream.flush()
                    }
                    result.success(uri.toString())
                } catch (e: Exception) {
                    result.error("WRITE_ERROR", e.message, null)
                }
            }
        }
    }
}
