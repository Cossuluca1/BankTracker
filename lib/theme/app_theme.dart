import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/app_locale_config.dart';

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

class AppRadii {
  static const double badge = 8;
  static const double chip = 12;
  static const double input = 14;
  static const double card = 18;
  static const double dialog = 22;
  static const double hero = 24;
}

class AppColors {
  // Brand & accents
  static const emerald = Color(0xFF059669);
  static const emeraldLight = Color(0xFF10B981);
  static const midnight = Color(0xFF0F172A);
  static const midnightCard = Color(0xFF131B26);
  static const darkScaffold = Color(0xFF090E16);
  static const lightScaffold = Color(0xFFF4F6FA);

  // Subtle surface & border tokens
  static const lightBorder = Color(0xFFE2E8F0);
  static const darkBorder = Color(0xFF223042);
  static const lightSurfaceSubtle = Color(0xFFF1F5F9);
  static const darkSurfaceSubtle = Color(0xFF1B2534);

  // High-contrast text tokens for dark fintech Hero surfaces (>= 7:1 AA/AAA)
  static const heroTextPrimary = Color(0xFFFFFFFF);
  static const heroTextSecondary = Color(0xFFE2E8F0);
  static const heroTextMuted = Color(0xFFCBD5E1);
  static const heroPositive = Color(0xFF6EE7B7);
  static const heroNegative = Color(0xFFFCA5A5);
  static const heroInfo = Color(0xFF7DD3FC);

  // Semantic
  static const income = Color(0xFF10B981);
  static const expense = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF3B82F6);
  static const fixedAccent = Color(0xFF6366F1);
}

class AppTheme {
  /// Returns [normal] or [Duration.zero] when OS Reduce Motion is active.
  static Duration animDuration(
    BuildContext context, [
    Duration normal = const Duration(milliseconds: 220),
  ]) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
  }

  /// Subtle elevation shadow for Hero cards on light surfaces; none in dark mode.
  static List<BoxShadow> heroShadow(Brightness brightness) {
    if (brightness == Brightness.dark) return const [];
    return [
      BoxShadow(
        color: AppColors.midnight.withValues(alpha: 0.16),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ];
  }

  static TextTheme _buildTextTheme(TextTheme base, Color onSurface, Color muted) {
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -0.9,
        color: onSurface,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: onSurface,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: onSurface,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.4,
        color: onSurface,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.35,
        color: muted,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.light,
      primary: AppColors.emerald,
      secondary: AppColors.midnight,
      surface: Colors.white,
    );
    final baseText = ThemeData(brightness: Brightness.light, useMaterial3: true).textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightScaffold,
      textTheme: _buildTextTheme(
        baseText,
        AppColors.midnight,
        const Color(0xFF475569),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.emerald,
        selectionColor: AppColors.emerald.withValues(alpha: 0.22),
        selectionHandleColor: AppColors.emerald,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.midnight,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.dialog),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.chip),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          side: const BorderSide(color: AppColors.lightBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.chip),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        side: const BorderSide(color: AppColors.lightBorder),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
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
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emerald : const Color(0xFF475569),
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.emerald.withValues(alpha: 0.14),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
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
    final baseText = ThemeData(brightness: Brightness.dark, useMaterial3: true).textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkScaffold,
      textTheme: _buildTextTheme(
        baseText,
        const Color(0xFFF1F5F9),
        const Color(0xFF94A3B8),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.emeraldLight,
        selectionColor: AppColors.emeraldLight.withValues(alpha: 0.25),
        selectionHandleColor: AppColors.emeraldLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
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
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.midnightCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.dialog),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.midnightCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.emeraldLight,
        foregroundColor: AppColors.midnight,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.chip),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          side: const BorderSide(color: AppColors.darkBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.chip),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        side: const BorderSide(color: AppColors.darkBorder),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0E1520),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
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
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emeraldLight : const Color(0xFF94A3B8),
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.midnightCard,
        indicatorColor: AppColors.emeraldLight.withValues(alpha: 0.16),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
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

  static IconData get currencyIcon => switch (_currency) {
        AppCurrency.eur => Icons.euro_rounded,
        AppCurrency.usd => Icons.attach_money_rounded,
        AppCurrency.gbp => Icons.currency_pound_rounded,
        AppCurrency.chf => Icons.payments_outlined,
      };

  static String currencyLabel(String base) => '$base (${_currency.symbol})';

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
