import 'package:flutter/material.dart';
import 'icon_catalog.dart';

class AccountItem {
  static const String defaultAccountId = 'main';

  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final double initialBalance;
  final bool isDefault;
  final int sortOrder;
  final DateTime createdAt;

  AccountItem({
    required this.id,
    required this.name,
    this.iconKey = 'account_balance',
    this.colorValue = 0xFF059669,
    this.initialBalance = 0.0,
    this.isDefault = false,
    this.sortOrder = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  IconData get icon => IconCatalog.getIcon(iconKey);
  Color get color => Color(colorValue);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconKey': iconKey,
      'colorValue': colorValue,
      'initialBalance': initialBalance,
      'isDefault': isDefault ? 1 : 0,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AccountItem.fromMap(Map<String, dynamic> map) {
    return AccountItem(
      id: map['id'] as String,
      name: map['name'] as String? ?? 'Conto Principale',
      iconKey: map['iconKey'] as String? ?? 'account_balance',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF059669,
      initialBalance: (map['initialBalance'] as num?)?.toDouble() ?? 0.0,
      isDefault: (map['isDefault'] as int? ?? 0) == 1,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }

  AccountItem copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    double? initialBalance,
    bool? isDefault,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return AccountItem(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      initialBalance: initialBalance ?? this.initialBalance,
      isDefault: isDefault ?? this.isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
