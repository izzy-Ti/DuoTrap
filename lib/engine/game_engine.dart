import 'dart:math';

import 'package:duotrap/models/game_models.dart';

class EnginePlayerRecord {
  EnginePlayerRecord({
    required this.playerId,
    required this.name,
    required this.avatar,
    required this.pairCode,
    required this.isHost,
    this.teamId,
    this.connected = true,
    this.wallet = 0,
    this.role = PlayerRole.goodGuy,
    this.privateNotice,
  });

  final String playerId;
  String name;
  String avatar;
  final String pairCode;
  final bool isHost;
  String? teamId;
  bool connected;
  int wallet;
  PlayerRole role;
  String? privateNotice;

  int helpedSyncCount = 0;
  int stoleSyncCount = 0;
  int betrayalStolenAmount = 0;
  bool wasOriginalImposter = false;
  bool betrayedPartner = false;
  bool stayedLoyal = false;
}

class EngineTeamRecord {
  EngineTeamRecord({
    required this.teamId,
    required this.name,
    required this.colorId,
    required this.iconId,
    required this.playerIds,
  });

  final String teamId;
  String name;
  String colorId;
  String iconId;
  final List<String> playerIds;
  final List<PartnerMessage> chatHistory = [];
  SecretDeal? activeDeal;
  String? lastRoundMove;
  final Set<int> stoleSyncedRounds = {};
}

class EngineDispatch {
  const EngineDispatch({
    this.secretDealsByPlayer = const {},
    this.partnerMessagesByPlayer = const {},
    this.roundResult,
  });

  final Map<String, SecretDeal> secretDealsByPlayer;
  final Map<String, PartnerMessage> partnerMessagesByPlayer;
  final RoundResultSummary? roundResult;
}

/// Pure, deterministic-friendly host-authoritative DuoTrap game engine.
/// Manages lobby pairing, secret role assignment, scoped anti-peek snapshots,
/// 5-round battery/wallet rules, secret deals, trials, partner betrayal,
/// leaderboard titles, and instant rematch.
class DuoTrapEngine {
  DuoTrapEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  int _matchId = 1;
  GamePhase _phase = GamePhase.lobby;
  int _round = 0;
  int _timer = 0;
  int _battery = GameConstants.maxBattery;
  bool _chatLocked = false;
  int _teamSequence = 0;
  int _messageSequence = 0;

  final Map<String, EnginePlayerRecord> _players = {};
  final List<String> _playerOrder = [];
  final Map<String, EngineTeamRecord> _teams = {};
  final List<String> _teamOrder = [];

  final Map<String, Set<String>> _incomingPairRequests = {};
  final Map<String, Set<String>> _outgoingPairRequests = {};

  final Map<String, ActionChoice> _actionChoices = {};
  final Map<String, String> _votes = {};
  final Map<String, BetrayalChoice> _betrayalChoices = {};
  final Set<String> _skipVotes = {};

  String? _originalImposterTeamId;
  String? _currentImposterTeamId;
  bool _convertedTeamHappened = false;
  bool _roleRevealBeforeSecretDeal = false;

  int _wiretapRound = 2;
  String? _wiretapHolderTeamId;
  bool _wiretapUsed = false;
  WiretapLeak? _wiretapLeak;

  RoundResultSummary? _lastRoundResult;
  TrialResultSummary? _lastTrialResult;
  GameOverSummary? _gameOverSummary;

  GamePhase get phase => _phase;
  int get round => _round;
  int get timer => _timer;
  int get battery => _battery;
  int get matchId => _matchId;
  bool get chatLocked => _chatLocked;
  List<String> get playerIds => List.unmodifiable(_playerOrder);
  List<String> get teamIds => List.unmodifiable(_teamOrder);

  String _nextPairCode() {
    final used = _players.values.map((p) => p.pairCode).toSet();
    for (var attempt = 0; attempt < 200; attempt++) {
      final code = (10 + _random.nextInt(90)).toString();
      if (!used.contains(code)) return code;
    }
    for (var code = 10; code <= 99; code++) {
      final str = code.toString();
      if (!used.contains(str)) return str;
    }
    return '${_players.length + 10}';
  }

  /// Registers a player or reconnects an existing `playerId` UUID.
  /// Returns `null` on success, or an error string if rejected.
  String? joinOrReconnectPlayer({
    required String playerId,
    required String name,
    required String avatar,
    required bool isHost,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return 'Please enter a valid nickname.';

    final existing = _players[playerId];
    if (existing != null) {
      existing.connected = true;
      if (_phase == GamePhase.lobby) {
        existing.name = trimmedName;
        existing.avatar = avatar;
      }
      return null;
    }

    if (_phase != GamePhase.lobby) {
      return 'Match is already in progress. Rejoin with your original player ID.';
    }

    final record = EnginePlayerRecord(
      playerId: playerId,
      name: trimmedName,
      avatar: avatar,
      pairCode: _nextPairCode(),
      isHost: isHost,
    );
    _players[playerId] = record;
    _playerOrder.add(playerId);
    _incomingPairRequests[playerId] = {};
    _outgoingPairRequests[playerId] = {};
    return null;
  }

  void markDisconnected(String playerId) {
    final player = _players[playerId];
    if (player != null) {
      player.connected = false;
    }
  }

  String? requestPair({
    required String fromPlayerId,
    String? targetPlayerId,
    String? targetPairCode,
  }) {
    if (_phase != GamePhase.lobby) {
      return 'Teams can only be changed in the lobby.';
    }
    final from = _players[fromPlayerId];
    if (from == null) return 'Player not found.';
    if (from.teamId != null) return 'You are already paired in a team.';

    EnginePlayerRecord? target;
    if (targetPlayerId != null) {
      target = _players[targetPlayerId];
    } else if (targetPairCode != null) {
      final normalized = targetPairCode.trim();
      for (final p in _players.values) {
        if (p.pairCode == normalized) {
          target = p;
          break;
        }
      }
    }

    if (target == null) return 'Target player not found.';
    if (target.playerId == fromPlayerId) {
      return 'You cannot pair with yourself.';
    }
    if (target.teamId != null) {
      return '${target.name} is already in a team.';
    }

    // Mutual request auto-pairs immediately.
    if (_incomingPairRequests[fromPlayerId]?.contains(target.playerId) ??
        false) {
      return _createTeamPair(target.playerId, fromPlayerId);
    }

    _outgoingPairRequests[fromPlayerId]?.add(target.playerId);
    _incomingPairRequests[target.playerId]?.add(fromPlayerId);
    return null;
  }

  String? respondPair({
    required String playerId,
    required String requesterPlayerId,
    required bool accept,
  }) {
    if (_phase != GamePhase.lobby) {
      return 'Teams can only be changed in the lobby.';
    }
    _incomingPairRequests[playerId]?.remove(requesterPlayerId);
    _outgoingPairRequests[requesterPlayerId]?.remove(playerId);

    if (!accept) return null;

    final p1 = _players[requesterPlayerId];
    final p2 = _players[playerId];
    if (p1 == null || p2 == null) return 'Player not found.';
    if (p1.teamId != null || p2.teamId != null) {
      return 'One of the players is already paired.';
    }

    return _createTeamPair(requesterPlayerId, playerId);
  }

  String? _createTeamPair(String playerAId, String playerBId) {
    _teamSequence++;
    final preset =
        GameConstants.teamStyleRefs[(_teamSequence - 1) %
            GameConstants.teamStyleRefs.length];
    final iconId =
        GameConstants.teamIconIds[(_teamSequence - 1) %
            GameConstants.teamIconIds.length];
    final teamId = 'team_$_teamSequence';
    final nameA = _players[playerAId]?.name ?? 'Player 1';
    final nameB = _players[playerBId]?.name ?? 'Player 2';
    final team = EngineTeamRecord(
      teamId: teamId,
      name: '$nameA & $nameB',
      colorId: preset.id,
      iconId: iconId,
      playerIds: [playerAId, playerBId],
    );
    _teams[teamId] = team;
    _teamOrder.add(teamId);

    _players[playerAId]!.teamId = teamId;
    _players[playerBId]!.teamId = teamId;
    _clearPairRequestsFor(playerAId);
    _clearPairRequestsFor(playerBId);
    return null;
  }

  void _clearPairRequestsFor(String playerId) {
    final incoming = List<String>.from(_incomingPairRequests[playerId] ?? []);
    for (final req in incoming) {
      _outgoingPairRequests[req]?.remove(playerId);
    }
    _incomingPairRequests[playerId]?.clear();

    final outgoing = List<String>.from(_outgoingPairRequests[playerId] ?? []);
    for (final target in outgoing) {
      _incomingPairRequests[target]?.remove(playerId);
    }
    _outgoingPairRequests[playerId]?.clear();
  }

  String? unpairPlayer(String playerId) {
    if (_phase != GamePhase.lobby) {
      return 'Teams can only be changed in the lobby.';
    }
    final player = _players[playerId];
    if (player == null || player.teamId == null) return null;
    final teamId = player.teamId!;
    final team = _teams.remove(teamId);
    _teamOrder.remove(teamId);
    if (team != null) {
      for (final pid in team.playerIds) {
        _players[pid]?.teamId = null;
      }
    }
    return null;
  }

  String? updateTeamIdentity({
    required String playerId,
    required String name,
    required String colorId,
    required String iconId,
  }) {
    if (_phase != GamePhase.lobby) {
      return 'Team identity can only be edited in the lobby.';
    }
    final player = _players[playerId];
    if (player == null || player.teamId == null) {
      return 'You must be in a team first.';
    }
    final team = _teams[player.teamId!];
    if (team == null) return 'Team not found.';
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      team.name = trimmed.length > 24 ? trimmed.substring(0, 24) : trimmed;
    }
    team.colorId = colorId;
    team.iconId = iconId;
    return null;
  }

  String? canStartMatch() {
    if (_phase != GamePhase.lobby) return 'Match already started.';
    if (_teamOrder.length < GameConstants.minTeamsToStart) {
      return 'Need at least ${GameConstants.minTeamsToStart} paired teams (${GameConstants.minTeamsToStart * 2} players) to start.';
    }
    final unpaired = _playerOrder
        .where((id) => _players[id]?.teamId == null)
        .map((id) => _players[id]!.name)
        .toList();
    if (unpaired.isNotEmpty) {
      return 'All players must pair into Teams of 2 first (waiting on: ${unpaired.join(', ')}).';
    }
    return null;
  }

  String? startGame() {
    final validation = canStartMatch();
    if (validation != null) return validation;

    _resetMatchStatsForStart();
    _assignInitialRoles();

    _round = 1;
    _phase = GamePhase.roleReveal;
    _timer = 0;
    return null;
  }

  void _resetMatchStatsForStart() {
    _battery = GameConstants.maxBattery;
    _chatLocked = false;
    _actionChoices.clear();
    _votes.clear();
    _betrayalChoices.clear();
    _skipVotes.clear();
    _lastRoundResult = null;
    _lastTrialResult = null;
    _gameOverSummary = null;
    _convertedTeamHappened = false;
    _roleRevealBeforeSecretDeal = false;
    _wiretapRound = 2 + _random.nextInt(3); // random round 2, 3, or 4
    _wiretapHolderTeamId = null;
    _wiretapUsed = false;
    _wiretapLeak = null;

    for (final player in _players.values) {
      player.wallet = 0;
      player.role = PlayerRole.goodGuy;
      player.privateNotice = null;
      player.helpedSyncCount = 0;
      player.stoleSyncCount = 0;
      player.betrayalStolenAmount = 0;
      player.wasOriginalImposter = false;
      player.betrayedPartner = false;
      player.stayedLoyal = false;
    }

    for (final team in _teams.values) {
      team.activeDeal = null;
      team.lastRoundMove = null;
      team.stoleSyncedRounds.clear();
      team.chatHistory.clear();
    }
  }

  void _assignInitialRoles() {
    final imposterTeamId = _teamOrder[_random.nextInt(_teamOrder.length)];
    _originalImposterTeamId = imposterTeamId;
    _currentImposterTeamId = imposterTeamId;
    final imposterTeam = _teams[imposterTeamId]!;
    for (final pid in imposterTeam.playerIds) {
      final p = _players[pid]!;
      p.role = PlayerRole.imposter;
      p.wasOriginalImposter = true;
    }
  }

  String? submitAction({
    required String playerId,
    required int round,
    required ActionChoice choice,
  }) {
    if (_phase != GamePhase.action || round != _round) {
      return 'Action phase is not active for round $round.';
    }
    final player = _players[playerId];
    if (player == null || player.teamId == null) {
      return 'Only paired players can act.';
    }
    _actionChoices[playerId] = choice;
    return null;
  }

  bool get allPlayersSubmittedAction =>
      _phase == GamePhase.action &&
      _players.values
          .where((p) => p.teamId != null)
          .every((p) => _actionChoices.containsKey(p.playerId));

  ({PartnerMessage? message, List<String> recipients, String? error})
  sendPartnerChat({required String senderId, required String text}) {
    if (_chatLocked) {
      return (
        message: null,
        recipients: const [],
        error: 'Private partner chat is locked for the Final Round!',
      );
    }
    final sender = _players[senderId];
    if (sender == null || sender.teamId == null) {
      return (
        message: null,
        recipients: const [],
        error: 'You must be paired in a team to chat.',
      );
    }
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return (message: null, recipients: const [], error: 'Empty message.');
    }
    final team = _teams[sender.teamId!]!;
    _messageSequence++;
    final msg = PartnerMessage(
      id: 'msg_${_matchId}_$_messageSequence',
      senderId: senderId,
      senderName: sender.name,
      text: trimmed.length > 240 ? trimmed.substring(0, 240) : trimmed,
      timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    team.chatHistory.add(msg);
    if (team.chatHistory.length > 80) {
      team.chatHistory.removeAt(0);
    }
    return (
      message: msg,
      recipients: List<String>.from(team.playerIds),
      error: null,
    );
  }

  String? submitVote({
    required String playerId,
    required String targetTeamId,
  }) {
    if (_phase != GamePhase.trial) {
      return 'Trial voting is not active.';
    }
    final player = _players[playerId];
    if (player == null || player.teamId == null) return 'Player not paired.';
    if (player.teamId == targetTeamId) {
      return 'You cannot vote for your own team.';
    }
    if (!_teams.containsKey(targetTeamId)) {
      return 'Selected team does not exist.';
    }
    _votes[playerId] = targetTeamId;
    return null;
  }

  bool get allPlayersSubmittedVote =>
      _phase == GamePhase.trial &&
      _players.values
          .where((p) => p.teamId != null)
          .every((p) => _votes.containsKey(p.playerId));

  String? submitBetrayal({
    required String playerId,
    required BetrayalChoice choice,
  }) {
    if (_phase != GamePhase.betrayal) {
      return 'Partner betrayal phase is not active.';
    }
    final player = _players[playerId];
    if (player == null || player.teamId == null) return 'Player not paired.';
    _betrayalChoices[playerId] = choice;
    return null;
  }

  bool get allPlayersSubmittedBetrayal =>
      _phase == GamePhase.betrayal &&
      _players.values
          .where((p) => p.teamId != null)
          .every((p) => _betrayalChoices.containsKey(p.playerId));

  List<EnginePlayerRecord> get _activeMatchPlayers {
    final connected = _players.values
        .where((p) => p.teamId != null && p.connected)
        .toList();
    if (connected.isNotEmpty) return connected;
    return _players.values.where((p) => p.teamId != null).toList();
  }

  /// Registers a unanimous vote from [playerId] to skip the current phase timer.
  String? submitSkipPhase(String playerId) {
    if (_phase == GamePhase.lobby || _phase == GamePhase.gameOver) {
      return 'Skip is only available during an active round.';
    }
    final player = _players[playerId];
    if (player == null || player.teamId == null) {
      return 'Only paired players can vote to skip.';
    }
    _skipVotes.add(playerId);
    return null;
  }

  bool get allPlayersVotedSkip {
    if (_phase == GamePhase.lobby || _phase == GamePhase.gameOver) return false;
    final active = _activeMatchPlayers;
    return active.isNotEmpty && active.every((p) => _skipVotes.contains(p.playerId));
  }

  /// Shrinks remaining countdown to [seconds] when all players have locked in.
  void fastForwardTimerTo(int seconds) {
    if (_timer > seconds && seconds >= 1) {
      _timer = seconds;
    }
  }

  /// Cancels an active match and returns all paired players/teams to lobby.
  void cancelToLobby() {
    _resetMatchStatsForStart();
    _phase = GamePhase.lobby;
    _round = 0;
    _timer = 0;
  }

  String? useWiretap({
    required String playerId,
    required String targetTeamId,
  }) {
    if (_phase == GamePhase.lobby ||
        _phase == GamePhase.gameOver ||
        _phase == GamePhase.roleReveal) {
      return 'Wiretap is not available right now.';
    }
    final player = _players[playerId];
    if (player == null || player.teamId == null) {
      return 'Only paired players can use Wiretap.';
    }
    if (player.teamId != _wiretapHolderTeamId || _round < _wiretapRound) {
      return 'Your team does not have Spy Power.';
    }
    if (_wiretapUsed) {
      return 'Spy Power was already used this match.';
    }
    if (targetTeamId == player.teamId) {
      return 'Pick a different team to wiretap.';
    }
    final targetTeam = _teams[targetTeamId];
    if (targetTeam == null) {
      return 'Selected team does not exist.';
    }

    final hasChat = targetTeam.chatHistory.isNotEmpty;
    final hasMove = targetTeam.lastRoundMove != null;
    final showChat = hasChat && (!hasMove || _random.nextBool());

    if (showChat) {
      final msg =
          targetTeam.chatHistory[_random.nextInt(targetTeam.chatHistory.length)];
      _wiretapLeak = WiretapLeak(
        targetTeamId: targetTeam.teamId,
        targetTeamName: targetTeam.name,
        factRound: max(1, _round - 1),
        factType: 'CHAT',
        chatSender: msg.senderName,
        chatText: msg.text,
      );
    } else {
      _wiretapLeak = WiretapLeak(
        targetTeamId: targetTeam.teamId,
        targetTeamName: targetTeam.name,
        factRound: max(1, _round - 1),
        factType: 'MOVE',
        leakedMove: targetTeam.lastRoundMove ?? 'NO_SYNC',
      );
    }

    _wiretapUsed = true;
    return null;
  }

  /// Timers are disabled; rounds advance when all players lock in or Host continues.
  EngineDispatch tickSecond() => const EngineDispatch();

  /// Resolves the active phase immediately (used when all lock in or Host continues).
  EngineDispatch advancePhaseNow() {
    _skipVotes.clear();
    switch (_phase) {
      case GamePhase.lobby:
      case GamePhase.gameOver:
        return const EngineDispatch();
      case GamePhase.roleReveal:
        if (_roleRevealBeforeSecretDeal) {
          _roleRevealBeforeSecretDeal = false;
          return _beginRoundWithSecretDeals(_round);
        }
        _phase = GamePhase.action;
        _timer = 0;
        return const EngineDispatch();
      case GamePhase.secretDeal:
        _phase = GamePhase.action;
        _timer = 0;
        return const EngineDispatch();
      case GamePhase.action:
        return _resolveActionRound();
      case GamePhase.roundSummary:
        return _advanceFromRoundSummary();
      case GamePhase.trial:
        return _resolveTrial();
      case GamePhase.trialResult:
        return _advanceFromTrialResult();
      case GamePhase.betrayal:
        _resolveBetrayal();
        return const EngineDispatch();
    }
  }

  EngineDispatch _resolveActionRound() {
    var helpedCount = 0;
    var stoleCount = 0;
    var failedSyncCount = 0;
    var teamBatteryDelta = 0;

    for (final teamId in _teamOrder) {
      final team = _teams[teamId]!;
      final pA = _players[team.playerIds[0]]!;
      final pB = _players[team.playerIds[1]]!;
      final cA = _actionChoices[pA.playerId];
      final cB = _actionChoices[pB.playerId];

      final isDoubleStakes =
          team.activeDeal != null &&
          team.activeDeal!.roundIssued == _round &&
          team.activeDeal!.type == SecretDealType.doubleStakes;
      final multiplier = isDoubleStakes ? 2 : 1;

      if (cA != null && cA == cB) {
        if (cA == ActionChoice.help) {
          helpedCount++;
          team.lastRoundMove = 'HELP';
          teamBatteryDelta += GameConstants.helpBatteryDelta * multiplier;
          final pts = GameConstants.helpPointsPerPlayer * multiplier;
          pA.wallet += pts;
          pB.wallet += pts;
          pA.helpedSyncCount++;
          pB.helpedSyncCount++;
        } else {
          stoleCount++;
          team.lastRoundMove = 'STEAL';
          teamBatteryDelta += GameConstants.stealBatteryDelta * multiplier;
          final pts = GameConstants.stealPointsPerPlayer * multiplier;
          pA.wallet += pts;
          pB.wallet += pts;
          pA.stoleSyncCount++;
          pB.stoleSyncCount++;
          team.stoleSyncedRounds.add(_round);
        }
        if (isDoubleStakes) {
          team.activeDeal = team.activeDeal!.copyWith(
            resolved: true,
            succeeded: true,
          );
        }
      } else {
        failedSyncCount++;
        team.lastRoundMove = 'NO_SYNC';
        if (isDoubleStakes) {
          team.activeDeal = team.activeDeal!.copyWith(
            resolved: true,
            succeeded: false,
          );
        }
      }
    }

    final prevBattery = _battery;
    final nextBattery =
        (_battery - GameConstants.baselineRoundDrain + teamBatteryDelta).clamp(
          0,
          GameConstants.maxBattery,
        );
    _battery = nextBattery;

    final summary = RoundResultSummary(
      round: _round,
      helpedCount: helpedCount,
      stoleCount: stoleCount,
      failedSyncCount: failedSyncCount,
      previousBattery: prevBattery,
      newBattery: nextBattery,
      bunkerShutDown: nextBattery <= 0,
    );
    _lastRoundResult = summary;
    _actionChoices.clear();
    for (final p in _players.values) {
      p.privateNotice = null;
    }

    _phase = GamePhase.roundSummary;
    _timer = GameConstants.roundSummarySeconds;
    return EngineDispatch(roundResult: summary);
  }

  EngineDispatch _advanceFromRoundSummary() {
    if (_battery <= 0) {
      _finalizeGameOver(
        winnerFaction: 'IMPOSTERS',
        winReason:
            'Shared Money hit 0% in Round $_round — immediate Imposter victory!',
        betrayalReveals: const [],
      );
      return const EngineDispatch();
    }

    if (_round == 2 || _round == 3) {
      _votes.clear();
      _phase = GamePhase.trial;
      _timer = GameConstants.trialSeconds;
      return const EngineDispatch();
    }

    if (_round == 1) {
      return _beginRoundWithSecretDeals(2);
    }

    if (_round == 4) {
      // Round 5 begins: Private Partner Chat locks shut before the final round.
      _round = 5;
      _chatLocked = true;
      for (final team in _teams.values) {
        team.activeDeal = null;
      }
      _phase = GamePhase.action;
      _timer = GameConstants.actionSeconds;
      return const EngineDispatch();
    }

    // Round 5 finished with Battery > 0 -> Partner Betrayal Climax.
    _betrayalChoices.clear();
    _phase = GamePhase.betrayal;
    _timer = GameConstants.betrayalSeconds;
    return const EngineDispatch();
  }

  EngineDispatch _beginRoundWithSecretDeals(int nextRound) {
    _round = nextRound;
    if (nextRound == _wiretapRound &&
        _wiretapHolderTeamId == null &&
        _teamOrder.isNotEmpty) {
      _wiretapHolderTeamId = _teamOrder[_random.nextInt(_teamOrder.length)];
    }
    for (final team in _teams.values) {
      team.activeDeal = null;
    }
    for (final p in _players.values) {
      p.privateNotice = null;
    }

    final goodGuyTeamIds = _teamOrder
        .where((id) => id != _currentImposterTeamId)
        .toList();
    final dealsByPlayer = <String, SecretDeal>{};

    if (goodGuyTeamIds.isNotEmpty) {
      goodGuyTeamIds.shuffle(_random);
      final maxRecipients = goodGuyTeamIds.length >= 3 ? 2 : 1;
      final recipientCount = min(
        goodGuyTeamIds.length,
        1 + _random.nextInt(maxRecipients),
      );
      final chosenIds = goodGuyTeamIds.take(recipientCount).toList();

      for (final teamId in chosenIds) {
        final deal = _createDealForTeam(teamId, nextRound);
        _teams[teamId]!.activeDeal = deal;
        for (final pid in _teams[teamId]!.playerIds) {
          dealsByPlayer[pid] = deal;
        }
      }
    }

    _phase = GamePhase.secretDeal;
    _timer = GameConstants.secretDealSeconds;
    return EngineDispatch(secretDealsByPlayer: dealsByPlayer);
  }

  SecretDeal _createDealForTeam(String teamId, int roundIssued) {
    // Round 4 has no following trial, so avoid trial-conditioned deals in Round 4.
    final availableTypes = roundIssued <= 3
        ? SecretDealType.values
        : [SecretDealType.doubleStakes];
    final type = availableTypes[_random.nextInt(availableTypes.length)];

    switch (type) {
      case SecretDealType.stealAndStayClean:
        return SecretDeal(
          dealId: type.dealId,
          type: type,
          roundIssued: roundIssued,
          description:
              'Press STEAL this round. If your team receives 0 votes in the next trial, both partners earn +${GameConstants.stealCleanDealBonus} bonus points!',
        );
      case SecretDealType.frameTeam:
        final otherTeams = _teamOrder.where((id) => id != teamId).toList();
        final targetId = otherTeams[_random.nextInt(otherTeams.length)];
        final targetName = _teams[targetId]!.name;
        return SecretDeal(
          dealId: type.dealId,
          type: type,
          roundIssued: roundIssued,
          targetTeamId: targetId,
          targetTeamName: targetName,
          description:
              'Convince the room to vote out $targetName in the next trial for +${GameConstants.frameTeamDealBonus} bonus points each!',
        );
      case SecretDealType.doubleStakes:
        return SecretDeal(
          dealId: type.dealId,
          type: type,
          roundIssued: roundIssued,
          description:
              'Double Stakes: Your team\'s next move applies 2x points and 2x Money change.',
        );
    }
  }

  EngineDispatch _resolveTrial() {
    final voteCounts = <String, int>{for (final id in _teamOrder) id: 0};
    for (final targetId in _votes.values) {
      if (voteCounts.containsKey(targetId)) {
        voteCounts[targetId] = voteCounts[targetId]! + 1;
      }
    }

    var maxVotes = 0;
    for (final count in voteCounts.values) {
      if (count > maxVotes) maxVotes = count;
    }

    final topTeams = maxVotes > 0
        ? voteCounts.entries
              .where((e) => e.value == maxVotes)
              .map((e) => e.key)
              .toList()
        : <String>[];

    String? exposedTeamId;
    String? exposedTeamName;
    bool? wasImposter;
    var tieOccurred = false;
    late String headline;

    for (final p in _players.values) {
      p.privateNotice = null;
    }

    if (maxVotes == 0) {
      headline = 'No votes cast — nobody was exposed.';
    } else if (topTeams.length > 1) {
      tieOccurred = true;
      headline = 'Tie vote! No team was exposed.';
    } else {
      exposedTeamId = topTeams.first;
      final exposedTeam = _teams[exposedTeamId]!;
      exposedTeamName = exposedTeam.name;
      wasImposter = exposedTeamId == _currentImposterTeamId;

      if (wasImposter) {
        for (final pid in exposedTeam.playerIds) {
          final p = _players[pid]!;
          p.wallet = max(0, p.wallet - GameConstants.caughtImposterPenalty);
          p.role = PlayerRole.goodGuy;
          p.privateNotice =
              'EXPOSED! Lost -${GameConstants.caughtImposterPenalty} pts and reverted to Good Guy.';
        }

        // Convert one random remaining Good Guy team secretly into new Imposters.
        final candidates = _teamOrder
            .where((id) => id != exposedTeamId)
            .toList();
        if (candidates.isNotEmpty) {
          final nextImposterTeamId =
              candidates[_random.nextInt(candidates.length)];
          _currentImposterTeamId = nextImposterTeamId;
          _convertedTeamHappened = true;
          for (final pid in _teams[nextImposterTeamId]!.playerIds) {
            final p = _players[pid]!;
            p.role = PlayerRole.imposter;
            p.privateNotice =
                'SECRET CONVERSION: You are now the new Imposters!';
          }
        }
        headline =
            '$exposedTeamName was EXPOSED as the Imposters! (-${GameConstants.caughtImposterPenalty} pts each)';
      } else {
        for (final pid in exposedTeam.playerIds) {
          final p = _players[pid]!;
          p.wallet = max(0, p.wallet - GameConstants.votedInnocentPenalty);
          p.privateNotice =
              'WRONGFULLY ACCUSED! Lost -${GameConstants.votedInnocentPenalty} pts.';
        }
        if (_currentImposterTeamId != null) {
          for (final pid in _teams[_currentImposterTeamId!]!.playerIds) {
            final p = _players[pid]!;
            p.wallet += GameConstants.imposterEscapedTrialBonus;
            p.privateNotice =
                'IMPOSTER BONUS! +${GameConstants.imposterEscapedTrialBonus} pts while $exposedTeamName took the blame.';
          }
        }
        headline =
            '$exposedTeamName was INNOCENT! (-${GameConstants.votedInnocentPenalty} pts each)';
      }
    }

    // Resolve trial-based Secret Deals issued for this round.
    for (final teamId in _teamOrder) {
      final team = _teams[teamId]!;
      final deal = team.activeDeal;
      if (deal == null || deal.roundIssued != _round || deal.resolved) continue;

      if (deal.type == SecretDealType.stealAndStayClean) {
        final stoleThisRound = team.stoleSyncedRounds.contains(_round);
        final zeroVotes = (voteCounts[teamId] ?? 0) == 0;
        final success = stoleThisRound && zeroVotes;
        team.activeDeal = deal.copyWith(resolved: true, succeeded: success);
        if (success) {
          for (final pid in team.playerIds) {
            final p = _players[pid]!;
            p.wallet += GameConstants.stealCleanDealBonus;
            p.privateNotice =
                'SECRET DEAL PAID OUT! +${GameConstants.stealCleanDealBonus} pts.';
          }
        }
      } else if (deal.type == SecretDealType.frameTeam) {
        final success =
            exposedTeamId != null && exposedTeamId == deal.targetTeamId;
        team.activeDeal = deal.copyWith(resolved: true, succeeded: success);
        if (success) {
          for (final pid in team.playerIds) {
            final p = _players[pid]!;
            p.wallet += GameConstants.frameTeamDealBonus;
            p.privateNotice =
                'SECRET DEAL PAID OUT! +${GameConstants.frameTeamDealBonus} pts.';
          }
        }
      }
    }

    _lastTrialResult = TrialResultSummary(
      afterRound: _round,
      exposedTeamId: exposedTeamId,
      exposedTeamName: exposedTeamName,
      wasImposter: wasImposter,
      tieOccurred: tieOccurred,
      voteCounts: voteCounts,
      headline: headline,
    );
    _votes.clear();
    _phase = GamePhase.trialResult;
    _timer = GameConstants.trialResultSeconds;
    return const EngineDispatch();
  }

  EngineDispatch _advanceFromTrialResult() {
    if (_lastTrialResult?.wasImposter == true) {
      for (final p in _players.values) {
        p.privateNotice = null;
      }
      _round++;
      _roleRevealBeforeSecretDeal = true;
      _phase = GamePhase.roleReveal;
      _timer = 0;
      return const EngineDispatch();
    }
    return _beginRoundWithSecretDeals(_round + 1);
  }

  void _resolveBetrayal() {
    final reveals = <BetrayalPairReveal>[];
    for (final teamId in _teamOrder) {
      final team = _teams[teamId]!;
      final pA = _players[team.playerIds[0]]!;
      final pB = _players[team.playerIds[1]]!;
      final cA = _betrayalChoices[pA.playerId] ?? BetrayalChoice.loyal;
      final cB = _betrayalChoices[pB.playerId] ?? BetrayalChoice.loyal;

      final beforeA = pA.wallet;
      final beforeB = pB.wallet;
      late String outcomeLabel;

      if (cA == BetrayalChoice.loyal && cB == BetrayalChoice.loyal) {
        pA.wallet += GameConstants.mutualLoyaltyBonus;
        pB.wallet += GameConstants.mutualLoyaltyBonus;
        pA.stayedLoyal = true;
        pB.stayedLoyal = true;
        outcomeLabel = 'Mutual Loyalty (+25 pts each)';
      } else if (cA == BetrayalChoice.betray && cB == BetrayalChoice.loyal) {
        final stolen = (pB.wallet * 0.5).round();
        pB.wallet -= stolen;
        pA.wallet += stolen;
        pA.betrayedPartner = true;
        pA.betrayalStolenAmount += stolen;
        pB.stayedLoyal = true;
        outcomeLabel = '${pA.name} betrayed ${pB.name} (+$stolen pts)';
      } else if (cB == BetrayalChoice.betray && cA == BetrayalChoice.loyal) {
        final stolen = (pA.wallet * 0.5).round();
        pA.wallet -= stolen;
        pB.wallet += stolen;
        pB.betrayedPartner = true;
        pB.betrayalStolenAmount += stolen;
        pA.stayedLoyal = true;
        outcomeLabel = '${pB.name} betrayed ${pA.name} (+$stolen pts)';
      } else {
        final lossA = (pA.wallet * 0.4).round();
        final lossB = (pB.wallet * 0.4).round();
        pA.wallet -= lossA;
        pB.wallet -= lossB;
        pA.betrayedPartner = true;
        pB.betrayedPartner = true;
        outcomeLabel = 'Double Cross (-40% wallets)';
      }

      reveals.add(
        BetrayalPairReveal(
          teamId: teamId,
          teamName: team.name,
          playerAId: pA.playerId,
          playerAName: pA.name,
          playerAChoice: cA,
          playerABefore: beforeA,
          playerAAfter: pA.wallet,
          playerBId: pB.playerId,
          playerBName: pB.name,
          playerBChoice: cB,
          playerBBefore: beforeB,
          playerBAfter: pB.wallet,
          outcomeLabel: outcomeLabel,
        ),
      );
    }

    final sorted = _players.values.where((p) => p.teamId != null).toList()
      ..sort((a, b) {
        final byWallet = b.wallet.compareTo(a.wallet);
        if (byWallet != 0) return byWallet;
        return b.helpedSyncCount.compareTo(a.helpedSyncCount);
      });

    final topWallet = sorted.isEmpty ? 0 : sorted.first.wallet;
    final imposterRichest = sorted.any(
      (p) => p.role == PlayerRole.imposter && p.wallet == topWallet,
    );

    if (imposterRichest) {
      _finalizeGameOver(
        winnerFaction: 'IMPOSTERS',
        winReason:
            'The group saved the Money, but an Imposter finished as the richest player!',
        betrayalReveals: reveals,
      );
    } else {
      _finalizeGameOver(
        winnerFaction: 'GOOD_GUYS',
        winReason:
            'Shared Money survived all 5 rounds at $_battery% and Good Guys topped the vault!',
        betrayalReveals: reveals,
      );
    }
  }

  void _finalizeGameOver({
    required String winnerFaction,
    required String winReason,
    required List<BetrayalPairReveal> betrayalReveals,
  }) {
    final activePlayers =
        _players.values.where((p) => p.teamId != null).toList()..sort((a, b) {
          final byWallet = b.wallet.compareTo(a.wallet);
          if (byWallet != 0) return byWallet;
          return a.name.compareTo(b.name);
        });

    final titles = _computePlayerTitles(activePlayers);
    final entries = <LeaderboardEntry>[];
    for (var i = 0; i < activePlayers.length; i++) {
      final p = activePlayers[i];
      entries.add(
        LeaderboardEntry(
          rank: i + 1,
          playerId: p.playerId,
          name: p.name,
          avatar: p.avatar,
          teamId: p.teamId!,
          teamName: _teams[p.teamId!]?.name ?? 'Team',
          wallet: p.wallet,
          finalRole: p.role,
          wasOriginalImposter: p.wasOriginalImposter,
          title: titles[p.playerId],
        ),
      );
    }

    final origTeamId = _originalImposterTeamId ?? _teamOrder.first;
    final finalTeamId = _currentImposterTeamId ?? origTeamId;
    _gameOverSummary = GameOverSummary(
      winnerFaction: winnerFaction,
      winReason: winReason,
      originalImposterTeamId: origTeamId,
      originalImposterTeamName: _teams[origTeamId]?.name ?? 'Unknown',
      finalImposterTeamId: finalTeamId,
      finalImposterTeamName: _teams[finalTeamId]?.name ?? 'Unknown',
      convertedTeamHappened: _convertedTeamHappened,
      betrayalReveals: betrayalReveals,
      leaderboard: entries,
    );
    _phase = GamePhase.gameOver;
    _timer = 0;
  }

  Map<String, String> _computePlayerTitles(List<EnginePlayerRecord> sorted) {
    final titles = <String, String>{};
    if (sorted.isEmpty) return titles;

    // 1. MVP -> #1 richest player
    titles[sorted.first.playerId] = 'MVP';

    // 2. Cold-Blooded Backstabber -> betrayer who stole the most
    final backstabbers =
        sorted.where((p) => p.betrayalStolenAmount > 0).toList()
          ..sort((a, b) => b.betrayalStolenAmount.compareTo(a.betrayalStolenAmount));
    for (final p in backstabbers) {
      if (!titles.containsKey(p.playerId)) {
        titles[p.playerId] = 'Cold-Blooded Backstabber';
        break;
      }
    }

    // 3. Master Manipulator -> highest-scoring Imposter
    final imposters = sorted
        .where((p) => p.role == PlayerRole.imposter || p.wasOriginalImposter)
        .toList();
    for (final p in imposters) {
      if (!titles.containsKey(p.playerId)) {
        titles[p.playerId] = 'Master Manipulator';
        break;
      }
    }

    // 4. Loyal Soul -> highest-scoring loyal Good Guy who helped most
    final loyalPlayers =
        sorted
            .where((p) => p.stayedLoyal && !p.betrayedPartner)
            .toList()
          ..sort((a, b) => b.helpedSyncCount.compareTo(a.helpedSyncCount));
    for (final p in loyalPlayers) {
      if (!titles.containsKey(p.playerId)) {
        titles[p.playerId] = 'Loyal Soul';
        break;
      }
    }

    return titles;
  }

  /// Instant Rematch: preserves connected players and restarts with either
  /// the existing teams or shuffled pairs of 2.
  String? rematch({required bool shufflePartners}) {
    if (_phase != GamePhase.gameOver) {
      return 'Rematch is only available after the match ends.';
    }

    _matchId++;

    if (shufflePartners) {
      final eligibleIds = _playerOrder
          .where((id) => _players[id]?.connected ?? false)
          .toList();
      if (eligibleIds.length < GameConstants.minTeamsToStart * 2) {
        // Fallback to all known players if some are briefly reconnecting.
        eligibleIds
          ..clear()
          ..addAll(_playerOrder);
      }
      eligibleIds.shuffle(_random);

      _teams.clear();
      _teamOrder.clear();
      for (final p in _players.values) {
        p.teamId = null;
      }

      for (var i = 0; i + 1 < eligibleIds.length; i += 2) {
        _createTeamPair(eligibleIds[i], eligibleIds[i + 1]);
      }
    }

    if (_teamOrder.length < GameConstants.minTeamsToStart ||
        _playerOrder.any((id) => _players[id]?.teamId == null)) {
      _phase = GamePhase.lobby;
      _round = 0;
      _timer = 0;
      _battery = GameConstants.maxBattery;
      _gameOverSummary = null;
      return null;
    }

    _resetMatchStatsForStart();
    _assignInitialRoles();
    _round = 1;
    _phase = GamePhase.roleReveal;
    _timer = 0;
    return null;
  }

  /// Produces a strictly scoped `ClientGameState` snapshot for [playerId].
  /// Anti-Peek guarantee: NO secret role, wallet, Secret Deal, action/vote/betrayal
  /// choice, or partner chat of any other player/team is ever included.
  ClientGameState buildStateForPlayer(String playerId) {
    final target = _players[playerId]!;

    final publicPlayers = _playerOrder.map((id) {
      final p = _players[id]!;
      var submitted = false;
      if (_phase == GamePhase.action) {
        submitted = _actionChoices.containsKey(id);
      } else if (_phase == GamePhase.trial) {
        submitted = _votes.containsKey(id);
      } else if (_phase == GamePhase.betrayal) {
        submitted = _betrayalChoices.containsKey(id);
      }
      return PlayerInfo(
        playerId: p.playerId,
        name: p.name,
        avatar: p.avatar,
        pairCode: p.pairCode,
        teamId: p.teamId,
        connected: p.connected,
        isHost: p.isHost,
        hasSubmitted: submitted,
      );
    }).toList();

    final publicTeams = _teamOrder.map((tid) {
      final t = _teams[tid]!;
      return TeamInfo(
        teamId: t.teamId,
        name: t.name,
        colorId: t.colorId,
        iconId: t.iconId,
        playerIds: List<String>.from(t.playerIds),
      );
    }).toList();

    final myTeam = target.teamId != null ? _teams[target.teamId!] : null;
    String? partnerId;
    if (myTeam != null) {
      for (final pid in myTeam.playerIds) {
        if (pid != playerId) partnerId = pid;
      }
    }

    final partnerLocked = switch (_phase) {
      GamePhase.action =>
        partnerId != null && _actionChoices.containsKey(partnerId),
      GamePhase.trial => partnerId != null && _votes.containsKey(partnerId),
      GamePhase.betrayal =>
        partnerId != null && _betrayalChoices.containsKey(partnerId),
      _ => false,
    };

    final activePlayers = _activeMatchPlayers;
    final skipVotesCount = activePlayers
        .where((p) => _skipVotes.contains(p.playerId))
        .length;
    final isWiretapHolder =
        target.teamId != null &&
        target.teamId == _wiretapHolderTeamId &&
        _round >= _wiretapRound;
    final wiretapAvailable =
        isWiretapHolder &&
        !_wiretapUsed &&
        _phase != GamePhase.lobby &&
        _phase != GamePhase.gameOver &&
        _phase != GamePhase.roleReveal;

    return ClientGameState(
      matchId: _matchId,
      phase: _phase,
      round: _round,
      timer: _timer,
      battery: _battery,
      wallet: target.wallet,
      role: target.role,
      myPlayerId: target.playerId,
      myPairCode: target.pairCode,
      myTeamId: target.teamId,
      chatLocked: _chatLocked,
      players: publicPlayers,
      teams: publicTeams,
      incomingPairRequests: List<String>.from(
        _incomingPairRequests[playerId] ?? const [],
      ),
      outgoingPairRequests: List<String>.from(
        _outgoingPairRequests[playerId] ?? const [],
      ),
      partnerMessages: myTeam != null
          ? List<PartnerMessage>.from(myTeam.chatHistory)
          : const [],
      myActionChoice: _actionChoices[playerId],
      partnerLocked: partnerLocked,
      myVoteTeamId: _votes[playerId],
      myBetrayalChoice: _betrayalChoices[playerId],
      skipVotesCount: skipVotesCount,
      skipTotalCount: activePlayers.length,
      mySkipVoted: _skipVotes.contains(playerId),
      wiretapAvailable: wiretapAvailable,
      wiretapLeak: isWiretapHolder ? _wiretapLeak : null,
      secretDeal: myTeam?.activeDeal,
      privateNotice: target.privateNotice,
      lastRoundResult: _lastRoundResult,
      lastTrialResult: _lastTrialResult,
      gameOverSummary: _phase == GamePhase.gameOver ? _gameOverSummary : null,
    );
  }
}
