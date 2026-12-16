import 'dart:io';

import 'package:duotrap/models/game_models.dart';

class HostIpCandidate {
  const HostIpCandidate({
    required this.interfaceName,
    required this.address,
    required this.score,
  });

  final String interfaceName;
  final String address;
  final int score;
}

class JoinEndpoint {
  const JoinEndpoint({
    required this.host,
    required this.port,
    required this.pin,
  });

  final String host;
  final int port;
  final String pin;

  Uri toWebSocketUri() => Uri(
    scheme: 'ws',
    host: host,
    port: port,
    queryParameters: {'pin': pin},
  );

  String toQrPayload() => toWebSocketUri().toString();

  static JoinEndpoint? tryParseQr(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'ws' && uri.scheme != 'wss') ||
        uri.host.isEmpty) {
      return null;
    }
    final pin = uri.queryParameters['pin']?.trim() ?? '';
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) return null;
    final port = uri.hasPort ? uri.port : GameConstants.defaultPort;
    return JoinEndpoint(host: uri.host, port: port, pin: pin);
  }

  static JoinEndpoint? tryParseManual({
    required String hostInput,
    required String pinInput,
    int defaultPort = GameConstants.defaultPort,
  }) {
    final pin = pinInput.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) return null;

    var rawHost = hostInput.trim();
    if (rawHost.isEmpty) return null;

    if (rawHost.startsWith('ws://') || rawHost.startsWith('wss://')) {
      final uri = Uri.tryParse(rawHost);
      if (uri == null || uri.host.isEmpty) return null;
      return JoinEndpoint(
        host: uri.host,
        port: uri.hasPort ? uri.port : defaultPort,
        pin: uri.queryParameters['pin'] ?? pin,
      );
    }

    var port = defaultPort;
    if (rawHost.contains(':')) {
      final parts = rawHost.split(':');
      if (parts.length != 2) return null;
      rawHost = parts[0].trim();
      final parsedPort = int.tryParse(parts[1].trim());
      if (parsedPort == null || parsedPort <= 0 || parsedPort > 65535) {
        return null;
      }
      port = parsedPort;
    }

    if (rawHost.isEmpty) return null;
    return JoinEndpoint(host: rawHost, port: port, pin: pin);
  }
}

/// Detects the phone's local Wi-Fi hotspot IPv4 address (e.g. `192.168.43.1`
/// on Android, `172.20.10.1` on iOS, `192.168.137.1` on Windows/tethering).
class HotspotIpService {
  static Future<List<HostIpCandidate>> detectCandidateIps() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );
      final candidates = <HostIpCandidate>[];
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final ip = addr.address;
          final score = scoreCandidate(iface.name, ip);
          candidates.add(
            HostIpCandidate(
              interfaceName: iface.name,
              address: ip,
              score: score,
            ),
          );
        }
      }
      candidates.sort((a, b) => b.score.compareTo(a.score));
      return candidates;
    } catch (_) {
      return const [];
    }
  }

  static Future<String> detectPrimaryHotspotIp() async {
    final candidates = await detectCandidateIps();
    if (candidates.isNotEmpty) return candidates.first.address;
    return Platform.isIOS ? '172.20.10.1' : '192.168.43.1';
  }

  static int scoreCandidate(String interfaceName, String ip) {
    final name = interfaceName.toLowerCase();
    var score = 0;

    // Exact standard mobile hotspot gateway IPs.
    if (ip == '192.168.43.1') score += 200; // Android Wi-Fi hotspot
    if (ip == '172.20.10.1') score += 200; // iOS Personal Hotspot
    if (ip == '192.168.137.1') score += 160; // Windows Mobile Hotspot

    // Hotspot / AP / Wi-Fi interface hints.
    if (name.contains('ap') || name.contains('hotspot')) score += 90;
    if (name.contains('bridge')) score += 85; // iOS Personal Hotspot bridge100
    if (name.contains('wlan') || name.contains('wi-fi') || name == 'en0') {
      score += 70;
    }

    // Standard private LAN subnets.
    if (ip.startsWith('192.168.')) score += 45;
    if (ip.startsWith('172.')) score += 35;
    if (ip.startsWith('10.')) score += 25;

    // Deprioritize cellular / VPN / virtual / link-local interfaces.
    if (name.contains('rmnet') ||
        name.contains('pdp_ip') ||
        name.contains('ccmni') ||
        name.contains('tun') ||
        name.contains('utun') ||
        name.contains('vpn') ||
        name.contains('vethernet') ||
        name.contains('wsl') ||
        name.contains('hyper-v') ||
        name.contains('virtualbox') ||
        name.contains('vmware') ||
        name.contains('docker')) {
      score -= 100;
    }
    if (ip.startsWith('169.254.')) score -= 120;

    return score;
  }
}
