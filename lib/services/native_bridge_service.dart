import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/bank_source_app.dart';
import 'bank_notification_parser.dart';

class RawBankNotification {
  final String packageName;
  final String appName;
  final String title;
  final String body;
  final DateTime timestamp;
  final double? structuredAmount;
  final String? structuredMerchant;
  final bool? structuredIsExpense;
  final String? cardName;

  const RawBankNotification({
    required this.packageName,
    required this.appName,
    required this.title,
    required this.body,
    required this.timestamp,
    this.structuredAmount,
    this.structuredMerchant,
    this.structuredIsExpense,
    this.cardName,
  });

  bool get isStructuredApplePay =>
      structuredAmount != null &&
      structuredAmount! > 0 &&
      structuredMerchant != null &&
      structuredMerchant!.trim().isNotEmpty &&
      structuredIsExpense == null;

  bool get isStructuredQuickReply =>
      structuredAmount != null &&
      structuredAmount! > 0 &&
      structuredMerchant != null &&
      structuredMerchant!.trim().isNotEmpty &&
      structuredIsExpense != null;

  factory RawBankNotification.fromMap(Map<dynamic, dynamic> map) {
    final ts = (map['timestamp'] as num?)?.toInt();
    final parsedAmount = BankNotificationParser.parseStructuredAmount(
      map['structuredAmount'],
    );
    final rawMerchant = map['structuredMerchant']?.toString().trim();
    final rawIsExpense = map['structuredIsExpense'];
    final parsedIsExpense = rawIsExpense is bool ? rawIsExpense : null;
    final rawCard = map['cardName']?.toString().trim();
    return RawBankNotification(
      packageName: map['packageName']?.toString() ?? '',
      appName: map['appName']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      timestamp: ts != null
          ? DateTime.fromMillisecondsSinceEpoch(ts)
          : DateTime.now(),
      structuredAmount: parsedAmount,
      structuredMerchant:
          (rawMerchant != null && rawMerchant.isNotEmpty) ? rawMerchant : null,
      structuredIsExpense: parsedIsExpense,
      cardName: (rawCard != null && rawCard.isNotEmpty) ? rawCard : null,
    );
  }
}

class QuickEntryPayload {
  final bool isExpense;
  final String title;
  final String notes;
  final DateTime timestamp;
  final String sourceApp;

  const QuickEntryPayload({
    required this.isExpense,
    required this.title,
    required this.notes,
    required this.timestamp,
    required this.sourceApp,
  });

  static const String actionPrefix = 'quick_entry:';

  static QuickEntryPayload? tryParseAction(String action) {
    if (!action.startsWith(actionPrefix)) return null;
    final rawJson = action.substring(actionPrefix.length);
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) return null;
      final ts = (decoded['timestamp'] as num?)?.toInt();
      return QuickEntryPayload(
        isExpense: decoded['isExpense'] != false,
        title: decoded['title']?.toString().trim() ?? '',
        notes: decoded['notes']?.toString().trim() ?? '',
        timestamp: ts != null
            ? DateTime.fromMillisecondsSinceEpoch(ts)
            : DateTime.now(),
        sourceApp: decoded['sourceApp']?.toString().trim() ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}

class NotificationDiagnosticEntry {
  final String packageName;
  final String appName;
  final String title;
  final String body;
  final DateTime timestamp;
  final String status;

  const NotificationDiagnosticEntry({
    required this.packageName,
    required this.appName,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.status,
  });

  factory NotificationDiagnosticEntry.fromMap(Map<dynamic, dynamic> map) {
    final ts = (map['timestamp'] as num?)?.toInt();
    return NotificationDiagnosticEntry(
      packageName: map['packageName']?.toString() ?? '',
      appName: map['appName']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      timestamp: ts != null
          ? DateTime.fromMillisecondsSinceEpoch(ts)
          : DateTime.now(),
      status: map['status']?.toString() ?? 'captured',
    );
  }
}

/// Mobile platform bridge for Android NotificationListenerService + Android/iOS file pick & save.
class NativeBridgeService {
  static final NativeBridgeService instance = NativeBridgeService._init();
  NativeBridgeService._init();

  static const _methodChannel = MethodChannel('com.lucacossu.banktracker/native');
  static const _eventChannel = EventChannel('com.lucacossu.banktracker/notifications');
  static const _widgetEventChannel = EventChannel('com.lucacossu.banktracker/widget_actions');

  Stream<RawBankNotification>? _liveStream;
  Stream<String>? _widgetActionStream;

  bool get supportsBankNotificationListener => !kIsWeb && Platform.isAndroid;
  bool get supportsApplePayShortcuts => !kIsWeb && Platform.isIOS;
  bool get supportsAndroidHomeWidget => !kIsWeb && Platform.isAndroid;

  Stream<String> get widgetActions {
    if (!supportsAndroidHomeWidget) {
      return const Stream.empty();
    }
    _widgetActionStream ??= _widgetEventChannel
        .receiveBroadcastStream()
        .where((event) => event is String)
        .cast<String>();
    return _widgetActionStream!;
  }

  Future<String?> consumeInitialWidgetAction() async {
    if (!supportsAndroidHomeWidget) return null;
    try {
      return await _methodChannel.invokeMethod<String>('consumeInitialWidgetAction');
    } catch (_) {
      return null;
    }
  }

  Future<void> updateHomeWidget({
    required String spendableFormatted,
    required bool isNegative,
    required bool discreetMode,
    bool forceSyncHidden = false,
    String subtitle = 'Spendibile Reale',
  }) async {
    if (!supportsAndroidHomeWidget) return;
    try {
      await _methodChannel.invokeMethod('updateHomeWidget', {
        'spendableFormatted': spendableFormatted,
        'isNegative': isNegative,
        'discreetMode': discreetMode,
        'forceSyncHidden': forceSyncHidden,
        'subtitle': subtitle,
      });
    } catch (_) {}
  }

  Future<bool> hasNotificationListenerFeature() async {
    if (!supportsBankNotificationListener) return false;
    try {
      final res = await _methodChannel.invokeMethod<bool>('hasNotificationListenerFeature');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Stream<RawBankNotification> get liveNotifications {
    if (!supportsBankNotificationListener && !supportsApplePayShortcuts) {
      return const Stream.empty();
    }
    _liveStream ??= _eventChannel
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map((event) => RawBankNotification.fromMap(event as Map));
    return _liveStream!;
  }

  Future<bool> isNotificationListenerEnabled() async {
    if (!supportsBankNotificationListener) return false;
    try {
      final res = await _methodChannel.invokeMethod<bool>('isNotificationListenerEnabled');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isNotificationListenerConnected() async {
    if (!supportsBankNotificationListener) return false;
    try {
      final res = await _methodChannel.invokeMethod<bool>('isNotificationListenerConnected');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestNotificationListenerRebind() async {
    if (!supportsBankNotificationListener) return false;
    try {
      final res = await _methodChannel.invokeMethod<bool>('requestNotificationListenerRebind');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openNotificationListenerSettings() async {
    if (!supportsBankNotificationListener) return;
    try {
      await _methodChannel.invokeMethod('openNotificationListenerSettings');
    } catch (_) {}
  }

  Future<void> openAutostartOrAppSettings() async {
    if (!supportsBankNotificationListener) return;
    try {
      await _methodChannel.invokeMethod('openAutostartOrAppSettings');
    } catch (_) {}
  }

  Future<void> syncNotificationConfig({
    required bool enabled,
    required Set<String> monitoredPackages,
    bool promptWhenAmountMissing = true,
    String languageCode = 'it',
  }) async {
    if (!supportsBankNotificationListener) return;
    try {
      await _methodChannel.invokeMethod('setNotificationConfig', {
        'enabled': enabled,
        'packages': monitoredPackages.toList(),
        'promptWhenAmountMissing': promptWhenAmountMissing,
        'languageCode': languageCode,
      });
    } catch (_) {}
  }

  Future<List<RawBankNotification>> drainPendingNotifications() async {
    if (!supportsBankNotificationListener && !supportsApplePayShortcuts) {
      return [];
    }
    try {
      final res = await _methodChannel.invokeMethod<List<dynamic>>('drainPendingNotifications');
      if (res == null) return [];
      return res
          .whereType<Map>()
          .map(RawBankNotification.fromMap)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<NotificationDiagnosticEntry>> getNotificationDiagnosticLog() async {
    if (!supportsBankNotificationListener) return [];
    try {
      final res = await _methodChannel
          .invokeMethod<List<dynamic>>('getNotificationDiagnosticLog');
      if (res == null) return [];
      return res
          .whereType<Map>()
          .map(NotificationDiagnosticEntry.fromMap)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> clearNotificationDiagnosticLog() async {
    if (!supportsBankNotificationListener) return;
    try {
      await _methodChannel.invokeMethod('clearNotificationDiagnosticLog');
    } catch (_) {}
  }

  Future<List<InstalledAppInfo>> getInstalledApps() async {
    if (!supportsBankNotificationListener) return [];
    try {
      final res = await _methodChannel.invokeMethod<List<dynamic>>('getInstalledApps');
      if (res == null) return [];
      return res
          .whereType<Map>()
          .map(InstalledAppInfo.fromMap)
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Picks a UTF-8 text file (CSV or JSON). Returns file contents or null if cancelled.
  Future<String?> pickTextFile({String dialogTitle = 'Seleziona file'}) async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        return await _methodChannel.invokeMethod<String>('pickTextFile');
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Saves text content (JSON backup or CSV export). Returns saved path/URI or null if cancelled.
  Future<String?> saveTextFile({
    required String fileName,
    required String mimeType,
    required String content,
  }) async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        return await _methodChannel.invokeMethod<String>('saveTextFile', {
          'fileName': fileName,
          'mimeType': mimeType,
          'content': content,
        });
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
