import 'dart:math';
import 'account_item.dart';

class RecurringExpense {
  final String id;
  final String title;
  final String? merchantPattern;
  final double amount; // Single monthly amount (or single installment amount)
  final String categoryId;
  final String accountId;
  final int dayOfMonth; // 1..31

  /// Null = infinite monthly recurring expense.
  /// >= 1 = finite installment plan ("A Rate / N mesi").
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
        initialPaidInstallments = max(0, initialPaidInstallments),
        createdAt = createdAt ?? DateTime.now();

  bool get isInstallment => totalInstallments != null && totalInstallments! >= 1;
  bool get isInfiniteRecurring => !isInstallment;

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
    return RecurringExpense(
      id: id ?? this.id,
      title: title ?? this.title,
      merchantPattern: merchantPattern ?? this.merchantPattern,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      totalInstallments: clearInstallments
          ? null
          : (totalInstallments ?? this.totalInstallments),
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
