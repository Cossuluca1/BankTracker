package com.lucacossu.spese.spese_app

import android.app.RemoteInput
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class QuickAmountReplyReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != AmountlessPromptNotifier.ACTION_QUICK_AMOUNT_REPLY) return

        val results = RemoteInput.getResultsFromIntent(intent) ?: return
        val replyText = results.getCharSequence(AmountlessPromptNotifier.KEY_QUICK_AMOUNT_REPLY)
            ?.toString()
            ?.trim()
            ?: ""

        val notificationId = intent.getIntExtra(AmountlessPromptNotifier.EXTRA_NOTIFICATION_ID, 41_000)
        val packageName = intent.getStringExtra(AmountlessPromptNotifier.EXTRA_PACKAGE_NAME) ?: ""
        val appName = intent.getStringExtra(AmountlessPromptNotifier.EXTRA_APP_NAME) ?: "Banca"
        val suggestedMerchant = intent.getStringExtra(AmountlessPromptNotifier.EXTRA_SUGGESTED_MERCHANT) ?: appName
        val isExpense = intent.getBooleanExtra(AmountlessPromptNotifier.EXTRA_IS_EXPENSE, true)
        val originalText = intent.getStringExtra(AmountlessPromptNotifier.EXTRA_ORIGINAL_TEXT) ?: ""
        val timestampMs = intent.getLongExtra(
            AmountlessPromptNotifier.EXTRA_TIMESTAMP_MS,
            System.currentTimeMillis(),
        )

        val languageCode = BankNotificationListenerService.getLanguageCode(context)
        val parsed = QuickAmountReplyParser.parse(replyText)
        if (parsed == null) {
            AmountlessPromptNotifier.showPrompt(
                context = context,
                notificationId = notificationId,
                packageName = packageName,
                sourceApp = appName,
                suggestedMerchant = suggestedMerchant,
                isExpense = isExpense,
                originalText = originalText,
                timestampMs = timestampMs,
                languageCode = languageCode,
                showInvalidHint = true,
            )
            return
        }

        val finalMerchant = parsed.merchantOverride ?: suggestedMerchant
        BankNotificationListenerService.enqueueQuickReplyAndNotifyLive(
            context = context,
            packageName = packageName,
            appName = appName,
            merchant = finalMerchant,
            amount = parsed.amount,
            isExpense = isExpense,
            originalText = originalText,
            timestampMs = timestampMs,
        )

        AmountlessPromptNotifier.showSavedConfirmation(
            context = context,
            notificationId = notificationId,
            merchant = finalMerchant,
            amount = parsed.amount,
            isExpense = isExpense,
            languageCode = languageCode,
        )
    }
}
