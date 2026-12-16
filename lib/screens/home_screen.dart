import 'package:flutter/material.dart';

import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/screens/join_screen.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';

/// Bold minimalist Home Screen with two buttons only: **Host Game** and **Join Game**.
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.volt,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '2 PLAYERS • 1 TRAP',
                    style: TextStyle(
                      color: DuoTrapColors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'DuoTrap',
                style: TextStyle(
                  color: DuoTrapColors.volt,
                  fontSize: 58,
                  fontWeight: FontWeight.w900,
                  height: 0.95,
                  letterSpacing: -2.0,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Team up. Power the bunker.\nTrust nobody in Round 5.',
                style: TextStyle(
                  color: DuoTrapColors.voltMuted,
                  fontSize: 18,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(flex: 3),
              ElevatedButton(
                key: const Key('home_host_button'),
                onPressed: _busy ? null : _onHostTapped,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(62),
                ),
                child: _busy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: DuoTrapColors.black,
                        ),
                      )
                    : const Text('Host Game'),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                key: const Key('home_join_button'),
                onPressed: _busy ? null : _onJoinTapped,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(62),
                ),
                child: const Text('Join Game'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
