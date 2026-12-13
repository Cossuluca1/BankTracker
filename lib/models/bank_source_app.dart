/// Catalog of known Italian & European banking / card / wallet Android apps.
class BankSourceApp {
  final String packageName;
  final String displayName;
  final String group;

  const BankSourceApp({
    required this.packageName,
    required this.displayName,
    this.group = 'Banca',
  });

  static const List<BankSourceApp> knownApps = [
    // Major Italian banks
    BankSourceApp(packageName: 'it.gruppobper.ams.android.bper', displayName: 'BPER Banca', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.bper.smartbanking', displayName: 'BPER Banca', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.bper.bpercard', displayName: 'BPER Card', group: 'Banca IT'),
    BankSourceApp(packageName: 'com.latuabancaperandroid', displayName: 'Intesa Sanpaolo', group: 'Banca IT'),
    BankSourceApp(packageName: 'com.isybank.app', displayName: 'Isybank', group: 'Banca IT'),
    BankSourceApp(packageName: 'com.unicredit', displayName: 'UniCredit', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.buddybank.app', displayName: 'Buddybank', group: 'Banca IT'),
    BankSourceApp(packageName: 'com.fineco.it', displayName: 'Fineco', group: 'Banca IT'),
    BankSourceApp(packageName: 'com.posteitaliane.spim', displayName: 'Poste Italiane (PostePay)', group: 'Banca IT'),
    BankSourceApp(packageName: 'posteitaliane.posteapp.apppostepay', displayName: 'PostePay (legacy)', group: 'Banca IT'),
    BankSourceApp(packageName: 'posteitaliane.posteapp.appbpol', displayName: 'BancoPosta (legacy)', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.poste.postepay', displayName: 'Poste Italiane (legacy)', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.bancamediolanum.android', displayName: 'Banca Mediolanum', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.gruppobpm.youapp', displayName: 'Banco BPM YouApp', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.credem.mobile', displayName: 'Credem', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.mps.app', displayName: 'Monte dei Paschi (MPS)', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.widiba.app', displayName: 'Widiba', group: 'Banca IT'),
    BankSourceApp(packageName: 'com.ing.mobile', displayName: 'ING Italia', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.illimity.mobile', displayName: 'Illimity', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.sella.bancasella', displayName: 'Banca Sella', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.bnl.apps.banking', displayName: 'BNL', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.creditagricole.app', displayName: 'Crédit Agricole Italia', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.findomestic.mobile', displayName: 'Findomestic', group: 'Banca IT'),
    BankSourceApp(packageName: 'it.chebanca.mobile', displayName: 'Mediobanca Premier', group: 'Banca IT'),
    // Digital banks & EU fintech
    BankSourceApp(packageName: 'com.revolut.revolut', displayName: 'Revolut', group: 'Fintech'),
    BankSourceApp(packageName: 'de.number26.android', displayName: 'N26', group: 'Fintech'),
    BankSourceApp(packageName: 'com.bbva.bbvacontigo', displayName: 'BBVA', group: 'Fintech'),
    BankSourceApp(packageName: 'it.hype.app', displayName: 'HYPE', group: 'Fintech'),
    BankSourceApp(packageName: 'com.traderepublic.app', displayName: 'Trade Republic', group: 'Fintech'),
    BankSourceApp(packageName: 'com.transferwise.android', displayName: 'Wise', group: 'Fintech'),
    BankSourceApp(packageName: 'com.imaginecurve.curve.prd', displayName: 'Curve', group: 'Fintech'),
    BankSourceApp(packageName: 'com.bunq.android', displayName: 'bunq', group: 'Fintech'),
    // Wallets & Cards
    BankSourceApp(packageName: 'com.google.android.apps.walletnfcrel', displayName: 'Google Wallet', group: 'Wallet & Carte'),
    BankSourceApp(packageName: 'com.samsung.android.spay', displayName: 'Samsung Wallet', group: 'Wallet & Carte'),
    BankSourceApp(packageName: 'com.satispay.customer', displayName: 'Satispay', group: 'Wallet & Carte'),
    BankSourceApp(packageName: 'com.paypal.android.p2pmobile', displayName: 'PayPal', group: 'Wallet & Carte'),
    BankSourceApp(packageName: 'com.scalapay.scalapay_customer_app', displayName: 'Scalapay', group: 'Wallet & Carte'),
    BankSourceApp(packageName: 'it.icbpi.mobile', displayName: 'Nexi Pay', group: 'Wallet & Carte'),
    BankSourceApp(packageName: 'com.americanexpress.android.acctsvcs.it', displayName: 'American Express', group: 'Wallet & Carte'),
    BankSourceApp(packageName: 'com.sumup.pay', displayName: 'SumUp Pay', group: 'Wallet & Carte'),
  ];

  static Set<String> get defaultMonitoredPackages =>
      knownApps.map((e) => e.packageName).toSet();

  static String resolveAppName(String packageName, [String? fallbackName]) {
    for (final app in knownApps) {
      if (app.packageName == packageName) return app.displayName;
    }
    if (fallbackName != null && fallbackName.trim().isNotEmpty) {
      return fallbackName.trim();
    }
    final parts = packageName.split('.');
    return parts.isNotEmpty ? parts.last : packageName;
  }
}

class InstalledAppInfo {
  final String packageName;
  final String appName;

  const InstalledAppInfo({
    required this.packageName,
    required this.appName,
  });

  factory InstalledAppInfo.fromMap(Map<dynamic, dynamic> map) {
    return InstalledAppInfo(
      packageName: map['packageName']?.toString() ?? '',
      appName: map['appName']?.toString() ?? '',
    );
  }
}
