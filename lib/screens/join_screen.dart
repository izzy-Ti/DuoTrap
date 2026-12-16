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
      setState(() => _error = 'Enter your nickname first.');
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
        () => _error = 'Enter a valid Host IP and 4-digit PIN.',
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
      appBar: AppBar(title: const Text('JOIN ROOM')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              key: const Key('join_name_field'),
              controller: _nameController,
              maxLength: 18,
              style: const TextStyle(
                color: DuoTrapColors.volt,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
              decoration: const InputDecoration(
                labelText: 'NICKNAME',
                hintText: 'Sam',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: DuoTrapCatalog.avatars.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = DuoTrapCatalog.avatars[index];
                  final selected = item.id == _avatar;
                  return InkWell(
                    onTap: () => setState(() => _avatar = item.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? DuoTrapColors.volt
                            : DuoTrapColors.black,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: DuoTrapColors.volt, width: 2),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item.icon,
                            size: 18,
                            color: selected
                                ? DuoTrapColors.black
                                : DuoTrapColors.volt,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.label.toUpperCase(),
                            style: TextStyle(
                              color: selected
                                  ? DuoTrapColors.black
                                  : DuoTrapColors.volt,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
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
                    label: 'SCAN QR',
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
                height: 300,
                decoration: BoxDecoration(
                  color: DuoTrapColors.black,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: DuoTrapColors.volt, width: 2.5),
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
                            'Camera unavailable (${error.errorCode.name}). Use PIN & IP.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: DuoTrapColors.volt,
                              fontWeight: FontWeight.w900,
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
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: DuoTrapColors.volt,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              TextField(
                key: const Key('join_host_ip_field'),
                controller: _hostIpController,
                style: const TextStyle(
                  color: DuoTrapColors.volt,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
                decoration: const InputDecoration(
                  labelText: 'HOST IP',
                  hintText: '192.168.43.1',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          _hostIpController.text = '192.168.43.1',
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                      child: const Text('ANDROID • 192.168.43.1'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          _hostIpController.text = '172.20.10.1',
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                      child: const Text('IOS • 172.20.10.1'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('join_pin_field'),
                controller: _pinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DuoTrapColors.volt,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 10,
                  fontSize: 28,
                ),
                decoration: const InputDecoration(
                  labelText: '4-DIGIT PIN',
                  hintText: '4829',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                key: const Key('join_connect_button'),
                onPressed: _connecting ? null : _submitManual,
                child: _connecting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: DuoTrapColors.black,
                        ),
                      )
                    : const Text('CONNECT'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: DuoTrapColors.volt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: DuoTrapColors.black,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ],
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? DuoTrapColors.volt : DuoTrapColors.black,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: DuoTrapColors.volt, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? DuoTrapColors.black : DuoTrapColors.volt,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? DuoTrapColors.black : DuoTrapColors.volt,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
