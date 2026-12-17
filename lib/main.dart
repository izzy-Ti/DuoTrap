import 'dart:async';

import 'package:flutter/material.dart';

import 'package:duotrap/l10n/app_strings.dart';
import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/screens/game_over_screen.dart';
import 'package:duotrap/screens/home_screen.dart';
import 'package:duotrap/screens/lobby_screen.dart';
import 'package:duotrap/screens/match_screen.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Graceful fallback instead of Flutter's jarring red error box if a transient
  // frame layout/widget issue ever occurs.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Container(
      color: DuoTrapColors.canvas,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: DuoTrapColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: DuoTrapColors.border, width: 1.5),
        ),
        child: const Text(
          'Syncing view...',
          style: TextStyle(
            color: DuoTrapColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  };

  runApp(const DuoTrapApp());
}

class DuoTrapApp extends StatefulWidget {
  const DuoTrapApp({
    super.key,
    this.sessionController,
    this.identityService,
  });

  final DuoTrapSessionController? sessionController;
  final PlayerIdentityService? identityService;

  @override
  State<DuoTrapApp> createState() => _DuoTrapAppState();
}

class _DuoTrapAppState extends State<DuoTrapApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final DuoTrapSessionController _session;
  late final PlayerIdentityService _identityService;
  late final bool _ownsSession;
  AppLanguage _language = AppLanguage.en;
  String? _bannerNotice;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _ownsSession = widget.sessionController == null;
    _session = widget.sessionController ?? DuoTrapSessionController();
    _identityService = widget.identityService ?? PlayerIdentityService();
    _session.addListener(_onSessionChanged);
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final saved = await _identityService.loadLanguage();
    if (mounted && saved != _language) {
      setState(() => _language = saved);
    }
  }

  void _toggleLanguage() {
    final next = _language == AppLanguage.en ? AppLanguage.am : AppLanguage.en;
    setState(() => _language = next);
    _identityService.saveLanguage(next);
  }

  void _showGracefulNotice(String raw) {
    final localized = AppStrings(_language).translateError(raw);
    _bannerTimer?.cancel();
    setState(() => _bannerNotice = localized);
    _bannerTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() => _bannerNotice = null);
      }
    });
  }

  void _onSessionChanged() {
    if (!mounted) return;
    final err = _session.lastError;
    if (err != null && _session.gameState != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showGracefulNotice(err);
        _session.clearError();
      });
    }
    setState(() {});
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _session.removeListener(_onSessionChanged);
    if (_ownsSession) {
      _session.dispose();
    }
    super.dispose();
  }

  Widget _buildActiveScreen() {
    final state = _session.gameState;
    if (state == null) {
      return HomeScreen(
        session: _session,
        identityService: _identityService,
        language: _language,
        onToggleLanguage: _toggleLanguage,
      );
    }

    switch (state.phase) {
      case GamePhase.lobby:
        return LobbyScreen(
          session: _session,
          state: state,
          language: _language,
          onToggleLanguage: _toggleLanguage,
        );
      case GamePhase.gameOver:
        return GameOverScreen(
          session: _session,
          state: state,
          language: _language,
          onToggleLanguage: _toggleLanguage,
        );
      case GamePhase.roleReveal:
      case GamePhase.secretDeal:
      case GamePhase.action:
      case GamePhase.roundSummary:
      case GamePhase.trial:
      case GamePhase.trialResult:
      case GamePhase.betrayal:
        return MatchScreen(
          session: _session,
          state: state,
          language: _language,
          onToggleLanguage: _toggleLanguage,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReconnecting = _session.status == ConnectionStatus.reconnecting;
    final s = AppStrings(_language);
    return MaterialApp(
      title: 'DuoTrap',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: buildDuoTrapTheme(),
      home: Stack(
        children: [
          _buildActiveScreen(),
          if (isReconnecting || _bannerNotice != null)
            Positioned(
              bottom: 72,
              left: 16,
              right: 16,
              child: SafeArea(
                top: false,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: DuoTrapColors.ink,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: DuoTrapColors.border.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            isReconnecting ? s.reconnecting : _bannerNotice!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        if (!isReconnecting)
                          GestureDetector(
                            onTap: () {
                              _bannerTimer?.cancel();
                              setState(() => _bannerNotice = null);
                            },
                            child: const Padding(
                              padding: EdgeInsets.only(left: 10),
                              child: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
