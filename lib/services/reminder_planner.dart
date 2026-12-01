import 'dart:math';
import '../models/recurring_expense.dart';
import '../models/transaction_item.dart';
import 'finance_engine.dart';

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
  final String languageCode;

  const DueSoonAlert({
    this.expense,
    this.transaction,
    required this.dueDate,
    required this.daysUntilDue,
    this.languageCode = 'it',
  });

  bool get isOneOffTransaction => transaction != null;
  String get title => expense?.title ?? transaction?.title ?? '';
  double get amount => expense?.amount ?? transaction?.amount ?? 0.0;

  String get urgencyLabel => urgencyLabelFor(languageCode);

  String urgencyLabelFor(String lang) {
    final code = lang.toLowerCase();
    if (daysUntilDue <= 0) {
      return switch (code) {
        'en' => 'Due today',
        'es' => 'Vence hoy',
        'fr' => "Échéance aujourd'hui",
        'de' => 'Heute fällig',
        _ => 'Scade oggi',
      };
    }
    if (daysUntilDue == 1) {
      return switch (code) {
        'en' => 'Due tomorrow',
        'es' => 'Vence mañana',
        'fr' => 'Échéance demain',
        'de' => 'Morgen fällig',
        _ => 'Scade domani',
      };
    }
    return switch (code) {
      'en' => 'Due in $daysUntilDue days',
      'es' => 'Vence en $daysUntilDue días',
      'fr' => 'Échéance dans $daysUntilDue jours',
      'de' => 'Fällig in $daysUntilDue Tagen',
      _ => 'Scade tra $daysUntilDue giorni',
    };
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
    String languageCode = 'it',
    String currencySymbol = '€',
  }) {
    final results = <ScheduledReminder>[];
    final lang = languageCode.toLowerCase();

    String formatAmount(double val) {
      final raw = val.toStringAsFixed(2);
      final formatted = lang == 'en' ? raw : raw.replaceAll('.', ',');
      return lang == 'en' ? '$currencySymbol$formatted' : '$currencySymbol $formatted';
    }

    String periodicWord(int intervalMonths) {
      return switch (lang) {
        'en' => switch (intervalMonths) {
            2 => 'bimonthly',
            3 => 'quarterly',
            6 => 'semi-annual',
            12 => 'annual',
            _ => 'monthly',
          },
        'es' => switch (intervalMonths) {
            2 => 'bimestral',
            3 => 'trimestral',
            6 => 'semestral',
            12 => 'anual',
            _ => 'mensual',
          },
        'fr' => switch (intervalMonths) {
            2 => 'bimestrielle',
            3 => 'trimestrielle',
            6 => 'semestrielle',
            12 => 'annuelle',
            _ => 'mensuelle',
          },
        'de' => switch (intervalMonths) {
            2 => 'zweimonatlich',
            3 => 'vierteljährlich',
            6 => 'halbjährlich',
            12 => 'jährlich',
            _ => 'monatlich',
          },
        _ => RecurringExpense.labelForInterval(intervalMonths).toLowerCase(),
      };
    }

    String dueTiming(int days) {
      if (days <= 0) {
        return switch (lang) {
          'en' => 'Due today:',
          'es' => 'Hoy vence',
          'fr' => "Échéance aujourd'hui :",
          'de' => 'Heute fällig:',
          _ => 'Oggi scade',
        };
      }
      if (days == 1) {
        return switch (lang) {
          'en' => 'Due tomorrow:',
          'es' => 'Mañana vence',
          'fr' => 'Échéance demain :',
          'de' => 'Morgen fällig:',
          _ => 'Domani scade',
        };
      }
      return switch (lang) {
        'en' => 'In $days days:',
        'es' => 'En $days días vence',
        'fr' => 'Dans $days jours :',
        'de' => 'In $days Tagen fällig:',
        _ => 'Tra $days giorni scade',
      };
    }

    String oneOffTiming(int days) {
      if (days <= 0) {
        return switch (lang) {
          'en' => 'Scheduled today:',
          'es' => 'Hoy está prevista',
          'fr' => "Prévue aujourd'hui :",
          'de' => 'Heute geplant:',
          _ => 'Oggi è prevista',
        };
      }
      if (days == 1) {
        return switch (lang) {
          'en' => 'Scheduled tomorrow:',
          'es' => 'Mañana está prevista',
          'fr' => 'Prévue demain :',
          'de' => 'Morgen geplant:',
          _ => 'Domani è prevista',
        };
      }
      return switch (lang) {
        'en' => 'In $days days:',
        'es' => 'En $days días está prevista',
        'fr' => 'Dans $days jours :',
        'de' => 'In $days Tagen geplant:',
        _ => 'Tra $days giorni è prevista',
      };
    }

    String installmentWord() => switch (lang) {
          'en' => 'installment',
          'es' => 'cuota',
          'fr' => 'échéance',
          'de' => 'Rate',
          _ => 'rata',
        };

    String recurringTitle(bool isPeriodic) {
      if (isPeriodic) {
        return switch (lang) {
          'en' => 'Upcoming periodic bill',
          'es' => 'Vencimiento periódico próximo',
          'fr' => 'Échéance périodique à venir',
          'de' => 'Periodische Zahlung fällig',
          _ => 'Scadenza periodica in arrivo',
        };
      }
      return switch (lang) {
        'en' => 'Upcoming fixed expense',
        'es' => 'Gasto fijo próximo',
        'fr' => 'Dépense fixe à venir',
        'de' => 'Fixkosten stehen bevor',
        _ => 'Spesa fissa in arrivo',
      };
    }

    String oneOffTitle() => switch (lang) {
          'en' => 'Upcoming planned expense',
          'es' => 'Gasto programado próximo',
          'fr' => 'Dépense planifiée à venir',
          'de' => 'Geplante Ausgabe steht bevor',
          _ => 'Spesa programmata in arrivo',
        };

    // 1. Recurring / Installment fixed expenses
    for (final expense in expenses) {
      if (!expense.isActive || !expense.enableNotification) continue;

      final linked = linkedInstallmentCounts[expense.id] ?? 0;
      if (expense.isCompleted(linked)) continue;

      final maxToSchedule = expense.isInstallment
          ? min(horizonMonths, expense.remainingCount(linked))
          : (expense.isPeriodic ? max(1, (12 / expense.intervalMonths).ceil()) : horizonMonths);
      if (maxToSchedule <= 0) continue;

      final scanMonths = expense.isPeriodic
          ? max(13, horizonMonths + 2)
          : horizonMonths + 2;

      int scheduledCount = 0;
      final basePaidCount = expense.paidCount(linked);

      for (int monthOffset = 0; monthOffset <= scanMonths; monthOffset++) {
        if (scheduledCount >= maxToSchedule) break;

        final target = DateTime(now.year, now.month + monthOffset, 1);
        if (!expense.isDueInMonth(target.year, target.month)) {
          continue;
        }

        final isCurrentMonth =
            target.year == now.year && target.month == now.month;
        final dueDate = expense.dueDateForMonth(target.year, target.month);

        if (expense.isPeriodic) {
          if (isCurrentMonth && paidRecurringIdsInCurrentMonth.contains(expense.id)) {
            continue;
          }
          if (futureTransactions.isNotEmpty &&
              FinanceEngine.isRecurringOccurrencePaid(
                recurring: expense,
                dueDate: dueDate,
                allTransactions: futureTransactions,
              )) {
            continue;
          }
        } else if (isCurrentMonth &&
            paidRecurringIdsInCurrentMonth.contains(expense.id)) {
          continue;
        }

        final remindDay = dueDate.subtract(Duration(days: expense.notifyDaysBefore));
        final scheduledAt = DateTime(
          remindDay.year,
          remindDay.month,
          remindDay.day,
          reminderHour,
          reminderMinute,
        );

        if (!scheduledAt.isAfter(now)) continue;

        final timingText = dueTiming(expense.notifyDaysBefore);

        final installmentSuffix = expense.isInstallment
            ? ' (${installmentWord()} ${basePaidCount + scheduledCount + 1}/${expense.totalInstallments})'
            : (expense.isPeriodic ? ' (${periodicWord(expense.intervalMonths)})' : '');

        final notifId =
            ('${expense.id}|${dueDate.year}-${dueDate.month}').hashCode.abs() %
                2000000000;

        results.add(ScheduledReminder(
          notificationId: notifId,
          recurringExpenseId: expense.id,
          title: recurringTitle(expense.isPeriodic),
          body: '$timingText ${expense.title}$installmentSuffix (${formatAmount(expense.amount)}).',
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

      final timingText = oneOffTiming(actualDaysBefore);

      final notifId = ('tx|${tx.id}').hashCode.abs() % 2000000000;

      results.add(ScheduledReminder(
        notificationId: notifId,
        transactionId: tx.id,
        title: oneOffTitle(),
        body: '$timingText ${tx.title} (${formatAmount(tx.amount)}).',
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
    String languageCode = 'it',
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final alerts = <DueSoonAlert>[];

    // 1. Recurring / Installment fixed expenses
    for (final expense in expenses) {
      if (!expense.isActive || !expense.enableNotification) continue;
      final linked = linkedInstallmentCounts[expense.id] ?? 0;
      if (expense.isCompleted(linked)) continue;

      for (int monthOffset = 0; monthOffset <= 2; monthOffset++) {
        final target = DateTime(today.year, today.month + monthOffset, 1);
        if (!expense.isDueInMonth(target.year, target.month)) {
          continue;
        }

        final dueDate = expense.dueDateForMonth(target.year, target.month);
        final isPaidForTarget = expense.isPeriodic
            ? ((monthOffset == 0 &&
                    paidRecurringIdsInCurrentMonth.contains(expense.id)) ||
                (monthOffset == 1 &&
                    paidRecurringIdsInNextMonth.contains(expense.id)) ||
                (futureTransactions.isNotEmpty &&
                    FinanceEngine.isRecurringOccurrencePaid(
                      recurring: expense,
                      dueDate: dueDate,
                      allTransactions: futureTransactions,
                    )))
            : (monthOffset == 0
                ? paidRecurringIdsInCurrentMonth.contains(expense.id)
                : (monthOffset == 1
                    ? paidRecurringIdsInNextMonth.contains(expense.id)
                    : false));
        if (isPaidForTarget) {
          continue;
        }

        final diffDays = dueDate.difference(today).inDays;
        if (diffDays >= 0 && diffDays <= expense.notifyDaysBefore) {
          alerts.add(DueSoonAlert(
            expense: expense,
            dueDate: dueDate,
            daysUntilDue: diffDays,
            languageCode: languageCode,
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
          languageCode: languageCode,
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
