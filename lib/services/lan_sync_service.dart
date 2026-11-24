import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

class DiscoveredPeer {
  final String name;
  final String host;
  final int port;
  final DateTime lastSeen;

  const DiscoveredPeer({
    required this.name,
    required this.host,
    required this.port,
    required this.lastSeen,
  });

  String get address => '$host:$port';
}

class SyncResult {
  final bool success;
  final String message;
  final int mergedTransactions;
  final int mergedRecurring;
  final int mergedSavingsPots;

  const SyncResult({
    required this.success,
    required this.message,
    this.mergedTransactions = 0,
    this.mergedRecurring = 0,
    this.mergedSavingsPots = 0,
  });
}

typedef SnapshotProvider = Future<Map<String, dynamic>> Function();
typedef SnapshotMerger = Future<SyncResult> Function(Map<String, dynamic> incoming);

/// 100% offline LAN Wi-Fi peer-to-peer sync between Android and Linux Desktop.
/// Uses pure dart:io (HttpServer + HttpClient + UDP LAN discovery) with a 6-digit session PIN.
class LanSyncService {
  static const int defaultHttpPort = 45821;
  static const int discoveryUdpPort = 45822;
  static const String _pinHeader = 'x-banktracker-pin';

  HttpServer? _server;
  RawDatagramSocket? _beaconSocket;
  Timer? _beaconTimer;
  RawDatagramSocket? _discoverySocket;

  String? _activePin;
  String? _localIp;
  int? _boundPort;

  bool get isHosting => _server != null;
  String? get activePin => _activePin;
  String? get localIp => _localIp;
  int? get boundPort => _boundPort;
  String? get hostAddress =>
      (_localIp != null && _boundPort != null) ? '$_localIp:$_boundPort' : null;

  static String get defaultDeviceName {
    if (Platform.isAndroid) return 'Android BankTracker';
    if (Platform.isIOS) return 'iPhone BankTracker';
    if (Platform.isLinux) return 'Linux Desktop';
    return Platform.operatingSystem;
  }

  /// Resolves the best private LAN IPv4 address of this device.
  static Future<String> resolveLocalIpv4() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      String? fallback;
      for (final iface in interfaces) {
        final lowerName = iface.name.toLowerCase();
        // Skip docker/virtual bridges if real Wi-Fi/Ethernet exists
        final isVirtual = lowerName.startsWith('docker') ||
            lowerName.startsWith('br-') ||
            lowerName.startsWith('virbr') ||
            lowerName.startsWith('veth') ||
            lowerName.startsWith('tun');
        for (final addr in iface.addresses) {
          final ip = addr.address;
          if (ip.startsWith('127.')) continue;
          if (!isVirtual &&
              (ip.startsWith('192.168.') ||
                  ip.startsWith('10.') ||
                  ip.startsWith('172.'))) {
            return ip;
          }
          fallback ??= ip;
        }
      }
      if (fallback != null) return fallback;
    } catch (_) {}
    return '127.0.0.1';
  }

  static String _generatePin() {
    final rng = Random.secure();
    final num = 100000 + rng.nextInt(900000);
    return num.toString();
  }

  /// Starts Host mode: binds local HTTP server, generates 6-digit PIN, and broadcasts UDP presence.
  Future<({String ip, int port, String pin})> startHosting({
    required SnapshotProvider getLocalSnapshot,
    required SnapshotMerger mergeIncomingSnapshot,
    void Function(String statusMessage)? onPeerSynced,
    int? portOverride,
  }) async {
    await stopHosting();

    _localIp = await resolveLocalIpv4();
    _activePin = _generatePin();

    try {
      _server = await HttpServer.bind(
        InternetAddress.anyIPv4,
        portOverride ?? defaultHttpPort,
        shared: true,
      );
    } catch (_) {
      // Fallback to OS-assigned free port
      _server = await HttpServer.bind(InternetAddress.anyIPv4, 0, shared: true);
    }
    _boundPort = _server!.port;

    _server!.listen((HttpRequest request) async {
      try {
        await _handleRequest(
          request,
          getLocalSnapshot: getLocalSnapshot,
          mergeIncomingSnapshot: mergeIncomingSnapshot,
          onPeerSynced: onPeerSynced,
        );
      } catch (e) {
        try {
          request.response
            ..statusCode = HttpStatus.internalServerError
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'error': e.toString()}));
          await request.response.close();
        } catch (_) {}
      }
    });

    // Start lightweight UDP discovery beacon (never includes PIN or data!)
    await _startUdpBeacon(_boundPort!);

    return (ip: _localIp!, port: _boundPort!, pin: _activePin!);
  }

  Future<void> _handleRequest(
    HttpRequest request, {
    required SnapshotProvider getLocalSnapshot,
    required SnapshotMerger mergeIncomingSnapshot,
    void Function(String statusMessage)? onPeerSynced,
  }) async {
    if (request.uri.path == '/ping' && request.method == 'GET') {
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({
          'app': 'BankTracker',
          'device': defaultDeviceName,
          'port': _boundPort,
        }));
      await request.response.close();
      return;
    }

    if (request.uri.path != '/sync' || request.method != 'POST') {
      request.response
        ..statusCode = HttpStatus.notFound
        ..write('Not found');
      await request.response.close();
      return;
    }

    final providedPin = request.headers.value(_pinHeader)?.replaceAll(' ', '') ?? '';
    if (_activePin == null || providedPin != _activePin) {
      request.response
        ..statusCode = HttpStatus.unauthorized
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'error': 'PIN non valido'}));
      await request.response.close();
      return;
    }

    final body = await utf8.decoder.bind(request).join();
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      request.response
        ..statusCode = HttpStatus.badRequest
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'error': 'Payload non valido'}));
      await request.response.close();
      return;
    }

    // 1. Merge incoming client snapshot into our local DB
    final mergeResult = await mergeIncomingSnapshot(decoded);

    // 2. Export our newly merged snapshot back to the client so both sides match 100%
    final mergedSnapshot = await getLocalSnapshot();
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(mergedSnapshot));
    await request.response.close();

    final peerName = decoded['deviceName']?.toString() ?? 'altro dispositivo';
    onPeerSynced?.call(
      'Sincronizzato con $peerName (${mergeResult.mergedTransactions} movimenti, ${mergeResult.mergedRecurring} fisse, ${mergeResult.mergedSavingsPots} salvadanai)',
    );
  }

  Future<void> _startUdpBeacon(int httpPort) async {
    try {
      _beaconSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _beaconSocket!.broadcastEnabled = true;

      final payload = utf8.encode(jsonEncode({
        'app': 'BankTracker',
        'name': defaultDeviceName,
        'port': httpPort,
      }));

      void sendOnce() {
        try {
          _beaconSocket?.send(
            payload,
            InternetAddress('255.255.255.255'),
            discoveryUdpPort,
          );
        } catch (_) {}
      }

      sendOnce();
      _beaconTimer = Timer.periodic(const Duration(seconds: 2), (_) => sendOnce());
    } catch (_) {
      // Broadcast may be unavailable in some networks; manual IP entry still works!
    }
  }

  Future<void> stopHosting() async {
    _beaconTimer?.cancel();
    _beaconTimer = null;
    _beaconSocket?.close();
    _beaconSocket = null;
    await _server?.close(force: true);
    _server = null;
    _activePin = null;
    _boundPort = null;
  }

  /// Listens for nearby BankTracker hosts on the same Wi-Fi LAN.
  Future<Stream<List<DiscoveredPeer>>> startDiscovery() async {
    stopDiscovery();
    final controller = StreamController<List<DiscoveredPeer>>.broadcast();
    final peers = <String, DiscoveredPeer>{};
    final myIp = await resolveLocalIpv4();

    try {
      _discoverySocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryUdpPort,
        reuseAddress: true,
      );
      _discoverySocket!.listen((event) {
        if (event != RawSocketEvent.read) return;
        final dg = _discoverySocket?.receive();
        if (dg == null) return;
        final senderIp = dg.address.address;
        if (senderIp == myIp) return; // Ignore ourselves

        try {
          final decoded = jsonDecode(utf8.decode(dg.data));
          if (decoded is Map && decoded['app'] == 'BankTracker') {
            final port = (decoded['port'] as num?)?.toInt() ?? defaultHttpPort;
            final name = decoded['name']?.toString() ?? 'BankTracker';
            final key = '$senderIp:$port';
            peers[key] = DiscoveredPeer(
              name: name,
              host: senderIp,
              port: port,
              lastSeen: DateTime.now(),
            );
            // Drop stale peers > 10s
            final cutoff = DateTime.now().subtract(const Duration(seconds: 10));
            peers.removeWhere((_, p) => p.lastSeen.isBefore(cutoff));
            if (!controller.isClosed) {
              controller.add(peers.values.toList());
            }
          }
        } catch (_) {}
      });
    } catch (_) {
      // UDP port busy or blocked -> user can still connect directly by IP!
    }

    return controller.stream;
  }

  void stopDiscovery() {
    _discoverySocket?.close();
    _discoverySocket = null;
  }

  /// Client mode: sends local snapshot to [host]:[port] authenticated with [pin],
  /// receives merged snapshot, and merges it locally so BOTH devices become identical!
  Future<SyncResult> syncWithHost({
    required String host,
    required int port,
    required String pin,
    required SnapshotProvider getLocalSnapshot,
    required SnapshotMerger mergeIncomingSnapshot,
  }) async {
    final cleanedHost = host.trim();
    final cleanedPin = pin.replaceAll(RegExp(r'\s+'), '');
    if (cleanedHost.isEmpty || cleanedPin.length != 6) {
      return const SyncResult(
        success: false,
        message: 'Inserisci un indirizzo IP valido e il PIN a 6 cifre.',
      );
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final localSnapshot = await getLocalSnapshot();
      final uri = Uri.http('$cleanedHost:$port', '/sync');
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.json;
      request.headers.set(_pinHeader, cleanedPin);
      request.write(jsonEncode(localSnapshot));

      final response = await request.close().timeout(const Duration(seconds: 15));
      final respBody = await utf8.decoder.bind(response).join();

      if (response.statusCode == HttpStatus.unauthorized) {
        return const SyncResult(
          success: false,
          message: 'PIN errato. Controlla le 6 cifre mostrate sull\'altro dispositivo.',
        );
      }

      if (response.statusCode != HttpStatus.ok) {
        return SyncResult(
          success: false,
          message: 'Errore dal dispositivo remoto (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(respBody);
      if (decoded is! Map<String, dynamic>) {
        return const SyncResult(
          success: false,
          message: 'Risposta non valida dal dispositivo remoto.',
        );
      }

      final merged = await mergeIncomingSnapshot(decoded);
      return SyncResult(
        success: true,
        message:
            'Sincronizzazione completata! (${merged.mergedTransactions} movimenti, ${merged.mergedRecurring} fisse, ${merged.mergedSavingsPots} salvadanai allineati)',
        mergedTransactions: merged.mergedTransactions,
        mergedRecurring: merged.mergedRecurring,
        mergedSavingsPots: merged.mergedSavingsPots,
      );
    } on SocketException catch (e) {
      return SyncResult(
        success: false,
        message:
            'Impossibile raggiungere $cleanedHost:$port sulla rete Wi-Fi (${e.osError?.message ?? e.message}). Verifica che entrambi siano sullo stesso Wi-Fi.',
      );
    } on TimeoutException {
      return SyncResult(
        success: false,
        message: 'Timeout di connessione verso $cleanedHost:$port.',
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Errore sincronizzazione: $e',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<void> dispose() async {
    await stopHosting();
    stopDiscovery();
  }
}
