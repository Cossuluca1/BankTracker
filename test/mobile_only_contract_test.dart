import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:spese_app/l10n/generated/app_localizations.dart';
import 'package:spese_app/main.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/screens/settings_screen.dart';
import 'package:spese_app/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('it_IT', null);
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  group('Seam 1: Mobile-only repository & OS permissions contract', () {
    test('desktop and web platform directories are removed', () {
      for (final dirName in ['linux', 'macos', 'windows', 'web']) {
        expect(
          Directory(dirName).existsSync(),
          isFalse,
          reason: '$dirName/ directory should be removed for mobile-only repo',
        );
      }
      expect(Directory('android').existsSync(), isTrue);
      expect(Directory('ios').existsSync(), isTrue);
    });

    test('Android release manifest declares zero network or cleartext permissions', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, isNot(contains('android.permission.INTERNET')));
      expect(
        manifest,
        isNot(contains('android.permission.ACCESS_NETWORK_STATE')),
      );
      expect(manifest, isNot(contains('usesCleartextTraffic')));
    });

    test('iOS Info.plist declares no Local Network or ATS cleartext keys', () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, isNot(contains('NSLocalNetworkUsageDescription')));
      expect(plist, isNot(contains('NSAllowsLocalNetworking')));
      expect(plist, isNot(contains('NSAppTransportSecurity')));
    });

    test('pubspec.yaml keeps sqflite_common_ffi out of runtime dependencies', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final depsStart = pubspec.indexOf('\ndependencies:');
      final devDepsStart = pubspec.indexOf('\ndev_dependencies:');
      expect(depsStart, isNonNegative);
      expect(devDepsStart, greaterThan(depsStart));

      final runtimeDepsSection = pubspec.substring(depsStart, devDepsStart);
      final devDepsSection = pubspec.substring(devDepsStart);

      expect(runtimeDepsSection, isNot(contains('sqflite_common_ffi')));
      expect(devDepsSection, contains('sqflite_common_ffi'));
    });
  });

  group('Seam 2: Mobile-only UI without Desktop or Wi-Fi LAN Sync', () {
    test('LAN sync service and screen files are removed', () {
      expect(File('lib/services/lan_sync_service.dart').existsSync(), isFalse);
      expect(File('lib/screens/wifi_sync_screen.dart').existsSync(), isFalse);
      expect(File('test/lan_sync_test.dart').existsSync(), isFalse);
    });

    testWidgets('Home AppBar omits Wi-Fi Sync action and keeps discreet + settings actions',
        (tester) async {
      final provider = BankTrackerProvider(autoInit: false);
      await tester.runAsync(() async {
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
      });

      await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.wifi_tethering_rounded), findsNothing);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      expect(
        find.byIcon(Icons.visibility_outlined),
        findsOneWidget,
      );
    });

    testWidgets('SettingsScreen omits Wi-Fi Sync and Desktop/Linux copy while preserving JSON backup',
        (tester) async {
      final provider = BankTrackerProvider(autoInit: false);
      await tester.runAsync(() async {
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
      });

      await tester.pumpWidget(
        ChangeNotifierProvider<BankTrackerProvider>.value(
          value: provider,
          child: const MaterialApp(
            locale: Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.wifi_tethering_rounded), findsNothing);
      expect(find.textContaining('Desktop'), findsNothing);
      expect(find.textContaining('Linux'), findsNothing);
      expect(find.text('Edizione Pubblica'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Esporta Backup Completo (JSON)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Esporta Backup Completo (JSON)'), findsOneWidget);
      expect(find.textContaining('Linux'), findsNothing);
      expect(find.byIcon(Icons.wifi_tethering_rounded), findsNothing);
    });
  });
}
