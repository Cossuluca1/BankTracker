import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/bank_source_app.dart';

class RawBankNotification {
  final String packageName;
  final String appName;
  final String title;
  final String body;
  final DateTime timestamp;

  const RawBankNotification({
    required this.packageName,
    required this.appName,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  factory RawBankNotification.fromMap(Map<dynamic, dynamic> map) {
    final ts = (map['timestamp'] as num?)?.toInt();
    return RawBankNotification(
      packageName: map['packageName']?.toString() ?? '',
      appName: map['appName']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      timestamp: ts != null
          ? DateTime.fromMillisecondsSinceEpoch(ts)
          : DateTime.now(),
    );
  }
}

/// Cross-platform bridge for Android NotificationListenerService + Android/iOS/Linux file pick & save.
class NativeBridgeService {
  static final NativeBridgeService instance = NativeBridgeService._init();
  NativeBridgeService._init();

  static const _methodChannel = MethodChannel('com.lucacossu.banktracker/native');
  static const _eventChannel = EventChannel('com.lucacossu.banktracker/notifications');
  static const _widgetEventChannel = EventChannel('com.lucacossu.banktracker/widget_actions');

  Stream<RawBankNotification>? _liveStream;
  Stream<String>? _widgetActionStream;

  bool get supportsBankNotificationListener => !kIsWeb && Platform.isAndroid;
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
    if (!supportsBankNotificationListener) {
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
  }) async {
    if (!supportsBankNotificationListener) return;
    try {
      await _methodChannel.invokeMethod('setNotificationConfig', {
        'enabled': enabled,
        'packages': monitoredPackages.toList(),
      });
    } catch (_) {}
  }

  Future<List<RawBankNotification>> drainPendingNotifications() async {
    if (!supportsBankNotificationListener) return [];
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
    if (!kIsWeb && Platform.isLinux) {
      final path = await _linuxPickPath(save: false, title: dialogTitle);
      if (path == null || path.isEmpty) return null;
      final file = File(path);
      if (await file.exists()) {
        return await file.readAsString();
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
    if (!kIsWeb && Platform.isLinux) {
      final picked = await _linuxPickPath(
        save: true,
        title: 'Salva $fileName',
        defaultFileName: fileName,
      );
      if (picked != null && picked.isNotEmpty) {
        final file = File(picked);
        await file.writeAsString(content);
        return file.path;
      }
      // Fallback: save cleanly into ~/BankTracker_Exports/
      final home = Platform.environment['HOME'] ?? '/tmp';
      final dir = Directory('$home/BankTracker_Exports');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final fallback = File('${dir.path}/$fileName');
      await fallback.writeAsString(content);
      return fallback.path;
    }
    return null;
  }

  Future<String?> _linuxPickPath({
    required bool save,
    required String title,
    String? defaultFileName,
  }) async {
    try {
      final args = <String>[
        '--file-selection',
        '--title=$title',
        if (save) '--save',
        if (save) '--confirm-overwrite',
        if (save && defaultFileName != null) '--filename=$defaultFileName',
      ];
      final res = await Process.run('zenity', args);
      if (res.exitCode == 0) {
        return res.stdout.toString().trim();
      }
    } catch (_) {
      // Try kdialog if zenity isn't installed
      try {
        final res = await Process.run(
          'kdialog',
          save
              ? ['--getsavefilename', defaultFileName ?? 'export.txt']
              : ['--getopenfilename', '.'],
        );
        if (res.exitCode == 0) {
          return res.stdout.toString().trim();
        }
      } catch (_) {}
    }
    return null;
  }
}
