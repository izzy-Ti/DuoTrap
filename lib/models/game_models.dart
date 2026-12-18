enum GamePhase {
  lobby('LOBBY'),
  roleReveal('ROLE_REVEAL'),
  secretDeal('SECRET_DEAL'),
  action('ACTION'),
  roundSummary('ROUND_SUMMARY'),
  trial('TRIAL'),
  trialResult('TRIAL_RESULT'),
  betrayal('BETRAYAL'),
  gameOver('GAME_OVER');

  const GamePhase(this.wireValue);
  final String wireValue;

  static GamePhase fromWire(String value) {
    for (final phase in values) {
      if (phase.wireValue == value) return phase;
    }
    return GamePhase.lobby;
  }
}

enum PlayerRole {
  goodGuy('GOOD_GUY'),
  imposter('IMPOSTER');

  const PlayerRole(this.wireValue);
  final String wireValue;

  String get displayName =>
      this == PlayerRole.imposter ? 'Imposter' : 'Survivor';

  static PlayerRole fromWire(String value) {
    return value == 'IMPOSTER' ? PlayerRole.imposter : PlayerRole.goodGuy;
  }
}

enum ActionChoice {
  help('HELP'),
  steal('STEAL');

  const ActionChoice(this.wireValue);
  final String wireValue;

  static ActionChoice? fromWire(String? value) {
    if (value == 'HELP') return ActionChoice.help;
    if (value == 'STEAL') return ActionChoice.steal;
    return null;
  }
}

enum BetrayalChoice {
  loyal('LOYAL'),
  betray('BETRAY');

  const BetrayalChoice(this.wireValue);
  final String wireValue;

  static BetrayalChoice? fromWire(String? value) {
    if (value == 'LOYAL') return BetrayalChoice.loyal;
    if (value == 'BETRAY') return BetrayalChoice.betray;
    return null;
  }
}

enum SecretDealType {
  stealAndStayClean('deal_01'),
  frameTeam('deal_02'),
  doubleStakes('deal_03');

  const SecretDealType(this.dealId);
  final String dealId;

  static SecretDealType fromId(String id) {
    for (final type in values) {
      if (type.dealId == id) return type;
    }
    return SecretDealType.doubleStakes;
  }
}

class GameConstants {
  GameConstants._();

  static const int totalRounds = 5;
  static const int minTeamsToStart = 3;
  static const int maxBattery = 100;
  static const int baselineRoundDrain = 20;
  static const int helpBatteryDelta = 15;
  static const int helpPointsPerPlayer = 10;
  static const int stealBatteryDelta = -10;
  static const int stealPointsPerPlayer = 35;

  static const int secretDealSeconds = 15;
  static const int actionSeconds = 180;
  static const int roundSummarySeconds = 12;
  static const int trialSeconds = 240;
  static const int trialResultSeconds = 12;
  static const int betrayalSeconds = 120;

  static const int caughtImposterPenalty = 50;
  static const int votedInnocentPenalty = 30;
  static const int imposterEscapedTrialBonus = 40;

  static const int stealCleanDealBonus = 60;
  static const int frameTeamDealBonus = 75;
  static const int mutualLoyaltyBonus = 25;

  static const int defaultPort = 8080;

  static const List<String> quickReplies = [
    'Press HELP 🟢',
    'Press STEAL 🔴',
    'Take the Deal 🤝',
    'Act normal 👀',
  ];

  static const List<({String id, String defaultName})> teamStyleRefs = [
    (id: 'blue', defaultName: 'Team Blue'),
    (id: 'coral', defaultName: 'Team Coral'),
    (id: 'mint', defaultName: 'Team Mint'),
    (id: 'violet', defaultName: 'Team Violet'),
    (id: 'gold', defaultName: 'Team Gold'),
    (id: 'sky', defaultName: 'Team Sky'),
  ];

  static const List<String> teamIconIds = [
    'bolt',
    'shield',
    'moon',
    'hexagon',
    'star',
    'flame',
    'diamond',
    'compass',
  ];
}

class PlayerInfo {
  const PlayerInfo({
    required this.playerId,
    required this.name,
    required this.avatar,
    required this.pairCode,
    required this.teamId,
    required this.connected,
    required this.isHost,
    required this.hasSubmitted,
  });

  final String playerId;
  final String name;
  final String avatar;
  final String pairCode;
  final String? teamId;
  final bool connected;
  final bool isHost;
  final bool hasSubmitted;

  Map<String, dynamic> toJson() => {
    'playerId': playerId,
    'name': name,
    'avatar': avatar,
    'pairCode': pairCode,
    'teamId': teamId,
    'connected': connected,
    'isHost': isHost,
    'hasSubmitted': hasSubmitted,
  };

  factory PlayerInfo.fromJson(Map<String, dynamic> json) => PlayerInfo(
    playerId: json['playerId'] as String,
    name: json['name'] as String,
    avatar: json['avatar'] as String,
    pairCode: json['pairCode'] as String,
    teamId: json['teamId'] as String?,
    connected: json['connected'] as bool? ?? true,
    isHost: json['isHost'] as bool? ?? false,
    hasSubmitted: json['hasSubmitted'] as bool? ?? false,
  );
}

class TeamInfo {
  const TeamInfo({
    required this.teamId,
    required this.name,
    required this.colorId,
    required this.iconId,
    required this.playerIds,
  });

  final String teamId;
  final String name;
  final String colorId;
  final String iconId;
  final List<String> playerIds;

  Map<String, dynamic> toJson() => {
    'teamId': teamId,
    'name': name,
    'colorId': colorId,
    'iconId': iconId,
    'playerIds': playerIds,
  };

  factory TeamInfo.fromJson(Map<String, dynamic> json) => TeamInfo(
    teamId: json['teamId'] as String,
    name: json['name'] as String,
    colorId: json['colorId'] as String? ?? 'blue',
    iconId: json['iconId'] as String? ?? 'shield',
    playerIds: List<String>.from(json['playerIds'] as List<dynamic>),
  );
}

class PartnerMessage {
  const PartnerMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final int timestamp;

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderId': senderId,
    'senderName': senderName,
    'text': text,
    'timestamp': timestamp,
  };

  factory PartnerMessage.fromJson(Map<String, dynamic> json) => PartnerMessage(
    id: json['id'] as String? ?? '',
    senderId: json['senderId'] as String? ?? '',
    senderName: json['senderName'] as String,
    text: json['text'] as String,
    timestamp: (json['timestamp'] as num).toInt(),
  );
}

class SecretDeal {
  const SecretDeal({
    required this.dealId,
    required this.type,
    required this.description,
    required this.roundIssued,
    this.targetTeamId,
    this.targetTeamName,
    this.resolved = false,
    this.succeeded,
  });

  final String dealId;
  final SecretDealType type;
  final String description;
  final int roundIssued;
  final String? targetTeamId;
  final String? targetTeamName;
  final bool resolved;
  final bool? succeeded;

  SecretDeal copyWith({bool? resolved, bool? succeeded}) {
    return SecretDeal(
      dealId: dealId,
      type: type,
      description: description,
      roundIssued: roundIssued,
      targetTeamId: targetTeamId,
      targetTeamName: targetTeamName,
      resolved: resolved ?? this.resolved,
      succeeded: succeeded ?? this.succeeded,
    );
  }

  Map<String, dynamic> toJson() => {
    'dealId': dealId,
    'type': type.dealId,
    'description': description,
    'roundIssued': roundIssued,
    'targetTeamId': targetTeamId,
    'targetTeamName': targetTeamName,
    'resolved': resolved,
    'succeeded': succeeded,
  };

  factory SecretDeal.fromJson(Map<String, dynamic> json) => SecretDeal(
    dealId: json['dealId'] as String,
    type: SecretDealType.fromId(json['type'] as String? ?? json['dealId'] as String),
    description: json['description'] as String,
    roundIssued: (json['roundIssued'] as num?)?.toInt() ?? 1,
    targetTeamId: json['targetTeamId'] as String?,
    targetTeamName: json['targetTeamName'] as String?,
    resolved: json['resolved'] as bool? ?? false,
    succeeded: json['succeeded'] as bool?,
  );
}

class WiretapLeak {
  const WiretapLeak({
    required this.targetTeamId,
    required this.targetTeamName,
    required this.factRound,
    required this.factType,
    this.leakedMove,
    this.chatSender,
    this.chatText,
  });

  final String targetTeamId;
  final String targetTeamName;
  final int factRound;
  final String factType; // 'MOVE' | 'CHAT'
  final String? leakedMove;
  final String? chatSender;
  final String? chatText;

  Map<String, dynamic> toJson() => {
    'targetTeamId': targetTeamId,
    'targetTeamName': targetTeamName,
    'factRound': factRound,
    'factType': factType,
    'leakedMove': leakedMove,
    'chatSender': chatSender,
    'chatText': chatText,
  };

  factory WiretapLeak.fromJson(Map<String, dynamic> json) => WiretapLeak(
    targetTeamId: json['targetTeamId'] as String? ?? '',
    targetTeamName: json['targetTeamName'] as String? ?? 'Team',
    factRound: (json['factRound'] as num?)?.toInt() ?? 1,
    factType: json['factType'] as String? ?? 'MOVE',
    leakedMove: json['leakedMove'] as String?,
    chatSender: json['chatSender'] as String?,
    chatText: json['chatText'] as String?,
  );
}

class RoundResultSummary {
  const RoundResultSummary({
    required this.round,
    required this.helpedCount,
    required this.stoleCount,
    required this.failedSyncCount,
    required this.previousBattery,
    required this.newBattery,
    required this.bunkerShutDown,
  });

  final int round;
  final int helpedCount;
  final int stoleCount;
  final int failedSyncCount;
  final int previousBattery;
  final int newBattery;
  final bool bunkerShutDown;

  Map<String, dynamic> toJson() => {
    'round': round,
    'helpedCount': helpedCount,
    'stoleCount': stoleCount,
    'failedSyncCount': failedSyncCount,
    'previousBattery': previousBattery,
    'newBattery': newBattery,
    'bunkerShutDown': bunkerShutDown,
  };

  factory RoundResultSummary.fromJson(Map<String, dynamic> json) =>
      RoundResultSummary(
        round: (json['round'] as num?)?.toInt() ?? 1,
        helpedCount: (json['helpedCount'] as num).toInt(),
        stoleCount: (json['stoleCount'] as num).toInt(),
        failedSyncCount: (json['failedSyncCount'] as num).toInt(),
        previousBattery: (json['previousBattery'] as num?)?.toInt() ?? 100,
        newBattery: (json['newBattery'] as num).toInt(),
        bunkerShutDown: json['bunkerShutDown'] as bool? ?? false,
      );
}

class TrialResultSummary {
  const TrialResultSummary({
    required this.afterRound,
    required this.exposedTeamId,
    required this.exposedTeamName,
    required this.wasImposter,
    required this.tieOccurred,
    required this.voteCounts,
    required this.headline,
  });

  final int afterRound;
  final String? exposedTeamId;
  final String? exposedTeamName;
  final bool? wasImposter;
  final bool tieOccurred;
  final Map<String, int> voteCounts;
  final String headline;

  Map<String, dynamic> toJson() => {
    'afterRound': afterRound,
    'exposedTeamId': exposedTeamId,
    'exposedTeamName': exposedTeamName,
    'wasImposter': wasImposter,
    'tieOccurred': tieOccurred,
    'voteCounts': voteCounts,
    'headline': headline,
  };

  factory TrialResultSummary.fromJson(Map<String, dynamic> json) {
    final rawCounts = (json['voteCounts'] as Map<String, dynamic>?) ?? {};
    return TrialResultSummary(
      afterRound: (json['afterRound'] as num).toInt(),
      exposedTeamId: json['exposedTeamId'] as String?,
      exposedTeamName: json['exposedTeamName'] as String?,
      wasImposter: json['wasImposter'] as bool?,
      tieOccurred: json['tieOccurred'] as bool? ?? false,
      voteCounts: rawCounts.map((k, v) => MapEntry(k, (v as num).toInt())),
      headline: json['headline'] as String,
    );
  }
}

class BetrayalPairReveal {
  const BetrayalPairReveal({
    required this.teamId,
    required this.teamName,
    required this.playerAId,
    required this.playerAName,
    required this.playerAChoice,
    required this.playerABefore,
    required this.playerAAfter,
    required this.playerBId,
    required this.playerBName,
    required this.playerBChoice,
    required this.playerBBefore,
    required this.playerBAfter,
    required this.outcomeLabel,
  });

  final String teamId;
  final String teamName;
  final String playerAId;
  final String playerAName;
  final BetrayalChoice playerAChoice;
  final int playerABefore;
  final int playerAAfter;
  final String playerBId;
  final String playerBName;
  final BetrayalChoice playerBChoice;
  final int playerBBefore;
  final int playerBAfter;
  final String outcomeLabel;

  Map<String, dynamic> toJson() => {
    'teamId': teamId,
    'teamName': teamName,
    'playerAId': playerAId,
    'playerAName': playerAName,
    'playerAChoice': playerAChoice.wireValue,
    'playerABefore': playerABefore,
    'playerAAfter': playerAAfter,
    'playerBId': playerBId,
    'playerBName': playerBName,
    'playerBChoice': playerBChoice.wireValue,
    'playerBBefore': playerBBefore,
    'playerBAfter': playerBAfter,
    'outcomeLabel': outcomeLabel,
  };

  factory BetrayalPairReveal.fromJson(Map<String, dynamic> json) =>
      BetrayalPairReveal(
        teamId: json['teamId'] as String,
        teamName: json['teamName'] as String,
        playerAId: json['playerAId'] as String,
        playerAName: json['playerAName'] as String,
        playerAChoice:
            BetrayalChoice.fromWire(json['playerAChoice'] as String?) ??
            BetrayalChoice.loyal,
        playerABefore: (json['playerABefore'] as num).toInt(),
        playerAAfter: (json['playerAAfter'] as num).toInt(),
        playerBId: json['playerBId'] as String,
        playerBName: json['playerBName'] as String,
        playerBChoice:
            BetrayalChoice.fromWire(json['playerBChoice'] as String?) ??
            BetrayalChoice.loyal,
        playerBBefore: (json['playerBBefore'] as num).toInt(),
        playerBAfter: (json['playerBAfter'] as num).toInt(),
        outcomeLabel: json['outcomeLabel'] as String,
      );
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.playerId,
    required this.name,
    required this.avatar,
    required this.teamId,
    required this.teamName,
    required this.wallet,
    required this.finalRole,
    required this.wasOriginalImposter,
    this.title,
  });

  final int rank;
  final String playerId;
  final String name;
  final String avatar;
  final String teamId;
  final String teamName;
  final int wallet;
  final PlayerRole finalRole;
  final bool wasOriginalImposter;
  final String? title;

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'playerId': playerId,
    'name': name,
    'avatar': avatar,
    'teamId': teamId,
    'teamName': teamName,
    'wallet': wallet,
    'finalRole': finalRole.wireValue,
    'wasOriginalImposter': wasOriginalImposter,
    'title': title,
  };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        rank: (json['rank'] as num).toInt(),
        playerId: json['playerId'] as String,
        name: json['name'] as String,
        avatar: json['avatar'] as String,
        teamId: json['teamId'] as String,
        teamName: json['teamName'] as String,
        wallet: (json['wallet'] as num).toInt(),
        finalRole: PlayerRole.fromWire(json['finalRole'] as String),
        wasOriginalImposter: json['wasOriginalImposter'] as bool? ?? false,
        title: json['title'] as String?,
      );
}

class GameOverSummary {
  const GameOverSummary({
    required this.winnerFaction,
    required this.winReason,
    required this.originalImposterTeamId,
    required this.originalImposterTeamName,
    required this.finalImposterTeamId,
    required this.finalImposterTeamName,
    required this.convertedTeamHappened,
    required this.betrayalReveals,
    required this.leaderboard,
  });

  final String winnerFaction;
  final String winReason;
  final String originalImposterTeamId;
  final String originalImposterTeamName;
  final String finalImposterTeamId;
  final String finalImposterTeamName;
  final bool convertedTeamHappened;
  final List<BetrayalPairReveal> betrayalReveals;
  final List<LeaderboardEntry> leaderboard;

  Map<String, dynamic> toJson() => {
    'winnerFaction': winnerFaction,
    'winReason': winReason,
    'originalImposterTeamId': originalImposterTeamId,
    'originalImposterTeamName': originalImposterTeamName,
    'finalImposterTeamId': finalImposterTeamId,
    'finalImposterTeamName': finalImposterTeamName,
    'convertedTeamHappened': convertedTeamHappened,
    'betrayalReveals': betrayalReveals.map((e) => e.toJson()).toList(),
    'leaderboard': leaderboard.map((e) => e.toJson()).toList(),
  };

  factory GameOverSummary.fromJson(Map<String, dynamic> json) =>
      GameOverSummary(
        winnerFaction: json['winnerFaction'] as String,
        winReason: json['winReason'] as String,
        originalImposterTeamId: json['originalImposterTeamId'] as String,
        originalImposterTeamName: json['originalImposterTeamName'] as String,
        finalImposterTeamId: json['finalImposterTeamId'] as String,
        finalImposterTeamName: json['finalImposterTeamName'] as String,
        convertedTeamHappened: json['convertedTeamHappened'] as bool? ?? false,
        betrayalReveals: (json['betrayalReveals'] as List<dynamic>)
            .map((e) => BetrayalPairReveal.fromJson(e as Map<String, dynamic>))
            .toList(),
        leaderboard: (json['leaderboard'] as List<dynamic>)
            .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ClientGameState {
  const ClientGameState({
    required this.matchId,
    required this.phase,
    required this.round,
    required this.timer,
    required this.battery,
    required this.wallet,
    required this.role,
    required this.myPlayerId,
    required this.myPairCode,
    required this.myTeamId,
    required this.chatLocked,
    required this.players,
    required this.teams,
    required this.incomingPairRequests,
    required this.outgoingPairRequests,
    required this.partnerMessages,
    this.myActionChoice,
    this.partnerLocked = false,
    this.myVoteTeamId,
    this.myBetrayalChoice,
    this.skipVotesCount = 0,
    this.skipTotalCount = 0,
    this.mySkipVoted = false,
    this.wiretapAvailable = false,
    this.wiretapLeak,
    this.secretDeal,
    this.privateNotice,
    this.lastRoundResult,
    this.lastTrialResult,
    this.gameOverSummary,
  });

  final int matchId;
  final GamePhase phase;
  final int round;
  final int timer;
  final int battery;
  final int wallet;
  final PlayerRole role;
  final String myPlayerId;
  final String myPairCode;
  final String? myTeamId;
  final bool chatLocked;
  final List<PlayerInfo> players;
  final List<TeamInfo> teams;
  final List<String> incomingPairRequests;
  final List<String> outgoingPairRequests;
  final List<PartnerMessage> partnerMessages;
  final ActionChoice? myActionChoice;
  final bool partnerLocked;
  final String? myVoteTeamId;
  final BetrayalChoice? myBetrayalChoice;
  final int skipVotesCount;
  final int skipTotalCount;
  final bool mySkipVoted;
  final bool wiretapAvailable;
  final WiretapLeak? wiretapLeak;
  final SecretDeal? secretDeal;
  final String? privateNotice;
  final RoundResultSummary? lastRoundResult;
  final TrialResultSummary? lastTrialResult;
  final GameOverSummary? gameOverSummary;

  PlayerInfo? get me {
    for (final p in players) {
      if (p.playerId == myPlayerId) return p;
    }
    return null;
  }

  TeamInfo? get myTeam {
    if (myTeamId == null) return null;
    for (final t in teams) {
      if (t.teamId == myTeamId) return t;
    }
    return null;
  }

  PlayerInfo? get partner {
    final team = myTeam;
    if (team == null) return null;
    for (final id in team.playerIds) {
      if (id != myPlayerId) {
        for (final p in players) {
          if (p.playerId == id) return p;
        }
      }
    }
    return null;
  }

  ClientGameState copyWith({
    int? matchId,
    GamePhase? phase,
    int? round,
    int? timer,
    int? battery,
    int? wallet,
    PlayerRole? role,
    String? myPlayerId,
    String? myPairCode,
    String? myTeamId,
    bool? chatLocked,
    List<PlayerInfo>? players,
    List<TeamInfo>? teams,
    List<String>? incomingPairRequests,
    List<String>? outgoingPairRequests,
    List<PartnerMessage>? partnerMessages,
    ActionChoice? myActionChoice,
    bool? partnerLocked,
    String? myVoteTeamId,
    BetrayalChoice? myBetrayalChoice,
    int? skipVotesCount,
    int? skipTotalCount,
    bool? mySkipVoted,
    bool? wiretapAvailable,
    WiretapLeak? wiretapLeak,
    SecretDeal? secretDeal,
    bool clearSecretDeal = false,
    String? privateNotice,
    RoundResultSummary? lastRoundResult,
    TrialResultSummary? lastTrialResult,
    GameOverSummary? gameOverSummary,
  }) {
    return ClientGameState(
      matchId: matchId ?? this.matchId,
      phase: phase ?? this.phase,
      round: round ?? this.round,
      timer: timer ?? this.timer,
      battery: battery ?? this.battery,
      wallet: wallet ?? this.wallet,
      role: role ?? this.role,
      myPlayerId: myPlayerId ?? this.myPlayerId,
      myPairCode: myPairCode ?? this.myPairCode,
      myTeamId: myTeamId ?? this.myTeamId,
      chatLocked: chatLocked ?? this.chatLocked,
      players: players ?? this.players,
      teams: teams ?? this.teams,
      incomingPairRequests: incomingPairRequests ?? this.incomingPairRequests,
      outgoingPairRequests: outgoingPairRequests ?? this.outgoingPairRequests,
      partnerMessages: partnerMessages ?? this.partnerMessages,
      myActionChoice: myActionChoice ?? this.myActionChoice,
      partnerLocked: partnerLocked ?? this.partnerLocked,
      myVoteTeamId: myVoteTeamId ?? this.myVoteTeamId,
      myBetrayalChoice: myBetrayalChoice ?? this.myBetrayalChoice,
      skipVotesCount: skipVotesCount ?? this.skipVotesCount,
      skipTotalCount: skipTotalCount ?? this.skipTotalCount,
      mySkipVoted: mySkipVoted ?? this.mySkipVoted,
      wiretapAvailable: wiretapAvailable ?? this.wiretapAvailable,
      wiretapLeak: wiretapLeak ?? this.wiretapLeak,
      secretDeal: clearSecretDeal ? null : (secretDeal ?? this.secretDeal),
      privateNotice: privateNotice ?? this.privateNotice,
      lastRoundResult: lastRoundResult ?? this.lastRoundResult,
      lastTrialResult: lastTrialResult ?? this.lastTrialResult,
      gameOverSummary: gameOverSummary ?? this.gameOverSummary,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': 'STATE_SYNC',
    'matchId': matchId,
    'phase': phase.wireValue,
    'round': round,
    'timer': timer,
    'battery': battery,
    'wallet': wallet,
    'role': role.wireValue,
    'publicState': {
      'matchId': matchId,
      'phase': phase.wireValue,
      'round': round,
      'timer': timer,
      'battery': battery,
      'chatLocked': chatLocked,
      'skipVotesCount': skipVotesCount,
      'skipTotalCount': skipTotalCount,
      'players': players.map((e) => e.toJson()).toList(),
      'teams': teams.map((e) => e.toJson()).toList(),
      'lastRoundResult': lastRoundResult?.toJson(),
      'lastTrialResult': lastTrialResult?.toJson(),
      'gameOverSummary': gameOverSummary?.toJson(),
    },
    'privateState': {
      'myPlayerId': myPlayerId,
      'myPairCode': myPairCode,
      'myTeamId': myTeamId,
      'wallet': wallet,
      'role': role.wireValue,
      'incomingPairRequests': incomingPairRequests,
      'outgoingPairRequests': outgoingPairRequests,
      'partnerMessages': partnerMessages.map((e) => e.toJson()).toList(),
      'myActionChoice': myActionChoice?.wireValue,
      'partnerLocked': partnerLocked,
      'myVoteTeamId': myVoteTeamId,
      'myBetrayalChoice': myBetrayalChoice?.wireValue,
      'mySkipVoted': mySkipVoted,
      'wiretapAvailable': wiretapAvailable,
      'wiretapLeak': wiretapLeak?.toJson(),
      'secretDeal': secretDeal?.toJson(),
      'privateNotice': privateNotice,
    },
  };

  factory ClientGameState.fromJson(Map<String, dynamic> json) {
    final pub = (json['publicState'] as Map<String, dynamic>?) ?? json;
    final priv = (json['privateState'] as Map<String, dynamic>?) ?? json;
    return ClientGameState(
      matchId: (pub['matchId'] as num?)?.toInt() ?? 1,
      phase: GamePhase.fromWire(
        (json['phase'] ?? pub['phase']) as String? ?? 'LOBBY',
      ),
      round: (pub['round'] as num?)?.toInt() ?? 0,
      timer: ((json['timer'] ?? pub['timer']) as num?)?.toInt() ?? 0,
      battery: ((json['battery'] ?? pub['battery']) as num?)?.toInt() ?? 100,
      wallet: ((json['wallet'] ?? priv['wallet']) as num?)?.toInt() ?? 0,
      role: PlayerRole.fromWire(
        (json['role'] ?? priv['role']) as String? ?? 'GOOD_GUY',
      ),
      myPlayerId: priv['myPlayerId'] as String? ?? '',
      myPairCode: priv['myPairCode'] as String? ?? '--',
      myTeamId: priv['myTeamId'] as String?,
      chatLocked: pub['chatLocked'] as bool? ?? false,
      players: ((pub['players'] as List<dynamic>?) ?? [])
          .map((e) => PlayerInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      teams: ((pub['teams'] as List<dynamic>?) ?? [])
          .map((e) => TeamInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      incomingPairRequests:
          List<String>.from(priv['incomingPairRequests'] as List<dynamic>? ?? []),
      outgoingPairRequests:
          List<String>.from(priv['outgoingPairRequests'] as List<dynamic>? ?? []),
      partnerMessages: ((priv['partnerMessages'] as List<dynamic>?) ?? [])
          .map((e) => PartnerMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      myActionChoice: ActionChoice.fromWire(priv['myActionChoice'] as String?),
      partnerLocked: priv['partnerLocked'] as bool? ?? false,
      myVoteTeamId: priv['myVoteTeamId'] as String?,
      myBetrayalChoice: BetrayalChoice.fromWire(
        priv['myBetrayalChoice'] as String?,
      ),
      skipVotesCount: (pub['skipVotesCount'] as num?)?.toInt() ?? 0,
      skipTotalCount: (pub['skipTotalCount'] as num?)?.toInt() ?? 0,
      mySkipVoted: priv['mySkipVoted'] as bool? ?? false,
      wiretapAvailable: priv['wiretapAvailable'] as bool? ?? false,
      wiretapLeak: priv['wiretapLeak'] != null
          ? WiretapLeak.fromJson(priv['wiretapLeak'] as Map<String, dynamic>)
          : null,
      secretDeal: priv['secretDeal'] != null
          ? SecretDeal.fromJson(priv['secretDeal'] as Map<String, dynamic>)
          : null,
      privateNotice: priv['privateNotice'] as String?,
      lastRoundResult: pub['lastRoundResult'] != null
          ? RoundResultSummary.fromJson(
              pub['lastRoundResult'] as Map<String, dynamic>,
            )
          : null,
      lastTrialResult: pub['lastTrialResult'] != null
          ? TrialResultSummary.fromJson(
              pub['lastTrialResult'] as Map<String, dynamic>,
            )
          : null,
      gameOverSummary: pub['gameOverSummary'] != null
          ? GameOverSummary.fromJson(
              pub['gameOverSummary'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}
