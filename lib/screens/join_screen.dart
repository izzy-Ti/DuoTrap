import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:duotrap/l10n/app_strings.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/network/hotspot_ip_service.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({
    super.key,
    required this.session,
    required this.identityService,
    required this.initialIdentity,
    required this.language,
    required this.onToggleLanguage,
  });

  final DuoTrapSessionController session;
  final PlayerIdentityService identityService;
  final PlayerIdentity initialIdentity;
  final AppLanguage language;
  final VoidCallback onToggleLanguage;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _hostIpController;
  late final TextEditingController _pinController;
  late String _avatar;
  late AppLanguage _lang;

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
    _lang = widget.language;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostIpController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _toggleLang() {
    widget.onToggleLanguage();
    setState(() {
      _lang = _lang == AppLanguage.en ? AppLanguage.am : AppLanguage.en;
    });
  }

  Future<void> _connectWithEndpoint(JoinEndpoint endpoint) async {
    final s = AppStrings(_lang);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = s.enterNicknameError);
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
        _error = widget.session.lastError ?? s.couldNotConnect;
      });
    }
  }

  void _submitManual() {
    final s = AppStrings(_lang);
    final endpoint = JoinEndpoint.tryParseManual(
      hostInput: _hostIpController.text,
      pinInput: _pinController.text,
    );
    if (endpoint == null) {
      setState(() => _error = s.invalidIpPin);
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
    final s = AppStrings(_lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.joinGame),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: LanguageTogglePill(
                language: _lang,
                onToggle: _toggleLang,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            SoftGameCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.playerProfile,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('join_name_field'),
                    controller: _nameController,
                    maxLength: 18,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      labelText: s.nickname,
                      hintText: s.nicknameHint,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 68,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: DuoTrapCatalog.avatars.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = DuoTrapCatalog.avatars[index];
                        final selected = item.id == _avatar;
                        return GestureDetector(
                          onTap: () => setState(() => _avatar = item.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 62,
                            decoration: BoxDecoration(
                              color: selected ? item.tint : item.softTint,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  item.icon,
                                  size: 20,
                                  color: selected
                                      ? DuoTrapColors.card
                                      : item.tint,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  s.avatarLabel(item.id),
                                  style: TextStyle(
                                    color: selected
                                        ? DuoTrapColors.card
                                        : item.tint,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: DuoTrapColors.card,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: DuoTrapColors.shadow,
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeTabButton(
                      label: s.tabPinIp,
                      icon: Icons.dialpad_rounded,
                      selected: !_scannerMode,
                      onTap: () => setState(() => _scannerMode = false),
                    ),
                  ),
                  Expanded(
                    child: _ModeTabButton(
                      label: s.tabScanQr,
                      icon: Icons.qr_code_scanner_rounded,
                      selected: _scannerMode,
                      onTap: () => setState(() => _scannerMode = true),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_scannerMode)
              SoftGameCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 280,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        MobileScanner(
                          onDetect: _onQrDetected,
                          errorBuilder: (context, error) => Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                s.cameraUnavailable(error.errorCode.name),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: DuoTrapColors.ink,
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
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: DuoTrapColors.card,
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SoftGameCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.connectHotspotTitle,
                      style: const TextStyle(
                        color: DuoTrapColors.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.connectHotspotSub,
                      style: const TextStyle(
                        color: DuoTrapColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('join_host_ip_field'),
                      controller: _hostIpController,
                      style: const TextStyle(
                        color: DuoTrapColors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        labelText: s.hostIp,
                        hintText: '192.168.43.1',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('Android (192.168.43.1)'),
                          backgroundColor: DuoTrapColors.primarySoft,
                          side: BorderSide.none,
                          labelStyle: const TextStyle(
                            color: DuoTrapColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onPressed: () =>
                              _hostIpController.text = '192.168.43.1',
                        ),
                        ActionChip(
                          label: const Text('iOS (172.20.10.1)'),
                          backgroundColor: DuoTrapColors.primarySoft,
                          side: BorderSide.none,
                          labelStyle: const TextStyle(
                            color: DuoTrapColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onPressed: () =>
                              _hostIpController.text = '172.20.10.1',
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
                        color: DuoTrapColors.ink,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 10,
                        fontSize: 26,
                      ),
                      decoration: InputDecoration(
                        labelText: s.pinLabel,
                        hintText: '4829',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 18),
                    PlayfulButton(
                      key: const Key('join_connect_button'),
                      label: s.connectToRoom,
                      loading: _connecting,
                      onPressed: _connecting ? null : _submitManual,
                    ),
                  ],
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: DuoTrapColors.coralSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: DuoTrapColors.coral,
                    fontWeight: FontWeight.w700,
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
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? DuoTrapColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? DuoTrapColors.card : DuoTrapColors.muted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? DuoTrapColors.card : DuoTrapColors.muted,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
