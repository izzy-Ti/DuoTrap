import 'package:flutter/material.dart';

import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/screens/join_screen.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';

/// Light, playful Home Screen with the custom 3D DuoTrap hero illustration and
/// two buttons only: **Host Game** and **Join Game**.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.session,
    required this.identityService,
  });

  final DuoTrapSessionController session;
  final PlayerIdentityService identityService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PlayerIdentity? _identity;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadIdentity();
  }

  Future<void> _loadIdentity() async {
    final id = await widget.identityService.loadOrCreate();
    if (mounted) {
      setState(() => _identity = id);
    }
  }

  Future<void> _onHostTapped() async {
    if (_busy) return;
    final identity = _identity ?? await widget.identityService.loadOrCreate();
    if (!mounted) return;

    final profile = await showModalBottomSheet<({String name, String avatar})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileEditorSheet(
        initialName: identity.name,
        initialAvatar: identity.avatar,
        title: 'Host a Match',
        subtitle:
            'Turn on your Wi-Fi hotspot first (no internet needed). You will also play!',
        confirmLabel: 'Create Room',
      ),
    );
    if (profile == null || !mounted) return;

    await widget.identityService.saveProfile(
      name: profile.name,
      avatar: profile.avatar,
    );
    _identity = PlayerIdentity(
      playerId: identity.playerId,
      name: profile.name,
      avatar: profile.avatar,
    );

    setState(() => _busy = true);
    final ok = await widget.session.startHosting(
      playerId: identity.playerId,
      name: profile.name,
      avatar: profile.avatar,
    );
    if (mounted) {
      setState(() => _busy = false);
      if (!ok && widget.session.lastError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.session.lastError!)),
        );
      }
    }
  }

  Future<void> _onJoinTapped() async {
    if (_busy) return;
    final identity = _identity ?? await widget.identityService.loadOrCreate();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JoinScreen(
          session: widget.session,
          identityService: widget.identityService,
          initialIdentity: identity,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      body: Column(
        children: [
          CurvedGameHeader(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 34),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Offline Party Game  •  Teams of 2',
                    style: TextStyle(
                      color: DuoTrapColors.card,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'DuoTrap',
                  style: TextStyle(
                    color: DuoTrapColors.card,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Flexible(
                    flex: 5,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 235),
                      child: const BunkerHeroGraphic(height: 235),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Power the bunker.\nOutsmart the room.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: DuoTrapColors.ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Connect over one phone\'s hotspot — no internet required.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: DuoTrapColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  PlayfulButton(
                    key: const Key('home_host_button'),
                    label: 'Host Game',
                    icon: Icons.wifi_tethering_rounded,
                    primary: true,
                    loading: _busy,
                    onPressed: _busy ? null : _onHostTapped,
                  ),
                  const SizedBox(height: 12),
                  PlayfulButton(
                    key: const Key('home_join_button'),
                    label: 'Join Game',
                    icon: Icons.qr_code_scanner_rounded,
                    primary: false,
                    onPressed: _busy ? null : _onJoinTapped,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
