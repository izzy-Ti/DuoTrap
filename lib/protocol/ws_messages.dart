import 'dart:convert';

import 'package:duotrap/models/game_models.dart';

/// Client -> Host and Host -> Client WebSocket JSON protocol definitions.
class WsMessageTypes {
  WsMessageTypes._();

  // Client -> Host
  static const String joinLobby = 'JOIN_LOBBY';
  static const String pairRequest = 'PAIR_REQUEST';
  static const String pairResponse = 'PAIR_RESPONSE';
  static const String unpairRequest = 'UNPAIR_REQUEST';
  static const String updateTeam = 'UPDATE_TEAM';
  static const String submitAction = 'SUBMIT_ACTION';
  static const String partnerChat = 'PARTNER_CHAT';
  static const String submitVote = 'SUBMIT_VOTE';
  static const String finalBetrayal = 'FINAL_BETRAYAL';
  static const String cancelMatch = 'CANCEL_MATCH';
  static const String rematchRequest = 'REMATCH_REQUEST';
  static const String skipPhase = 'SKIP_PHASE';
  static const String hostContinue = 'HOST_CONTINUE';
  static const String useWiretap = 'USE_WIRETAP';

  // Host -> Client
  static const String stateSync = 'STATE_SYNC';
  static const String secretDeal = 'SECRET_DEAL';
  static const String partnerMsg = 'PARTNER_MSG';
  static const String roundResult = 'ROUND_RESULT';
  static const String error = 'ERROR';
}

class WsIncomingMessage {
  const WsIncomingMessage({required this.type, required this.raw});

  final String type;
  final Map<String, dynamic> raw;

  static WsIncomingMessage? tryParse(dynamic data) {
    if (data is! String) return null;
    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map<String, dynamic>) return null;
      final type = decoded['type'];
      if (type is! String || type.isEmpty) return null;
      return WsIncomingMessage(type: type, raw: decoded);
    } catch (_) {
      return null;
    }
  }
}

class WsOutboundBuilders {
  WsOutboundBuilders._();

  static String joinLobby({
    required String playerId,
    required String name,
    required String avatar,
  }) => jsonEncode({
    'type': WsMessageTypes.joinLobby,
    'playerId': playerId,
    'name': name,
    'avatar': avatar,
  });

  static String pairRequest({String? targetPlayerId, String? targetPairCode}) =>
      jsonEncode({
        'type': WsMessageTypes.pairRequest,
        'targetPlayerId': ?targetPlayerId,
        'targetPairCode': ?targetPairCode,
      });

  static String pairResponse({
    required String requesterPlayerId,
    required bool accept,
  }) => jsonEncode({
    'type': WsMessageTypes.pairResponse,
    'requesterPlayerId': requesterPlayerId,
    'accept': accept,
  });

  static String unpairRequest() =>
      jsonEncode({'type': WsMessageTypes.unpairRequest});

  static String updateTeam({
    required String name,
    required String colorId,
    required String iconId,
  }) => jsonEncode({
    'type': WsMessageTypes.updateTeam,
    'name': name,
    'colorId': colorId,
    'iconId': iconId,
  });

  static String submitAction({
    required int round,
    required ActionChoice choice,
  }) => jsonEncode({
    'type': WsMessageTypes.submitAction,
    'round': round,
    'choice': choice.wireValue,
  });

  static String partnerChat(String text) =>
      jsonEncode({'type': WsMessageTypes.partnerChat, 'text': text});

  static String submitVote(String targetTeamId) => jsonEncode({
    'type': WsMessageTypes.submitVote,
    'targetTeamId': targetTeamId,
  });

  static String finalBetrayal(BetrayalChoice choice) => jsonEncode({
    'type': WsMessageTypes.finalBetrayal,
    'choice': choice.wireValue,
  });

  static String cancelMatch() =>
      jsonEncode({'type': WsMessageTypes.cancelMatch});

  static String rematchRequest({bool shufflePartners = false}) => jsonEncode({
    'type': WsMessageTypes.rematchRequest,
    'shufflePartners': shufflePartners,
  });

  static String skipPhase() =>
      jsonEncode({'type': WsMessageTypes.skipPhase});

  static String hostContinue() =>
      jsonEncode({'type': WsMessageTypes.hostContinue});

  static String useWiretap(String targetTeamId) => jsonEncode({
    'type': WsMessageTypes.useWiretap,
    'targetTeamId': targetTeamId,
  });

  static String secretDeal(SecretDeal deal) => jsonEncode({
    'type': WsMessageTypes.secretDeal,
    'dealId': deal.dealId,
    'description': deal.description,
    'typeCode': deal.type.dealId,
    'roundIssued': deal.roundIssued,
    'targetTeamId': ?deal.targetTeamId,
    'targetTeamName': ?deal.targetTeamName,
  });

  static String partnerMsg(PartnerMessage msg) => jsonEncode({
    'type': WsMessageTypes.partnerMsg,
    'id': msg.id,
    'senderId': msg.senderId,
    'senderName': msg.senderName,
    'text': msg.text,
    'timestamp': msg.timestamp,
  });

  static String roundResult(RoundResultSummary summary) => jsonEncode({
    'type': WsMessageTypes.roundResult,
    'round': summary.round,
    'helpedCount': summary.helpedCount,
    'stoleCount': summary.stoleCount,
    'failedSyncCount': summary.failedSyncCount,
    'previousBattery': summary.previousBattery,
    'newBattery': summary.newBattery,
    'bunkerShutDown': summary.bunkerShutDown,
  });

  static String error({required String code, required String message}) =>
      jsonEncode({
        'type': WsMessageTypes.error,
        'code': code,
        'message': message,
      });
}
