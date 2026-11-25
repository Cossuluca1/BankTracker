import 'package:flutter_test/flutter_test.dart';
import 'package:spese_app/models/account_item.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/services/database_helper.dart';
import 'package:spese_app/services/lan_sync_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('LanSyncService rejects wrong PIN and bidirectionally merges over loopback HTTP', () async {
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    final db = DatabaseHelper.instance;

    // Host has transaction A + recurring R1
    await db.insertTransaction(TransactionItem(
      id: 'tx_host',
      title: 'Spesa Host',
      amount: 42.0,
      type: TransactionType.expense,
      categoryId: 'spesa',
      date: DateTime(2026, 11, 5),
    ));
    await db.upsertRecurringExpense(RecurringExpense(
      id: 'rec_host',
      title: 'Affitto',
      amount: 600.0,
      categoryId: 'casa',
      dayOfMonth: 5,
      totalInstallments: 3,
    ));

    final hostSync = LanSyncService();
    final clientSync = LanSyncService();

    final hostInfo = await hostSync.startHosting(
      getLocalSnapshot: db.exportSyncSnapshot,
      mergeIncomingSnapshot: db.mergeSyncSnapshot,
      portOverride: 0,
    );

    // Build a synthetic client snapshot containing transaction B (new) + duplicate of tx_host
    final clientSnapshot = <String, dynamic>{
      'app': 'BankTracker',
      'schemaVersion': 1,
      'deviceName': 'Test Android',
      'lastModifiedAt': DateTime.now().add(const Duration(minutes: 1)).toIso8601String(),
      'app_settings': [
        {'key': 'account_name', 'value': 'Conto Principale'},
        {'key': 'initial_balance', 'value': '1500.0'},
      ],
      'accounts': [
        AccountItem(
          id: 'acc_client',
          name: 'Revolut Client',
          initialBalance: 300.0,
        ).toMap(),
      ],
      'categories': <Map<String, dynamic>>[],
      'savings_pots': <Map<String, dynamic>>[],
      'recurring_expenses': <Map<String, dynamic>>[],
      'merchant_rules': <Map<String, dynamic>>[],
      'transactions': [
        TransactionItem(
          id: 'tx_client',
          title: 'Benzina Client',
          amount: 55.0,
          type: TransactionType.expense,
          categoryId: 'trasporti',
          date: DateTime(2026, 11, 6),
        ).toMap(),
      ],
    };

    // 1. Wrong PIN must be rejected
    final wrongPinRes = await clientSync.syncWithHost(
      host: '127.0.0.1',
      port: hostInfo.port,
      pin: hostInfo.pin == '000000' ? '111111' : '000000',
      getLocalSnapshot: () async => clientSnapshot,
      mergeIncomingSnapshot: (_) async => const SyncResult(success: true, message: 'ok'),
    );
    expect(wrongPinRes.success, isFalse);
    expect(wrongPinRes.message, contains('PIN errato'));

    // 2. Correct PIN succeeds and merges both ways!
    Map<String, dynamic>? receivedMergedOnClient;
    final okRes = await clientSync.syncWithHost(
      host: '127.0.0.1',
      port: hostInfo.port,
      pin: hostInfo.pin,
      getLocalSnapshot: () async => clientSnapshot,
      mergeIncomingSnapshot: (incoming) async {
        receivedMergedOnClient = incoming;
        return const SyncResult(success: true, message: 'ok', mergedTransactions: 2);
      },
    );
    expect(okRes.success, isTrue);

    // Host DB now has BOTH tx_host AND tx_client, plus synced acc_client
    final hostTxs = await db.getAllTransactions();
    expect(hostTxs.map((t) => t.id).toSet(), {'tx_host', 'tx_client'});
    final hostAccounts = await db.getAccounts();
    expect(hostAccounts.any((a) => a.id == 'acc_client'), isTrue);

    // Client received merged snapshot containing BOTH tx_host AND tx_client AND rec_host AND accounts
    expect(receivedMergedOnClient, isNotNull);
    final clientReceivedTxIds = (receivedMergedOnClient!['transactions'] as List)
        .map((m) => (m as Map)['id'])
        .toSet();
    expect(clientReceivedTxIds, {'tx_host', 'tx_client'});
    expect((receivedMergedOnClient!['recurring_expenses'] as List).length, 1);
    final clientReceivedAccIds = (receivedMergedOnClient!['accounts'] as List)
        .map((m) => (m as Map)['id'])
        .toSet();
    expect(clientReceivedAccIds.contains('acc_client'), isTrue);

    // 3. Test deletion tombstone propagation
    await db.deleteTransaction('tx_client');
    final afterDeleteHost = await db.getAllTransactions();
    expect(afterDeleteHost.map((t) => t.id).toSet(), {'tx_host'});

    // If client re-sends old snapshot containing tx_client, host tombstone blocks resurrection!
    await db.mergeSyncSnapshot(clientSnapshot);
    final afterResyncHost = await db.getAllTransactions();
    expect(afterResyncHost.map((t) => t.id).toSet(), {'tx_host'});

    await hostSync.dispose();
    await clientSync.dispose();
    await db.close();
  });
}
