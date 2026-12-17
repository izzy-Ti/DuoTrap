import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_host_server.dart';
import 'package:duotrap/network/hotspot_ip_service.dart';
import 'package:duotrap/protocol/ws_messages.dart';

class _TestSocketClient {
  _TestSocketClient._(this.socket) {
    socket.listen((dynamic data) {
      if (data is String) {
        final map = jsonDecode(data) as Map<String, dynamic>;
        messages.add(map);
        if (map['type'] == WsMessageTypes.stateSync) {
          latestState = ClientGameState.fromJson(map);
        }
      }
    });
  }

  final WebSocket socket;
  final List<Map<String, dynamic>> messages = [];
  ClientGameState? latestState;

  static Future<_TestSocketClient> connect(Uri uri) async {
    final socket = await WebSocket.connect(uri.toString());
    return _TestSocketClient._(socket);
  }

  Future<void> waitFor(bool Function() condition) async {
    final deadline = DateTime.now().add(const Duration(seconds: 4));
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        throw TimeoutException('Timed out waiting for WebSocket condition');
      }
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
  }

  Future<void> close() => socket.close();
}

void main() {
  test('WebSocket server enforces PIN, anti-peek chat/state, and reconnect recovery', () async {
    final server = DuoTrapHostServer(
      hostPlayerId: 'p0',
      pin: '4829',
      port: 0,
    );
    final port = await server.start();

    try {
      // Wrong PIN gets ERROR and closed.
      final badUri = JoinEndpoint(
        host: '127.0.0.1',
        port: port,
        pin: '0000',
      ).toWebSocketUri();
      final badClient = await _TestSocketClient.connect(badUri);
      await badClient.waitFor(
        () => badClient.messages.any((m) => m['type'] == WsMessageTypes.error),
      );
      expect(badClient.messages.first['code'], 'INVALID_PIN');
      await badClient.close();

      // Connect 6 valid players
      final goodUri = JoinEndpoint(
        host: '127.0.0.1',
        port: port,
        pin: '4829',
      ).toWebSocketUri();
      final clients = <_TestSocketClient>[];
      for (var i = 0; i < 6; i++) {
        final client = await _TestSocketClient.connect(goodUri);
        client.socket.add(
          WsOutboundBuilders.joinLobby(
            playerId: 'p$i',
            name: 'Player$i',
            avatar: 'fox',
          ),
        );
        clients.add(client);
      }

      await clients.last.waitFor(
        () => (clients.last.latestState?.players.length ?? 0) == 6,
      );

      // Pair 3 teams over WebSocket
      for (var t = 0; t < 3; t++) {
        final a = t * 2;
        final b = t * 2 + 1;
        clients[a].socket.add(
          WsOutboundBuilders.pairRequest(targetPlayerId: 'p$b'),
        );
        await clients[b].waitFor(
          () => clients[b].latestState?.incomingPairRequests.contains('p$a') ??
              false,
        );
        clients[b].socket.add(
          WsOutboundBuilders.pairResponse(
            requesterPlayerId: 'p$a',
            accept: true,
          ),
        );
      }

      await clients[0].waitFor(
        () => (clients[0].latestState?.teams.length ?? 0) == 3,
      );

      // Host starts game -> opens on blank Role Reveal screen
      expect(server.hostStartGame(), isNull);
      await clients[2].waitFor(
        () => clients[2].latestState?.phase == GamePhase.roleReveal,
      );

      // Everyone taps Role Reveal -> transitions into Round 1 Action
      for (var i = 0; i < 6; i++) {
        clients[i].socket.add(WsOutboundBuilders.skipPhase());
      }
      await clients[2].waitFor(
        () => clients[2].latestState?.phase == GamePhase.action,
      );

      // Team 0 sends partner chat — ONLY p0 and p1 must receive PARTNER_MSG
      clients[0].socket.add(WsOutboundBuilders.partnerChat('Press HELP 🟢'));
      await clients[1].waitFor(
        () => clients[1].messages.any(
          (m) => m['type'] == WsMessageTypes.partnerMsg,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(
        clients[2].messages.any((m) => m['type'] == WsMessageTypes.partnerMsg),
        isFalse,
      );
      expect(clients[2].latestState!.partnerMessages, isEmpty);

      // Disconnect p2 mid-match and reconnect with same UUID -> restores team & state
      final oldTeamId = clients[2].latestState!.myTeamId;
      final oldRole = clients[2].latestState!.role;
      await clients[2].close();
      await clients[0].waitFor(
        () =>
            clients[0].latestState!.players
                .firstWhere((p) => p.playerId == 'p2')
                .connected ==
            false,
      );

      final rejoined = await _TestSocketClient.connect(goodUri);
      rejoined.socket.add(
        WsOutboundBuilders.joinLobby(
          playerId: 'p2',
          name: 'Player2',
          avatar: 'fox',
        ),
      );
      await rejoined.waitFor(() => rejoined.latestState != null);
      expect(rejoined.latestState!.myTeamId, oldTeamId);
      expect(rejoined.latestState!.role, oldRole);
      expect(rejoined.latestState!.phase, GamePhase.action);

      // Client cannot call HOST_CONTINUE; Host calls HOST_CONTINUE -> advances cleanly
      clients[2] = rejoined;
      clients[2].socket.add(WsOutboundBuilders.hostContinue());
      await clients[2].waitFor(
        () => clients[2].messages.any((m) => m['type'] == WsMessageTypes.error),
      );
      expect(clients[2].latestState!.phase, GamePhase.action);

      clients[0].socket.add(WsOutboundBuilders.hostContinue());
      await clients[0].waitFor(
        () => clients[0].latestState?.phase == GamePhase.roundSummary,
      );
      expect(clients[0].latestState!.skipVotesCount, 0);

      for (var i = 0; i < clients.length; i++) {
        await clients[i].close();
      }
    } finally {
      await server.stop();
    }
  });
}
