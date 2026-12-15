package com.lucacossu.spese.spese_app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.RemoteInput
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONObject
import java.util.Locale

object AmountlessPromptNotifier {
    const val CHANNEL_ID = "banktracker_quick_amount"
    const val KEY_QUICK_AMOUNT_REPLY = "key_quick_amount_reply"
    const val ACTION_QUICK_AMOUNT_REPLY = "com.lucacossu.banktracker.ACTION_QUICK_AMOUNT_REPLY"

    const val EXTRA_NOTIFICATION_ID = "extra_notification_id"
    const val EXTRA_PACKAGE_NAME = "extra_package_name"
    const val EXTRA_APP_NAME = "extra_app_name"
    const val EXTRA_SUGGESTED_MERCHANT = "extra_suggested_merchant"
    const val EXTRA_IS_EXPENSE = "extra_is_expense"
    const val EXTRA_ORIGINAL_TEXT = "extra_original_text"
    const val EXTRA_TIMESTAMP_MS = "extra_timestamp_ms"

    private data class LocalizedPromptCopy(
        val channelName: String,
        val channelDesc: String,
        val expenseTitle: (String) -> String,
        val incomeTitle: (String) -> String,
        val bodyHint: String,
        val invalidAmountHint: String,
        val replyActionLabel: String,
        val replyInputHint: String,
        val savedTitle: String,
        val savedBody: (String, String) -> String,
    )

    private fun copyFor(lang: String): LocalizedPromptCopy {
        return when (lang.lowercase()) {
            "en" -> LocalizedPromptCopy(
                channelName = "Amountless payment prompts",
                channelDesc = "Quick prompt to enter the amount when a bank notification omits it",
                expenseTitle = { app -> "$app expense detected" },
                incomeTitle = { app -> "$app credit detected" },
                bodyHint = "Amount missing: reply here (e.g. 12.50 or 12.50 Coffee) or tap to open",
                invalidAmountHint = "Invalid amount — reply e.g. 12.50 or 12.50 Coffee, or tap to open",
                replyActionLabel = "Enter amount",
                replyInputHint = "e.g. 12.50 or 12.50 Coffee",
                savedTitle = "Transaction saved",
                savedBody = { merchant, amt -> "$merchant ($amt)" },
            )
            "es" -> LocalizedPromptCopy(
                channelName = "Avisos de pago sin importe",
                channelDesc = "Aviso rápido para añadir el importe cuando la notificación bancaria no lo incluye",
                expenseTitle = { app -> "Gasto de $app detectado" },
                incomeTitle = { app -> "Ingreso de $app detectado" },
                bodyHint = "Falta el importe: responde aquí (ej. 12,50 o 12,50 Café) o toca para abrir",
                invalidAmountHint = "Importe no válido — responde ej. 12,50 o 12,50 Café, o toca para abrir",
                replyActionLabel = "Añadir importe",
                replyInputHint = "ej. 12,50 o 12,50 Café",
                savedTitle = "Movimiento guardado",
                savedBody = { merchant, amt -> "$merchant ($amt)" },
            )
            "fr" -> LocalizedPromptCopy(
                channelName = "Rappels de paiement sans montant",
                channelDesc = "Rappel rapide pour saisir le montant lorsque la notification bancaire ne l'indique pas",
                expenseTitle = { app -> "Dépense $app détectée" },
                incomeTitle = { app -> "Crédit $app détecté" },
                bodyHint = "Montant manquant : répondez ici (ex. 12,50 ou 12,50 Café) ou touchez pour ouvrir",
                invalidAmountHint = "Montant invalide — répondez ex. 12,50 ou 12,50 Café, ou touchez pour ouvrir",
                replyActionLabel = "Saisir le montant",
                replyInputHint = "ex. 12,50 ou 12,50 Café",
                savedTitle = "Transaction enregistrée",
                savedBody = { merchant, amt -> "$merchant ($amt)" },
            )
            "de" -> LocalizedPromptCopy(
                channelName = "Zahlungshinweise ohne Betrag",
                channelDesc = "Schnellhinweis zur Betragseingabe, wenn die Bank-Benachrichtigung keinen Betrag enthält",
                expenseTitle = { app -> "$app-Ausgabe erkannt" },
                incomeTitle = { app -> "$app-Gutschrift erkannt" },
                bodyHint = "Betrag fehlt: hier antworten (z.B. 12,50 oder 12,50 Café) oder tippen zum Öffnen",
                invalidAmountHint = "Ungültiger Betrag — z.B. 12,50 oder 12,50 Café antworten oder tippen",
                replyActionLabel = "Betrag eingeben",
                replyInputHint = "z.B. 12,50 oder 12,50 Café",
                savedTitle = "Transaktion gespeichert",
                savedBody = { merchant, amt -> "$merchant ($amt)" },
            )
            else -> LocalizedPromptCopy(
                channelName = "Promemoria pagamenti senza importo",
                channelDesc = "Avviso rapido per inserire l'importo quando la notifica bancaria non lo include",
                expenseTitle = { app -> "Spesa $app rilevata" },
                incomeTitle = { app -> "Entrata $app rilevata" },
                bodyHint = "Manca l'importo: rispondi qui (es. 12,50 o 12,50 Bar) oppure tocca per aprire",
                invalidAmountHint = "Importo non valido — scrivi es. 12,50 o 12,50 Bar, oppure tocca per aprire",
                replyActionLabel = "Inserisci importo",
                replyInputHint = "es. 12,50 o 12,50 Bar",
                savedTitle = "Movimento salvato",
                savedBody = { merchant, amt -> "$merchant ($amt)" },
            )
        }
    }

    private fun ensureChannel(context: Context, manager: NotificationManager, copy: LocalizedPromptCopy) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                copy.channelName,
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = copy.channelDesc
            }
            manager.createNotificationChannel(channel)
        }
    }

    fun showPrompt(
        context: Context,
        notificationId: Int,
        packageName: String,
        sourceApp: String,
        suggestedMerchant: String,
        isExpense: Boolean,
        originalText: String,
        timestampMs: Long,
        languageCode: String,
        showInvalidHint: Boolean = false,
    ) {
        try {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !manager.areNotificationsEnabled()) {
                return
            }

            val copy = copyFor(languageCode)
            ensureChannel(context, manager, copy)

            val title = if (isExpense) copy.expenseTitle(sourceApp) else copy.incomeTitle(sourceApp)
            val body = if (showInvalidHint) copy.invalidAmountHint else copy.bodyHint

            // 1. Tap notification body -> open MainActivity directly on AddTransactionScreen pre-filled
            val quickEntryJson = JSONObject().apply {
                put("isExpense", isExpense)
                put("title", suggestedMerchant)
                put("notes", originalText.take(240))
                put("timestamp", timestampMs)
                put("sourceApp", sourceApp)
            }.toString()

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(BankTrackerWidgetProvider.EXTRA_WIDGET_ACTION, "quick_entry:$quickEntryJson")
            }
            val openFlags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
            val openPendingIntent = PendingIntent.getActivity(
                context,
                notificationId,
                openIntent,
                openFlags,
            )

            // 2. Inline RemoteInput reply action -> QuickAmountReplyReceiver
            val replyIntent = Intent(context, QuickAmountReplyReceiver::class.java).apply {
                action = ACTION_QUICK_AMOUNT_REPLY
                putExtra(EXTRA_NOTIFICATION_ID, notificationId)
                putExtra(EXTRA_PACKAGE_NAME, packageName)
                putExtra(EXTRA_APP_NAME, sourceApp)
                putExtra(EXTRA_SUGGESTED_MERCHANT, suggestedMerchant)
                putExtra(EXTRA_IS_EXPENSE, isExpense)
                putExtra(EXTRA_ORIGINAL_TEXT, originalText)
                putExtra(EXTRA_TIMESTAMP_MS, timestampMs)
            }
            val replyFlags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
            val replyPendingIntent = PendingIntent.getBroadcast(
                context,
                notificationId + 10_000,
                replyIntent,
                replyFlags,
            )

            val remoteInput = RemoteInput.Builder(KEY_QUICK_AMOUNT_REPLY)
                .setLabel(copy.replyInputHint)
                .build()

            val replyAction = Notification.Action.Builder(
                context.applicationInfo.icon,
                copy.replyActionLabel,
                replyPendingIntent,
            )
                .addRemoteInput(remoteInput)
                .apply {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                        setAllowGeneratedReplies(false)
                    }
                }
                .build()

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
            }

            builder
                .setSmallIcon(context.applicationInfo.icon)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setAutoCancel(true)
                .setContentIntent(openPendingIntent)
                .addAction(replyAction)
                .setWhen(timestampMs)
                .setShowWhen(true)

            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
                @Suppress("DEPRECATION")
                builder.setPriority(Notification.PRIORITY_HIGH)
            }

            manager.notify(notificationId, builder.build())
        } catch (_: Exception) {
        }
    }

    fun showSavedConfirmation(
        context: Context,
        notificationId: Int,
        merchant: String,
        amount: Double,
        isExpense: Boolean,
        languageCode: String,
    ) {
        try {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return
            val copy = copyFor(languageCode)
            ensureChannel(context, manager, copy)

            val sign = if (isExpense) "-" else "+"
            val formattedAmt = String.format(Locale.getDefault(), "%s%.2f", sign, amount)

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL_ID).setTimeoutAfter(3500L)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
            }

            builder
                .setSmallIcon(context.applicationInfo.icon)
                .setContentTitle(copy.savedTitle)
                .setContentText(copy.savedBody(merchant, formattedAmt))
                .setAutoCancel(true)
                .setOnlyAlertOnce(true)

            manager.notify(notificationId, builder.build())
        } catch (_: Exception) {
        }
    }
}
