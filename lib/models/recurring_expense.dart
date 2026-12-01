import 'dart:math';
import 'account_item.dart';

class RecurringExpense {
  static const List<int> supportedIntervals = [1, 2, 3, 6, 12];

  final String id;
  final String title;
  final String? merchantPattern;
  final double amount; // Single occurrence amount (or single installment amount)
  final String categoryId;
  final String accountId;
  final int dayOfMonth; // 1..31

  /// Recurrence cadence in months for infinite recurring expenses:
  /// 1 = Monthly, 2 = Bimonthly, 3 = Quarterly, 6 = Semi-annual, 12 = Annual.
  /// Always forced to 1 when [isInstallment] is true.
  final int intervalMonths;

  /// Reference year/month of the first/anchor due date when [intervalMonths] > 1.
  final int? anchorYear;
  final int? anchorMonth;

  /// Null = infinite recurring expense (monthly or periodic).
  /// >= 1 = finite monthly installment plan ("A Rate / N mesi").
  final int? totalInstallments;

  /// Installments already paid BEFORE tracking started in BankTracker.
  final int initialPaidInstallments;

  /// When [isInstallment] is true:
  /// - true (default): reserves ALL remaining installments from Spendable Balance.
  /// - false: reserves only the current month's installment (useful for long loans).
  final bool reserveAllRemaining;

  final bool autoInsert;
  final bool enableNotification;
  final int notifyDaysBefore;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;

  RecurringExpense({
    required this.id,
    required this.title,
    this.merchantPattern,
    required this.amount,
    required this.categoryId,
    this.accountId = AccountItem.defaultAccountId,
    required this.dayOfMonth,
    int intervalMonths = 1,
    int? anchorYear,
    int? anchorMonth,
    int? totalInstallments,
    int initialPaidInstallments = 0,
    this.reserveAllRemaining = true,
    this.autoInsert = false,
    this.enableNotification = true,
    this.notifyDaysBefore = 2,
    this.isActive = true,
    this.notes,
    DateTime? createdAt,
  })  : totalInstallments = (totalInstallments != null && totalInstallments >= 1)
            ? totalInstallments
            : null,
        intervalMonths = (totalInstallments != null && totalInstallments >= 1)
            ? 1
            : (supportedIntervals.contains(intervalMonths) ? intervalMonths : 1),
        anchorYear = (totalInstallments != null && totalInstallments >= 1)
            ? null
            : ((supportedIntervals.contains(intervalMonths) && intervalMonths > 1)
                ? anchorYear
                : null),
        anchorMonth = (totalInstallments != null && totalInstallments >= 1)
            ? null
            : ((supportedIntervals.contains(intervalMonths) && intervalMonths > 1 && anchorMonth != null)
                ? anchorMonth.clamp(1, 12)
                : null),
        initialPaidInstallments = max(0, initialPaidInstallments),
        createdAt = createdAt ?? DateTime.now();

  bool get isInstallment => totalInstallments != null && totalInstallments! >= 1;
  bool get isInfiniteRecurring => !isInstallment;
  bool get isPeriodic => !isInstallment && intervalMonths > 1;

  String get frequencyLabel {
    if (isInstallment) return 'A Rate';
    return labelForInterval(intervalMonths);
  }

  String get frequencyUnitLabel {
    if (isInstallment) return 'al mese';
    return unitLabelForInterval(intervalMonths);
  }

  static String labelForInterval(int months) {
    return switch (months) {
      2 => 'Bimestrale',
      3 => 'Trimestrale',
      6 => 'Semestrale',
      12 => 'Annuale',
      _ => 'Mensile',
    };
  }

  static String unitLabelForInterval(int months) {
    return switch (months) {
      2 => 'ogni 2 mesi',
      3 => 'ogni 3 mesi',
      6 => 'ogni 6 mesi',
      12 => 'ogni anno',
      _ => 'ogni mese',
    };
  }

  /// True if this recurring expense has an occurrence scheduled in `(year, month)`.
  bool isDueInMonth(int year, int month) {
    if (!isPeriodic) return true;
    final aYear = anchorYear ?? createdAt.year;
    final aMonth = anchorMonth ?? createdAt.month;
    final diffMonths = (year - aYear) * 12 + (month - aMonth);
    return diffMonths >= 0 && diffMonths % intervalMonths == 0;
  }

  /// Returns the first occurrence date >= [fromDate] (calendar-day precision).
  DateTime nextDueDateOnOrAfter(DateTime fromDate) {
    final fromDay = DateTime(fromDate.year, fromDate.month, fromDate.day);
    if (!isPeriodic) {
      final thisMonth = dueDateForMonth(fromDay.year, fromDay.month);
      if (!thisMonth.isBefore(fromDay)) return thisMonth;
      final nextM = DateTime(fromDay.year, fromDay.month + 1, 1);
      return dueDateForMonth(nextM.year, nextM.month);
    }

    final aYear = anchorYear ?? createdAt.year;
    final aMonth = anchorMonth ?? createdAt.month;
    final anchorIdx = aYear * 12 + (aMonth - 1);
    final fromIdx = fromDay.year * 12 + (fromDay.month - 1);

    int targetIdx;
    if (anchorIdx >= fromIdx) {
      targetIdx = anchorIdx;
    } else {
      final delta = fromIdx - anchorIdx;
      final k = (delta + intervalMonths - 1) ~/ intervalMonths;
      targetIdx = anchorIdx + k * intervalMonths;
    }

    var candidate = dueDateForMonth(targetIdx ~/ 12, (targetIdx % 12) + 1);
    if (candidate.isBefore(fromDay)) {
      targetIdx += intervalMonths;
      candidate = dueDateForMonth(targetIdx ~/ 12, (targetIdx % 12) + 1);
    }
    return candidate;
  }

  /// Returns the first occurrence date falling in `(year, month)` or any subsequent due month.
  DateTime nextDueDateInOrAfterMonth(int year, int month) {
    return nextDueDateOnOrAfter(DateTime(year, month, 1));
  }

  /// Total value of the installment plan (single installment * totalInstallments).
  double? get totalPlanAmount =>
      isInstallment ? amount * totalInstallments! : null;

  int paidCount(int linkedTransactionsCount) {
    if (!isInstallment) return linkedTransactionsCount;
    return (initialPaidInstallments + linkedTransactionsCount)
        .clamp(0, totalInstallments!);
  }

  int remainingCount(int linkedTransactionsCount) {
    if (!isInstallment) return 0;
    return max(0, totalInstallments! - paidCount(linkedTransactionsCount));
  }

  double remainingAmount(int linkedTransactionsCount) {
    return remainingCount(linkedTransactionsCount) * amount;
  }

  double? progress(int linkedTransactionsCount) {
    if (!isInstallment) return null;
    return (paidCount(linkedTransactionsCount) / totalInstallments!)
        .clamp(0.0, 1.0);
  }

  bool isCompleted(int linkedTransactionsCount) {
    return isInstallment && remainingCount(linkedTransactionsCount) == 0;
  }

  String get effectiveMatchPattern {
    final p = merchantPattern?.trim();
    return (p != null && p.isNotEmpty) ? p.toLowerCase() : title.toLowerCase();
  }

  /// Clamps dayOfMonth to the last day of shorter months (e.g. 31 -> 28/29 in Feb).
  DateTime dueDateForMonth(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final effectiveDay = dayOfMonth > daysInMonth ? daysInMonth : dayOfMonth;
    return DateTime(year, month, effectiveDay);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'merchantPattern': merchantPattern,
      'amount': amount,
      'categoryId': categoryId,
      'accountId': accountId,
      'dayOfMonth': dayOfMonth,
      'intervalMonths': intervalMonths,
      'anchorYear': anchorYear,
      'anchorMonth': anchorMonth,
      // Keep legacy 'multiplier' column populated for backwards compatibility with older DB rows
      'multiplier': totalInstallments ?? 1,
      'totalInstallments': totalInstallments,
      'initialPaidInstallments': initialPaidInstallments,
      'reserveAllRemaining': reserveAllRemaining ? 1 : 0,
      'autoInsert': autoInsert ? 1 : 0,
      'enableNotification': enableNotification ? 1 : 0,
      'notifyDaysBefore': notifyDaysBefore,
      'isActive': isActive ? 1 : 0,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RecurringExpense.fromMap(Map<String, dynamic> map) {
    int? parsedTotal = (map['totalInstallments'] as num?)?.toInt();
    // Migrate legacy multiplier > 1 if totalInstallments column wasn't set yet
    if (parsedTotal == null && !map.containsKey('totalInstallments')) {
      final legacyMult = (map['multiplier'] as num?)?.toInt() ?? 1;
      if (legacyMult >= 2) {
        parsedTotal = legacyMult;
      }
    }

    final parsedInterval = (map['intervalMonths'] as num?)?.toInt() ?? 1;
    final parsedAnchorYear = (map['anchorYear'] as num?)?.toInt();
    final parsedAnchorMonth = (map['anchorMonth'] as num?)?.toInt();

    return RecurringExpense(
      id: map['id'] as String,
      title: map['title'] as String,
      merchantPattern: map['merchantPattern'] as String?,
      amount: (map['amount'] as num).toDouble(),
      categoryId: map['categoryId'] as String? ?? 'altro',
      accountId: (map['accountId'] as String?)?.isNotEmpty == true
          ? map['accountId'] as String
          : AccountItem.defaultAccountId,
      dayOfMonth: (map['dayOfMonth'] as num).toInt().clamp(1, 31),
      intervalMonths: parsedInterval,
      anchorYear: parsedAnchorYear,
      anchorMonth: parsedAnchorMonth,
      totalInstallments: parsedTotal,
      initialPaidInstallments:
          (map['initialPaidInstallments'] as num?)?.toInt() ?? 0,
      reserveAllRemaining: (map['reserveAllRemaining'] as int? ?? 1) == 1,
      autoInsert: (map['autoInsert'] as int? ?? 0) == 1,
      enableNotification: (map['enableNotification'] as int? ?? 1) == 1,
      notifyDaysBefore: (map['notifyDaysBefore'] as num?)?.toInt() ?? 2,
      isActive: (map['isActive'] as int? ?? 1) == 1,
      notes: map['notes'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }

  RecurringExpense copyWith({
    String? id,
    String? title,
    String? merchantPattern,
    double? amount,
    String? categoryId,
    String? accountId,
    int? dayOfMonth,
    int? intervalMonths,
    int? anchorYear,
    int? anchorMonth,
    bool clearAnchor = false,
    int? totalInstallments,
    bool clearInstallments = false,
    int? initialPaidInstallments,
    bool? reserveAllRemaining,
    bool? autoInsert,
    bool? enableNotification,
    int? notifyDaysBefore,
    bool? isActive,
    String? notes,
    DateTime? createdAt,
  }) {
    final nextTotal = clearInstallments
        ? null
        : (totalInstallments ?? this.totalInstallments);
    final nextInterval = (nextTotal != null && nextTotal >= 1)
        ? 1
        : (intervalMonths ?? this.intervalMonths);
    return RecurringExpense(
      id: id ?? this.id,
      title: title ?? this.title,
      merchantPattern: merchantPattern ?? this.merchantPattern,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      intervalMonths: nextInterval,
      anchorYear: clearAnchor ? null : (anchorYear ?? this.anchorYear),
      anchorMonth: clearAnchor ? null : (anchorMonth ?? this.anchorMonth),
      totalInstallments: nextTotal,
      initialPaidInstallments: clearInstallments
          ? 0
          : (initialPaidInstallments ?? this.initialPaidInstallments),
      reserveAllRemaining: reserveAllRemaining ?? this.reserveAllRemaining,
      autoInsert: autoInsert ?? this.autoInsert,
      enableNotification: enableNotification ?? this.enableNotification,
      notifyDaysBefore: notifyDaysBefore ?? this.notifyDaysBefore,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
