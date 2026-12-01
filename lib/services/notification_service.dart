import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/recurring_expense.dart';
import '../models/transaction_item.dart';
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
  bool _isInitialized = false;

  NotificationService._init() : _customAdapter = null;

  /// Test-friendly constructor injecting a custom delivery seam.
  NotificationService.withAdapter(NotificationDeliveryAdapter adapter)
      : _customAdapter = adapter,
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
      final linuxInit = LinuxInitializationSettings(
        defaultActionName: 'Apri BankTracker',
      );

      final initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
        linux: linuxInit,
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
  /// On Linux Desktop (when no custom adapter is injected), skips OS popups as requested.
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
}
