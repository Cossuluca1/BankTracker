import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../providers/bank_tracker_provider.dart';
import '../screens/settings_screen.dart';
import '../screens/wifi_sync_screen.dart';

/// Shared AppBar actions: Wi-Fi LAN sync + discreet eye toggle + Settings gear.
List<Widget> buildGlobalAppBarActions(
  BuildContext context, {
  List<Widget> extra = const [],
}) {
  final provider = context.watch<BankTrackerProvider>();
  final l10n = context.l10n;
  return [
    ...extra,
    IconButton(
      icon: const Icon(Icons.wifi_tethering_rounded),
      tooltip: l10n.tooltipWifiSync,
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
      tooltip: provider.discreetMode
          ? l10n.tooltipShowAmounts
          : l10n.tooltipHideAmounts,
      onPressed: provider.toggleDiscreetMode,
    ),
    IconButton(
      icon: const Icon(Icons.settings_outlined),
      tooltip: l10n.tooltipSettings,
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        );
      },
    ),
  ];
}
