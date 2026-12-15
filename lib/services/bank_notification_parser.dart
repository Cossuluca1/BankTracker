import '../models/bank_source_app.dart';
import '../models/merchant_rule.dart';
import '../models/recurring_expense.dart';
import '../models/transaction_item.dart';

class ParsedBankNotification {
  final double amount;
  final String merchant;
  final String merchantKey;
  final bool isExpense;
  final String suggestedCategoryId;
  final String sourceApp;
  final String? matchedRecurringId;
  final String? matchedRuleDisplayName;

  const ParsedBankNotification({
    required this.amount,
    required this.merchant,
    required this.merchantKey,
    required this.isExpense,
    required this.suggestedCategoryId,
    required this.sourceApp,
    this.matchedRecurringId,
    this.matchedRuleDisplayName,
  });
}

/// Universal offline parser for banking, card and digital wallet notifications
/// (BPER, Intesa, UniCredit, Revolut, PostePay, Fineco, N26, BBVA, Satispay, PayPal, Google Wallet, etc.).
class BankNotificationParser {
  static const List<String> _noiseKeywords = [
    'codice otp',
    'codice di sicurezza',
    'codice temporaneo',
    'codice verifica',
    'codice pin',
    'pin temporaneo',
    'il tuo pin',
    'nuovo pin',
    'reset pin',
    'verification code',
    'security code',
    'conferma l\'accesso',
    'accesso effettuato',
    'nuovo accesso',
    'estratto conto disponibile',
    'documento disponibile',
    'messaggio in bacheca',
    'scopri l\'offerta',
    'promozione',
    'invita un amico',
    'password',
    'non è andata a buon fine',
    'non andata a buon fine',
    'operazione negata',
    'pagamento negato',
    'transazione negata',
    'operazione rifiutata',
    'pagamento rifiutato',
    'transazione rifiutata',
    'saldo insufficiente',
    'non autorizzata',
    'non autorizzato',
  ];

  /// True when Android 15+ (e.g. Samsung One UI 7) redacted a banking notification's text
  /// for a sideloaded listener lacking `RECEIVE_SENSITIVE_NOTIFICATIONS`.
  static bool isRedactedSensitiveNotification(String text) {
    final lower = text.toLowerCase();
    return lower.contains('contenuto sensibile nascosto') ||
        lower.contains('sensitive notification content hidden') ||
        lower.contains('contenuto nascosto') ||
        lower.contains('contents hidden');
  }

  static final RegExp _otpWordRegex = RegExp(r'\botp\b', caseSensitive: false);

  static const List<String> _incomeKeywords = [
    'accredito',
    'accreditato',
    'accreditati',
    'bonifico ricevuto',
    'hai ricevuto',
    'ricevuto un',
    'ricevuto da',
    'rimborso',
    'storno',
    'cashback',
    'entrata',
    'stipendio',
    'versamento ricevuto',
    'received',
    'refund',
    'credited',
    'deposit from',
    'ti ha inviato',
  ];

  static const List<String> _expenseKeywords = [
    'pagamento',
    'pagato',
    'hai speso',
    'speso',
    'spesa di',
    'addebito',
    'addebitato',
    'acquisto',
    'acquistato',
    'autorizzazione',
    'autorizzato',
    'transazione',
    'operazione carta',
    'prelievo',
    'bonifico disposto',
    'bonifico inviato',
    'hai inviato',
    'hai pagato',
    'paid',
    'spent',
    'purchase',
    'charged',
    'sent to',
    'payment',
    'card ',
    'carta ',
    'pos ',
  ];

  /// Built-in Italian merchant hints used for automatic category suggestion (word-boundary matched).
  static const Map<String, String> _builtInCategoryHints = {
    // Spesa & Alimentari
    'conad': 'spesa',
    'esselunga': 'spesa',
    'coop': 'spesa',
    'lidl': 'spesa',
    'eurospin': 'spesa',
    'carrefour': 'spesa',
    'pam': 'spesa',
    'despar': 'spesa',
    'aldi': 'spesa',
    'md spa': 'spesa',
    'crai': 'spesa',
    'tigros': 'spesa',
    'bennet': 'spesa',
    'supermercato': 'spesa',
    // Ristoranti & Bar
    'mcdonald': 'ristoranti',
    'burger king': 'ristoranti',
    'starbucks': 'ristoranti',
    'deliveroo': 'ristoranti',
    'glovo': 'ristoranti',
    'just eat': 'ristoranti',
    'pizzeria': 'ristoranti',
    'ristorante': 'ristoranti',
    'trattoria': 'ristoranti',
    'bar': 'ristoranti',
    'caffetteria': 'ristoranti',
    'sushi': 'ristoranti',
    // Utenze & Bollette
    'enel': 'utenze',
    'eni plenitude': 'utenze',
    'a2a': 'utenze',
    'hera': 'utenze',
    'iren': 'utenze',
    'tim': 'utenze',
    'vodafone': 'utenze',
    'fastweb': 'utenze',
    'windtre': 'utenze',
    'iliad': 'utenze',
    'luce': 'utenze',
    'bolletta': 'utenze',
    // Abbonamenti & Tech
    'netflix': 'abbonamenti',
    'spotify': 'abbonamenti',
    'disney': 'abbonamenti',
    'apple.com': 'abbonamenti',
    'icloud': 'abbonamenti',
    'google one': 'abbonamenti',
    'youtube': 'abbonamenti',
    'prime video': 'abbonamenti',
    'dazn': 'abbonamenti',
    'openai': 'abbonamenti',
    'chatgpt': 'abbonamenti',
    'playstation': 'abbonamenti',
    'steam': 'abbonamenti',
    // Trasporti & Auto
    'q8': 'trasporti',
    'ip': 'trasporti',
    'eni station': 'trasporti',
    'tamoil': 'trasporti',
    'esso': 'trasporti',
    'telepass': 'trasporti',
    'autostrade': 'trasporti',
    'trenitalia': 'trasporti',
    'italo': 'trasporti',
    'atm': 'trasporti',
    'atac': 'trasporti',
    'uber': 'trasporti',
    'parking': 'trasporti',
    'parcheggio': 'trasporti',
    // Salute & Sport
    'farmacia': 'salute',
    'parafarmacia': 'salute',
    'palestra': 'salute',
    'virgin active': 'salute',
    'mcfit': 'salute',
    'decathlon': 'salute',
    'dentista': 'salute',
    // Shopping
    'amazon': 'shopping',
    'zalando': 'shopping',
    'zara': 'shopping',
    'h&m': 'shopping',
    'ikea': 'shopping',
    'mediaworld': 'shopping',
    'unieuro': 'shopping',
    'leroy merlin': 'shopping',
    // Casa
    'affitto': 'casa',
    'condominio': 'casa',
    'mutuo': 'casa',
  };

  static final List<(RegExp, String)> _compiledCategoryHints =
      _builtInCategoryHints.entries
          .map(
            (e) => (
              RegExp(
                '(?<![a-z0-9àèéìòù])${RegExp.escape(e.key)}(?![a-z0-9àèéìòù])',
                caseSensitive: false,
              ),
              e.value,
            ),
          )
          .toList(growable: false);

  static ParsedBankNotification? parse({
    required String packageName,
    required String appName,
    required String title,
    required String body,
    required DateTime receivedAt,
    required List<MerchantRule> rules,
    required List<RecurringExpense> activeRecurring,
    required Set<String> paidRecurringIdsThisMonth,
  }) {
    final combined = '$title $body'.trim();
    if (combined.isEmpty) return null;
    final lower = combined.toLowerCase();

    // 1. Filter out OTP / login / promotional noise
    if (_otpWordRegex.hasMatch(lower)) return null;
    for (final noise in _noiseKeywords) {
      if (lower.contains(noise)) return null;
    }

    // 2. Extract currency amount
    final amountMatch = _extractAmount(combined);
    if (amountMatch == null || amountMatch.amount <= 0) return null;

    // 3. Determine expense vs income
    bool isExpense = true;
    final hasIncomeWord = _incomeKeywords.any(lower.contains);
    final hasExpenseWord = _expenseKeywords.any(lower.contains);

    if (amountMatch.explicitSign == '+') {
      isExpense = false;
    } else if (amountMatch.explicitSign == '-') {
      isExpense = true;
    } else if (hasIncomeWord && !hasExpenseWord) {
      isExpense = false;
    } else if (hasExpenseWord) {
      isExpense = true;
    } else if (hasIncomeWord) {
      isExpense = false;
    }

    // 4. Extract merchant / counterparty description
    final merchant = _extractMerchant(
      title: title,
      body: body,
      fallbackAppName: BankSourceApp.resolveAppName(packageName, appName),
      isExpense: isExpense,
    );
    final merchantKey = TransactionItem.normalizeMerchantKey(merchant);

    // 5. Try smart matching against an unpaid active recurring expense (to avoid duplicates!)
    String? matchedRecurringId;
    RecurringExpense? matchedRecurring;
    if (isExpense) {
      matchedRecurring = _matchRecurringExpense(
        merchantKey: merchantKey,
        combinedLower: lower,
        amount: amountMatch.amount,
        receivedAt: receivedAt,
        activeRecurring: activeRecurring,
        paidRecurringIdsThisMonth: paidRecurringIdsThisMonth,
      );
      matchedRecurringId = matchedRecurring?.id;
    }

    // 6. Check user-learned merchant rules (most specific same-direction word-boundary match)
    final matchedRule = matchBestRule(
      rules: rules,
      merchantKey: merchantKey,
      isExpense: isExpense,
      fallbackText: lower,
    );

    // 7. Determine suggested category & display name
    String suggestedCategoryId;
    String finalMerchant = merchant;

    if (matchedRecurring != null) {
      suggestedCategoryId = matchedRecurring.categoryId;
      finalMerchant = matchedRecurring.title;
    } else if (matchedRule != null) {
      suggestedCategoryId = matchedRule.categoryId;
      if (matchedRule.displayName.trim().isNotEmpty) {
        finalMerchant = matchedRule.displayName.trim();
      }
    } else if (!isExpense) {
      suggestedCategoryId = guessCategory('$merchantKey $lower', isExpense: false);
    } else {
      suggestedCategoryId = guessCategory(merchantKey, isExpense: true);
      if (suggestedCategoryId == 'altro' || isGenericMerchantName(merchant)) {
        final bodyGuess = guessCategory(lower, isExpense: true);
        if (bodyGuess != 'altro') {
          suggestedCategoryId = bodyGuess;
        }
      }
    }

    return ParsedBankNotification(
      amount: amountMatch.amount,
      merchant: finalMerchant,
      merchantKey: TransactionItem.normalizeMerchantKey(finalMerchant),
      isExpense: isExpense,
      suggestedCategoryId: suggestedCategoryId,
      sourceApp: BankSourceApp.resolveAppName(packageName, appName),
      matchedRecurringId: matchedRecurringId,
      matchedRuleDisplayName: matchedRule?.displayName,
    );
  }

  /// Parses an amount coming from a structured source (e.g. Apple Shortcuts Apple Pay trigger),
  /// supporting plain numbers as well as localized currency strings like "€ 12,50", "$1,250.50", "CHF 42.90".
  static double? parseStructuredAmount(Object? raw) {
    if (raw == null) return null;
    if (raw is num) {
      final v = raw.toDouble();
      return (v.isFinite && v > 0) ? v : null;
    }
    final trimmed = raw.toString().trim();
    if (trimmed.isEmpty) return null;
    if (RegExp(r'(?:^|\s)-\s*\d').hasMatch(trimmed)) return null;

    final currencyMatch = _extractAmount(trimmed);
    if (currencyMatch != null) {
      if (currencyMatch.explicitSign == '-') return null;
      return currencyMatch.amount > 0 ? currencyMatch.amount : null;
    }

    final plainMatch = RegExp(
      r'''^\s*(\d{1,3}(?:[.,'\s]\d{3})+|\d+)(?:([.,])(\d{1,2}))?\s*$''',
    ).firstMatch(trimmed);
    if (plainMatch == null) return null;
    final value = _parseLocalizedNumber(plainMatch.group(1)!, plainMatch.group(3));
    return (value != null && value > 0) ? value : null;
  }

  /// Parses a structured transaction entered via the Android inline RemoteInput quick-reply
  /// for an amountless bank notification (e.g. PostePay).
  static ParsedBankNotification? parseQuickReply({
    required double amount,
    required String merchant,
    required bool isExpense,
    required String sourceApp,
    required DateTime receivedAt,
    required List<MerchantRule> rules,
    required List<RecurringExpense> activeRecurring,
    required Set<String> paidRecurringIdsThisMonth,
  }) {
    if (!amount.isFinite || amount <= 0) return null;

    final cleanedRaw = _cleanMerchantName(merchant.trim());
    final cleanedMerchant =
        cleanedRaw.isEmpty ? (sourceApp.isNotEmpty ? sourceApp : 'Banca') : cleanedRaw;
    final merchantKey = TransactionItem.normalizeMerchantKey(cleanedMerchant);
    final lower = cleanedMerchant.toLowerCase();

    RecurringExpense? matchedRecurring;
    if (isExpense) {
      matchedRecurring = _matchRecurringExpense(
        merchantKey: merchantKey,
        combinedLower: lower,
        amount: amount,
        receivedAt: receivedAt,
        activeRecurring: activeRecurring,
        paidRecurringIdsThisMonth: paidRecurringIdsThisMonth,
      );
    }

    final matchedRule = matchBestRule(
      rules: rules,
      merchantKey: merchantKey,
      isExpense: isExpense,
      fallbackText: lower,
    );

    String suggestedCategoryId;
    String finalMerchant = cleanedMerchant;

    if (matchedRecurring != null) {
      suggestedCategoryId = matchedRecurring.categoryId;
      finalMerchant = matchedRecurring.title;
    } else if (matchedRule != null) {
      suggestedCategoryId = matchedRule.categoryId;
      if (matchedRule.displayName.trim().isNotEmpty) {
        finalMerchant = matchedRule.displayName.trim();
      }
    } else {
      suggestedCategoryId = guessCategory(merchantKey, isExpense: isExpense);
    }

    return ParsedBankNotification(
      amount: amount,
      merchant: finalMerchant,
      merchantKey: TransactionItem.normalizeMerchantKey(finalMerchant),
      isExpense: isExpense,
      suggestedCategoryId: suggestedCategoryId,
      sourceApp: sourceApp.isNotEmpty ? sourceApp : 'Banca',
      matchedRecurringId: matchedRecurring?.id,
      matchedRuleDisplayName: matchedRule?.displayName,
    );
  }

  /// Parses a structured Apple Pay transaction received from iOS Shortcuts App Intent.
  static ParsedBankNotification? parseApplePay({
    required double amount,
    required String merchant,
    required String? cardName,
    required DateTime receivedAt,
    required List<MerchantRule> rules,
    required List<RecurringExpense> activeRecurring,
    required Set<String> paidRecurringIdsThisMonth,
  }) {
    if (!amount.isFinite || amount <= 0) return null;

    final cleanedRaw = _cleanMerchantName(merchant.trim());
    final cleanedMerchant = cleanedRaw.isEmpty ? 'Apple Pay' : cleanedRaw;
    final merchantKey = TransactionItem.normalizeMerchantKey(cleanedMerchant);
    final lower = cleanedMerchant.toLowerCase();

    final matchedRecurring = _matchRecurringExpense(
      merchantKey: merchantKey,
      combinedLower: lower,
      amount: amount,
      receivedAt: receivedAt,
      activeRecurring: activeRecurring,
      paidRecurringIdsThisMonth: paidRecurringIdsThisMonth,
    );

    final matchedRule = matchBestRule(
      rules: rules,
      merchantKey: merchantKey,
      isExpense: true,
      fallbackText: lower,
    );

    String suggestedCategoryId;
    String finalMerchant = cleanedMerchant;

    if (matchedRecurring != null) {
      suggestedCategoryId = matchedRecurring.categoryId;
      finalMerchant = matchedRecurring.title;
    } else if (matchedRule != null) {
      suggestedCategoryId = matchedRule.categoryId;
      if (matchedRule.displayName.trim().isNotEmpty) {
        finalMerchant = matchedRule.displayName.trim();
      }
    } else {
      suggestedCategoryId = guessCategory(merchantKey, isExpense: true);
    }

    final cleanCard = cardName?.trim() ?? '';
    final sourceApp = cleanCard.isEmpty ? 'Apple Pay' : 'Apple Pay · $cleanCard';

    return ParsedBankNotification(
      amount: amount,
      merchant: finalMerchant,
      merchantKey: TransactionItem.normalizeMerchantKey(finalMerchant),
      isExpense: true,
      suggestedCategoryId: suggestedCategoryId,
      sourceApp: sourceApp,
      matchedRecurringId: matchedRecurring?.id,
      matchedRuleDisplayName: matchedRule?.displayName,
    );
  }

  /// Finds the most specific learned [MerchantRule] matching [merchantKey] in the same
  /// transaction direction ([isExpense]), preferring exact matches and longer word-boundary patterns.
  static MerchantRule? matchBestRule({
    required List<MerchantRule> rules,
    required String merchantKey,
    required bool isExpense,
    String? fallbackText,
  }) {
    MerchantRule? best;
    int bestScore = -1;
    final normKey = TransactionItem.normalizeMerchantKey(merchantKey);
    final normFallback = fallbackText != null
        ? TransactionItem.normalizeMerchantKey(fallbackText)
        : null;

    for (final rule in rules) {
      if (rule.isExpense != isExpense) continue;
      final pat = TransactionItem.normalizeMerchantKey(rule.merchantPattern);
      if (pat.isEmpty || pat == 'altro') continue;

      int score = -1;
      if (normKey == pat) {
        score = 3000 + pat.length;
      } else if (_hasWordBoundaryMatch(normKey, pat)) {
        score = 2000 + pat.length;
      } else if (normFallback != null &&
          isGenericMerchantName(merchantKey) &&
          _hasWordBoundaryMatch(normFallback, pat)) {
        score = 1000 + pat.length;
      }

      if (score > bestScore) {
        bestScore = score;
        best = rule;
      }
    }
    return best;
  }

  static bool _hasWordBoundaryMatch(String haystack, String needle) {
    if (needle.isEmpty || haystack.isEmpty) return false;
    final reg = RegExp(
      '(?<![a-z0-9àèéìòù])${RegExp.escape(needle)}(?![a-z0-9àèéìòù])',
      caseSensitive: false,
    );
    return reg.hasMatch(haystack);
  }

  static String guessCategory(String text, {required bool isExpense}) {
    if (!isExpense) {
      final lower = text.toLowerCase();
      if (lower.contains('stipendio') || lower.contains('emolument') || lower.contains('paga')) {
        return 'stipendio';
      }
      if (lower.contains('rimborso') || lower.contains('cashback') || lower.contains('storno')) {
        return 'rimborsi';
      }
      return 'stipendio';
    }

    final lower = text.toLowerCase();
    for (final (pattern, categoryId) in _compiledCategoryHints) {
      if (pattern.hasMatch(lower)) {
        return categoryId;
      }
    }
    return 'altro';
  }

  static _AmountExtraction? _extractAmount(String text) {
    // Pattern 1: currency BEFORE amount (e.g. "€ 12,50", "$1,250.50", "£42.80", "CHF 1'240.00", "EUR 29,90")
    final beforeRegex = RegExp(
      r'''([+-])?\s*(?:€|\$|£|\b(?:EUR(?:O)?|USD|GBP|CHF)\b)\s*([+-])?\s*(\d{1,3}(?:[.,'\s]\d{3})+|\d+)(?:([.,])(\d{1,2}))?''',
      caseSensitive: false,
    );
    // Pattern 2: currency AFTER amount (e.g. "12,50 €", "45.00 USD", "14,50 Euro", "120 CHF", "99.90 £")
    final afterRegex = RegExp(
      r'''([+-])?\s*(\d{1,3}(?:[.,'\s]\d{3})+|\d+)(?:([.,])(\d{1,2}))?\s*(?:€|\$|£|\b(?:EUR(?:O)?|USD|GBP|CHF)\b)''',
      caseSensitive: false,
    );

    final m1 = beforeRegex.firstMatch(text);
    if (m1 != null) {
      final sign = m1.group(1) ?? m1.group(2);
      final value = _parseLocalizedNumber(m1.group(3)!, m1.group(5));
      if (value != null) return _AmountExtraction(value, sign);
    }

    final m2 = afterRegex.firstMatch(text);
    if (m2 != null) {
      final sign = m2.group(1);
      final value = _parseLocalizedNumber(m2.group(2)!, m2.group(4));
      if (value != null) return _AmountExtraction(value, sign);
    }

    // Pattern 3: currencyless fallback ONLY when preceded by an explicit payment verb
    // and having mandatory 2 decimal digits (e.g. "PostePay: importo 14,50 presso Bar Centrale").
    final verbRegex = RegExp(
      r'''\b(?:importo|pagamento|spesa|addebito|operazione|acquisto|prelievo|accredito|bonifico|speso|pagato|ricevuto)\b(?:\s+(?:di|pari\s+a|:))?\s*([+-])?\s*(\d{1,3}(?:[.,'\s]\d{3})+|\d+)([.,])(\d{2})(?!\s*%|\d)''',
      caseSensitive: false,
    );
    final m3 = verbRegex.firstMatch(text);
    if (m3 != null) {
      final sign = m3.group(1);
      final value = _parseLocalizedNumber(m3.group(2)!, m3.group(4));
      if (value != null) return _AmountExtraction(value, sign);
    }

    return null;
  }

  static double? _parseLocalizedNumber(String intPart, String? fracPart) {
    final cleanedInt = intPart.replaceAll(RegExp(r'''[.,'\s]'''), '');
    if (fracPart == null || fracPart.isEmpty) {
      return double.tryParse(cleanedInt);
    }
    return double.tryParse('$cleanedInt.$fracPart');
  }

  static String _extractMerchant({
    required String title,
    required String body,
    required String fallbackAppName,
    required bool isExpense,
  }) {
    final text = body.isNotEmpty ? body : title;

    // Common Italian/English prepositions before merchant name (word-boundary anchored!)
    final patterns = [
      RegExp(
        r'\b(?:presso|esercente|beneficiario|a favore di|in favore di|da parte di|ordinante|at|from|to)\b\s+([A-Za-z0-9À-ÿ&.\-\*\x27# ]{2,55})',
        caseSensitive: false,
      ),
      RegExp(
        r'\b(?:pagato a|inviato a|ricevuto da|paid to|sent to|received from)\b\s+([A-Za-z0-9À-ÿ&.\-\*\x27# ]{2,55})',
        caseSensitive: false,
      ),
      // PostePay / Italian card notifications often use "su <ESERCENTE>" (excluding "su carta/postepay/conto/mastercard/visa")
      RegExp(
        r'\bsu\b\s+(?!(?:carta|la\s+carta|postepay|bancoposta|conto|circuito|mastercard|visa)\b)([A-Za-z0-9À-ÿ&.\-\*\x27# ]{2,55})',
        caseSensitive: false,
      ),
    ];

    for (final reg in patterns) {
      final match = reg.firstMatch(text);
      if (match != null) {
        final cleaned = _cleanMerchantName(match.group(1)!);
        if (cleaned.length >= 2) return cleaned;
      }
    }

    // Google Wallet / Samsung Wallet often put the merchant directly as notification title!
    final lowerTitle = title.toLowerCase();
    final isGenericTitle = lowerTitle.isEmpty ||
        lowerTitle.contains('bper') ||
        lowerTitle.contains('intesa') ||
        lowerTitle.contains('unicredit') ||
        lowerTitle.contains('revolut') ||
        lowerTitle.contains('postepay') ||
        lowerTitle.contains('poste italiane') ||
        lowerTitle == 'poste' ||
        lowerTitle.contains('bancoposta') ||
        lowerTitle.contains('fineco') ||
        lowerTitle.contains('samsung wallet') ||
        lowerTitle.contains('samsung pay') ||
        lowerTitle.contains('pagamento') ||
        lowerTitle.contains('addebito') ||
        lowerTitle.contains('operazione') ||
        lowerTitle.contains('transazione') ||
        lowerTitle.contains('notifica') ||
        lowerTitle.contains('avviso') ||
        lowerTitle.contains('autorizzazione') ||
        lowerTitle.contains('wallet');

    if (!isGenericTitle && title.trim().length >= 2 && title.trim().length <= 45) {
      return _cleanMerchantName(title);
    }

    return isExpense ? 'Pagamento $fallbackAppName' : 'Accredito $fallbackAppName';
  }

  /// True when [merchant] is a generic fallback label (e.g. "Pagamento Google Wallet").
  static bool isGenericMerchantName(String merchant) {
    final lower = merchant.trim().toLowerCase();
    return lower.isEmpty ||
        lower.startsWith('pagamento ') ||
        lower.startsWith('accredito ');
  }

  static String _cleanMerchantName(String raw) {
    var s = raw.trim();
    // Strip common POS / payment gateway prefixes (e.g. "SUMUP *BAR ROSSI", "SQ *CAFE", "POS CONAD")
    s = s.replaceFirst(
      RegExp(
        r'^(?:sumup|sq|square|paypal|iz|izettle|zettle|nexi|stripe|mypos|satispay)\s*[\*\-]\s*',
        caseSensitive: false,
      ),
      '',
    );
    s = s.replaceFirst(
      RegExp(r'^(?:pos|pagobancomat|bancomat)\s+', caseSensitive: false),
      '',
    );
    // Cut off trailing noise like "con carta", "il 12/05", "effettuata il", "in data", "****", "di €", "per €"
    s = s.replaceAll(
      RegExp(
        r'\s+(?:con\s+carta|con\s+la\s+(?:tua\s+)?carta|con\s+postepay|carta\s+\*|su\s+carta|effettuat[oa]\s+il|in\s+data|alle\s+ore|il\s+\d{1,2}[/-]\d{1,2}|del\s+\d{1,2}|di\s+€|per\s+€|€|\*\*\*\*).*$',
        caseSensitive: false,
      ),
      '',
    );
    // Strip trailing terminal / store numeric codes (e.g. "BAR ROSSI 042" or "CONAD #1234")
    s = s.replaceAll(RegExp(r'(?:\s+#?\d{2,6})+$'), '');
    s = s.replaceAll(RegExp(r'[\.,;:\-\s]+$'), '').trim();
    if (s.isEmpty) return '';
    // Title-case ALL CAPS merchant strings like "CONAD SUPERSTORE" -> "Conad Superstore"
    if (s == s.toUpperCase() && s.length > 3) {
      s = s
          .toLowerCase()
          .split(' ')
          .where((w) => w.isNotEmpty)
          .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
    }
    return s;
  }

  static RecurringExpense? _matchRecurringExpense({
    required String merchantKey,
    required String combinedLower,
    required double amount,
    required DateTime receivedAt,
    required List<RecurringExpense> activeRecurring,
    required Set<String> paidRecurringIdsThisMonth,
  }) {
    for (final rec in activeRecurring) {
      if (!rec.isActive || paidRecurringIdsThisMonth.contains(rec.id)) continue;

      final pattern = rec.effectiveMatchPattern;
      final tokens = pattern
          .split(RegExp(r'\s+'))
          .where((t) => t.length >= 3)
          .toList();

      final nameMatched = _hasWordBoundaryMatch(merchantKey, pattern) ||
          _hasWordBoundaryMatch(combinedLower, pattern) ||
          (tokens.isNotEmpty &&
              tokens.any((tok) =>
                  _hasWordBoundaryMatch(merchantKey, tok) ||
                  _hasWordBoundaryMatch(combinedLower, tok)));

      final amountDiffRatio = (amount - rec.amount).abs() / (rec.amount > 0 ? rec.amount : 1);
      final dueDate = rec.dueDateForMonth(receivedAt.year, receivedAt.month);
      final daysApart = (receivedAt.difference(dueDate).inDays).abs();
      final isGeneric = isGenericMerchantName(merchantKey);

      // Match if (name matches AND amount within 15%) OR (generic merchant with exact amount within 2 days of dueDate)
      if ((nameMatched && amountDiffRatio <= 0.15) ||
          (isGeneric && amountDiffRatio <= 0.005 && daysApart <= 2)) {
        return rec;
      }
    }
    return null;
  }
}

class _AmountExtraction {
  final double amount;
  final String? explicitSign;
  const _AmountExtraction(this.amount, this.explicitSign);
}
