enum PendingNotificationStatus {
  pending,
  confirmed,
  dismissed,
}

class PendingNotificationItem {
  final String id;
  final String packageName;
  final String appName;
  final String rawTitle;
  final String rawBody;
  final double parsedAmount;
  final String parsedMerchant;
  final String suggestedCategoryId;
  final bool isExpense;
  final String? matchedRecurringId;
  final DateTime receivedAt;
  final PendingNotificationStatus status;

  PendingNotificationItem({
    required this.id,
    required this.packageName,
    required this.appName,
    required this.rawTitle,
    required this.rawBody,
    required this.parsedAmount,
    required this.parsedMerchant,
    required this.suggestedCategoryId,
    required this.isExpense,
    this.matchedRecurringId,
    required this.receivedAt,
    this.status = PendingNotificationStatus.pending,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'packageName': packageName,
      'appName': appName,
      'rawTitle': rawTitle,
      'rawBody': rawBody,
      'parsedAmount': parsedAmount,
      'parsedMerchant': parsedMerchant,
      'suggestedCategoryId': suggestedCategoryId,
      'isExpense': isExpense ? 1 : 0,
      'matchedRecurringId': matchedRecurringId,
      'receivedAt': receivedAt.toIso8601String(),
      'status': status.name,
    };
  }

  factory PendingNotificationItem.fromMap(Map<String, dynamic> map) {
    return PendingNotificationItem(
      id: map['id'] as String,
      packageName: map['packageName'] as String? ?? '',
      appName: map['appName'] as String? ?? 'Banca',
      rawTitle: map['rawTitle'] as String? ?? '',
      rawBody: map['rawBody'] as String? ?? '',
      parsedAmount: (map['parsedAmount'] as num).toDouble(),
      parsedMerchant: map['parsedMerchant'] as String? ?? 'Pagamento',
      suggestedCategoryId: map['suggestedCategoryId'] as String? ?? 'altro',
      isExpense: (map['isExpense'] as int? ?? 1) == 1,
      matchedRecurringId: map['matchedRecurringId'] as String?,
      receivedAt: DateTime.parse(map['receivedAt'] as String),
      status: PendingNotificationStatus.values.firstWhere(
        (s) => s.name == (map['status'] as String? ?? 'pending'),
        orElse: () => PendingNotificationStatus.pending,
      ),
    );
  }

  PendingNotificationItem copyWith({
    String? parsedMerchant,
    double? parsedAmount,
    String? suggestedCategoryId,
    bool? isExpense,
    String? matchedRecurringId,
    PendingNotificationStatus? status,
  }) {
    return PendingNotificationItem(
      id: id,
      packageName: packageName,
      appName: appName,
      rawTitle: rawTitle,
      rawBody: rawBody,
      parsedAmount: parsedAmount ?? this.parsedAmount,
      parsedMerchant: parsedMerchant ?? this.parsedMerchant,
      suggestedCategoryId: suggestedCategoryId ?? this.suggestedCategoryId,
      isExpense: isExpense ?? this.isExpense,
      matchedRecurringId: matchedRecurringId ?? this.matchedRecurringId,
      receivedAt: receivedAt,
      status: status ?? this.status,
    );
  }
}
