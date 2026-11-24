import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:spese_app/main.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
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

  testWidgets('BankTracker renders 5 navigation tabs and toggles discreet mode', (tester) async {
    final provider = BankTrackerProvider(autoInit: false);
    await tester.runAsync(() async {
      await provider.reloadAll();
    });

    await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
    await tester.pumpAndSettle();

    expect(find.text('BankTracker'), findsWidgets);
    expect(find.text('Saldo Spendibile Reale'), findsOneWidget);

    // Check all 5 tabs exist
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Fisse'), findsOneWidget);
    expect(find.text('Movimenti'), findsOneWidget);
    expect(find.text('Salvadanai'), findsOneWidget);
    expect(find.text('Analisi'), findsOneWidget);

    // Toggle discreet mode
    expect(find.byIcon(Icons.visibility_outlined), findsWidgets);
    await tester.runAsync(() async {
      await provider.toggleDiscreetMode();
    });
    await tester.pumpAndSettle();
    expect(find.text('•••• €'), findsWidgets);

    // Switch to Salvadanai tab
    await tester.tap(find.text('Salvadanai'));
    await tester.pumpAndSettle();
    expect(find.text('Salvadanai & Risparmi'), findsOneWidget);

    // Switch to Analisi tab
    await tester.tap(find.text('Analisi'));
    await tester.pumpAndSettle();
    expect(find.text('Analisi & Trend'), findsOneWidget);
  });

  test('createFixedExpenseFromTransaction handles both recurring and finite installment modes cleanly', () async {
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    final provider = BankTrackerProvider(autoInit: false);
    await provider.reloadAll();
    await provider.setInitialBalance(2000.0);

    // 1. Add 3-rate installment plan (100€/mo x 3) with 1st installment ALREADY PAID this month
    await provider.createFixedExpenseFromTransaction(
      title: 'PayPal 3 Rate',
      amount: 100.0,
      categoryId: 'shopping',
      date: DateTime.now(),
      totalInstallments: 3,
      reserveAllRemaining: true,
      alreadyPaidThisMonth: true,
    );

    // Paid 100 -> bank balance = 1900; 2 remaining installments (200) reserved -> spendable = 1700
    expect(provider.currentMainBalance, 1900.0);
    expect(provider.liveRecurringReserve.pendingThisMonth, 0.0);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 200.0);
    expect(provider.spendableBalance, 1700.0);

    // 2. Toggle reserveAllRemaining OFF (like a long loan) -> spendable jumps to 1900
    await provider.toggleRecurringReserveAll(provider.recurringExpenses.first, false);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 0.0);
    expect(provider.spendableBalance, 1900.0);

    // 3. Turn reserveAllRemaining back ON and bump totalInstallments 3 -> 4 (3 remaining = 300€)
    await provider.toggleRecurringReserveAll(provider.recurringExpenses.first, true);
    await provider.updateRecurringInstallments(provider.recurringExpenses.first, 4);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 300.0);
    expect(provider.spendableBalance, 1600.0);

    // 4. Add infinite monthly recurring bill (500€) NOT paid yet this month
    await provider.createFixedExpenseFromTransaction(
      title: 'Affitto',
      amount: 500.0,
      categoryId: 'casa',
      date: DateTime.now(),
      totalInstallments: null,
      alreadyPaidThisMonth: false,
    );
    expect(provider.currentMainBalance, 1900.0);
    expect(provider.liveRecurringReserve.pendingThisMonth, 500.0);
    expect(provider.spendableBalance, 1100.0);
  });
}
