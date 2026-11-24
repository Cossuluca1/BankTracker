import 'package:flutter/material.dart';

/// Tree-shake-safe icon catalog for custom categories and savings pots.
class IconCatalog {
  static const Map<String, IconData> icons = {
    'home': Icons.home_rounded,
    'bolt': Icons.bolt_rounded,
    'shopping_cart': Icons.shopping_cart_rounded,
    'restaurant': Icons.restaurant_rounded,
    'local_cafe': Icons.local_cafe_rounded,
    'directions_car': Icons.directions_car_rounded,
    'local_gas_station': Icons.local_gas_station_rounded,
    'train': Icons.train_rounded,
    'subscriptions': Icons.subscriptions_rounded,
    'devices': Icons.devices_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'medical': Icons.medical_services_rounded,
    'shopping_bag': Icons.shopping_bag_rounded,
    'checkroom': Icons.checkroom_rounded,
    'flight': Icons.flight_takeoff_rounded,
    'pets': Icons.pets_rounded,
    'school': Icons.school_rounded,
    'movie': Icons.movie_rounded,
    'music_note': Icons.music_note_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'savings': Icons.savings_rounded,
    'account_balance': Icons.account_balance_rounded,
    'wallet': Icons.account_balance_wallet_rounded,
    'work': Icons.work_rounded,
    'trending_up': Icons.trending_up_rounded,
    'shield': Icons.shield_rounded,
    'beach_access': Icons.beach_access_rounded,
    'build': Icons.build_rounded,
    'child_care': Icons.child_care_rounded,
    'category': Icons.category_rounded,
  };

  static const List<int> palette = [
    0xFF059669, // Emerald
    0xFF0284C7, // Ocean Blue
    0xFF4F46E5, // Indigo
    0xFF7C3AED, // Violet
    0xFFDB2777, // Rose
    0xFFDC2626, // Red
    0xFFEA580C, // Orange
    0xFFD97706, // Amber
    0xFF0D9488, // Teal
    0xFF475569, // Slate
    0xFF16A34A, // Green
    0xFF9333EA, // Purple
  ];

  static IconData getIcon(String key) {
    return icons[key] ?? Icons.category_rounded;
  }
}
