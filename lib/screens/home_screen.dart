import 'package:flutter/material.dart';

import 'package:duotrap/l10n/app_strings.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/screens/join_screen.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';
import 'package:duotrap/widgets/duotrap_widgets.dart';

/// Clean airy white Home Screen with the DuoTrap 3D illustration, language
/// toggle (`EN` / `AM`), and two primary actions: **Host Game** and **Join Game**.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.session,
    required this.identityService,
    required this.language,
    required this.onToggleLanguage,
  });

  final DuoTrapSessionController session;
  final PlayerIdentityService identityService;
  final AppLanguage language;
  final VoidCallback onToggleLanguage;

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
    final s = AppStrings(widget.language);

    final profile = await showModalBottomSheet<({String name, String avatar})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileEditorSheet(
        initialName: identity.name,
        initialAvatar: identity.avatar,
        title: s.hostSheetTitle,
        subtitle: s.hostSheetSub,
        confirmLabel: s.createRoom,
        strings: s,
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
          language: widget.language,
          onToggleLanguage: widget.onToggleLanguage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);

    return Scaffold(
      backgroundColor: DuoTrapColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: DuoTrapColors.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      s.homePill,
                      style: const TextStyle(
                        color: DuoTrapColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  LanguageTogglePill(
                    language: widget.language,
                    onToggle: widget.onToggleLanguage,
                  ),
                ],
              ),
              const Spacer(),
              Flexible(
                flex: 5,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 230),
                  child: const BunkerHeroGraphic(height: 230),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'DuoTrap',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.homeHeadline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.homeSub,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DuoTrapColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              PlayfulButton(
                key: const Key('home_host_button'),
                label: s.hostGame,
                icon: Icons.wifi_tethering_rounded,
                primary: true,
                loading: _busy,
                onPressed: _busy ? null : _onHostTapped,
              ),
              const SizedBox(height: 12),
              PlayfulButton(
                key: const Key('home_join_button'),
                label: s.joinGame,
                icon: Icons.qr_code_scanner_rounded,
                primary: false,
                onPressed: _busy ? null : _onJoinTapped,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
