import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/analytics_models.dart';
import '../models/recurring_expense.dart';
import '../models/transaction_item.dart';
import '../theme/app_theme.dart';
import 'reminder_planner.dart';

/// Seam 2 delivery boundary so NotificationService can be verified in TDD without Android OS alarms.
abstract class NotificationDeliveryAdapter {
  Future<void> cancelAll();
  Future<void> schedule(ScheduledReminder reminder);
}

class _FlutterLocalDeliveryAdapter implements NotificationDeliveryAdapter {
  final FlutterLocalNotificationsPlugin _plugin;
  _FlutterLocalDeliveryAdapter(this._plugin);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> schedule(ScheduledReminder reminder) async {
    const androidDetails = AndroidNotificationDetails(
      'banktracker_reminders',
      'Promemoria Spese',
      channelDescription:
          'Avvisi schedulati prima della scadenza delle spese fisse e programmate',
      importance: Importance.high,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final tzDate = tz.TZDateTime(
      tz.local,
      reminder.scheduledAt.year,
      reminder.scheduledAt.month,
      reminder.scheduledAt.day,
      reminder.scheduledAt.hour,
      reminder.scheduledAt.minute,
    );

    await _plugin.zonedSchedule(
      id: reminder.notificationId,
      title: reminder.title,
      body: reminder.body,
      scheduledDate: tzDate,
      notificationDetails: const NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final NotificationDeliveryAdapter? _customAdapter;
  final Future<void> Function({
    required int id,
    required String title,
    required String body,
  })? onImmediateNotification;
  bool _isInitialized = false;

  NotificationService._init()
      : _customAdapter = null,
        onImmediateNotification = null;

  /// Test-friendly constructor injecting a custom delivery seam.
  NotificationService.withAdapter(
    NotificationDeliveryAdapter adapter, {
    this.onImmediateNotification,
  })  : _customAdapter = adapter,
        _isInitialized = true;

  Future<void> init() async {
    if (_isInitialized || kIsWeb) return;

    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Europe/Rome'));
      } catch (_) {}

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _plugin.initialize(settings: initSettings);

      if (Platform.isAndroid) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.requestNotificationsPermission();
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  /// Cancels stale scheduled alarms and reschedules upcoming fixed-expense reminders.
  Future<void> syncRecurringReminders({
    required List<RecurringExpense> expenses,
    List<TransactionItem> futureTransactions = const [],
    required Set<String> paidRecurringIdsInCurrentMonth,
    required Map<String, int> linkedInstallmentCounts,
    DateTime? now,
    int reminderHour = 9,
    int reminderMinute = 0,
    int horizonMonths = 3,
    String languageCode = 'it',
    String currencySymbol = '€',
  }) async {
    if (_customAdapter == null) {
      if (!_isInitialized || kIsWeb) return;
      if (!Platform.isAndroid && !Platform.isIOS) return;
    }

    final adapter = _customAdapter ?? _FlutterLocalDeliveryAdapter(_plugin);
    final planned = ReminderPlanner.buildSchedule(
      expenses: expenses,
      futureTransactions: futureTransactions,
      paidRecurringIdsInCurrentMonth: paidRecurringIdsInCurrentMonth,
      linkedInstallmentCounts: linkedInstallmentCounts,
      now: now ?? DateTime.now(),
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      horizonMonths: horizonMonths,
      languageCode: languageCode,
      currencySymbol: currencySymbol,
    );

    try {
      await adapter.cancelAll();
      for (final reminder in planned) {
        await adapter.schedule(reminder);
      }
    } catch (e) {
      debugPrint('syncRecurringReminders error: $e');
    }
  }

  Future<void> showTestNotification() async {
    if (!_isInitialized || kIsWeb) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        'banktracker_reminders',
        'Promemoria Spese',
        channelDescription:
            'Avvisi schedulati prima della scadenza delle spese fisse e programmate',
        importance: Importance.max,
        priority: Priority.high,
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      await _plugin.show(
        id: 1001,
        title: 'BankTracker attivo',
        body: 'Le notifiche promemoria (2 giorni prima) funzionano correttamente!',
        notificationDetails: const NotificationDetails(
          android: androidDetails,
          iOS: darwinDetails,
        ),
      );
    } catch (e) {
      debugPrint('showTestNotification error: $e');
    }
  }

  /// Sends a high-priority heads-up local notification when the monthly spending
  /// budget crosses 80% (warning) or 100% (exceeded).
  Future<void> showBudgetThresholdAlert({
    required MonthlyBudgetAlertEvent event,
    required String languageCode,
  }) async {
    final isExceeded = event.threshold == MonthlyBudgetThreshold.exceeded100;
    final pct = (event.status.ratio * 100).round();
    final spentStr = MoneyFormatter.format(event.status.spent);
    final budgetStr = MoneyFormatter.format(event.status.budget);
    final overspentStr = MoneyFormatter.format(event.status.overspent);
    final remainingStr = MoneyFormatter.format(event.status.remaining);

    final (title, body) = _formatBudgetAlertCopy(
      languageCode: languageCode,
      isExceeded: isExceeded,
      pct: pct,
      spentStr: spentStr,
      budgetStr: budgetStr,
      overspentStr: overspentStr,
      remainingStr: remainingStr,
    );

    final notifId = isExceeded ? 2002 : 2001;

    if (_customAdapter != null) {
      await onImmediateNotification?.call(
        id: notifId,
        title: title,
        body: body,
      );
      return;
    }

    if (!_isInitialized || kIsWeb) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;

    try {
      const androidDetails = AndroidNotificationDetails(
        'banktracker_budget_alerts',
        'Avvisi Budget Mensile',
        channelDescription:
            'Notifiche a comparsa al raggiungimento dell\'80% o del 100% del budget mensile',
        importance: Importance.max,
        priority: Priority.high,
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: true,
      );
      await _plugin.show(
        id: notifId,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: androidDetails,
          iOS: darwinDetails,
        ),
      );
    } catch (e) {
      debugPrint('showBudgetThresholdAlert error: $e');
    }
  }

  static (String, String) _formatBudgetAlertCopy({
    required String languageCode,
    required bool isExceeded,
    required int pct,
    required String spentStr,
    required String budgetStr,
    required String overspentStr,
    required String remainingStr,
  }) {
    final code = languageCode.toLowerCase();
    if (isExceeded) {
      return switch (code) {
        'en' => (
            'Monthly budget exceeded ($pct%)',
            'Spent $spentStr of $budgetStr (over by $overspentStr).',
          ),
        'es' => (
            'Presupuesto mensual superado ($pct%)',
            'Gastado $spentStr de $budgetStr (excedido en $overspentStr).',
          ),
        'fr' => (
            'Budget mensuel dépassé ($pct%)',
            'Dépensé $spentStr sur $budgetStr (dépassé de $overspentStr).',
          ),
        'de' => (
            'Monatsbudget überschritten ($pct%)',
            'Ausgegeben $spentStr von $budgetStr (überzogen um $overspentStr).',
          ),
        _ => (
            'Budget mensile superato ($pct%)',
            'Hai speso $spentStr su $budgetStr (sforato di $overspentStr).',
          ),
      };
    }
    return switch (code) {
      'en' => (
          'Monthly budget at $pct%',
          'Spent $spentStr of $budgetStr ($remainingStr remaining).',
        ),
      'es' => (
          'Presupuesto mensual al $pct%',
          'Gastado $spentStr de $budgetStr (quedan $remainingStr).',
        ),
      'fr' => (
          'Budget mensuel à $pct%',
          'Dépensé $spentStr sur $budgetStr ($remainingStr restants).',
        ),
      'de' => (
          'Monatsbudget bei $pct%',
          'Ausgegeben $spentStr von $budgetStr ($remainingStr verbleibend).',
        ),
      _ => (
          'Budget mensile all\'$pct%',
          'Hai speso $spentStr su $budgetStr (restano $remainingStr).',
        ),
    };
  }
}
