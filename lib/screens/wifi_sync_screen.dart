import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../providers/bank_tracker_provider.dart';
import '../services/lan_sync_service.dart';
import '../theme/app_theme.dart';

class WifiSyncScreen extends StatefulWidget {
  const WifiSyncScreen({super.key});

  @override
  State<WifiSyncScreen> createState() => _WifiSyncScreenState();
}

class _WifiSyncScreenState extends State<WifiSyncScreen> {
  final LanSyncService _syncService = LanSyncService();
  final _hostCtrl = TextEditingController();
  final _portCtrl = TextEditingController(text: '${LanSyncService.defaultHttpPort}');
  final _pinCtrl = TextEditingController();

  bool _isHostTab = true;
  bool _isSyncing = false;
  String? _statusMessage;
  bool _statusIsError = false;

  StreamSubscription<List<DiscoveredPeer>>? _discoverySub;
  List<DiscoveredPeer> _peers = [];

  @override
  void initState() {
    super.initState();
    final provider = context.read<BankTrackerProvider>();
    if (provider.lastSyncHost.isNotEmpty) {
      _hostCtrl.text = provider.lastSyncHost;
    }
    _startDiscovery();
  }

  @override
  void dispose() {
    _discoverySub?.cancel();
    _syncService.dispose();
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _startDiscovery() async {
    _discoverySub?.cancel();
    final stream = await _syncService.startDiscovery();
    _discoverySub = stream.listen((list) {
      if (mounted) {
        setState(() => _peers = list);
      }
    });
  }

  Future<void> _toggleHost() async {
    final provider = context.read<BankTrackerProvider>();
    if (_syncService.isHosting) {
      await _syncService.stopHosting();
      if (mounted) {
        setState(() {
          _statusMessage = 'Modalità ricezione interrotta.';
          _statusIsError = false;
        });
      }
      return;
    }

    try {
      final info = await _syncService.startHosting(
        getLocalSnapshot: provider.exportSyncSnapshot,
        mergeIncomingSnapshot: provider.mergeSyncSnapshot,
        onPeerSynced: (msg) {
          if (mounted) {
            setState(() {
              _statusMessage = msg;
              _statusIsError = false;
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          _statusMessage =
              'In ascolto su ${info.ip}:${info.port}. Inserisci questo IP e il PIN sull\'altro dispositivo.';
          _statusIsError = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Impossibile avviare il server locale: $e';
          _statusIsError = true;
        });
      }
    }
  }

  Future<void> _runClientSync() async {
    final provider = context.read<BankTrackerProvider>();
    final host = _hostCtrl.text.trim();
    final port = int.tryParse(_portCtrl.text.trim()) ?? LanSyncService.defaultHttpPort;
    final pin = _pinCtrl.text.trim();

    setState(() {
      _isSyncing = true;
      _statusMessage = 'Connessione a $host:$port in corso...';
      _statusIsError = false;
    });

    await provider.saveLastSyncHost(host);

    final result = await _syncService.syncWithHost(
      host: host,
      port: port,
      pin: pin,
      getLocalSnapshot: provider.exportSyncSnapshot,
      mergeIncomingSnapshot: provider.mergeSyncSnapshot,
    );

    if (mounted) {
      setState(() {
        _isSyncing = false;
        _statusMessage = result.message;
        _statusIsError = !result.success;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final lastSynced = provider.lastSyncedAt;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.wifiSyncScreenTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
            children: [
              // Privacy & overview banner
              Card(
                color: AppColors.emerald.withValues(alpha: 0.09),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: AppColors.emerald.withValues(alpha: 0.3)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppColors.emerald,
                        child: Icon(Icons.wifi_tethering_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sincronizzazione Diretta iOS / Android ↔ Linux',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '100% sulla tua rete Wi-Fi di casa, zero cloud. Entrambi i dispositivi si uniscono senza duplicati.',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (lastSynced != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Ultima sync: ${DateFormat('dd/MM/yyyy HH:mm').format(lastSynced)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Mode switcher
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.hostModeTab),
                    icon: const Icon(Icons.podcasts_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.clientModeTab),
                    icon: const Icon(Icons.sync_rounded, size: 18),
                  ),
                ],
                selected: {_isHostTab},
                onSelectionChanged: (sel) => setState(() => _isHostTab = sel.first),
              ),
              const SizedBox(height: 16),

              if (_isHostTab) _buildHostCard(theme) else _buildClientCard(theme),

              if (_statusMessage != null) ...[
                const SizedBox(height: 14),
                Card(
                  color: (_statusIsError ? AppColors.expense : AppColors.emerald)
                      .withValues(alpha: 0.10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: (_statusIsError ? AppColors.expense : AppColors.emerald)
                          .withValues(alpha: 0.35),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          _statusIsError
                              ? Icons.error_outline_rounded
                              : Icons.check_circle_outline_rounded,
                          color: _statusIsError ? AppColors.expense : AppColors.emerald,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _statusMessage!,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.tips_and_updates_outlined, size: 18, color: AppColors.info),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          (!kIsWeb && Platform.isIOS)
                              ? 'Consiglio iPhone / iPad: consenti il permesso "Rete locale" quando richiesto da iOS. Se il dispositivo non compare in automatico, inserisci semplicemente l\'indirizzo IP e il PIN a 6 cifre mostrati sull\'Host.'
                              : 'Consiglio Fedora Linux: per evitare blocchi del firewall di Linux, avvia "Attendi Sync (Host)" sul telefono (iPhone o Android) e premi "Connetti" dal PC Linux. In un solo passaggio si aggiornano entrambi!',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHostCard(ThemeData theme) {
    final hosting = _syncService.isHosting;
    final pin = _syncService.activePin ?? '';
    final formattedPin = pin.length == 6
        ? '${pin.substring(0, 3)} ${pin.substring(3)}'
        : pin;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Apri questo dispositivo alla sincronizzazione',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Avvia la modalità Host su un dispositivo, poi apri "Connetti" sull\'altro e inserisci il PIN di sicurezza.',
              style: TextStyle(fontSize: 12.5, color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            if (hosting) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      'INDIRIZZO WI-FI LOCALE',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _syncService.hostAddress ?? '',
                          style: MoneyFormatter.tabular(const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          )),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          tooltip: 'Copia IP',
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: _syncService.localIp ?? ''),
                            );
                          },
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Text(
                      'PIN DI SICUREZZA (6 CIFRE)',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedPin,
                      style: MoneyFormatter.tabular(TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                        color: theme.colorScheme.primary,
                      )),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: hosting ? AppColors.expense : AppColors.emerald,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: Icon(hosting ? Icons.stop_rounded : Icons.podcasts_rounded),
              label: Text(
                hosting ? 'Interrompi Host' : 'Avvia Modalità Host',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: _toggleHost,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Connetti e sincronizza con l\'altro dispositivo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (_peers.isNotEmpty) ...[
              Text(
                'Dispositivi BankTracker trovati sul Wi-Fi:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              ..._peers.map((peer) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.devices_rounded, size: 18),
                      label: Text('${peer.name} (${peer.address})'),
                      onPressed: () {
                        setState(() {
                          _hostCtrl.text = peer.host;
                          _portCtrl.text = '${peer.port}';
                        });
                      },
                    ),
                  )),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _hostCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Indirizzo IP (es. 192.168.1.42)',
                      prefixIcon: Icon(Icons.wifi_rounded),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: _portCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Porta',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              style: MoneyFormatter.tabular(const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
              )),
              decoration: const InputDecoration(
                labelText: 'PIN a 6 cifre mostrato sull\'Host',
                prefixIcon: Icon(Icons.pin_outlined),
                hintText: '123456',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: _isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.sync_rounded),
              label: Text(
                _isSyncing ? 'Sincronizzazione...' : 'Sincronizza Ora',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: _isSyncing ? null : _runClientSync,
            ),
          ],
        ),
      ),
    );
  }
}
