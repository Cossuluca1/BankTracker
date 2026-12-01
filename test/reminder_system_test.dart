import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:spese_app/main.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/services/database_helper.dart';
import 'package:spese_app/services/notification_service.dart';
import 'package:spese_app/services/reminder_planner.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeDeliveryAdapter implements NotificationDeliveryAdapter {
  int cancelAllCalls = 0;
  final List<ScheduledReminder> scheduled = [];

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled.clear();
  }

  @override
  Future<void> schedule(ScheduledReminder reminder) async {
    scheduled.add(reminder);
  }
}

void main() {
  group('Seam 1: ReminderPlanner.buildSchedule', () {
    test('schedules 2 days before due date across month boundary and skips already-paid current month', () {
      final rent = RecurringExpense(
        id: 'rent',
        title: 'Affitto',
        amount: 650.0,
        categoryId: 'casa',
        dayOfMonth: 1,
        notifyDaysBefore: 2,
      );
      final billPaidEarly = RecurringExpense(
        id: 'bill',
        title: 'Bolletta Luce',
        amount: 65.0,
        categoryId: 'utenze',
        dayOfMonth: 25,
        notifyDaysBefore: 2,
      );
      final muted = RecurringExpense(
        id: 'muted',
        title: 'Spotify',
        amount: 10.99,
        categoryId: 'abbonamenti',
        dayOfMonth: 24,
        enableNotification: false,
      );
      final paused = RecurringExpense(
        id: 'paused',
        title: 'Palestra',
        amount: 45.0,
        categoryId: 'salute',
        dayOfMonth: 24,
        isActive: false,
      );

      final reminders = ReminderPlanner.buildSchedule(
        expenses: [rent, billPaidEarly, muted, paused],
        paidRecurringIdsInCurrentMonth: const {'bill'},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 2, 20, 8, 0),
        reminderHour: 9,
        reminderMinute: 0,
        horizonMonths: 1,
      );

      // Rent due 1 March 2026 -> 2 days before is 27 Feb 2026 at 09:00
      final rentReminders = reminders.where((r) => r.recurringExpenseId == 'rent').toList();
      expect(rentReminders.length, 1);
      expect(rentReminders.first.scheduledAt, DateTime(2026, 2, 27, 9, 0));
      expect(rentReminders.first.dueDate, DateTime(2026, 3, 1));
      expect(rentReminders.first.body, contains('Affitto'));
      expect(rentReminders.first.body, contains('650'));

      // Bill due 25 Feb 2026 was already paid early -> skips Feb 23, schedules next month (23 Mar 2026 at 09:00)
      final billReminders = reminders.where((r) => r.recurringExpenseId == 'bill').toList();
      expect(billReminders.length, 1);
      expect(billReminders.first.scheduledAt, DateTime(2026, 3, 23, 9, 0));
      expect(billReminders.first.dueDate, DateTime(2026, 3, 25));

      // Muted & paused produce zero reminders
      expect(reminders.where((r) => r.recurringExpenseId == 'muted'), isEmpty);
      expect(reminders.where((r) => r.recurringExpenseId == 'paused'), isEmpty);
    });

    test('caps scheduled reminders to remaining installments and stops when completed', () {
      final almostDone = RecurringExpense(
        id: 'pp3',
        title: 'PayPal Tech',
        amount: 100.0,
        categoryId: 'shopping',
        dayOfMonth: 25,
        totalInstallments: 3,
        notifyDaysBefore: 2,
      );
      final completed = RecurringExpense(
        id: 'done',
        title: 'Corso',
        amount: 80.0,
        categoryId: 'altro',
        dayOfMonth: 25,
        totalInstallments: 3,
        notifyDaysBefore: 2,
      );

      final reminders = ReminderPlanner.buildSchedule(
        expenses: [almostDone, completed],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {'pp3': 2, 'done': 3},
        now: DateTime(2026, 4, 10, 8, 0),
        horizonMonths: 3,
      );

      // pp3 has 1 installment left (rata 3/3) -> must schedule ONLY 1 reminder (April 23), NOT May/June!
      final pp3List = reminders.where((r) => r.recurringExpenseId == 'pp3').toList();
      expect(pp3List.length, 1);
      expect(pp3List.first.scheduledAt, DateTime(2026, 4, 23, 9, 0));
      expect(pp3List.first.body, contains('3/3'));

      // completed plan schedules 0 reminders
      expect(reminders.where((r) => r.recurringExpenseId == 'done'), isEmpty);
    });

    test('findDueSoon returns unpaid bills due within notifyDaysBefore across month boundaries sorted by urgency', () {
      final affitto = RecurringExpense(
        id: 'affitto',
        title: 'Affitto',
        amount: 650.0,
        categoryId: 'casa',
        dayOfMonth: 1,
        notifyDaysBefore: 2,
      );
      final netflix = RecurringExpense(
        id: 'netflix',
        title: 'Netflix',
        amount: 12.99,
        categoryId: 'abbonamenti',
        dayOfMonth: 28,
        notifyDaysBefore: 2,
      );
      final fibra = RecurringExpense(
        id: 'fibra',
        title: 'Fibra',
        amount: 29.90,
        categoryId: 'utenze',
        dayOfMonth: 27,
        notifyDaysBefore: 2,
      );
      final palestra = RecurringExpense(
        id: 'palestra',
        title: 'Palestra',
        amount: 45.0,
        categoryId: 'salute',
        dayOfMonth: 15,
        notifyDaysBefore: 2,
      );
      final paidBill = RecurringExpense(
        id: 'paid',
        title: 'Acqua',
        amount: 30.0,
        categoryId: 'utenze',
        dayOfMonth: 28,
        notifyDaysBefore: 2,
      );

      final alerts = ReminderPlanner.findDueSoon(
        expenses: [affitto, netflix, fibra, palestra, paidBill],
        paidRecurringIdsInCurrentMonth: const {'paid'},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 2, 27, 14, 0),
      );

      expect(alerts.map((a) => a.expense?.id).toList(), ['fibra', 'netflix', 'affitto']);
      expect(alerts[0].daysUntilDue, 0);
      expect(alerts[0].dueDate, DateTime(2026, 2, 27));
      expect(alerts[1].daysUntilDue, 1);
      expect(alerts[1].dueDate, DateTime(2026, 2, 28));
      expect(alerts[2].daysUntilDue, 2);
      expect(alerts[2].dueDate, DateTime(2026, 3, 1));
    });

    test('schedules and detects due-soon alerts for future one-off non-fixed expenses with remindDaysBefore', () {
      final bollo = TransactionItem(
        id: 'tx_bollo',
        title: 'Bollo Auto',
        amount: 240.0,
        type: TransactionType.expense,
        categoryId: 'trasporti',
        date: DateTime(2026, 6, 10),
        isFixed: false,
        remindDaysBefore: 2,
      );
      final noReminder = TransactionItem(
        id: 'tx_silent',
        title: 'Cena Amici',
        amount: 40.0,
        type: TransactionType.expense,
        categoryId: 'ristoranti',
        date: DateTime(2026, 6, 10),
        isFixed: false,
        remindDaysBefore: null,
      );

      final scheduled = ReminderPlanner.buildSchedule(
        expenses: const [],
        futureTransactions: [bollo, noReminder],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 6, 1, 8, 0),
        reminderHour: 9,
        reminderMinute: 0,
      );

      expect(scheduled.length, 1);
      expect(scheduled.first.transactionId, 'tx_bollo');
      expect(scheduled.first.scheduledAt, DateTime(2026, 6, 8, 9, 0));
      expect(scheduled.first.body, contains('Bollo Auto'));
      expect(scheduled.first.body, contains('240'));

      // 2 days before (2026-06-08) it must appear in findDueSoon
      final alerts = ReminderPlanner.findDueSoon(
        expenses: const [],
        futureTransactions: [bollo, noReminder],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 6, 8, 12, 0),
      );
      expect(alerts.length, 1);
      expect(alerts.first.title, 'Bollo Auto');
      expect(alerts.first.daysUntilDue, 2);
      expect(alerts.first.isOneOffTransaction, isTrue);
    });

    test('falls back to next upcoming reminder slot when near-term future expense is within remindDaysBefore window', () {
      // Added at 15:00 on June 8 for June 9 (tomorrow) with remindDaysBefore = 2:
      // Ideal day (June 7 09:00) is past -> must fall back to June 9 09:00 ("Oggi è prevista")
      final tomorrowTx = TransactionItem(
        id: 'tx_tomorrow',
        title: 'Tagliando Auto',
        amount: 180.0,
        type: TransactionType.expense,
        categoryId: 'trasporti',
        date: DateTime(2026, 6, 9),
        isFixed: false,
        remindDaysBefore: 2,
      );
      // Added at 15:00 on June 8 for June 10 (in 2 days) with remindDaysBefore = 2:
      // Ideal slot (June 8 09:00) is already passed -> must fall back to June 9 09:00 ("Domani è prevista")
      final twoDaysTx = TransactionItem(
        id: 'tx_two_days',
        title: 'Visita Medica',
        amount: 90.0,
        type: TransactionType.expense,
        categoryId: 'salute',
        date: DateTime(2026, 6, 10),
        isFixed: false,
        remindDaysBefore: 2,
      );

      final scheduled = ReminderPlanner.buildSchedule(
        expenses: const [],
        futureTransactions: [tomorrowTx, twoDaysTx],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 6, 8, 15, 0),
        reminderHour: 9,
        reminderMinute: 0,
      );

      expect(scheduled.length, 2);
      final tomorrowRem =
          scheduled.firstWhere((r) => r.transactionId == 'tx_tomorrow');
      expect(tomorrowRem.scheduledAt, DateTime(2026, 6, 9, 9, 0));
      expect(tomorrowRem.body, contains('Oggi è prevista'));
      expect(tomorrowRem.body, contains('Tagliando Auto'));

      final twoDaysRem =
          scheduled.firstWhere((r) => r.transactionId == 'tx_two_days');
      expect(twoDaysRem.scheduledAt, DateTime(2026, 6, 9, 9, 0));
      expect(twoDaysRem.body, contains('Domani è prevista'));
      expect(twoDaysRem.body, contains('Visita Medica'));

      // Added at 08:00 on June 8 for June 9 (tomorrow) -> must fire TODAY at 09:00 ("Domani è prevista")
      final morningScheduled = ReminderPlanner.buildSchedule(
        expenses: const [],
        futureTransactions: [tomorrowTx],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 6, 8, 8, 0),
        reminderHour: 9,
        reminderMinute: 0,
      );
      expect(morningScheduled.length, 1);
      expect(morningScheduled.first.scheduledAt, DateTime(2026, 6, 8, 9, 0));
      expect(morningScheduled.first.body, contains('Domani è prevista'));
    });
  });

  group('Seam 2: NotificationService with NotificationDeliveryAdapter', () {
    test('defaults notifyDaysBefore to 2, cancels stale alarms, schedules at custom hour, and drops current month once paid', () async {
      final adapter = _FakeDeliveryAdapter();
      final service = NotificationService.withAdapter(adapter);

      final rent = RecurringExpense(
        id: 'rent',
        title: 'Affitto',
        amount: 650.0,
        categoryId: 'casa',
        dayOfMonth: 5,
      );
      expect(rent.notifyDaysBefore, 2);

      await service.syncRecurringReminders(
        expenses: [rent],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 5, 1, 8, 0),
        reminderHour: 18,
        reminderMinute: 30,
        horizonMonths: 2,
      );

      expect(adapter.cancelAllCalls, 1);
      expect(adapter.scheduled.length, 2);
      expect(adapter.scheduled[0].scheduledAt, DateTime(2026, 5, 3, 18, 30));
      expect(adapter.scheduled[1].scheduledAt, DateTime(2026, 6, 3, 18, 30));

      // User pays May rent early -> resync drops May 3 alarm and schedules June + July
      await service.syncRecurringReminders(
        expenses: [rent],
        paidRecurringIdsInCurrentMonth: const {'rent'},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 5, 1, 10, 0),
        reminderHour: 18,
        reminderMinute: 30,
        horizonMonths: 2,
      );

      expect(adapter.cancelAllCalls, 2);
      expect(adapter.scheduled.length, 2);
      expect(adapter.scheduled[0].scheduledAt, DateTime(2026, 6, 3, 18, 30));
      expect(adapter.scheduled[1].scheduledAt, DateTime(2026, 7, 3, 18, 30));
    });

    test('schedules and cancels one-off future non-fixed expense reminders through delivery adapter', () async {
      final adapter = _FakeDeliveryAdapter();
      final service = NotificationService.withAdapter(adapter);

      final futureExpense = TransactionItem(
        id: 'tx_dentista',
        title: 'Dentista',
        amount: 120.0,
        type: TransactionType.expense,
        categoryId: 'salute',
        date: DateTime(2026, 7, 20),
        isFixed: false,
        remindDaysBefore: 3,
      );

      await service.syncRecurringReminders(
        expenses: const [],
        futureTransactions: [futureExpense],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 7, 10, 10, 0),
        reminderHour: 9,
        reminderMinute: 0,
      );

      expect(adapter.scheduled.length, 1);
      expect(adapter.scheduled.first.transactionId, 'tx_dentista');
      expect(adapter.scheduled.first.scheduledAt, DateTime(2026, 7, 17, 9, 0));
      expect(adapter.scheduled.first.body, contains('Tra 3 giorni è prevista Dentista'));

      // Clearing reminder drops the OS alarm on next sync
      await service.syncRecurringReminders(
        expenses: const [],
        futureTransactions: [futureExpense.copyWith(clearReminder: true)],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 7, 10, 10, 5),
        reminderHour: 9,
        reminderMinute: 0,
      );
      expect(adapter.scheduled, isEmpty);
    });
  });

  group('Seam 3: Home due-soon banner', () {
    setUpAll(() async {
      await initializeDateFormatting('it_IT', null);
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    testWidgets('shows banner for bill due in 2 days and hides it after tapping Segna pagata', (tester) async {
      tester.view.physicalSize = const Size(520, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.now();
      final dueInTwoDays = DateTime(now.year, now.month, now.day).add(const Duration(days: 2));

      late BankTrackerProvider provider;
      await tester.runAsync(() async {
        await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
        provider = BankTrackerProvider(
          notifications: NotificationService.withAdapter(_FakeDeliveryAdapter()),
          autoInit: false,
        );
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
        await provider.saveRecurringExpense(
          RecurringExpense(
            id: '',
            title: 'Affitto Urgente',
            amount: 650.0,
            categoryId: 'casa',
            dayOfMonth: dueInTwoDays.day,
            notifyDaysBefore: 2,
            autoInsert: false,
          ),
          isNew: true,
        );
      });

      await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
      await tester.pumpAndSettle();

      // Banner must appear with title, urgency label and 1-tap action
      expect(find.text('In scadenza a breve'), findsOneWidget);
      expect(find.text('Affitto Urgente'), findsWidgets);
      expect(find.text('Scade tra 2 giorni'), findsOneWidget);
      expect(find.text('Segna pagata'), findsOneWidget);

      // Scroll button cleanly into view so it is never obscured by NavigationBar
      await tester.ensureVisible(find.text('Segna pagata'));
      await tester.pumpAndSettle();

      // Tap "Segna pagata" inside runAsync so sqflite_ffi isolate I/O completes cleanly
      await tester.runAsync(() async {
        await tester.tap(find.text('Segna pagata'));
        for (int i = 0; i < 40 && provider.allTransactions.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      });
      await tester.pumpAndSettle();

      expect(find.text('Saldo Spendibile Reale'), findsOneWidget);
      expect(find.text('In scadenza a breve'), findsNothing);
      expect(find.text('Scade tra 2 giorni'), findsNothing);
      expect(provider.allTransactions.any((t) => t.title == 'Affitto Urgente'), isTrue);

      await tester.runAsync(() => DatabaseHelper.instance.close());
    });

    testWidgets('schedules notification and shows Home banner for future one-off non-fixed expense until dismissed', (tester) async {
      tester.view.physicalSize = const Size(520, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.now();
      final futureDate = DateTime(now.year, now.month, now.day).add(const Duration(days: 2));
      final adapter = _FakeDeliveryAdapter();

      late BankTrackerProvider provider;
      await tester.runAsync(() async {
        await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
        provider = BankTrackerProvider(
          notifications: NotificationService.withAdapter(adapter),
          autoInit: false,
        );
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
        await provider.addTransaction(
          title: 'Assicurazione Auto',
          amount: 420.0,
          type: TransactionType.expense,
          categoryId: 'trasporti',
          date: futureDate,
          isFixed: false,
          remindDaysBefore: 2,
        );
      });

      // Local OS notification MUST have been scheduled even if created after 09:00
      expect(adapter.scheduled.any((r) => r.body.contains('Assicurazione Auto')), isTrue);

      await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
      await tester.pumpAndSettle();

      expect(find.text('In scadenza a breve'), findsOneWidget);
      expect(find.text('Assicurazione Auto'), findsWidgets);
      expect(find.text('Scade tra 2 giorni • Programmata'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);

      await tester.ensureVisible(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        await tester.tap(find.text('OK'));
        for (int i = 0; i < 40 && provider.dueSoonAlerts().isNotEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      });
      await tester.pumpAndSettle();

      expect(find.text('In scadenza a breve'), findsNothing);
      expect(adapter.scheduled, isEmpty);

      await tester.runAsync(() => DatabaseHelper.instance.close());
    });
  });

  group('Periodic recurring reminders (12-month horizon & 30-day advance)', () {
    test('buildSchedule schedules annual expense 8 months away and skips non-due months', () {
      final bollo = RecurringExpense(
        id: 'bollo_ann',
        title: 'Bollo Auto',
        amount: 210.0,
        categoryId: 'trasporti',
        dayOfMonth: 20,
        intervalMonths: 12,
        anchorYear: 2027,
        anchorMonth: 8,
        enableNotification: true,
        notifyDaysBefore: 15,
      );

      final planned = ReminderPlanner.buildSchedule(
        expenses: [bollo],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 12, 1, 10, 0),
        reminderHour: 9,
        reminderMinute: 0,
      );

      expect(planned.length, 1);
      expect(planned.first.dueDate, DateTime(2027, 8, 20));
      expect(planned.first.scheduledAt, DateTime(2027, 8, 5, 9, 0));
      expect(planned.first.body, contains('annuale'));
    });

    test('findDueSoon triggers 30-day advance alert across month boundary and clears after early payment', () {
      final assicurazione = RecurringExpense(
        id: 'assic_30',
        title: 'Assicurazione',
        amount: 540.0,
        categoryId: 'trasporti',
        dayOfMonth: 15,
        intervalMonths: 12,
        anchorYear: 2027,
        anchorMonth: 3,
        enableNotification: true,
        notifyDaysBefore: 30,
      );

      final alertsBeforePay = ReminderPlanner.findDueSoon(
        expenses: [assicurazione],
        futureTransactions: const [],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2027, 2, 20),
      );
      expect(alertsBeforePay.length, 1);
      expect(alertsBeforePay.first.daysUntilDue, 23);
      expect(alertsBeforePay.first.dueDate, DateTime(2027, 3, 15));

      final earlyTx = TransactionItem(
        id: 'early_assic',
        title: 'Assicurazione',
        amount: 540.0,
        type: TransactionType.expense,
        categoryId: 'trasporti',
        date: DateTime(2027, 2, 21),
        isFixed: true,
        recurringExpenseId: 'assic_30',
      );
      final alertsAfterPay = ReminderPlanner.findDueSoon(
        expenses: [assicurazione],
        futureTransactions: [earlyTx],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2027, 2, 22),
      );
      expect(alertsAfterPay, isEmpty);
    });
  });
}
