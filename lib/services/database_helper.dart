import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/account_item.dart';
import '../models/category_item.dart';
import '../models/merchant_rule.dart';
import '../models/pending_notification_item.dart';
import '../models/recurring_expense.dart';
import '../models/savings_pot.dart';
import '../models/transaction_item.dart';
import 'lan_sync_service.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static String? _overrideDbPath;

  DatabaseHelper._init();

  /// Used in tests to isolate the SQLite database (e.g., inMemoryDatabasePath).
  static Future<void> setTestDatabasePath(String? path) async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    _overrideDbPath = path;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('banktracker.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final String fullPath;
    if (_overrideDbPath != null) {
      fullPath = _overrideDbPath!;
    } else {
      final dbPath = await getDatabasesPath();
      fullPath = join(dbPath, fileName);
    }

    return await openDatabase(
      fullPath,
      version: 6,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await _ensureLatestColumns(db);
        }
        if (oldVersion < 4) {
          // One-time migration: disable auto-insert on existing recurring expenses
          // so Conto Principale only reflects confirmed/charged card movements.
          await db.execute('UPDATE recurring_expenses SET autoInsert = 0');
        }
        if (oldVersion < 5) {
          await _ensureLatestColumns(db);
          await _ensureDefaultAccountSeeded(db);
        }
        if (oldVersion < 6) {
          await _ensureLatestColumns(db);
        }
      },
      onOpen: (db) async {
        await _ensureLatestColumns(db);
        await _ensureDefaultAccountSeeded(db);
      },
    );
  }

  Future<void> _ensureLatestColumns(Database db) async {
    Future<void> safeAlter(String sql) async {
      try {
        await db.execute(sql);
      } catch (_) {}
    }

    await safeAlter('''
      CREATE TABLE IF NOT EXISTS accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        iconKey TEXT NOT NULL DEFAULT 'account_balance',
        colorValue INTEGER NOT NULL DEFAULT 4278556265,
        initialBalance REAL NOT NULL DEFAULT 0.0,
        isDefault INTEGER NOT NULL DEFAULT 0,
        sortOrder INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');
    await safeAlter('ALTER TABLE categories ADD COLUMN monthlyBudget REAL');
    await safeAlter('ALTER TABLE recurring_expenses ADD COLUMN intervalMonths INTEGER NOT NULL DEFAULT 1');
    await safeAlter('ALTER TABLE recurring_expenses ADD COLUMN anchorYear INTEGER');
    await safeAlter('ALTER TABLE recurring_expenses ADD COLUMN anchorMonth INTEGER');
    await safeAlter('ALTER TABLE recurring_expenses ADD COLUMN totalInstallments INTEGER');
    await safeAlter('ALTER TABLE recurring_expenses ADD COLUMN initialPaidInstallments INTEGER NOT NULL DEFAULT 0');
    await safeAlter('ALTER TABLE recurring_expenses ADD COLUMN reserveAllRemaining INTEGER NOT NULL DEFAULT 1');
    await safeAlter("ALTER TABLE recurring_expenses ADD COLUMN accountId TEXT NOT NULL DEFAULT 'main'");
    await safeAlter('ALTER TABLE transactions ADD COLUMN remindDaysBefore INTEGER');
    await safeAlter("ALTER TABLE transactions ADD COLUMN accountId TEXT NOT NULL DEFAULT 'main'");
    await safeAlter('ALTER TABLE transactions ADD COLUMN targetAccountId TEXT');
  }

  Future<void> _ensureDefaultAccountSeeded(Database db) async {
    try {
      final countRes = await db.rawQuery('SELECT COUNT(*) as c FROM accounts');
      final count = (countRes.first['c'] as num?)?.toInt() ?? 0;
      if (count > 0) return;

      final settingsRows = await db.query(
        'app_settings',
        where: 'key IN (?, ?)',
        whereArgs: ['account_name', 'initial_balance'],
      );
      String name = 'Conto Principale';
      double initialBal = 0.0;
      for (final row in settingsRows) {
        if (row['key'] == 'account_name' && (row['value'] as String).trim().isNotEmpty) {
          name = (row['value'] as String).trim();
        } else if (row['key'] == 'initial_balance') {
          initialBal = double.tryParse(row['value'] as String) ?? 0.0;
        }
      }

      await db.insert(
        'accounts',
        AccountItem(
          id: AccountItem.defaultAccountId,
          name: name,
          iconKey: 'account_balance',
          colorValue: 0xFF059669,
          initialBalance: initialBal,
          isDefault: true,
          sortOrder: 0,
        ).toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } catch (_) {}
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        iconKey TEXT NOT NULL DEFAULT 'account_balance',
        colorValue INTEGER NOT NULL DEFAULT 4278556265,
        initialBalance REAL NOT NULL DEFAULT 0.0,
        isDefault INTEGER NOT NULL DEFAULT 0,
        sortOrder INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        iconKey TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        isIncome INTEGER NOT NULL DEFAULT 0,
        isSystem INTEGER NOT NULL DEFAULT 0,
        sortOrder INTEGER NOT NULL DEFAULT 0,
        monthlyBudget REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_pots (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        iconKey TEXT NOT NULL DEFAULT 'savings',
        colorValue INTEGER NOT NULL DEFAULT 4278556265,
        balance REAL NOT NULL DEFAULT 0.0,
        targetAmount REAL,
        notes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_expenses (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        merchantPattern TEXT,
        amount REAL NOT NULL,
        categoryId TEXT NOT NULL,
        accountId TEXT NOT NULL DEFAULT 'main',
        dayOfMonth INTEGER NOT NULL,
        intervalMonths INTEGER NOT NULL DEFAULT 1,
        anchorYear INTEGER,
        anchorMonth INTEGER,
        multiplier INTEGER NOT NULL DEFAULT 1,
        totalInstallments INTEGER,
        initialPaidInstallments INTEGER NOT NULL DEFAULT 0,
        reserveAllRemaining INTEGER NOT NULL DEFAULT 1,
        autoInsert INTEGER NOT NULL DEFAULT 0,
        enableNotification INTEGER NOT NULL DEFAULT 1,
        notifyDaysBefore INTEGER NOT NULL DEFAULT 1,
        isActive INTEGER NOT NULL DEFAULT 1,
        notes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        merchantKey TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL DEFAULT 'expense',
        categoryId TEXT NOT NULL,
        date TEXT NOT NULL,
        accountId TEXT NOT NULL DEFAULT 'main',
        targetAccountId TEXT,
        recurringExpenseId TEXT,
        savingsPotId TEXT,
        isFixed INTEGER NOT NULL DEFAULT 0,
        source TEXT NOT NULL DEFAULT 'manual',
        sourceApp TEXT,
        notes TEXT,
        externalHash TEXT,
        remindDaysBefore INTEGER
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_tx_date ON transactions(date)',
    );
    await db.execute(
      'CREATE INDEX idx_tx_recurring ON transactions(recurringExpenseId, date)',
    );
    await db.execute(
      'CREATE INDEX idx_tx_hash ON transactions(externalHash)',
    );

    await db.execute('''
      CREATE TABLE pending_notifications (
        id TEXT PRIMARY KEY,
        packageName TEXT NOT NULL,
        appName TEXT NOT NULL,
        rawTitle TEXT NOT NULL,
        rawBody TEXT NOT NULL,
        parsedAmount REAL NOT NULL,
        parsedMerchant TEXT NOT NULL,
        suggestedCategoryId TEXT NOT NULL,
        isExpense INTEGER NOT NULL DEFAULT 1,
        matchedRecurringId TEXT,
        receivedAt TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');

    await db.execute('''
      CREATE TABLE merchant_rules (
        id TEXT PRIMARY KEY,
        merchantPattern TEXT NOT NULL UNIQUE,
        displayName TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        isExpense INTEGER NOT NULL DEFAULT 1,
        autoSave INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL
      )
    ''');

    await _seedDefaults(db);
  }

  Future<void> _seedDefaults(Database db) async {
    final batch = db.batch();
    for (final cat in CategoryItem.defaultCategories) {
      batch.insert(
        'categories',
        cat.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    batch.insert(
      'app_settings',
      {'key': 'account_name', 'value': 'Conto Principale'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    batch.insert(
      'app_settings',
      {'key': 'initial_balance', 'value': '0.0'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    batch.insert(
      'app_settings',
      {'key': 'theme_mode', 'value': 'system'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    batch.insert(
      'app_settings',
      {'key': 'discreet_mode', 'value': 'false'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await batch.commit(noResult: true);
    await _ensureDefaultAccountSeeded(db);
  }

  // --- ACCOUNTS ---

  Future<List<AccountItem>> getAccounts() async {
    final db = await database;
    var maps = await db.query(
      'accounts',
      orderBy: 'isDefault DESC, sortOrder ASC, createdAt ASC',
    );
    if (maps.isEmpty) {
      await _ensureDefaultAccountSeeded(db);
      maps = await db.query(
        'accounts',
        orderBy: 'isDefault DESC, sortOrder ASC, createdAt ASC',
      );
    }
    return maps.map(AccountItem.fromMap).toList();
  }

  Future<void> upsertAccount(AccountItem account) async {
    final db = await database;
    await db.transaction((txn) async {
      if (account.isDefault) {
        await txn.update('accounts', {'isDefault': 0});
      }
      await txn.insert(
        'accounts',
        account.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      if (account.isDefault) {
        await txn.insert(
          'app_settings',
          {'key': 'account_name', 'value': account.name},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await txn.insert(
          'app_settings',
          {'key': 'initial_balance', 'value': account.initialBalance.toString()},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await txn.insert(
        'app_settings',
        {'key': 'last_modified_at', 'value': DateTime.now().toIso8601String()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<bool> deleteAccount(String id) async {
    final db = await database;
    bool deleted = false;
    await db.transaction((txn) async {
      final all = (await txn.query(
        'accounts',
        orderBy: 'isDefault DESC, sortOrder ASC, createdAt ASC',
      ))
          .map(AccountItem.fromMap)
          .toList();
      if (all.length <= 1) return;

      final remaining = all.where((a) => a.id != id).toList();
      if (remaining.length == all.length) return;

      final fallback = remaining.firstWhere(
        (a) => a.isDefault,
        orElse: () => remaining.first,
      );
      if (!fallback.isDefault) {
        await txn.update(
          'accounts',
          {'isDefault': 1},
          where: 'id = ?',
          whereArgs: [fallback.id],
        );
      }

      // Remove transfers between deleted account and fallback (they would become self-transfers)
      await txn.delete(
        'transactions',
        where:
            "type = 'accountTransfer' AND ((accountId = ? AND targetAccountId = ?) OR (accountId = ? AND targetAccountId = ?))",
        whereArgs: [id, fallback.id, fallback.id, id],
      );
      await txn.update(
        'transactions',
        {'accountId': fallback.id},
        where: 'accountId = ?',
        whereArgs: [id],
      );
      await txn.update(
        'transactions',
        {'targetAccountId': fallback.id},
        where: 'targetAccountId = ?',
        whereArgs: [id],
      );
      await txn.update(
        'recurring_expenses',
        {'accountId': fallback.id},
        where: 'accountId = ?',
        whereArgs: [id],
      );
      await txn.delete('accounts', where: 'id = ?', whereArgs: [id]);
      await _recordTombstone(txn, 'accounts', id);
      deleted = true;
    });
    return deleted;
  }

  // --- SETTINGS ---

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final maps = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first['value'] as String?;
  }

  Future<Map<String, String>> getAllSettings() async {
    final db = await database;
    final maps = await db.query('app_settings');
    return {
      for (final m in maps) m['key'] as String: m['value'] as String,
    };
  }

  // --- CATEGORIES ---

  Future<List<CategoryItem>> getCategories() async {
    final db = await database;
    final maps = await db.query(
      'categories',
      orderBy: 'sortOrder ASC, name ASC',
    );
    if (maps.isEmpty) {
      await _seedDefaults(db);
      final seeded = await db.query(
        'categories',
        orderBy: 'sortOrder ASC, name ASC',
      );
      return seeded.map(CategoryItem.fromMap).toList();
    }
    return maps.map(CategoryItem.fromMap).toList();
  }

  Future<void> upsertCategory(CategoryItem category) async {
    final db = await database;
    await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'transactions',
        {'categoryId': 'altro'},
        where: 'categoryId = ?',
        whereArgs: [id],
      );
      await txn.update(
        'recurring_expenses',
        {'categoryId': 'altro'},
        where: 'categoryId = ?',
        whereArgs: [id],
      );
      await txn.update(
        'merchant_rules',
        {'categoryId': 'altro'},
        where: 'categoryId = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'categories',
        where: 'id = ? AND isSystem = 0',
        whereArgs: [id],
      );
      await _recordTombstone(txn, 'categories', id);
    });
  }

  // --- SAVINGS POTS ---

  Future<List<SavingsPot>> getSavingsPots() async {
    final db = await database;
    final maps = await db.query(
      'savings_pots',
      orderBy: 'createdAt ASC',
    );
    return maps.map(SavingsPot.fromMap).toList();
  }

  Future<void> upsertSavingsPot(SavingsPot pot) async {
    final db = await database;
    await db.insert(
      'savings_pots',
      pot.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await touchLastModified();
  }

  Future<void> deleteSavingsPot(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'savings_pots',
        where: 'id = ?',
        whereArgs: [id],
      );
      await _recordTombstone(txn, 'savings_pots', id);
    });
  }

  /// Atomically adjusts a savings pot balance and records the transfer transaction.
  Future<void> executeSavingsTransfer({
    required SavingsPot pot,
    required TransactionItem transferTx,
  }) async {
    final db = await database;
    final delta = transferTx.type == TransactionType.savingsDeposit
        ? transferTx.amount
        : -transferTx.amount;
    final newBalance = (pot.balance + delta).clamp(0.0, double.infinity);

    await db.transaction((txn) async {
      await txn.update(
        'savings_pots',
        {'balance': newBalance},
        where: 'id = ?',
        whereArgs: [pot.id],
      );
      await txn.insert(
        'transactions',
        transferTx.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  // --- RECURRING EXPENSES ---

  Future<List<RecurringExpense>> getRecurringExpenses({bool onlyActive = false}) async {
    final db = await database;
    final maps = await db.query(
      'recurring_expenses',
      where: onlyActive ? 'isActive = 1' : null,
      orderBy: 'dayOfMonth ASC, title ASC',
    );
    return maps.map(RecurringExpense.fromMap).toList();
  }

  Future<void> upsertRecurringExpense(RecurringExpense item) async {
    final db = await database;
    await db.insert(
      'recurring_expenses',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await touchLastModified();
  }

  Future<void> deleteRecurringExpense(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'recurring_expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
      await _recordTombstone(txn, 'recurring_expenses', id);
    });
  }

  // --- TRANSACTIONS ---

  Future<List<TransactionItem>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );
    return maps.map(TransactionItem.fromMap).toList();
  }

  Future<List<TransactionItem>> getTransactionsForMonth(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    final endDate = DateTime(year, month + 1, 1).toIso8601String();
    final maps = await db.query(
      'transactions',
      where: 'date >= ? AND date < ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date DESC, id DESC',
    );
    return maps.map(TransactionItem.fromMap).toList();
  }

  Future<void> insertTransaction(TransactionItem item) async {
    final db = await database;
    await db.insert(
      'transactions',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertTransactionsBatch(List<TransactionItem> items) async {
    final db = await database;
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        'transactions',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> updateTransaction(TransactionItem item) async {
    final db = await database;
    await db.update(
      'transactions',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        final tx = TransactionItem.fromMap(rows.first);
        if (tx.savingsPotId != null && tx.isSavingsTransfer) {
          final potRows = await txn.query(
            'savings_pots',
            where: 'id = ?',
            whereArgs: [tx.savingsPotId],
            limit: 1,
          );
          if (potRows.isNotEmpty) {
            final pot = SavingsPot.fromMap(potRows.first);
            final reverseDelta = tx.type == TransactionType.savingsDeposit
                ? -tx.amount
                : tx.amount;
            final updatedBal = (pot.balance + reverseDelta).clamp(0.0, double.infinity);
            await txn.update(
              'savings_pots',
              {'balance': updatedBal},
              where: 'id = ?',
              whereArgs: [pot.id],
            );
          }
        }
      }
      await txn.delete('transactions', where: 'id = ?', whereArgs: [id]);
      await _recordTombstone(txn, 'transactions', id);
    });
  }

  Future<bool> hasTransactionWithExternalHash(String hash) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      columns: ['id'],
      where: 'externalHash = ?',
      whereArgs: [hash],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<Set<String>> getExistingExternalHashes() async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      columns: ['externalHash'],
      where: 'externalHash IS NOT NULL',
    );
    return rows
        .map((r) => r['externalHash'] as String?)
        .whereType<String>()
        .toSet();
  }

  Future<bool> isRecurringRegisteredForMonth(
    String recurringId,
    int year,
    int month,
  ) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    final endDate = DateTime(year, month + 1, 1).toIso8601String();
    final rows = await db.query(
      'transactions',
      columns: ['id'],
      where: 'recurringExpenseId = ? AND date >= ? AND date < ?',
      whereArgs: [recurringId, startDate, endDate],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // --- PENDING NOTIFICATIONS (INBOX) ---

  Future<List<PendingNotificationItem>> getPendingNotifications() async {
    final db = await database;
    final maps = await db.query(
      'pending_notifications',
      where: 'status = ?',
      whereArgs: [PendingNotificationStatus.pending.name],
      orderBy: 'receivedAt DESC',
    );
    return maps.map(PendingNotificationItem.fromMap).toList();
  }

  Future<void> insertPendingNotification(PendingNotificationItem item) async {
    final db = await database;
    await db.insert(
      'pending_notifications',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updatePendingNotificationStatus(
    String id,
    PendingNotificationStatus status,
  ) async {
    final db = await database;
    await db.update(
      'pending_notifications',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- MERCHANT RULES ---

  Future<List<MerchantRule>> getMerchantRules() async {
    final db = await database;
    final maps = await db.query(
      'merchant_rules',
      orderBy: 'displayName ASC',
    );
    return maps.map(MerchantRule.fromMap).toList();
  }

  Future<void> upsertMerchantRule(MerchantRule rule) async {
    final db = await database;
    await db.insert(
      'merchant_rules',
      rule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMerchantRule(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'merchant_rules',
        where: 'id = ?',
        whereArgs: [id],
      );
      await _recordTombstone(txn, 'merchant_rules', id);
    });
  }

  // --- SYNC TOMBSTONES & BIDIRECTIONAL LAN MERGE ---

  Future<void> _recordTombstone(DatabaseExecutor db, String table, String id) async {
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: ['sync_tombstones'],
      limit: 1,
    );
    final map = <String, String>{};
    if (rows.isNotEmpty) {
      try {
        final decoded = jsonDecode(rows.first['value'] as String);
        if (decoded is Map) {
          for (final e in decoded.entries) {
            map[e.key.toString()] = e.value.toString();
          }
        }
      } catch (_) {}
    }
    map['$table:$id'] = DateTime.now().toIso8601String();
    await db.insert(
      'app_settings',
      {'key': 'sync_tombstones', 'value': jsonEncode(map)},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.insert(
      'app_settings',
      {'key': 'last_modified_at', 'value': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> touchLastModified() async {
    await setSetting('last_modified_at', DateTime.now().toIso8601String());
  }

  Future<Map<String, dynamic>> exportSyncSnapshot() async {
    final map = await exportFullBackup();
    map['deviceName'] = LanSyncService.defaultDeviceName;
    map['lastModifiedAt'] =
        await getSetting('last_modified_at') ?? DateTime.now().toIso8601String();
    return map;
  }

  /// Bidirectionally merges an incoming sync snapshot from another BankTracker device
  /// without duplicating records and while propagating deletions cleanly.
  Future<SyncResult> mergeSyncSnapshot(Map<String, dynamic> incoming) async {
    final db = await database;
    int txAddedOrUpdated = 0;
    int recAddedOrUpdated = 0;
    int potAddedOrUpdated = 0;

    await db.transaction((txn) async {
      // 1. Merge settings & tombstones
      final localSettingsRows = await txn.query('app_settings');
      final localSettings = {
        for (final r in localSettingsRows)
          r['key'] as String: r['value'] as String,
      };

      final incomingSettings = <String, String>{};
      if (incoming['app_settings'] is List) {
        for (final row in incoming['app_settings'] as List) {
          if (row is Map && row['key'] != null && row['value'] != null) {
            incomingSettings[row['key'].toString()] = row['value'].toString();
          }
        }
      }

      final localMod = DateTime.tryParse(localSettings['last_modified_at'] ?? '');
      final incomingMod = DateTime.tryParse(
        incoming['lastModifiedAt']?.toString() ??
            incomingSettings['last_modified_at'] ??
            '',
      );
      final incomingIsNewer = incomingMod != null &&
          (localMod == null || incomingMod.isAfter(localMod));

      // Union tombstones from both devices
      final tombstones = <String, String>{};
      void absorbTombstones(String? raw) {
        if (raw == null || raw.isEmpty) return;
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            for (final e in decoded.entries) {
              tombstones[e.key.toString()] = e.value.toString();
            }
          }
        } catch (_) {}
      }

      absorbTombstones(localSettings['sync_tombstones']);
      absorbTombstones(incomingSettings['sync_tombstones']);

      bool isTombstoned(String table, String id) =>
          tombstones.containsKey('$table:$id');

      // Sync shared account settings (keep local UI prefs like theme/discreet/monitored_packages)
      for (final sharedKey in ['account_name', 'initial_balance']) {
        final incVal = incomingSettings[sharedKey];
        if (incVal != null) {
          final localVal = localSettings[sharedKey];
          final localIsDefault = localVal == null ||
              (sharedKey == 'initial_balance' && (double.tryParse(localVal) ?? 0) == 0) ||
              (sharedKey == 'account_name' && localVal == 'Conto Principale');
          if (localIsDefault || incomingIsNewer) {
            await txn.insert(
              'app_settings',
              {'key': sharedKey, 'value': incVal},
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      // 1b. Merge accounts
      final localAccIds = (await txn.query('accounts', columns: ['id']))
          .map((r) => r['id'] as String)
          .toSet();
      if (incoming['accounts'] is List) {
        for (final row in incoming['accounts'] as List) {
          if (row is! Map<String, dynamic>) continue;
          final id = row['id']?.toString();
          if (id == null || isTombstoned('accounts', id)) continue;
          if (!localAccIds.contains(id) || incomingIsNewer) {
            await txn.insert(
              'accounts',
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      // 2. Merge categories
      final localCatIds = (await txn.query('categories', columns: ['id']))
          .map((r) => r['id'] as String)
          .toSet();
      if (incoming['categories'] is List) {
        for (final row in incoming['categories'] as List) {
          if (row is! Map<String, dynamic>) continue;
          final id = row['id']?.toString();
          if (id == null || isTombstoned('categories', id)) continue;
          if (!localCatIds.contains(id) || incomingIsNewer) {
            await txn.insert(
              'categories',
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      // 3. Merge savings pots
      final localPotIds = (await txn.query('savings_pots', columns: ['id']))
          .map((r) => r['id'] as String)
          .toSet();
      if (incoming['savings_pots'] is List) {
        for (final row in incoming['savings_pots'] as List) {
          if (row is! Map<String, dynamic>) continue;
          final id = row['id']?.toString();
          if (id == null || isTombstoned('savings_pots', id)) continue;
          if (!localPotIds.contains(id) || incomingIsNewer) {
            await txn.insert(
              'savings_pots',
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            potAddedOrUpdated++;
          }
        }
      }

      // 4. Merge recurring expenses
      final localRecIds = (await txn.query('recurring_expenses', columns: ['id']))
          .map((r) => r['id'] as String)
          .toSet();
      if (incoming['recurring_expenses'] is List) {
        for (final row in incoming['recurring_expenses'] as List) {
          if (row is! Map<String, dynamic>) continue;
          final id = row['id']?.toString();
          if (id == null || isTombstoned('recurring_expenses', id)) continue;
          if (!localRecIds.contains(id) || incomingIsNewer) {
            await txn.insert(
              'recurring_expenses',
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            recAddedOrUpdated++;
          }
        }
      }

      // 5. Merge merchant rules
      final localRulePatterns =
          (await txn.query('merchant_rules', columns: ['merchantPattern']))
              .map((r) => r['merchantPattern'] as String)
              .toSet();
      if (incoming['merchant_rules'] is List) {
        for (final row in incoming['merchant_rules'] as List) {
          if (row is! Map<String, dynamic>) continue;
          final id = row['id']?.toString();
          final pat = row['merchantPattern']?.toString();
          if (id == null || pat == null || isTombstoned('merchant_rules', id)) {
            continue;
          }
          if (!localRulePatterns.contains(pat) || incomingIsNewer) {
            await txn.insert(
              'merchant_rules',
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      // 6. Merge transactions (deduplicate by id AND non-null externalHash!)
      final localTxRows =
          await txn.query('transactions', columns: ['id', 'externalHash']);
      final localTxIds = localTxRows.map((r) => r['id'] as String).toSet();
      final localHashes = localTxRows
          .map((r) => r['externalHash'] as String?)
          .whereType<String>()
          .toSet();

      if (incoming['transactions'] is List) {
        for (final row in incoming['transactions'] as List) {
          if (row is! Map<String, dynamic>) continue;
          final id = row['id']?.toString();
          if (id == null || isTombstoned('transactions', id)) continue;
          final extHash = row['externalHash']?.toString();
          final isDuplicateHash =
              extHash != null && extHash.isNotEmpty && !localTxIds.contains(id) && localHashes.contains(extHash);
          if (isDuplicateHash) continue;

          if (!localTxIds.contains(id) || incomingIsNewer) {
            await txn.insert(
              'transactions',
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            localTxIds.add(id);
            if (extHash != null && extHash.isNotEmpty) {
              localHashes.add(extHash);
            }
            txAddedOrUpdated++;
          }
        }
      }

      // 7. Apply unioned tombstones locally so deletions propagate both ways
      for (final key in tombstones.keys) {
        final parts = key.split(':');
        if (parts.length != 2) continue;
        final table = parts[0];
        final id = parts[1];
        if (const {
          'transactions',
          'recurring_expenses',
          'savings_pots',
          'categories',
          'merchant_rules',
          'accounts',
        }.contains(table)) {
          if (table == 'accounts') {
            final remainingCount =
                ((await txn.rawQuery('SELECT COUNT(*) as c FROM accounts')).first['c'] as num?)?.toInt() ?? 0;
            if (remainingCount <= 1) continue;
          }
          await txn.delete(table, where: 'id = ?', whereArgs: [id]);
        }
      }

      // Persist merged tombstones and sync timestamp
      await txn.insert(
        'app_settings',
        {'key': 'sync_tombstones', 'value': jsonEncode(tombstones)},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'app_settings',
        {'key': 'last_synced_at', 'value': DateTime.now().toIso8601String()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });

    return SyncResult(
      success: true,
      message: 'Unione completata',
      mergedTransactions: txAddedOrUpdated,
      mergedRecurring: recAddedOrUpdated,
      mergedSavingsPots: potAddedOrUpdated,
    );
  }

  // --- FULL BACKUP / RESTORE / RESET ---

  Future<Map<String, dynamic>> exportFullBackup() async {
    final db = await database;
    return {
      'app': 'BankTracker',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'app_settings': await db.query('app_settings'),
      'accounts': await db.query('accounts'),
      'categories': await db.query('categories'),
      'savings_pots': await db.query('savings_pots'),
      'recurring_expenses': await db.query('recurring_expenses'),
      'transactions': await db.query('transactions'),
      'merchant_rules': await db.query('merchant_rules'),
      'pending_notifications': await db.query(
        'pending_notifications',
        where: 'status = ?',
        whereArgs: [PendingNotificationStatus.pending.name],
      ),
    };
  }

  Future<void> restoreFullBackup(Map<String, dynamic> data) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('app_settings');
      await txn.delete('accounts');
      await txn.delete('categories');
      await txn.delete('savings_pots');
      await txn.delete('recurring_expenses');
      await txn.delete('transactions');
      await txn.delete('merchant_rules');
      await txn.delete('pending_notifications');

      Future<void> insertList(String table, dynamic list) async {
        if (list is! List) return;
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            await txn.insert(
              table,
              item,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      await insertList('app_settings', data['app_settings']);
      await insertList('accounts', data['accounts']);
      await insertList('categories', data['categories']);
      await insertList('savings_pots', data['savings_pots']);
      await insertList('recurring_expenses', data['recurring_expenses']);
      await insertList('transactions', data['transactions']);
      await insertList('merchant_rules', data['merchant_rules']);
      await insertList('pending_notifications', data['pending_notifications']);
    });

    final cats = await getCategories();
    if (cats.isEmpty) {
      await _seedDefaults(db);
    }
    await _ensureDefaultAccountSeeded(db);
  }

  Future<void> resetAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('recurring_expenses');
      await txn.delete('savings_pots');
      await txn.delete('pending_notifications');
      await txn.delete('merchant_rules');
      await txn.delete('categories');
      await txn.delete('accounts');
      await txn.delete('app_settings');
    });
    await _seedDefaults(db);
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
