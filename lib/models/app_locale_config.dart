import 'package:flutter/material.dart';

enum AppCurrency {
  eur('EUR', '€', 'Euro'),
  usd('USD', r'$', 'US Dollar'),
  gbp('GBP', '£', 'British Pound'),
  chf('CHF', 'CHF', 'Swiss Franc');

  final String code;
  final String symbol;
  final String displayName;

  const AppCurrency(this.code, this.symbol, this.displayName);

  static AppCurrency fromCode(String? code) {
    final normalized = code?.trim().toUpperCase();
    for (final c in values) {
      if (c.code == normalized) return c;
    }
    return AppCurrency.eur;
  }
}

class AppLocaleConfig {
  static const String systemCode = 'system';
  static const List<String> supportedLanguageCodes = ['it', 'en', 'es', 'fr', 'de'];
  static const List<Locale> supportedLocales = [
    Locale('it'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
  ];

  static String normalizePreference(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty || normalized == systemCode) {
      return systemCode;
    }
    if (supportedLanguageCodes.contains(normalized)) {
      return normalized;
    }
    return systemCode;
  }

  /// Resolves the active [Locale] given a stored preference ('system' or 'it'/'en'/'es'/'fr'/'de')
  /// and the device's platform locale. Unsupported locales fall back to Italian ('it').
  static Locale resolveEffectiveLocale(
    String? preference,
    Locale? platformLocale,
  ) {
    final normalized = normalizePreference(preference);
    if (normalized != systemCode) {
      return Locale(normalized);
    }
    final platformCode = platformLocale?.languageCode.toLowerCase();
    if (platformCode != null && supportedLanguageCodes.contains(platformCode)) {
      return Locale(platformCode);
    }
    return const Locale('it');
  }

  static String intlLocaleFor(String languageCode) {
    return switch (languageCode.toLowerCase()) {
      'en' => 'en_US',
      'es' => 'es_ES',
      'fr' => 'fr_FR',
      'de' => 'de_DE',
      _ => 'it_IT',
    };
  }

  static String nativeLanguageName(String code) {
    return switch (code.toLowerCase()) {
      'en' => 'English',
      'es' => 'Español',
      'fr' => 'Français',
      'de' => 'Deutsch',
      _ => 'Italiano',
    };
  }
}
