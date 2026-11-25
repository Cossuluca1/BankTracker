import 'package:flutter/material.dart';
import 'icon_catalog.dart';

class CategoryItem {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final bool isIncome;
  final bool isSystem;
  final int sortOrder;
  /// Optional monthly variable-expense budget cap in €. Null = no budget.
  final double? monthlyBudget;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    this.isIncome = false,
    this.isSystem = false,
    this.sortOrder = 0,
    this.monthlyBudget,
  });

  IconData get icon => IconCatalog.getIcon(iconKey);
  Color get color => Color(colorValue);
  bool get hasMonthlyBudget => monthlyBudget != null && monthlyBudget! > 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconKey': iconKey,
      'colorValue': colorValue,
      'isIncome': isIncome ? 1 : 0,
      'isSystem': isSystem ? 1 : 0,
      'sortOrder': sortOrder,
      'monthlyBudget': monthlyBudget,
    };
  }

  factory CategoryItem.fromMap(Map<String, dynamic> map) {
    final parsedBudget = (map['monthlyBudget'] as num?)?.toDouble();
    return CategoryItem(
      id: map['id'] as String,
      name: map['name'] as String,
      iconKey: map['iconKey'] as String? ?? 'category',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF475569,
      isIncome: (map['isIncome'] as int? ?? 0) == 1,
      isSystem: (map['isSystem'] as int? ?? 0) == 1,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      monthlyBudget:
          (parsedBudget != null && parsedBudget > 0) ? parsedBudget : null,
    );
  }

  CategoryItem copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    bool? isIncome,
    bool? isSystem,
    int? sortOrder,
    double? monthlyBudget,
    bool clearBudget = false,
  }) {
    final nextBudget =
        clearBudget ? null : (monthlyBudget ?? this.monthlyBudget);
    return CategoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isIncome: isIncome ?? this.isIncome,
      isSystem: isSystem ?? this.isSystem,
      sortOrder: sortOrder ?? this.sortOrder,
      monthlyBudget:
          (nextBudget != null && nextBudget > 0) ? nextBudget : null,
    );
  }

  static const CategoryItem fallback = CategoryItem(
    id: 'altro',
    name: 'Altro',
    iconKey: 'category',
    colorValue: 0xFF475569,
    isSystem: true,
    sortOrder: 99,
  );

  static const List<CategoryItem> defaultCategories = [
    CategoryItem(
      id: 'casa',
      name: 'Casa & Affitto',
      iconKey: 'home',
      colorValue: 0xFF4F46E5,
      isSystem: false,
      sortOrder: 1,
    ),
    CategoryItem(
      id: 'utenze',
      name: 'Utenze & Bollette',
      iconKey: 'bolt',
      colorValue: 0xFFD97706,
      isSystem: false,
      sortOrder: 2,
    ),
    CategoryItem(
      id: 'spesa',
      name: 'Spesa & Alimentari',
      iconKey: 'shopping_cart',
      colorValue: 0xFF059669,
      isSystem: false,
      sortOrder: 3,
    ),
    CategoryItem(
      id: 'ristoranti',
      name: 'Ristoranti & Bar',
      iconKey: 'restaurant',
      colorValue: 0xFFEA580C,
      isSystem: false,
      sortOrder: 4,
    ),
    CategoryItem(
      id: 'trasporti',
      name: 'Trasporti & Auto',
      iconKey: 'directions_car',
      colorValue: 0xFF0D9488,
      isSystem: false,
      sortOrder: 5,
    ),
    CategoryItem(
      id: 'abbonamenti',
      name: 'Abbonamenti & Tech',
      iconKey: 'subscriptions',
      colorValue: 0xFFDB2777,
      isSystem: false,
      sortOrder: 6,
    ),
    CategoryItem(
      id: 'salute',
      name: 'Salute & Sport',
      iconKey: 'fitness_center',
      colorValue: 0xFF7C3AED,
      isSystem: false,
      sortOrder: 7,
    ),
    CategoryItem(
      id: 'shopping',
      name: 'Shopping',
      iconKey: 'shopping_bag',
      colorValue: 0xFF0284C7,
      isSystem: false,
      sortOrder: 8,
    ),
    CategoryItem(
      id: 'stipendio',
      name: 'Stipendio & Entrate',
      iconKey: 'wallet',
      colorValue: 0xFF16A34A,
      isIncome: true,
      isSystem: false,
      sortOrder: 9,
    ),
    CategoryItem(
      id: 'rimborsi',
      name: 'Rimborsi & Bonus',
      iconKey: 'trending_up',
      colorValue: 0xFF059669,
      isIncome: true,
      isSystem: false,
      sortOrder: 10,
    ),
    CategoryItem(
      id: 'risparmi',
      name: 'Trasferimento Salvadanaio',
      iconKey: 'savings',
      colorValue: 0xFF0284C7,
      isSystem: true,
      sortOrder: 98,
    ),
    fallback,
  ];
}
