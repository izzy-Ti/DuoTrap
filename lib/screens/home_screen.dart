import 'package:flutter/material.dart';

import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/screens/join_screen.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';

/// Bold game Home Screen with a figurative Bunker graphic and two buttons only:
/// **Host Game** and **Join Game**.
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
      backgroundColor: DuoTrapColors.black,
      builder: (_) => ProfileEditorSheet(
        initialName: identity.name,
        initialAvatar: identity.avatar,
        title: 'Host Game',
        subtitle: 'Turn on Wi-Fi Hotspot first. Internet can stay off.',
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
      backgroundColor: DuoTrapColors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const BunkerHeroGraphic(height: 158),
              const SizedBox(height: 18),
              const Text(
                'DuoTrap',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuoTrapColors.amber,
                  fontSize: 54,
                  fontWeight: FontWeight.w900,
                  height: 0.95,
                  letterSpacing: -1.8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '2 PLAYERS PER TEAM  •  KEEP THE BUNKER ALIVE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuoTrapColors.amberMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
              const Spacer(flex: 2),
              ArcadeButton(
                key: const Key('home_host_button'),
                label: 'Host Game',
                icon: Icons.cell_tower_rounded,
                filled: true,
                loading: _busy,
                onPressed: _busy ? null : _onHostTapped,
              ),
              const SizedBox(height: 16),
              ArcadeButton(
                key: const Key('home_join_button'),
                label: 'Join Game',
                icon: Icons.qr_code_scanner_rounded,
                filled: false,
                onPressed: _busy ? null : _onJoinTapped,
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}
