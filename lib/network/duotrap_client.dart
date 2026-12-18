import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_host_server.dart';
import 'package:duotrap/network/hotspot_ip_service.dart';
import 'package:duotrap/protocol/ws_messages.dart';

enum ConnectionStatus { disconnected, connecting, connected, reconnecting }

/// App session controller managing both Host Mode (starts local WebSocket
/// server + connects Host player to `ws://127.0.0.1:8080`) and Join Mode
/// (connects to Host IP + PIN with automatic reconnect).
class DuoTrapSessionController extends ChangeNotifier {
  DuoTrapSessionController();

  DuoTrapHostServer? _hostServer;
  WebSocket? _socket;
  Timer? _reconnectTimer;

  ConnectionStatus _status = ConnectionStatus.disconnected;
  bool _isHostMode = false;
  bool _intentionalDisconnect = false;
  int _reconnectAttempts = 0;

  Uri? _activeEndpoint;
  String? _myPlayerId;
  String? _myName;
  String? _myAvatar;

  List<HostIpCandidate> _ipCandidates = const [];
  String? _selectedHostIp;
  String? _roomPin;
  String? _lastError;

  ClientGameState? _gameState;
  SecretDeal? _latestDealPopup;
  RoundResultSummary? _latestRoundEvent;

  ConnectionStatus get status => _status;
  bool get isHostMode => _isHostMode;
  ClientGameState? get gameState => _gameState;
  List<HostIpCandidate> get ipCandidates => _ipCandidates;
  String? get selectedHostIp => _selectedHostIp;
  String? get roomPin => _roomPin;
  String? get lastError => _lastError;
  SecretDeal? get latestDealPopup => _latestDealPopup;
  RoundResultSummary? get latestRoundEvent => _latestRoundEvent;

  String? get hostQrPayload {
    if (!_isHostMode || _selectedHostIp == null || _roomPin == null) {
      return null;
    }
    final port = _hostServer?.boundPort ?? GameConstants.defaultPort;
    return JoinEndpoint(
      host: _selectedHostIp!,
      port: port,
      pin: _roomPin!,
    ).toQrPayload();
  }

  void clearError() {
    if (_lastError != null) {
      _lastError = null;
      notifyListeners();
    }
  }

  void dismissDealPopup() {
    if (_latestDealPopup != null) {
      _latestDealPopup = null;
      notifyListeners();
    }
  }

  void selectHostIp(String ip) {
    _selectedHostIp = ip;
    notifyListeners();
  }

  Future<void> refreshHostIps() async {
    _ipCandidates = await HotspotIpService.detectCandidateIps();
    if (_ipCandidates.isNotEmpty &&
        (_selectedHostIp == null ||
            !_ipCandidates.any((c) => c.address == _selectedHostIp))) {
      _selectedHostIp = _ipCandidates.first.address;
    } else {
      _selectedHostIp ??= await HotspotIpService.detectPrimaryHotspotIp();
    }
    notifyListeners();
  }

  Future<bool> startHosting({
    required String playerId,
    required String name,
    required String avatar,
    int port = GameConstants.defaultPort,
  }) async {
    await leaveSession();
    _intentionalDisconnect = false;
    _isHostMode = true;
    _myPlayerId = playerId;
    _myName = name;
    _myAvatar = avatar;
    _lastError = null;

    try {
      await refreshHostIps();
      final server = DuoTrapHostServer(hostPlayerId: playerId, port: port);
      final boundPort = await server.start();
      _hostServer = server;
      _roomPin = server.pin;

      final localUri = JoinEndpoint(
        host: '127.0.0.1',
        port: boundPort,
        pin: server.pin,
      ).toWebSocketUri();
      await _connectToUri(localUri);
      return true;
    } catch (_) {
      _lastError = 'Could not start room on port $port. Close any open game and retry.';
      await leaveSession();
      return false;
    }
  }

  Future<bool> joinGame({
    required JoinEndpoint endpoint,
    required String playerId,
    required String name,
    required String avatar,
  }) async {
    await leaveSession();
    _intentionalDisconnect = false;
    _isHostMode = false;
    _myPlayerId = playerId;
    _myName = name;
    _myAvatar = avatar;
    _roomPin = endpoint.pin;
    _selectedHostIp = endpoint.host;
    _lastError = null;

    return _connectToUri(endpoint.toWebSocketUri());
  }

  Future<bool> _connectToUri(Uri uri) async {
    _activeEndpoint = uri;
    _status = _reconnectAttempts == 0
        ? ConnectionStatus.connecting
        : ConnectionStatus.reconnecting;
    notifyListeners();

    try {
      final socket = await WebSocket.connect(
        uri.toString(),
      ).timeout(const Duration(seconds: 6));
      _socket = socket;
      _status = ConnectionStatus.connected;
      _reconnectAttempts = 0;
      _lastError = null;

      socket.listen(
        _onServerMessage,
        onDone: _onSocketClosed,
        onError: (_) => _onSocketClosed(),
        cancelOnError: true,
      );

      socket.add(
        WsOutboundBuilders.joinLobby(
          playerId: _myPlayerId!,
          name: _myName!,
          avatar: _myAvatar!,
        ),
      );
      notifyListeners();
      return true;
    } catch (_) {
      if (_reconnectAttempts == 0) {
        _lastError = 'Could not connect to host (${uri.host}). Check Wi-Fi and PIN.';
      }
      _scheduleReconnectIfNeeded();
      notifyListeners();
      return false;
    }
  }

  void _onServerMessage(dynamic rawData) {
    if (rawData is! String) return;
    Map<String, dynamic> decoded;
    try {
      final parsed = jsonDecode(rawData);
      if (parsed is! Map<String, dynamic>) return;
      decoded = parsed;
    } catch (_) {
      return;
    }

    final type = decoded['type'] as String?;
    switch (type) {
      case WsMessageTypes.stateSync:
        final nextState = ClientGameState.fromJson(decoded);
        final prevPhase = _gameState?.phase;
        final prevRound = _gameState?.round;
        _gameState = nextState;
        if (nextState.phase == GamePhase.secretDeal &&
            nextState.secretDeal != null &&
            (prevPhase != GamePhase.secretDeal || prevRound != nextState.round)) {
          _latestDealPopup = nextState.secretDeal;
        } else if (nextState.phase != GamePhase.secretDeal &&
            nextState.phase != GamePhase.action) {
          _latestDealPopup = null;
        }
        notifyListeners();
        break;
      case WsMessageTypes.secretDeal:
        _latestDealPopup = SecretDeal(
          dealId: decoded['dealId'] as String? ?? 'deal_03',
          type: SecretDealType.fromId(
            decoded['typeCode'] as String? ??
                decoded['dealId'] as String? ??
                'deal_03',
          ),
          description: decoded['description'] as String? ?? '',
          roundIssued: (decoded['roundIssued'] as num?)?.toInt() ?? 2,
          targetTeamId: decoded['targetTeamId'] as String?,
          targetTeamName: decoded['targetTeamName'] as String?,
        );
        notifyListeners();
        break;
      case WsMessageTypes.roundResult:
        _latestRoundEvent = RoundResultSummary.fromJson(decoded);
        notifyListeners();
        break;
      case WsMessageTypes.error:
        _lastError = decoded['message'] as String? ?? 'Action rejected.';
        if (decoded['code'] == 'INVALID_PIN' ||
            decoded['code'] == 'JOIN_REJECTED') {
          _intentionalDisconnect = true;
        }
        notifyListeners();
        break;
      case WsMessageTypes.partnerMsg:
        // StateSync also delivers complete chat history; append optimistically if absent.
        final msg = PartnerMessage.fromJson(decoded);
        final current = _gameState;
        if (current != null &&
            !current.partnerMessages.any((m) => m.id == msg.id)) {
          _gameState = current.copyWith(
            partnerMessages: [...current.partnerMessages, msg],
          );
          notifyListeners();
        }
        break;
    }
  }

  void _onSocketClosed() {
    _socket = null;
    if (_intentionalDisconnect) {
      _status = ConnectionStatus.disconnected;
      notifyListeners();
      return;
    }
    _scheduleReconnectIfNeeded();
  }

  void _scheduleReconnectIfNeeded() {
    if (_intentionalDisconnect || _activeEndpoint == null || _isHostMode) {
      _status = ConnectionStatus.disconnected;
      notifyListeners();
      return;
    }
    _reconnectTimer?.cancel();
    _reconnectAttempts++;
    final delaySeconds = (_reconnectAttempts <= 3) ? _reconnectAttempts : 3;
    _status = ConnectionStatus.reconnecting;
    notifyListeners();

    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      if (_intentionalDisconnect || _activeEndpoint == null) return;
      _connectToUri(_activeEndpoint!);
    });
  }

  void _send(String payload) {
    final socket = _socket;
    if (socket == null || socket.readyState != WebSocket.open) {
      _lastError = 'Not connected to host.';
      notifyListeners();
      return;
    }
    socket.add(payload);
  }

  void requestPairById(String targetPlayerId) {
    _send(WsOutboundBuilders.pairRequest(targetPlayerId: targetPlayerId));
  }

  void requestPairByCode(String pairCode) {
    _send(WsOutboundBuilders.pairRequest(targetPairCode: pairCode));
  }

  void respondToPair({
    required String requesterPlayerId,
    required bool accept,
  }) {
    _send(
      WsOutboundBuilders.pairResponse(
        requesterPlayerId: requesterPlayerId,
        accept: accept,
      ),
    );
  }

  void unpair() {
    _send(WsOutboundBuilders.unpairRequest());
  }

  void updateTeamIdentity({
    required String name,
    required String colorId,
    required String iconId,
  }) {
    _send(
      WsOutboundBuilders.updateTeam(
        name: name,
        colorId: colorId,
        iconId: iconId,
      ),
    );
  }

  String? hostStartMatch() {
    final server = _hostServer;
    if (!_isHostMode || server == null) return 'Only the Host can start.';
    final err = server.hostStartGame();
    if (err != null) {
      _lastError = err;
      notifyListeners();
    }
    return err;
  }

  void submitAction(ActionChoice choice) {
    final round = _gameState?.round ?? 1;
    _send(WsOutboundBuilders.submitAction(round: round, choice: choice));
  }

  void sendPartnerChat(String text) {
    _send(WsOutboundBuilders.partnerChat(text));
  }

  void submitVote(String targetTeamId) {
    _send(WsOutboundBuilders.submitVote(targetTeamId));
  }

  void submitBetrayal(BetrayalChoice choice) {
    _send(WsOutboundBuilders.finalBetrayal(choice));
  }

  void voteSkipPhase() {
    _send(WsOutboundBuilders.skipPhase());
  }

  void hostContinuePhase() {
    final server = _hostServer;
    if (_isHostMode && server != null) {
      server.hostContinuePhase();
      return;
    }
    _send(WsOutboundBuilders.hostContinue());
  }

  void useWiretap(String targetTeamId) {
    _send(WsOutboundBuilders.useWiretap(targetTeamId));
  }

  String? hostRematch({required bool shufflePartners}) {
    final server = _hostServer;
    if (_isHostMode && server != null) {
      final err = server.hostRematch(shufflePartners: shufflePartners);
      if (err != null) {
        _lastError = err;
        notifyListeners();
      }
      return err;
    }
    _send(WsOutboundBuilders.rematchRequest(shufflePartners: shufflePartners));
    return null;
  }

  void hostCancelMatch() {
    final server = _hostServer;
    if (_isHostMode && server != null) {
      server.hostCancelMatch();
      return;
    }
    _send(WsOutboundBuilders.cancelMatch());
  }

  Future<void> leaveSession() async {
    _intentionalDisconnect = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    _activeEndpoint = null;

    final socket = _socket;
    _socket = null;
    if (socket != null) {
      try {
        await socket.close(1000, 'Left session');
      } catch (_) {}
    }

    final server = _hostServer;
    _hostServer = null;
    if (server != null) {
      await server.stop();
    }

    _isHostMode = false;
    _gameState = null;
    _roomPin = null;
    _latestDealPopup = null;
    _latestRoundEvent = null;
    _status = ConnectionStatus.disconnected;
    notifyListeners();
  }

  @override
  void dispose() {
    leaveSession();
    super.dispose();
  }
}
