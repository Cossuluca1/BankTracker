import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/merchant_rule.dart';
import '../models/transaction_item.dart';
import 'bank_notification_parser.dart';

class CsvImportPreview {
  final List<TransactionItem> newTransactions;
  final int duplicateCount;
  final int skippedInvalidRows;

  const CsvImportPreview({
    required this.newTransactions,
    required this.duplicateCount,
    required this.skippedInvalidRows,
  });
}

/// Offline CSV statement importer (BPER, Intesa, UniCredit, Revolut, PostePay, generic CSV)
/// + JSON Full Backup + Excel-compatible CSV Exporter.
class ImportExportService {
  static const _uuid = Uuid();

  static CsvImportPreview parseBankCsv({
    required String csvContent,
    required Set<String> existingHashes,
    required List<MerchantRule> rules,
  }) {
    final normalizedContent = csvContent
        .replaceAll('\uFEFF', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');

    final lines = normalizedContent
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.length < 2) {
      return const CsvImportPreview(
        newTransactions: [],
        duplicateCount: 0,
        skippedInvalidRows: 0,
      );
    }

    // Find the header row (skipping Italian bank preamble metadata rows)
    int headerIndex = -1;
    String delimiter = ';';
    List<String> headers = [];

    for (int i = 0; i < lines.length && i < 20; i++) {
      final candidateDelimiter = _detectDelimiter(lines[i]);
      final cols = _splitCsvLine(lines[i], candidateDelimiter)
          .map((c) => c.toLowerCase().trim())
          .toList();
      final hasDate = cols.any((c) => c.contains('data') || c.contains('date'));
      final hasAmount = cols.any((c) =>
          c.contains('importo') ||
          c.contains('amount') ||
          c.contains('dare') ||
          c.contains('avere') ||
          c.contains('entrate') ||
          c.contains('uscite'));
      if (hasDate && hasAmount) {
        headerIndex = i;
        delimiter = candidateDelimiter;
        headers = cols;
        break;
      }
    }

    if (headerIndex == -1) {
      return const CsvImportPreview(
        newTransactions: [],
        duplicateCount: 0,
        skippedInvalidRows: 0,
      );
    }

    final dateCol = _findCol(headers, ['data operazione', 'data contabile', 'data', 'completed date', 'started date', 'date']);
    final descCol = _findCol(headers, ['descrizione', 'causale', 'dettagli', 'esercente', 'beneficiario', 'description', 'merchant', 'titolo']);
    final notesCol = _findCol(headers, ['note', 'dettaglio', 'causale', 'reference']);
    final amountCol = _findCol(headers, ['importo', 'amount', 'valore', 'saldo movimento']);
    final debitCol = _findCol(headers, ['dare', 'uscite', 'addebiti', 'debit']);
    final creditCol = _findCol(headers, ['avere', 'entrate', 'accrediti', 'credit']);

    final newItems = <TransactionItem>[];
    final seenInBatch = <String>{};
    int duplicates = 0;
    int skipped = 0;

    for (int i = headerIndex + 1; i < lines.length; i++) {
      final cols = _splitCsvLine(lines[i], delimiter);
      if (cols.length < 2) {
        skipped++;
        continue;
      }

      final rawDate = _safeCol(cols, dateCol);
      final parsedDate = _parseDate(rawDate);
      if (parsedDate == null) {
        skipped++;
        continue;
      }

      double? signedAmount;
      if (amountCol != -1) {
        signedAmount = _parseAmount(_safeCol(cols, amountCol));
      } else {
        final debit = _parseAmount(_safeCol(cols, debitCol));
        final credit = _parseAmount(_safeCol(cols, creditCol));
        if (debit != null && debit != 0) {
          signedAmount = -debit.abs();
        } else if (credit != null && credit != 0) {
          signedAmount = credit.abs();
        }
      }

      if (signedAmount == null || signedAmount == 0) {
        skipped++;
        continue;
      }

      final rawDesc = _safeCol(cols, descCol).trim();
      final rawNote = notesCol != -1 && notesCol != descCol
          ? _safeCol(cols, notesCol).trim()
          : '';
      final title = rawDesc.isNotEmpty
          ? rawDesc
          : (rawNote.isNotEmpty ? rawNote : 'Movimento bancario');

      final isExpense = signedAmount < 0;
      final absAmount = signedAmount.abs();
      final merchantKey = TransactionItem.normalizeMerchantKey(title);
      final hash = _computeHash(parsedDate, signedAmount, merchantKey);

      if (existingHashes.contains(hash) || !seenInBatch.add(hash)) {
        duplicates++;
        continue;
      }

      String categoryId = BankNotificationParser.guessCategory(
        merchantKey,
        isExpense: isExpense,
      );
      String finalTitle = title;
      final matchedRule = BankNotificationParser.matchBestRule(
        rules: rules,
        merchantKey: merchantKey,
        isExpense: isExpense,
      );
      if (matchedRule != null) {
        categoryId = matchedRule.categoryId;
        if (matchedRule.displayName.trim().isNotEmpty) {
          finalTitle = matchedRule.displayName.trim();
        }
      }

      newItems.add(TransactionItem(
        id: _uuid.v4(),
        title: finalTitle,
        merchantKey: TransactionItem.normalizeMerchantKey(finalTitle),
        amount: absAmount,
        type: isExpense ? TransactionType.expense : TransactionType.income,
        categoryId: categoryId,
        date: parsedDate,
        source: TransactionSource.csvImport,
        sourceApp: 'Import CSV',
        notes: rawNote.isNotEmpty ? rawNote : null,
        externalHash: hash,
      ));
    }

    return CsvImportPreview(
      newTransactions: newItems,
      duplicateCount: duplicates,
      skippedInvalidRows: skipped,
    );
  }

  static String exportTransactionsToCsv({
    required List<TransactionItem> transactions,
    required Map<String, String> categoryNamesById,
  }) {
    final buf = StringBuffer('\uFEFF'); // UTF-8 BOM for Excel Italian compatibility
    buf.writeln('Data;Tipo;Titolo;Categoria;Importo;Fissa;Origine;Note');
    final df = DateFormat('dd/MM/yyyy');

    for (final tx in transactions) {
      final typeLabel = switch (tx.type) {
        TransactionType.expense => 'Uscita',
        TransactionType.income => 'Entrata',
        TransactionType.savingsDeposit => 'Versamento Salvadanaio',
        TransactionType.savingsWithdrawal => 'Prelievo Salvadanaio',
        TransactionType.accountTransfer => 'Giroconto',
      };
      final signed = tx.mainAccountDelta;
      final amountStr = signed.toStringAsFixed(2).replaceAll('.', ',');
      final catName = categoryNamesById[tx.categoryId] ?? tx.categoryId;
      final sourceLabel = tx.sourceApp ?? tx.source.name;

      buf.writeln([
        df.format(tx.date),
        typeLabel,
        _csvEscape(tx.title),
        _csvEscape(catName),
        amountStr,
        tx.isFixed ? 'Si' : 'No',
        _csvEscape(sourceLabel),
        _csvEscape(tx.notes ?? ''),
      ].join(';'));
    }

    return buf.toString();
  }

  static String encodeBackupJson(Map<String, dynamic> backupMap) {
    return const JsonEncoder.withIndent('  ').convert(backupMap);
  }

  static Map<String, dynamic>? decodeBackupJson(String jsonContent) {
    try {
      final decoded = jsonDecode(jsonContent);
      if (decoded is Map<String, dynamic> &&
          decoded.containsKey('transactions') &&
          decoded.containsKey('recurring_expenses')) {
        return decoded;
      }
    } catch (_) {}
    return null;
  }

  static String _csvEscape(String value) {
    if (value.contains(';') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static String _detectDelimiter(String line) {
    final semi = ';'.allMatches(line).length;
    final comma = ','.allMatches(line).length;
    final tab = '\t'.allMatches(line).length;
    if (tab >= semi && tab >= comma && tab > 0) return '\t';
    if (semi >= comma && semi > 0) return ';';
    return ',';
  }

  static List<String> _splitCsvLine(String line, String delimiter) {
    final result = <String>[];
    final current = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == delimiter && !inQuotes) {
        result.add(current.toString().trim());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString().trim());
    return result;
  }

  static int _findCol(List<String> headers, List<String> candidates) {
    for (final cand in candidates) {
      final idx = headers.indexWhere((h) => h == cand || h.contains(cand));
      if (idx != -1) return idx;
    }
    return -1;
  }

  static String _safeCol(List<String> cols, int index) {
    if (index < 0 || index >= cols.length) return '';
    return cols[index];
  }

  static DateTime? _parseDate(String raw) {
    final s = raw.trim().split(' ').first;
    if (s.isEmpty) return null;

    // dd/MM/yyyy or dd-MM-yyyy or dd.MM.yyyy
    final itMatch = RegExp(r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})$').firstMatch(s);
    if (itMatch != null) {
      final d = int.tryParse(itMatch.group(1)!);
      final m = int.tryParse(itMatch.group(2)!);
      var y = int.tryParse(itMatch.group(3)!);
      if (d != null && m != null && y != null) {
        if (y < 100) y += 2000;
        if (m >= 1 && m <= 12 && d >= 1 && d <= 31) {
          return DateTime(y, m, d);
        }
      }
    }

    // yyyy-MM-dd
    final isoMatch = RegExp(r'^(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})$').firstMatch(s);
    if (isoMatch != null) {
      final y = int.tryParse(isoMatch.group(1)!);
      final m = int.tryParse(isoMatch.group(2)!);
      final d = int.tryParse(isoMatch.group(3)!);
      if (y != null && m != null && d != null) {
        return DateTime(y, m, d);
      }
    }

    return DateTime.tryParse(raw.trim());
  }

  static double? _parseAmount(String raw) {
    var s = raw
        .replaceAll('€', '')
        .replaceAll('EUR', '')
        .replaceAll('eur', '')
        .replaceAll(' ', '')
        .trim();
    if (s.isEmpty) return null;

    // Italian format: 1.234,56 -> 1234.56
    if (s.contains(',') && s.contains('.')) {
      if (s.lastIndexOf(',') > s.lastIndexOf('.')) {
        s = s.replaceAll('.', '').replaceAll(',', '.');
      } else {
        s = s.replaceAll(',', '');
      }
    } else if (s.contains(',')) {
      s = s.replaceAll(',', '.');
    }

    return double.tryParse(s);
  }

  static String _computeHash(DateTime date, double signedAmount, String merchantKey) {
    final day = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final amt = signedAmount.toStringAsFixed(2);
    return 'csv|$day|$amt|$merchantKey';
  }
}
