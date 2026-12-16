import 'package:flutter/material.dart';

import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/screens/join_screen.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';

/// Home Screen containing strictly two primary action buttons:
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
      backgroundColor: DuoTrapColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ProfileEditorSheet(
        initialName: identity.name,
        initialAvatar: identity.avatar,
        title: 'Host DuoTrap Room',
        subtitle:
            'Turn on your phone Wi-Fi hotspot first (internet can stay off). You will also play in this match.',
        confirmLabel: 'Start Room Server',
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
      body: NightSkylineBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 3),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: DuoTrapColors.deepIndigo.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: DuoTrapColors.grenadinePink.withValues(alpha: 0.72),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: DuoTrapColors.grenadinePink,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'OFFLINE HOTSPOT PARTY GAME',
                          style: TextStyle(
                            color: DuoTrapColors.deepIndigo,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'DuoTrap',
                        style: TextStyle(
                          color: DuoTrapColors.grenadinePink,
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Pair up in Teams of 2. Keep the Bunker Battery alive through 5 rounds — or sabotage from within.',
                        style: TextStyle(
                          color: DuoTrapColors.mutedText,
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  key: const Key('home_host_button'),
                  onPressed: _busy ? null : _onHostTapped,
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: DuoTrapColors.deepIndigo,
                          ),
                        )
                      : const Text('Host Game'),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  key: const Key('home_join_button'),
                  onPressed: _busy ? null : _onJoinTapped,
                  child: const Text('Join Game'),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
