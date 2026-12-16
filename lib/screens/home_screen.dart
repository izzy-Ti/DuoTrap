import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../network/duotrap_client.dart';
import '../services/player_identity_service.dart';
import '../theme/duotrap_theme.dart';
import '../widgets/bunker_art.dart';
import '../widgets/duotrap_widgets.dart';
import 'join_screen.dart';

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
    final identity = _identity ?? await widget.identityService.loadOrCreate();
    if (!mounted) return;
    final s = AppStrings(widget.language);

    final result = await showModalBottomSheet<({String name, String avatar})>(
      context: context,
      backgroundColor: DuoTrapColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => ProfileEditorSheet(
        initialName: identity.name,
        initialAvatar: identity.avatar,
        title: s.hostSheetTitle,
        subtitle: s.hostSheetSub,
        confirmLabel: s.createRoom,
        strings: s,
      ),
    );

    if (result == null) return;
    await widget.identityService.saveProfile(
      name: result.name,
      avatar: result.avatar,
    );
    await _loadIdentity();

    await widget.session.startHosting(
      playerId: identity.playerId,
      name: result.name,
      avatar: result.avatar,
    );
  }

  Future<void> _onJoinTapped() async {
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
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Clean utility top bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => showHowToPlayDialog(context, s),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: DuoTrapColors.inputFill,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: DuoTrapColors.border),
                      ),
                      child: const Center(
                        child: Text(
                          '?',
                          style: TextStyle(
                            color: DuoTrapColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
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

              const Spacer(flex: 2),

              // Minimal geometric emblem + bold editorial title
              const Center(child: BunkerHeroGraphic(size: 112)),
              const SizedBox(height: 22),

              Text(
                s.homePill.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DuoTrapColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.appTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DuoTrapColors.ink,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.6,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                s.homeHeadline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DuoTrapColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Spacer(flex: 3),

              // Clear two-action bottom deck
              PlayfulButton(
                key: const Key('home_host_button'),
                label: s.hostGame,
                onPressed: _onHostTapped,
              ),
              const SizedBox(height: 12),
              PlayfulButton(
                key: const Key('home_join_button'),
                label: s.joinGame,
                outlined: true,
                onPressed: _onJoinTapped,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
