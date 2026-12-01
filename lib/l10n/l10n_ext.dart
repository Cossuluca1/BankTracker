import 'package:flutter/material.dart';
import 'generated/app_localizations.dart';
import 'generated/app_localizations_it.dart';

export 'generated/app_localizations.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsIt();
}

extension AppLocalizationsHelpers on AppLocalizations {
  String frequencyLabelFor(int intervalMonths) {
    return switch (intervalMonths) {
      2 => freqBimonthly,
      3 => freqQuarterly,
      6 => freqSemiannual,
      12 => freqAnnual,
      _ => freqMonthly,
    };
  }

  String frequencyUnitFor(int intervalMonths) {
    return switch (intervalMonths) {
      2 => unitBimonthly,
      3 => unitQuarterly,
      6 => unitSemiannual,
      12 => unitAnnual,
      _ => unitMonthly,
    };
  }

  String advanceDaysLabel(int days) {
    if (days <= 0) return advSameDay;
    if (days == 1) return advOneDay;
    return advDaysBefore(days);
  }
}
