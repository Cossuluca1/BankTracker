import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/app_locale_config.dart';

class AppColors {
  // Brand & accents
  static const emerald = Color(0xFF059669);
  static const emeraldLight = Color(0xFF10B981);
  static const midnight = Color(0xFF0F172A);
  static const midnightCard = Color(0xFF131A22);
  static const darkScaffold = Color(0xFF0A0E14);
  static const lightScaffold = Color(0xFFF5F7FA);

  // Semantic
  static const income = Color(0xFF10B981);
  static const expense = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF3B82F6);
  static const fixedAccent = Color(0xFF6366F1);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.light,
      primary: AppColors.emerald,
      secondary: const Color(0xFF0F172A),
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightScaffold,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.emerald.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emerald : const Color(0xFF64748B),
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE2E8F0),
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emeraldLight,
      brightness: Brightness.dark,
      primary: AppColors.emeraldLight,
      secondary: const Color(0xFF38BDF8),
      surface: AppColors.midnightCard,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkScaffold,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Color(0xFFF1F5F9),
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.midnightCard,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF1F2937), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F151D),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1F2937)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.emeraldLight, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.midnightCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.emeraldLight.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emeraldLight : const Color(0xFF94A3B8),
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF1F2937),
        thickness: 1,
        space: 1,
      ),
    );
  }
}

class MoneyFormatter {
  static String _localeTag = 'it_IT';
  static AppCurrency _currency = AppCurrency.eur;
  static NumberFormat _full = NumberFormat.currency(locale: 'it_IT', symbol: '€');
  static NumberFormat _compact = NumberFormat.compactCurrency(
    locale: 'it_IT',
    symbol: '€',
  );

  static String get currentLocaleTag => _localeTag;
  static AppCurrency get currentCurrency => _currency;
  static String get currencySymbol => _currency.symbol;

  static void configure({
    required String localeTag,
    required AppCurrency currency,
  }) {
    _localeTag = localeTag;
    _currency = currency;
    _full = NumberFormat.currency(locale: localeTag, symbol: currency.symbol);
    _compact = NumberFormat.compactCurrency(
      locale: localeTag,
      symbol: currency.symbol,
    );
  }

  static String format(
    double value, {
    bool discreet = false,
    bool showPlus = false,
    String? localeTag,
    AppCurrency? currency,
  }) {
    final effectiveCurrency = currency ?? _currency;
    if (discreet) return '•••• ${effectiveCurrency.symbol}';
    final prefix = (showPlus && value > 0) ? '+' : '';
    final formatter = (localeTag != null || currency != null)
        ? NumberFormat.currency(
            locale: localeTag ?? _localeTag,
            symbol: effectiveCurrency.symbol,
          )
        : _full;
    return '$prefix${formatter.format(value)}';
  }

  static String compact(
    double value, {
    bool discreet = false,
    String? localeTag,
    AppCurrency? currency,
  }) {
    if (discreet) return '••';
    final effectiveCurrency = currency ?? _currency;
    final formatter = (localeTag != null || currency != null)
        ? NumberFormat.compactCurrency(
            locale: localeTag ?? _localeTag,
            symbol: effectiveCurrency.symbol,
          )
        : _compact;
    return formatter.format(value);
  }

  static TextStyle tabular(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
