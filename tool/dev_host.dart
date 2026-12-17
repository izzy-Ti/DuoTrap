import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_host_server.dart';
import 'package:duotrap/network/hotspot_ip_service.dart';
import 'package:duotrap/protocol/ws_messages.dart';

/// Standalone terminal Host + 5 WebSocket bot players so a developer can test
/// the full DuoTrap game solo from a phone, emulator, or desktop client.
///
/// Usage:
///   dart run tool/dev_host.dart
///   dart run tool/dev_host.dart --pin=4829 --port=8080
Future<void> main(List<String> args) async {
  var pin = '4829';
  var port = GameConstants.defaultPort;

  for (final arg in args) {
    if (arg.startsWith('--pin=')) {
      final candidate = arg.substring('--pin='.length).trim();
      if (RegExp(r'^\d{4}$').hasMatch(candidate)) {
        pin = candidate;
      }
    } else if (arg.startsWith('--port=')) {
      final parsed = int.tryParse(arg.substring('--port='.length).trim());
      if (parsed != null && parsed > 0 && parsed <= 65535) {
        port = parsed;
      }
    }
  }

  final server = DuoTrapHostServer(
    hostPlayerId: 'bot_0',
    pin: pin,
    port: port,
    allowRemoteHostControls: true,
  );
  final boundPort = await server.start();
  final ips = await HotspotIpService.detectCandidateIps();
  final primaryIp = ips.isNotEmpty ? ips.first.address : '127.0.0.1';

  stdout.writeln('==================================================');
  stdout.writeln('  DUOTRAP LIVE TEST ROOM');
  stdout.writeln('==================================================');
  stdout.writeln('  Room PIN       : $pin');
  stdout.writeln('  Port           : $boundPort');
  stdout.writeln('  Primary LAN IP : $primaryIp');
  for (final candidate in ips.take(4)) {
    stdout.writeln(
      '    - ${candidate.address} (${candidate.interfaceName})',
    );
  }
  stdout.writeln('  Emulator Host  : 10.0.2.2');
  stdout.writeln('  QR Payload     : ws://$primaryIp:$boundPort?pin=$pin');
  stdout.writeln('--------------------------------------------------');
  stdout.writeln('  5 Bots joining -> 2 paired teams + Bot-Koda waiting for YOU!');
  stdout.writeln('  Commands: start | rematch | shuffle | status | quit');
  stdout.writeln('==================================================');

  final swarm = _BotSwarm(
    server: server,
    wsUri: JoinEndpoint(host: '127.0.0.1', port: boundPort, pin: pin)
        .toWebSocketUri(),
  );
  await swarm.start();

  // Optional interactive terminal controls when stdin is attached.
  try {
    stdin
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) async {
          final cmd = line.trim().toLowerCase();
          if (cmd == 'start') {
            final err = server.hostStartGame();
            stdout.writeln(err ?? '[HOST] Match started!');
          } else if (cmd == 'rematch') {
            final err = server.hostRematch(shufflePartners: false);
            stdout.writeln(err ?? '[HOST] Rematch started (kept teams)!');
          } else if (cmd == 'shuffle') {
            final err = server.hostRematch(shufflePartners: true);
            stdout.writeln(err ?? '[HOST] Rematch started (shuffled teams)!');
          } else if (cmd == 'status') {
            final e = server.engine;
            stdout.writeln(
              '[STATUS] phase=${e.phase.wireValue} round=${e.round} '
              'battery=${e.battery}% players=${e.playerIds.length} '
              'teams=${e.teamIds.length}',
            );
          } else if (cmd == 'quit' || cmd == 'exit') {
            await swarm.dispose();
            await server.stop();
            exit(0);
          }
        }, onError: (_) {});
  } catch (_) {}

  ProcessSignal.sigint.watch().listen((_) async {
    await swarm.dispose();
    await server.stop();
    exit(0);
  });
}

class _BotSwarm {
  _BotSwarm({required this.server, required this.wsUri});

  final DuoTrapHostServer server;
  final Uri wsUri;
  final Random _random = Random();
  final List<_BotClient> _bots = [];

  Timer? _autoStartTimer;
  int _lastKnownHumanCount = 0;

  Future<void> start() async {
    const specs = [
      (id: 'bot_0', name: 'Bot-Host', avatar: 'wolf', isPartnerBot: false),
      (id: 'bot_1', name: 'Bot-Nova', avatar: 'owl', isPartnerBot: false),
      (id: 'bot_2', name: 'Bot-Rex', avatar: 'bear', isPartnerBot: false),
      (id: 'bot_3', name: 'Bot-Vex', avatar: 'viper', isPartnerBot: false),
      (id: 'bot_4', name: 'Bot-Koda', avatar: 'fox', isPartnerBot: true),
    ];

    for (final spec in specs) {
      final bot = _BotClient(
        playerId: spec.id,
        name: spec.name,
        avatar: spec.avatar,
        isPartnerBot: spec.isPartnerBot,
        random: _random,
        onStateChanged: _onAnyBotState,
      );
      await bot.connect(wsUri);
      _bots.add(bot);
    }

    // Wait briefly for all 5 bots to receive lobby state, then pair bot teams.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _bots[0].send(WsOutboundBuilders.pairRequest(targetPlayerId: 'bot_1'));
    _bots[2].send(WsOutboundBuilders.pairRequest(targetPlayerId: 'bot_3'));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _bots[1].send(
      WsOutboundBuilders.pairResponse(
        requesterPlayerId: 'bot_0',
        accept: true,
      ),
    );
    _bots[3].send(
      WsOutboundBuilders.pairResponse(
        requesterPlayerId: 'bot_2',
        accept: true,
      ),
    );
    stdout.writeln('[BOTS] Team 1 & Team 2 paired. Bot-Koda is waiting for you!');
  }

  void _onAnyBotState(ClientGameState state, _BotClient bot) {
    if (bot.playerId != 'bot_0') return;

    final humans = state.players
        .where((p) => !p.playerId.startsWith('bot_'))
        .toList();
    if (humans.length != _lastKnownHumanCount) {
      _lastKnownHumanCount = humans.length;
      if (humans.isNotEmpty) {
        stdout.writeln(
          '[LOBBY] Player joined: ${humans.map((h) => "${h.name} (#${h.pairCode})").join(", ")}',
        );
      }
    }

    if (state.phase == GamePhase.lobby) {
      final canStart =
          state.teams.length >= GameConstants.minTeamsToStart &&
          state.players.every((p) => p.teamId != null) &&
          humans.isNotEmpty;

      if (canStart && _autoStartTimer == null) {
        stdout.writeln(
          '[HOST] All ${state.teams.length} teams paired! Auto-starting match in 5s...',
        );
        _autoStartTimer = Timer(const Duration(seconds: 5), () {
          _autoStartTimer = null;
          final err = server.hostStartGame();
          if (err == null) {
            stdout.writeln('[HOST] Match started!');
          } else {
            stdout.writeln('[HOST] Start delayed: $err');
          }
        });
      } else if (!canStart && _autoStartTimer != null) {
        _autoStartTimer?.cancel();
        _autoStartTimer = null;
      }
    } else if (state.phase == GamePhase.gameOver) {
      _autoStartTimer?.cancel();
      _autoStartTimer = null;
      final summary = state.gameOverSummary;
      stdout.writeln(
        '[GAME OVER] Winner: ${summary?.winnerFaction} — waiting for player to choose Play Again or Leave Game.',
      );
    } else {
      _autoStartTimer?.cancel();
      _autoStartTimer = null;
    }
  }

  Future<void> dispose() async {
    _autoStartTimer?.cancel();
    for (final bot in _bots) {
      await bot.close();
    }
  }
}

class _BotClient {
  _BotClient({
    required this.playerId,
    required this.name,
    required this.avatar,
    required this.isPartnerBot,
    required this.random,
    required this.onStateChanged,
  });

  final String playerId;
  final String name;
  final String avatar;
  final bool isPartnerBot;
  final Random random;
  final void Function(ClientGameState state, _BotClient bot) onStateChanged;

  WebSocket? _socket;
  ClientGameState? _state;
  String _lastPhaseKey = '';
  String? _invitedHumanId;
  ActionChoice? _requestedByPartner;
  Timer? _actionTimer;
  Timer? _fallbackTimer;

  Future<void> connect(Uri uri) async {
    _socket = await WebSocket.connect(uri.toString());
    _socket!.listen(_onMessage, onError: (_) {}, onDone: () {});
    send(
      WsOutboundBuilders.joinLobby(
        playerId: playerId,
        name: name,
        avatar: avatar,
      ),
    );
  }

  void send(String payload) {
    final socket = _socket;
    if (socket != null && socket.readyState == WebSocket.open) {
      socket.add(payload);
    }
  }

  void _onMessage(dynamic raw) {
    if (raw is! String) return;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final type = map['type'] as String?;

    if (type == WsMessageTypes.partnerMsg && isPartnerBot) {
      final msg = PartnerMessage.fromJson(map);
      if (msg.senderId != playerId && _state?.phase == GamePhase.action) {
        final lower = msg.text.toLowerCase();
        if (lower.contains('steal')) {
          _requestedByPartner = ActionChoice.steal;
          send(WsOutboundBuilders.partnerChat('Copy that — STEAL 🔴'));
          send(
            WsOutboundBuilders.submitAction(
              round: _state!.round,
              choice: ActionChoice.steal,
            ),
          );
        } else if (lower.contains('help')) {
          _requestedByPartner = ActionChoice.help;
          send(WsOutboundBuilders.partnerChat('Got it — HELP 🟢'));
          send(
            WsOutboundBuilders.submitAction(
              round: _state!.round,
              choice: ActionChoice.help,
            ),
          );
        }
      }
      return;
    }

    if (type != WsMessageTypes.stateSync) return;
    final state = ClientGameState.fromJson(map);
    _state = state;
    onStateChanged(state, this);

    // If a human tapped Skip Timer during an active round, bots unanimously vote skip too.
    if (state.phase != GamePhase.lobby &&
        state.phase != GamePhase.gameOver &&
        state.skipVotesCount > 0 &&
        !state.mySkipVoted) {
      send(WsOutboundBuilders.skipPhase());
    }

    if (state.phase == GamePhase.lobby && isPartnerBot) {
      _handlePartnerLobby(state);
    }

    if (isPartnerBot) {
      _syncBotKodaWithHuman(state);
    }

    final phaseKey = '${state.matchId}:${state.phase.wireValue}:${state.round}';
    if (phaseKey != _lastPhaseKey) {
      _lastPhaseKey = phaseKey;
      _requestedByPartner = null;
      _actionTimer?.cancel();
      _fallbackTimer?.cancel();
      _schedulePhaseBehavior(state);
    }
  }

  void _syncBotKodaWithHuman(ClientGameState state) {
    if (!state.partnerLocked) return;

    if (state.phase == GamePhase.action && state.myActionChoice == null) {
      final choice = _requestedByPartner ??
          (state.role == PlayerRole.imposter
              ? ActionChoice.steal
              : ActionChoice.help);
      send(
        WsOutboundBuilders.submitAction(
          round: state.round,
          choice: choice,
        ),
      );
    } else if (state.phase == GamePhase.trial && state.myVoteTeamId == null) {
      final candidates = state.teams
          .where((t) => t.teamId != state.myTeamId)
          .toList();
      if (candidates.isNotEmpty) {
        send(
          WsOutboundBuilders.submitVote(
            candidates[random.nextInt(candidates.length)].teamId,
          ),
        );
      }
    } else if (state.phase == GamePhase.betrayal &&
        state.myBetrayalChoice == null) {
      send(
        WsOutboundBuilders.finalBetrayal(
          random.nextBool() ? BetrayalChoice.loyal : BetrayalChoice.betray,
        ),
      );
    }
  }

  void _handlePartnerLobby(ClientGameState state) {
    // Auto-accept incoming invite from the human player immediately.
    for (final reqId in state.incomingPairRequests) {
      send(
        WsOutboundBuilders.pairResponse(
          requesterPlayerId: reqId,
          accept: true,
        ),
      );
      stdout.writeln('[BOT-KODA] Accepted pair request from $reqId!');
      return;
    }

    // If still unpaired after human joins, invite them after 3s so they can test YES/NO too.
    if (state.myTeamId == null && _invitedHumanId == null) {
      final human = state.players
          .where((p) => !p.playerId.startsWith('bot_') && p.teamId == null)
          .firstOrNull;
      if (human != null) {
        _invitedHumanId = human.playerId;
        Future<void>.delayed(const Duration(seconds: 3), () {
          if (_state?.phase == GamePhase.lobby &&
              _state?.myTeamId == null &&
              !(_state?.outgoingPairRequests.contains(human.playerId) ??
                  false)) {
            send(
              WsOutboundBuilders.pairRequest(targetPlayerId: human.playerId),
            );
            stdout.writeln(
              '[BOT-KODA] Sent partner invite to ${human.name}!',
            );
          }
        });
      }
    }
  }

  void _schedulePhaseBehavior(ClientGameState state) {
    if (state.phase == GamePhase.action) {
      if (isPartnerBot) {
        _actionTimer = Timer(const Duration(seconds: 2), () {
          if (_state?.phase != GamePhase.action) return;
          if (_state?.secretDeal != null) {
            send(WsOutboundBuilders.partnerChat('Take the Deal 🤝'));
          } else {
            send(WsOutboundBuilders.partnerChat('Press HELP 🟢'));
          }
        });
      } else {
        final delay = 3 + random.nextInt(3);
        _actionTimer = Timer(Duration(seconds: delay), () {
          final current = _state;
          if (current == null || current.phase != GamePhase.action) return;
          final choice = current.role == PlayerRole.imposter
              ? (random.nextDouble() < 0.75
                    ? ActionChoice.steal
                    : ActionChoice.help)
              : (current.secretDeal != null
                    ? ActionChoice.steal
                    : (random.nextDouble() < 0.85
                          ? ActionChoice.help
                          : ActionChoice.steal));
          send(
            WsOutboundBuilders.submitAction(
              round: current.round,
              choice: choice,
            ),
          );
        });
      }
    } else if (state.phase == GamePhase.trial && !isPartnerBot) {
      final delay = 4 + random.nextInt(4);
      _actionTimer = Timer(Duration(seconds: delay), () {
        final current = _state;
        if (current == null || current.phase != GamePhase.trial) return;
        final candidates = current.teams
            .where((t) => t.teamId != current.myTeamId)
            .toList();
        if (candidates.isEmpty) return;
        final pick = candidates[random.nextInt(candidates.length)];
        send(WsOutboundBuilders.submitVote(pick.teamId));
      });
    } else if (state.phase == GamePhase.betrayal && !isPartnerBot) {
      final delay = 3 + random.nextInt(3);
      _actionTimer = Timer(Duration(seconds: delay), () {
        final current = _state;
        if (current == null || current.phase != GamePhase.betrayal) return;
        final choice = random.nextBool()
            ? BetrayalChoice.loyal
            : BetrayalChoice.betray;
        send(WsOutboundBuilders.finalBetrayal(choice));
      });
    }
  }

  Future<void> close() async {
    _actionTimer?.cancel();
    _fallbackTimer?.cancel();
    await _socket?.close();
  }
}
