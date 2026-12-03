import 'package:flutter/material.dart';
import '../models/account_item.dart';
import '../models/category_item.dart';
import 'generated/app_localizations.dart';
import 'generated/app_localizations_it.dart';

export 'generated/app_localizations.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsIt();
}

extension AppLocalizationsHelpers on AppLocalizations {
  static final Map<String, String> _defaultCategoryCanonicalNames = {
    for (final c in CategoryItem.defaultCategories) c.id: c.name,
  };

  /// Returns the localized display name for built-in default categories when
  /// the user has not renamed them; otherwise returns the stored custom name.
  String localizedCategoryName(CategoryItem category) {
    final canonical = _defaultCategoryCanonicalNames[category.id];
    if (canonical == null || category.name != canonical) {
      return category.name;
    }
    return switch (category.id) {
      'casa' => catHomeRent,
      'utenze' => catUtilitiesBills,
      'spesa' => catGroceriesFood,
      'ristoranti' => catDiningBars,
      'trasporti' => catTransportCar,
      'abbonamenti' => catSubscriptionsTech,
      'salute' => catHealthSport,
      'shopping' => catShopping,
      'stipendio' => catSalaryIncome,
      'rimborsi' => catRefundsBonus,
      'risparmi' => catSavingsTransfer,
      'altro' => catOther,
      _ => category.name,
    };
  }

  /// Returns the localized display name for the default main account when the
  /// user has not renamed it; otherwise returns the stored custom account name.
  String localizedAccountName(AccountItem account) {
    if (account.id == AccountItem.defaultAccountId &&
        account.name == 'Conto Principale') {
      return defaultMainAccountName;
    }
    return account.name;
  }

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
