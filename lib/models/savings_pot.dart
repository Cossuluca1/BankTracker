import 'package:flutter/material.dart';
import 'icon_catalog.dart';

/// Separate savings pot/account (e.g., conto deposito, libretto, vacanze).
/// Depositing into a SavingsPot deducts from the Main Account balance and adds here.
class SavingsPot {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final double balance;
  final double? targetAmount;
  final String? notes;
  final DateTime createdAt;

  SavingsPot({
    required this.id,
    required this.name,
    this.iconKey = 'savings',
    this.colorValue = 0xFF059669,
    this.balance = 0.0,
    this.targetAmount,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  IconData get icon => IconCatalog.getIcon(iconKey);
  Color get color => Color(colorValue);

  double? get progress {
    if (targetAmount == null || targetAmount! <= 0) return null;
    return (balance / targetAmount!).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconKey': iconKey,
      'colorValue': colorValue,
      'balance': balance,
      'targetAmount': targetAmount,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SavingsPot.fromMap(Map<String, dynamic> map) {
    return SavingsPot(
      id: map['id'] as String,
      name: map['name'] as String,
      iconKey: map['iconKey'] as String? ?? 'savings',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF059669,
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      targetAmount: (map['targetAmount'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }

  SavingsPot copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    double? balance,
    double? targetAmount,
    bool clearTarget = false,
    String? notes,
    DateTime? createdAt,
  }) {
    return SavingsPot(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      balance: balance ?? this.balance,
      targetAmount: clearTarget ? null : (targetAmount ?? this.targetAmount),
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
