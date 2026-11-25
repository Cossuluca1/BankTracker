import 'account_item.dart';

enum TransactionType {
  expense,
  income,
  savingsDeposit,
  savingsWithdrawal,
  accountTransfer,
}

enum TransactionSource {
  manual,
  notification,
  csvImport,
  autoRecurring,
}

class TransactionItem {
  final String id;
  final String title;
  final String merchantKey;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final DateTime date;
  final String accountId;
  final String? targetAccountId;
  final String? recurringExpenseId;
  final String? savingsPotId;
  final bool isFixed;
  final TransactionSource source;
  final String? sourceApp;
  final String? notes;
  final String? externalHash;
  /// Optional advance reminder in days (e.g. 2) for one-off future expenses. Null = no reminder.
  final int? remindDaysBefore;

  TransactionItem({
    required this.id,
    required this.title,
    String? merchantKey,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    this.accountId = AccountItem.defaultAccountId,
    this.targetAccountId,
    this.recurringExpenseId,
    this.savingsPotId,
    this.isFixed = false,
    this.source = TransactionSource.manual,
    this.sourceApp,
    this.notes,
    this.externalHash,
    this.remindDaysBefore,
  }) : merchantKey = merchantKey ?? normalizeMerchantKey(title);

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;
  bool get isSavingsTransfer =>
      type == TransactionType.savingsDeposit ||
      type == TransactionType.savingsWithdrawal;
  bool get isAccountTransfer => type == TransactionType.accountTransfer;

  /// Impact on the combined liquid accounts balance (transfers between own accounts are net 0).
  double get mainAccountDelta {
    switch (type) {
      case TransactionType.income:
      case TransactionType.savingsWithdrawal:
        return amount;
      case TransactionType.expense:
      case TransactionType.savingsDeposit:
        return -amount;
      case TransactionType.accountTransfer:
        return 0.0;
    }
  }

  /// Impact on a specific account's balance.
  double deltaForAccount(String targetId) {
    if (type == TransactionType.accountTransfer) {
      double delta = 0.0;
      if (accountId == targetId) delta -= amount;
      if (targetAccountId == targetId) delta += amount;
      return delta;
    }
    return accountId == targetId ? mainAccountDelta : 0.0;
  }

  static String normalizeMerchantKey(String raw) {
    final cleaned = raw
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9àèéìòù\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isEmpty ? 'altro' : cleaned;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'merchantKey': merchantKey,
      'amount': amount,
      'type': type.name,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'accountId': accountId,
      'targetAccountId': targetAccountId,
      'recurringExpenseId': recurringExpenseId,
      'savingsPotId': savingsPotId,
      'isFixed': isFixed ? 1 : 0,
      'source': source.name,
      'sourceApp': sourceApp,
      'notes': notes,
      'externalHash': externalHash,
      'remindDaysBefore': remindDaysBefore,
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] as String,
      title: map['title'] as String,
      merchantKey: map['merchantKey'] as String?,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (t) => t.name == (map['type'] as String? ?? 'expense'),
        orElse: () => TransactionType.expense,
      ),
      categoryId: map['categoryId'] as String? ?? 'altro',
      date: DateTime.parse(map['date'] as String),
      accountId: (map['accountId'] as String?)?.isNotEmpty == true
          ? map['accountId'] as String
          : AccountItem.defaultAccountId,
      targetAccountId: map['targetAccountId'] as String?,
      recurringExpenseId: map['recurringExpenseId'] as String?,
      savingsPotId: map['savingsPotId'] as String?,
      isFixed: (map['isFixed'] as int? ?? 0) == 1,
      source: TransactionSource.values.firstWhere(
        (s) => s.name == (map['source'] as String? ?? 'manual'),
        orElse: () => TransactionSource.manual,
      ),
      sourceApp: map['sourceApp'] as String?,
      notes: map['notes'] as String?,
      externalHash: map['externalHash'] as String?,
      remindDaysBefore: (map['remindDaysBefore'] as num?)?.toInt(),
    );
  }

  TransactionItem copyWith({
    String? id,
    String? title,
    String? merchantKey,
    double? amount,
    TransactionType? type,
    String? categoryId,
    DateTime? date,
    String? accountId,
    String? targetAccountId,
    String? recurringExpenseId,
    String? savingsPotId,
    bool? isFixed,
    TransactionSource? source,
    String? sourceApp,
    String? notes,
    String? externalHash,
    int? remindDaysBefore,
    bool clearReminder = false,
  }) {
    final newTitle = title ?? this.title;
    return TransactionItem(
      id: id ?? this.id,
      title: newTitle,
      merchantKey: merchantKey ?? normalizeMerchantKey(newTitle),
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      targetAccountId: targetAccountId ?? this.targetAccountId,
      recurringExpenseId: recurringExpenseId ?? this.recurringExpenseId,
      savingsPotId: savingsPotId ?? this.savingsPotId,
      isFixed: isFixed ?? this.isFixed,
      source: source ?? this.source,
      sourceApp: sourceApp ?? this.sourceApp,
      notes: notes ?? this.notes,
      externalHash: externalHash ?? this.externalHash,
      remindDaysBefore:
          clearReminder ? null : (remindDaysBefore ?? this.remindDaysBefore),
    );
  }
}
