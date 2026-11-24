import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bank_tracker_provider.dart';
import '../screens/settings_screen.dart';
import '../screens/wifi_sync_screen.dart';

/// Shared AppBar actions: Wi-Fi LAN sync + discreet eye toggle + Settings gear.
List<Widget> buildGlobalAppBarActions(
  BuildContext context, {
  List<Widget> extra = const [],
}) {
  final provider = context.watch<BankTrackerProvider>();
  return [
    ...extra,
    IconButton(
      icon: const Icon(Icons.wifi_tethering_rounded),
      tooltip: 'Sync Wi-Fi Locale (Android ↔ Linux)',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const WifiSyncScreen()),
        );
      },
    ),
    IconButton(
      icon: Icon(
        provider.discreetMode
            ? Icons.visibility_off_rounded
            : Icons.visibility_outlined,
      ),
      tooltip: provider.discreetMode ? 'Mostra importi' : 'Oscura importi',
      onPressed: provider.toggleDiscreetMode,
    ),
    IconButton(
      icon: const Icon(Icons.settings_outlined),
      tooltip: 'Impostazioni',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        );
      },
    ),
  ];
}
