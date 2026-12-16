import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/network/hotspot_ip_service.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({
    super.key,
    required this.session,
    required this.identityService,
    required this.initialIdentity,
  });

  final DuoTrapSessionController session;
  final PlayerIdentityService identityService;
  final PlayerIdentity initialIdentity;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _hostIpController;
  late final TextEditingController _pinController;
  late String _avatar;

  bool _scannerMode = false;
  bool _connecting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialIdentity.name);
    _hostIpController = TextEditingController(text: '192.168.43.1');
    _pinController = TextEditingController();
    _avatar = widget.initialIdentity.avatar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostIpController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _connectWithEndpoint(JoinEndpoint endpoint) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter your player nickname first.');
      return;
    }

    setState(() {
      _connecting = true;
      _error = null;
      _scannerMode = false;
    });

    await widget.identityService.saveProfile(name: name, avatar: _avatar);
    final ok = await widget.session.joinGame(
      endpoint: endpoint,
      playerId: widget.initialIdentity.playerId,
      name: name,
      avatar: _avatar,
    );
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _connecting = false;
        _error = widget.session.lastError ?? 'Could not connect to Host.';
      });
    }
  }

  void _submitManual() {
    final endpoint = JoinEndpoint.tryParseManual(
      hostInput: _hostIpController.text,
      pinInput: _pinController.text,
    );
    if (endpoint == null) {
      setState(
        () => _error = 'Enter a valid Host IP and 4-digit PIN (e.g. 4829).',
      );
      return;
    }
    _connectWithEndpoint(endpoint);
  }

  void _onQrDetected(BarcodeCapture capture) {
    if (_connecting) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final endpoint = JoinEndpoint.tryParseQr(raw);
      if (endpoint != null) {
        _hostIpController.text = '${endpoint.host}:${endpoint.port}';
        _pinController.text = endpoint.pin;
        _connectWithEndpoint(endpoint);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join DuoTrap')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: DuoTrapColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: DuoTrapColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '1. Your Profile',
                      style: TextStyle(
                        color: DuoTrapColors.grenadinePink,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('join_name_field'),
                      controller: _nameController,
                      maxLength: 18,
                      style: const TextStyle(
                        color: DuoTrapColors.grenadinePink,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Nickname',
                        hintText: 'e.g. Sam',
                        counterStyle: TextStyle(color: DuoTrapColors.mutedText),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: DuoTrapCatalog.avatars.map((item) {
                        final selected = item.id == _avatar;
                        return ChoiceChip(
                          label: Text(item.label),
                          avatar: Icon(
                            item.icon,
                            size: 16,
                            color: selected
                                ? DuoTrapColors.deepIndigo
                                : DuoTrapColors.grenadinePink,
                          ),
                          selected: selected,
                          selectedColor: DuoTrapColors.grenadinePink,
                          backgroundColor: DuoTrapColors.surfaceElevated,
                          labelStyle: TextStyle(
                            color: selected
                                ? DuoTrapColors.deepIndigo
                                : DuoTrapColors.grenadinePink,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          side: BorderSide(
                            color: selected
                                ? DuoTrapColors.grenadinePink
                                : DuoTrapColors.borderSubtle,
                          ),
                          onSelected: (_) => setState(() => _avatar = item.id),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _ModeTabButton(
                      label: 'PIN & IP',
                      icon: Icons.dialpad_rounded,
                      selected: !_scannerMode,
                      onTap: () => setState(() => _scannerMode = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeTabButton(
                      label: 'Scan QR Code',
                      icon: Icons.qr_code_scanner_rounded,
                      selected: _scannerMode,
                      onTap: () => setState(() => _scannerMode = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_scannerMode)
                Container(
                  height: 290,
                  decoration: BoxDecoration(
                    color: DuoTrapColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: DuoTrapColors.grenadinePink,
                      width: 2,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      MobileScanner(
                        onDetect: _onQrDetected,
                        errorBuilder: (context, error) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'Camera scanner unavailable (${error.errorCode.name}). Use PIN & IP mode above.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: DuoTrapColors.grenadinePink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: DuoTrapColors.grenadinePink,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: DuoTrapColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '2. Connect to Host Hotspot',
                        style: TextStyle(
                          color: DuoTrapColors.grenadinePink,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Connect to the Host phone\'s Wi-Fi hotspot first, then enter the IP & 4-digit PIN.',
                        style: TextStyle(
                          color: DuoTrapColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('join_host_ip_field'),
                        controller: _hostIpController,
                        style: const TextStyle(
                          color: DuoTrapColors.grenadinePink,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Host IP (or IP:Port)',
                          hintText: '192.168.43.1',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ActionChip(
                            label: const Text('Android (192.168.43.1)'),
                            backgroundColor: DuoTrapColors.surfaceElevated,
                            side: BorderSide(color: DuoTrapColors.borderSubtle),
                            labelStyle: const TextStyle(
                              color: DuoTrapColors.grenadinePink,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                            onPressed: () =>
                                _hostIpController.text = '192.168.43.1',
                          ),
                          ActionChip(
                            label: const Text('iOS (172.20.10.1)'),
                            backgroundColor: DuoTrapColors.surfaceElevated,
                            side: BorderSide(color: DuoTrapColors.borderSubtle),
                            labelStyle: const TextStyle(
                              color: DuoTrapColors.grenadinePink,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                            onPressed: () =>
                                _hostIpController.text = '172.20.10.1',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('join_pin_field'),
                        controller: _pinController,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        style: const TextStyle(
                          color: DuoTrapColors.grenadinePink,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6,
                          fontSize: 20,
                        ),
                        decoration: InputDecoration(
                          labelText: '4-Digit Room PIN',
                          hintText: '4829',
                          counterStyle: TextStyle(color: DuoTrapColors.mutedText),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        key: const Key('join_connect_button'),
                        onPressed: _connecting ? null : _submitManual,
                        child: _connecting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: DuoTrapColors.deepIndigo,
                                ),
                              )
                            : const Text('Connect to Room'),
                      ),
                    ],
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DuoTrapColors.grenadinePink),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: DuoTrapColors.grenadinePink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? DuoTrapColors.grenadinePink
              : DuoTrapColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: DuoTrapColors.grenadinePink),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? DuoTrapColors.deepIndigo
                  : DuoTrapColors.grenadinePink,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? DuoTrapColors.deepIndigo
                    : DuoTrapColors.grenadinePink,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
