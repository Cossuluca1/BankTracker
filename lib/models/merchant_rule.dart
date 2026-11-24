class MerchantRule {
  final String id;
  final String merchantPattern; // lowercase substring
  final String displayName;
  final String categoryId;
  final bool isExpense;
  final bool autoSave;
  final DateTime createdAt;

  MerchantRule({
    required this.id,
    required this.merchantPattern,
    required this.displayName,
    required this.categoryId,
    this.isExpense = true,
    this.autoSave = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'merchantPattern': merchantPattern.toLowerCase().trim(),
      'displayName': displayName,
      'categoryId': categoryId,
      'isExpense': isExpense ? 1 : 0,
      'autoSave': autoSave ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MerchantRule.fromMap(Map<String, dynamic> map) {
    return MerchantRule(
      id: map['id'] as String,
      merchantPattern: (map['merchantPattern'] as String).toLowerCase(),
      displayName: map['displayName'] as String,
      categoryId: map['categoryId'] as String? ?? 'altro',
      isExpense: (map['isExpense'] as int? ?? 1) == 1,
      autoSave: (map['autoSave'] as int? ?? 1) == 1,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }

  MerchantRule copyWith({
    String? merchantPattern,
    String? displayName,
    String? categoryId,
    bool? isExpense,
    bool? autoSave,
  }) {
    return MerchantRule(
      id: id,
      merchantPattern: merchantPattern ?? this.merchantPattern,
      displayName: displayName ?? this.displayName,
      categoryId: categoryId ?? this.categoryId,
      isExpense: isExpense ?? this.isExpense,
      autoSave: autoSave ?? this.autoSave,
      createdAt: createdAt,
    );
  }
}
