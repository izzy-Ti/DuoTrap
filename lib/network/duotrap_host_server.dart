import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:duotrap/engine/game_engine.dart';
import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/protocol/ws_messages.dart';

/// Host-authoritative WebSocket server listening on `0.0.0.0:8080` (by default).
/// Owns [DuoTrapEngine], validates room PINs, maps each socket to its
/// `playerId` & `teamId`, enforces scoped anti-peek state broadcasts, and drives
/// authoritative countdown timers.
class DuoTrapHostServer {
  DuoTrapHostServer({
    required this.hostPlayerId,
    DuoTrapEngine? engine,
    String? pin,
    this.port = GameConstants.defaultPort,
    this.allowRemoteHostControls = false,
  }) : engine = engine ?? DuoTrapEngine(),
       pin = pin ?? _generatePin();

  final String hostPlayerId;
  final DuoTrapEngine engine;
  final String pin;
  final int port;
  final bool allowRemoteHostControls;

  HttpServer? _server;
  Timer? _tickTimer;
  int? _boundPort;

  final Map<String, WebSocket> _socketsByPlayer = {};
  final Map<WebSocket, String> _playerBySocket = {};

  int get boundPort => _boundPort ?? port;
  bool get isRunning => _server != null;

  static String _generatePin() {
    final code = 1000 + Random().nextInt(9000);
    return code.toString();
  }

  Future<int> start() async {
    if (_server != null) return boundPort;
    final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    _server = server;
    _boundPort = server.port;

    server.listen((HttpRequest request) async {
      if (!WebSocketTransformer.isUpgradeRequest(request)) {
        request.response
          ..statusCode = HttpStatus.ok
          ..write('DuoTrap Host Server')
          ..close();
        return;
      }

      final requestPin = request.uri.queryParameters['pin']?.trim() ?? '';
      final socket = await WebSocketTransformer.upgrade(request);
      if (requestPin != pin) {
        socket.add(
          WsOutboundBuilders.error(
            code: 'INVALID_PIN',
            message: 'Invalid 4-digit room PIN.',
          ),
        );
        await socket.close(4001, 'Invalid PIN');
        return;
      }

      _attachSocket(socket);
    });

    return _boundPort!;
  }

  void _attachSocket(WebSocket socket) {
    socket.listen(
      (dynamic rawData) {
        final msg = WsIncomingMessage.tryParse(rawData);
        if (msg == null) {
          socket.add(
            WsOutboundBuilders.error(
              code: 'BAD_JSON',
              message: 'Malformed message payload.',
            ),
          );
          return;
        }
        _handleMessage(socket, msg);
      },
      onDone: () => _handleDisconnect(socket),
      onError: (_) => _handleDisconnect(socket),
      cancelOnError: true,
    );
  }

  void _handleDisconnect(WebSocket socket) {
    final playerId = _playerBySocket.remove(socket);
    if (playerId == null) return;
    if (identical(_socketsByPlayer[playerId], socket)) {
      _socketsByPlayer.remove(playerId);
      engine.markDisconnected(playerId);
      broadcastScopedStates();
    }
  }

  void _handleMessage(WebSocket socket, WsIncomingMessage msg) {
    final raw = msg.raw;
    if (msg.type == WsMessageTypes.joinLobby) {
      final playerId = (raw['playerId'] as String? ?? '').trim();
      final name = (raw['name'] as String? ?? '').trim();
      final avatar = (raw['avatar'] as String? ?? 'fox').trim();
      if (playerId.isEmpty) {
        socket.add(
          WsOutboundBuilders.error(
            code: 'MISSING_PLAYER_ID',
            message: 'playerId is required.',
          ),
        );
        return;
      }

      final err = engine.joinOrReconnectPlayer(
        playerId: playerId,
        name: name.isEmpty ? 'Player' : name,
        avatar: avatar,
        isHost: playerId == hostPlayerId,
      );
      if (err != null) {
        socket.add(
          WsOutboundBuilders.error(code: 'JOIN_REJECTED', message: err),
        );
        return;
      }

      final previous = _socketsByPlayer[playerId];
      if (previous != null && !identical(previous, socket)) {
        _playerBySocket.remove(previous);
        try {
          previous.close(4002, 'Reconnected on newer socket');
        } catch (_) {}
      }
      _socketsByPlayer[playerId] = socket;
      _playerBySocket[socket] = playerId;
      broadcastScopedStates();
      return;
    }

    final playerId = _playerBySocket[socket];
    if (playerId == null) {
      socket.add(
        WsOutboundBuilders.error(
          code: 'NOT_JOINED',
          message: 'Send JOIN_LOBBY before game actions.',
        ),
      );
      return;
    }

    String? err;
    switch (msg.type) {
      case WsMessageTypes.pairRequest:
        err = engine.requestPair(
          fromPlayerId: playerId,
          targetPlayerId: raw['targetPlayerId'] as String?,
          targetPairCode: raw['targetPairCode'] as String?,
        );
        break;
      case WsMessageTypes.pairResponse:
        err = engine.respondPair(
          playerId: playerId,
          requesterPlayerId: raw['requesterPlayerId'] as String? ?? '',
          accept: raw['accept'] as bool? ?? false,
        );
        break;
      case WsMessageTypes.unpairRequest:
        err = engine.unpairPlayer(playerId);
        break;
      case WsMessageTypes.updateTeam:
        err = engine.updateTeamIdentity(
          playerId: playerId,
          name: raw['name'] as String? ?? '',
          colorId: raw['colorId'] as String? ?? 'blue',
          iconId: raw['iconId'] as String? ?? 'shield',
        );
        break;
      case WsMessageTypes.submitAction:
        final round = (raw['round'] as num?)?.toInt() ?? 0;
        final choice = ActionChoice.fromWire(raw['choice'] as String?);
        if (choice == null) {
          err = 'Invalid action choice.';
        } else {
          err = engine.submitAction(
            playerId: playerId,
            round: round,
            choice: choice,
          );
          if (err == null && engine.allPlayersSubmittedAction) {
            final dispatch = engine.advancePhaseNow();
            _emitDispatchAndSync(dispatch);
            return;
          }
        }
        break;
      case WsMessageTypes.partnerChat:
        final result = engine.sendPartnerChat(
          senderId: playerId,
          text: raw['text'] as String? ?? '',
        );
        err = result.error;
        if (err == null && result.message != null) {
          final chatPayload = WsOutboundBuilders.partnerMsg(result.message!);
          for (final recipientId in result.recipients) {
            _sendRaw(recipientId, chatPayload);
          }
        }
        break;
      case WsMessageTypes.submitVote:
        err = engine.submitVote(
          playerId: playerId,
          targetTeamId: raw['targetTeamId'] as String? ?? '',
        );
        if (err == null && engine.allPlayersSubmittedVote) {
          final dispatch = engine.advancePhaseNow();
          _emitDispatchAndSync(dispatch);
          return;
        }
        break;
      case WsMessageTypes.finalBetrayal:
        final choice = BetrayalChoice.fromWire(raw['choice'] as String?);
        if (choice == null) {
          err = 'Invalid betrayal choice.';
        } else {
          err = engine.submitBetrayal(playerId: playerId, choice: choice);
          if (err == null && engine.allPlayersSubmittedBetrayal) {
            final dispatch = engine.advancePhaseNow();
            _emitDispatchAndSync(dispatch);
            return;
          }
        }
        break;
      case WsMessageTypes.cancelMatch:
        if (playerId == hostPlayerId || allowRemoteHostControls) {
          engine.cancelToLobby();
        } else {
          err = 'Only the Host can cancel the match.';
        }
        break;
      case WsMessageTypes.rematchRequest:
        if (playerId == hostPlayerId || allowRemoteHostControls) {
          final shuffle = raw['shufflePartners'] as bool? ?? false;
          err = engine.rematch(shufflePartners: shuffle);
        } else {
          err = 'Only the Host can restart the match.';
        }
        break;
      case WsMessageTypes.skipPhase:
        err = engine.submitSkipPhase(playerId);
        if (err == null && engine.allPlayersVotedSkip) {
          final dispatch = engine.advancePhaseNow();
          _emitDispatchAndSync(dispatch);
          return;
        }
        break;
      case WsMessageTypes.hostContinue:
        if (playerId == hostPlayerId || allowRemoteHostControls) {
          final dispatch = engine.advancePhaseNow();
          _emitDispatchAndSync(dispatch);
          return;
        } else {
          err = 'Only the Host can continue.';
        }
        break;
      case WsMessageTypes.useWiretap:
        err = engine.useWiretap(
          playerId: playerId,
          targetTeamId: raw['targetTeamId'] as String? ?? '',
        );
        break;
      default:
        err = 'Unknown message type: ${msg.type}';
    }

    if (err != null) {
      socket.add(
        WsOutboundBuilders.error(code: 'ACTION_REJECTED', message: err),
      );
      return;
    }

    broadcastScopedStates();
  }

  String? hostStartGame() {
    final err = engine.startGame();
    if (err == null) {
      broadcastScopedStates();
    }
    return err;
  }

  void hostContinuePhase() {
    final dispatch = engine.advancePhaseNow();
    _emitDispatchAndSync(dispatch);
  }

  String? hostRematch({required bool shufflePartners}) {
    final err = engine.rematch(shufflePartners: shufflePartners);
    if (err == null) {
      broadcastScopedStates();
    }
    return err;
  }

  void hostCancelMatch() {
    engine.cancelToLobby();
    broadcastScopedStates();
  }

  void _emitDispatchAndSync(EngineDispatch dispatch) {
    for (final entry in dispatch.secretDealsByPlayer.entries) {
      _sendRaw(entry.key, WsOutboundBuilders.secretDeal(entry.value));
    }
    if (dispatch.roundResult != null) {
      final resultPayload = WsOutboundBuilders.roundResult(
        dispatch.roundResult!,
      );
      for (final playerId in _socketsByPlayer.keys.toList()) {
        _sendRaw(playerId, resultPayload);
      }
    }
    broadcastScopedStates();
  }

  /// Sends each connected socket ONLY its own scoped `STATE_SYNC` payload.
  void broadcastScopedStates() {
    for (final entry in _socketsByPlayer.entries.toList()) {
      final playerId = entry.key;
      final socket = entry.value;
      if (socket.readyState != WebSocket.open) continue;
      final scoped = engine.buildStateForPlayer(playerId);
      try {
        socket.add(jsonEncode(scoped.toJson()));
      } catch (_) {}
    }
  }

  void _sendRaw(String playerId, String payload) {
    final socket = _socketsByPlayer[playerId];
    if (socket == null || socket.readyState != WebSocket.open) return;
    try {
      socket.add(payload);
    } catch (_) {}
  }

  Future<void> stop() async {
    _tickTimer?.cancel();
    _tickTimer = null;
    for (final socket in _socketsByPlayer.values.toList()) {
      try {
        await socket.close(1000, 'Host closed match');
      } catch (_) {}
    }
    _socketsByPlayer.clear();
    _playerBySocket.clear();
    await _server?.close(force: true);
    _server = null;
    _boundPort = null;
  }
}
