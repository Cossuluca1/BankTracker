package com.lucacossu.spese.spese_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class BankTrackerWidgetProvider : AppWidgetProvider() {

    companion object {
        const val PREFS_NAME = "banktracker_widget_prefs"
        const val KEY_SPENDABLE_FORMATTED = "spendable_formatted"
        const val KEY_IS_NEGATIVE = "is_negative"
        const val KEY_IS_HIDDEN = "is_hidden"
        const val KEY_SUBTITLE = "subtitle"

        const val ACTION_TOGGLE_PRIVACY = "com.lucacossu.banktracker.ACTION_TOGGLE_PRIVACY"
        const val EXTRA_WIDGET_ACTION = "widget_action"
        const val WIDGET_ACTION_ADD_EXPENSE = "add_expense"

        private const val REQ_OPEN_HOME = 4101
        private const val REQ_ADD_EXPENSE = 4102
        private const val REQ_TOGGLE_PRIVACY = 4103

        fun saveAndUpdate(
            context: Context,
            spendableFormatted: String,
            isNegative: Boolean,
            discreetMode: Boolean,
            forceSyncHidden: Boolean,
            subtitle: String = "Spendibile Reale"
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val editor = prefs.edit()
                .putString(KEY_SPENDABLE_FORMATTED, spendableFormatted)
                .putBoolean(KEY_IS_NEGATIVE, isNegative)
                .putString(KEY_SUBTITLE, subtitle)
            if (forceSyncHidden || !prefs.contains(KEY_IS_HIDDEN)) {
                editor.putBoolean(KEY_IS_HIDDEN, discreetMode)
            }
            editor.apply()
            updateAllWidgets(context)
        }

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, BankTrackerWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids.isEmpty()) return
            for (id in ids) {
                updateWidget(context, manager, id)
            }
        }

        private fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val amountStr = prefs.getString(KEY_SPENDABLE_FORMATTED, "€ 0,00") ?: "€ 0,00"
            val isNegative = prefs.getBoolean(KEY_IS_NEGATIVE, false)
            val isHidden = prefs.getBoolean(KEY_IS_HIDDEN, false)
            val subtitle = prefs.getString(KEY_SUBTITLE, "Spendibile Reale") ?: "Spendibile Reale"

            val views = RemoteViews(context.packageName, R.layout.widget_banktracker_compact)
            views.setTextViewText(R.id.widget_label, subtitle)
            views.setTextViewText(
                R.id.widget_amount,
                if (isHidden) "••••" else amountStr
            )

            val amountColorRes = if (!isHidden && isNegative) {
                R.color.widget_negative
            } else {
                R.color.widget_text_primary
            }
            views.setTextColor(
                R.id.widget_amount,
                context.resources.getColor(amountColorRes, context.theme)
            )
            views.setImageViewResource(
                R.id.widget_btn_eye,
                if (isHidden) R.drawable.ic_widget_eye_off else R.drawable.ic_widget_eye_open
            )

            val immutableFlags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

            // 1. Tap on balance area -> Open BankTracker Home
            val homeIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val homePending = PendingIntent.getActivity(
                context,
                REQ_OPEN_HOME,
                homeIntent,
                immutableFlags
            )
            views.setOnClickPendingIntent(R.id.widget_balance_area, homePending)

            // 2. Tap on '+' -> Open BankTracker directly on Add Expense screen
            val addIntent = Intent(context, MainActivity::class.java).apply {
                action = "com.lucacossu.banktracker.ACTION_ADD_EXPENSE"
                putExtra(EXTRA_WIDGET_ACTION, WIDGET_ACTION_ADD_EXPENSE)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val addPending = PendingIntent.getActivity(
                context,
                REQ_ADD_EXPENSE,
                addIntent,
                immutableFlags
            )
            views.setOnClickPendingIntent(R.id.widget_btn_add, addPending)

            // 3. Tap on Eye -> Instant local privacy toggle (no app launch)
            val toggleIntent = Intent(context, BankTrackerWidgetProvider::class.java).apply {
                action = ACTION_TOGGLE_PRIVACY
            }
            val togglePending = PendingIntent.getBroadcast(
                context,
                REQ_TOGGLE_PRIVACY,
                toggleIntent,
                immutableFlags
            )
            views.setOnClickPendingIntent(R.id.widget_btn_eye, togglePending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_TOGGLE_PRIVACY) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val current = prefs.getBoolean(KEY_IS_HIDDEN, false)
            prefs.edit().putBoolean(KEY_IS_HIDDEN, !current).apply()
            updateAllWidgets(context)
        }
    }
}
