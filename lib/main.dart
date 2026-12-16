import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    _ownsSession = widget.sessionController == null;
    _session = widget.sessionController ?? DuoTrapSessionController();
    _identityService = widget.identityService ?? PlayerIdentityService();
    _session.addListener(_onSessionChanged);
  }

  void _onSessionChanged() {
    if (!mounted) return;
    final err = _session.lastError;
    if (err != null && _session.gameState != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(err)));
        _session.clearError();
      });
    }
    setState(() {});
  }

  @override
  void dispose() {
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
      );
    }

    switch (state.phase) {
      case GamePhase.lobby:
        return LobbyScreen(session: _session, state: state);
      case GamePhase.gameOver:
        return GameOverScreen(session: _session, state: state);
      case GamePhase.secretDeal:
      case GamePhase.action:
      case GamePhase.roundSummary:
      case GamePhase.trial:
      case GamePhase.trialResult:
      case GamePhase.betrayal:
        return MatchScreen(session: _session, state: state);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReconnecting = _session.status == ConnectionStatus.reconnecting;
    return MaterialApp(
      title: 'DuoTrap',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: buildDuoTrapTheme(),
      home: Stack(
        children: [
          _buildActiveScreen(),
          if (isReconnecting)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Material(
                  color: DuoTrapColors.grenadinePink,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    child: Text(
                      'Connection lost — reconnecting to Host...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: DuoTrapColors.deepIndigo,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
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
