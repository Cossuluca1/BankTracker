import 'dart:math';
import '../models/recurring_expense.dart';
import '../models/transaction_item.dart';

class ScheduledReminder {
  final int notificationId;
  final String? recurringExpenseId;
  final String? transactionId;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final DateTime dueDate;

  const ScheduledReminder({
    required this.notificationId,
    this.recurringExpenseId,
    this.transactionId,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.dueDate,
  });
}

class DueSoonAlert {
  final RecurringExpense? expense;
  final TransactionItem? transaction;
  final DateTime dueDate;
  final int daysUntilDue;

  const DueSoonAlert({
    this.expense,
    this.transaction,
    required this.dueDate,
    required this.daysUntilDue,
  });

  bool get isOneOffTransaction => transaction != null;
  String get title => expense?.title ?? transaction?.title ?? '';
  double get amount => expense?.amount ?? transaction?.amount ?? 0.0;

  String get urgencyLabel {
    if (daysUntilDue <= 0) return 'Scade oggi';
    if (daysUntilDue == 1) return 'Scade domani';
    return 'Scade tra $daysUntilDue giorni';
  }
}

/// Pure, clock-injectable planner for fixed-expense reminders, one-off future expense reminders,
/// and in-app due-soon alerts.
class ReminderPlanner {
  /// Computes the exact upcoming notification timestamp for a future one-off expense.
  /// If the ideal reminder day (`dueDate - remindDaysBefore`) at `reminderHour:reminderMinute`
  /// is already in the past (e.g. expense added for tomorrow or 2 days ahead after 09:00),
  /// falls back to the next upcoming `reminderHour:reminderMinute` slot up to and including `dueDate`.
  static DateTime? computeOneOffScheduleTime({
    required DateTime dueDate,
    required int remindDaysBefore,
    required DateTime now,
    int reminderHour = 9,
    int reminderMinute = 0,
  }) {
    final normalizedDue = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final dueSlot = DateTime(
      normalizedDue.year,
      normalizedDue.month,
      normalizedDue.day,
      reminderHour,
      reminderMinute,
    );
    if (!dueSlot.isAfter(now)) return null;

    final clampedDays = remindDaysBefore < 0 ? 0 : remindDaysBefore;
    final remindDay = normalizedDue.subtract(Duration(days: clampedDays));
    final idealSlot = DateTime(
      remindDay.year,
      remindDay.month,
      remindDay.day,
      reminderHour,
      reminderMinute,
    );
    if (idealSlot.isAfter(now)) {
      return idealSlot;
    }

    final todaySlot = DateTime(
      now.year,
      now.month,
      now.day,
      reminderHour,
      reminderMinute,
    );
    final nextSlot = todaySlot.isAfter(now)
        ? todaySlot
        : DateTime(
            now.year,
            now.month,
            now.day + 1,
            reminderHour,
            reminderMinute,
          );
    return nextSlot.isAfter(dueSlot) ? null : nextSlot;
  }

  static List<ScheduledReminder> buildSchedule({
    required List<RecurringExpense> expenses,
    List<TransactionItem> futureTransactions = const [],
    required Set<String> paidRecurringIdsInCurrentMonth,
    required Map<String, int> linkedInstallmentCounts,
    required DateTime now,
    int reminderHour = 9,
    int reminderMinute = 0,
    int horizonMonths = 3,
  }) {
    final results = <ScheduledReminder>[];

    // 1. Recurring / Installment fixed expenses
    for (final expense in expenses) {
      if (!expense.isActive || !expense.enableNotification) continue;

      final linked = linkedInstallmentCounts[expense.id] ?? 0;
      if (expense.isCompleted(linked)) continue;

      final maxToSchedule = expense.isInstallment
          ? min(horizonMonths, expense.remainingCount(linked))
          : horizonMonths;
      if (maxToSchedule <= 0) continue;

      int scheduledCount = 0;
      final basePaidCount = expense.paidCount(linked);

      for (int monthOffset = 0; monthOffset <= horizonMonths + 2; monthOffset++) {
        if (scheduledCount >= maxToSchedule) break;

        final target = DateTime(now.year, now.month + monthOffset, 1);
        final isCurrentMonth =
            target.year == now.year && target.month == now.month;
        if (isCurrentMonth && paidRecurringIdsInCurrentMonth.contains(expense.id)) {
          continue;
        }

        final dueDate = expense.dueDateForMonth(target.year, target.month);
        final remindDay = dueDate.subtract(Duration(days: expense.notifyDaysBefore));
        final scheduledAt = DateTime(
          remindDay.year,
          remindDay.month,
          remindDay.day,
          reminderHour,
          reminderMinute,
        );

        if (!scheduledAt.isAfter(now)) continue;

        final amountStr = expense.amount.toStringAsFixed(2).replaceAll('.', ',');
        final days = expense.notifyDaysBefore;
        final timingText = days == 0
            ? 'Oggi scade'
            : days == 1
                ? 'Domani scade'
                : 'Tra $days giorni scade';

        final installmentSuffix = expense.isInstallment
            ? ' (rata ${basePaidCount + scheduledCount + 1}/${expense.totalInstallments})'
            : '';

        final notifId =
            ('${expense.id}|${dueDate.year}-${dueDate.month}').hashCode.abs() %
                2000000000;

        results.add(ScheduledReminder(
          notificationId: notifId,
          recurringExpenseId: expense.id,
          title: 'Spesa fissa in arrivo',
          body: '$timingText ${expense.title}$installmentSuffix (€ $amountStr).',
          scheduledAt: scheduledAt,
          dueDate: dueDate,
        ));
        scheduledCount++;
      }
    }

    // 2. Future one-off non-fixed expenses with remindDaysBefore set
    for (final tx in futureTransactions) {
      if (!tx.isExpense || tx.isFixed || tx.remindDaysBefore == null) continue;
      final dueDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      final scheduledAt = computeOneOffScheduleTime(
        dueDate: dueDate,
        remindDaysBefore: tx.remindDaysBefore!,
        now: now,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
      );

      if (scheduledAt == null) continue;

      final scheduledDay =
          DateTime(scheduledAt.year, scheduledAt.month, scheduledAt.day);
      final actualDaysBefore = dueDate.difference(scheduledDay).inDays;

      final amountStr = tx.amount.toStringAsFixed(2).replaceAll('.', ',');
      final timingText = actualDaysBefore <= 0
          ? 'Oggi è prevista'
          : actualDaysBefore == 1
              ? 'Domani è prevista'
              : 'Tra $actualDaysBefore giorni è prevista';

      final notifId = ('tx|${tx.id}').hashCode.abs() % 2000000000;

      results.add(ScheduledReminder(
        notificationId: notifId,
        transactionId: tx.id,
        title: 'Spesa programmata in arrivo',
        body: '$timingText ${tx.title} (€ $amountStr).',
        scheduledAt: scheduledAt,
        dueDate: dueDate,
      ));
    }

    results.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return results;
  }

  /// Returns unpaid active fixed expenses AND future one-off expenses with reminders
  /// whose due date falls within [0..notifyDaysBefore] days.
  static List<DueSoonAlert> findDueSoon({
    required List<RecurringExpense> expenses,
    List<TransactionItem> futureTransactions = const [],
    required Set<String> paidRecurringIdsInCurrentMonth,
    Set<String> paidRecurringIdsInNextMonth = const {},
    required Map<String, int> linkedInstallmentCounts,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final alerts = <DueSoonAlert>[];

    // 1. Recurring / Installment fixed expenses
    for (final expense in expenses) {
      if (!expense.isActive || !expense.enableNotification) continue;
      final linked = linkedInstallmentCounts[expense.id] ?? 0;
      if (expense.isCompleted(linked)) continue;

      for (int monthOffset = 0; monthOffset <= 1; monthOffset++) {
        final target = DateTime(today.year, today.month + monthOffset, 1);
        final isPaidForTarget = monthOffset == 0
            ? paidRecurringIdsInCurrentMonth.contains(expense.id)
            : paidRecurringIdsInNextMonth.contains(expense.id);
        if (isPaidForTarget) {
          continue;
        }

        final dueDate = expense.dueDateForMonth(target.year, target.month);
        final diffDays = dueDate.difference(today).inDays;
        if (diffDays >= 0 && diffDays <= expense.notifyDaysBefore) {
          alerts.add(DueSoonAlert(
            expense: expense,
            dueDate: dueDate,
            daysUntilDue: diffDays,
          ));
          break;
        }
      }
    }

    // 2. Future one-off non-fixed expenses with remindDaysBefore set
    for (final tx in futureTransactions) {
      if (!tx.isExpense || tx.isFixed || tx.remindDaysBefore == null) continue;
      final dueDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      final diffDays = dueDate.difference(today).inDays;
      if (diffDays >= 0 && diffDays <= tx.remindDaysBefore!) {
        alerts.add(DueSoonAlert(
          transaction: tx,
          dueDate: dueDate,
          daysUntilDue: diffDays,
        ));
      }
    }

    alerts.sort((a, b) {
      final byDays = a.daysUntilDue.compareTo(b.daysUntilDue);
      if (byDays != 0) return byDays;
      return b.amount.compareTo(a.amount);
    });
    return alerts;
  }
}
