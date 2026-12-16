import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/app_strings.dart';
import '../network/duotrap_client.dart';
import '../network/hotspot_ip_service.dart';
import '../services/player_identity_service.dart';
import '../theme/duotrap_theme.dart';
import '../widgets/bunker_art.dart';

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
  int _tabIndex = 0; // 0 = PIN & IP, 1 = Scan QR
  bool _connecting = false;
  bool _handledQr = false;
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

  void _toggleLocalLanguage() {
    widget.onToggleLanguage();
    setState(() {
      _lang = _lang == AppLanguage.en ? AppLanguage.am : AppLanguage.en;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostIpController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _connectWithEndpoint(JoinEndpoint endpoint, AppStrings s) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = s.enterNicknameError);
      return;
    }

    setState(() {
      _connecting = true;
      _error = null;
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
        _handledQr = false;
        _error = widget.session.lastError ?? s.couldNotConnect;
      });
    }
  }

  void _connectManual(AppStrings s) {
    final endpoint = JoinEndpoint.tryParseManual(
      hostInput: _hostIpController.text.trim(),
      pinInput: _pinController.text.trim(),
    );
    if (endpoint == null) {
      setState(() => _error = s.invalidIpPin);
      return;
    }
    _connectWithEndpoint(endpoint, s);
  }

  void _onDetectQr(BarcodeCapture capture, AppStrings s) {
    if (_handledQr || _connecting) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final endpoint = JoinEndpoint.tryParseQr(raw);
      if (endpoint != null) {
        _handledQr = true;
        _connectWithEndpoint(endpoint, s);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(_lang);

    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      appBar: AppBar(
        title: Text(s.joinGame),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: LanguageTogglePill(
              language: _lang,
              onToggle: _toggleLocalLanguage,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                // Profile section (flat, open layout — no nested card boxes)
                Text(
                  s.nickname.toUpperCase(),
                  style: const TextStyle(
                    color: DuoTrapColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  key: const Key('join_name_field'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 16,
                  style: const TextStyle(
                    color: DuoTrapColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: s.nicknameHint,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.pickAvatar.toUpperCase(),
                  style: const TextStyle(
                    color: DuoTrapColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(DuoTrapCatalog.avatars.length, (index) {
                    final item = DuoTrapCatalog.avatars[index];
                    final selected = item.id == _avatar;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _avatar = item.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected
                              ? DuoTrapColors.ink
                              : DuoTrapColors.card,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: selected
                                ? DuoTrapColors.ink
                                : DuoTrapColors.border,
                            width: 1.25,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.icon,
                              size: 15,
                              color: selected ? Colors.white : DuoTrapColors.ink,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              s.avatarLabel(item.id),
                              style: TextStyle(
                                color: selected ? Colors.white : DuoTrapColors.ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 22),
                const Divider(),
                const SizedBox(height: 18),

                // Flat segmented switcher
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.inputFill,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: DuoTrapColors.border),
                  ),
                  child: Row(
                    children: [
                      _JoinModeTab(
                        label: s.tabPinIp,
                        icon: Icons.dialpad_rounded,
                        selected: _tabIndex == 0,
                        onTap: () => setState(() {
                          _tabIndex = 0;
                          _error = null;
                        }),
                      ),
                      _JoinModeTab(
                        label: s.tabScanQr,
                        icon: Icons.qr_code_scanner_rounded,
                        selected: _tabIndex == 1,
                        onTap: () => setState(() {
                          _tabIndex = 1;
                          _error = null;
                          _handledQr = false;
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DuoTrapColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: DuoTrapColors.primary, width: 1.25),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: DuoTrapColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                if (_tabIndex == 0) ...[
                  Text(
                    s.hostIp.toUpperCase(),
                    style: const TextStyle(
                      color: DuoTrapColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    key: const Key('join_host_ip_field'),
                    controller: _hostIpController,
                    keyboardType: TextInputType.url,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: const InputDecoration(
                      hintText: '192.168.43.1',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.pinLabel.toUpperCase(),
                    style: const TextStyle(
                      color: DuoTrapColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    key: const Key('join_pin_field'),
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    style: const TextStyle(
                      color: DuoTrapColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      hintText: '4829',
                    ),
                    onSubmitted: (_) => _connectManual(s),
                  ),
                  const SizedBox(height: 20),
                  PlayfulButton(
                    key: const Key('join_connect_button'),
                    label: _connecting ? '...' : s.connectToRoom,
                    onPressed: _connecting ? null : () => _connectManual(s),
                  ),
                ] else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 280,
                      decoration: BoxDecoration(
                        color: DuoTrapColors.ink,
                        border: Border.all(color: DuoTrapColors.ink, width: 1.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: MobileScanner(
                        onDetect: (capture) => _onDetectQr(capture, s),
                        errorBuilder: (context, error) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                s.cameraUnavailable(error.errorCode.name),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        },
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

class _JoinModeTab extends StatelessWidget {
  const _JoinModeTab({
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
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? DuoTrapColors.card : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? DuoTrapColors.ink : DuoTrapColors.muted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? DuoTrapColors.ink : DuoTrapColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
