import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:duotrap/l10n/app_strings.dart';
import 'package:duotrap/main.dart';
import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/network/duotrap_client.dart';
import 'package:duotrap/network/hotspot_ip_service.dart';
import 'package:duotrap/screens/game_over_screen.dart';
import 'package:duotrap/screens/lobby_screen.dart';
import 'package:duotrap/screens/match_screen.dart';
import 'package:duotrap/services/player_identity_service.dart';
import 'package:duotrap/theme/duotrap_theme.dart';
import 'package:duotrap/widgets/bunker_art.dart';

class _FakeIdentityService extends PlayerIdentityService {
  @override
  Future<PlayerIdentity> loadOrCreate() async {
    return const PlayerIdentity(
      playerId: 'test-uuid',
      name: 'Alex',
      avatar: 'fox',
    );
  }

  @override
  Future<void> saveProfile({
    required String name,
    required String avatar,
  }) async {}

  @override
  Future<AppLanguage> loadLanguage() async => AppLanguage.en;

  @override
  Future<void> saveLanguage(AppLanguage lang) async {}
}

ClientGameState _sampleState({
  required GamePhase phase,
  int round = 1,
  bool chatLocked = false,
  SecretDeal? secretDeal,
  int skipVotesCount = 0,
  int skipTotalCount = 6,
  bool mySkipVoted = false,
  bool wiretapAvailable = false,
  WiretapLeak? wiretapLeak,
  RoundResultSummary? lastRoundResult,
  TrialResultSummary? lastTrialResult,
}) {
  const players = [
    PlayerInfo(
      playerId: 'p0',
      name: 'Alex',
      avatar: 'fox',
      pairCode: '11',
      teamId: 'team_1',
      connected: true,
      isHost: true,
      hasSubmitted: false,
    ),
    PlayerInfo(
      playerId: 'p1',
      name: 'Sam',
      avatar: 'owl',
      pairCode: '22',
      teamId: 'team_1',
      connected: true,
      isHost: false,
      hasSubmitted: true,
    ),
    PlayerInfo(
      playerId: 'p2',
      name: 'Kai',
      avatar: 'wolf',
      pairCode: '33',
      teamId: 'team_2',
      connected: true,
      isHost: false,
      hasSubmitted: false,
    ),
    PlayerInfo(
      playerId: 'p3',
      name: 'Mia',
      avatar: 'cat',
      pairCode: '44',
      teamId: 'team_2',
      connected: true,
      isHost: false,
      hasSubmitted: false,
    ),
    PlayerInfo(
      playerId: 'p4',
      name: 'Leo',
      avatar: 'raven',
      pairCode: '55',
      teamId: 'team_3',
      connected: true,
      isHost: false,
      hasSubmitted: false,
    ),
    PlayerInfo(
      playerId: 'p5',
      name: 'Zoe',
      avatar: 'bear',
      pairCode: '66',
      teamId: 'team_3',
      connected: true,
      isHost: false,
      hasSubmitted: false,
    ),
  ];

  const teams = [
    TeamInfo(
      teamId: 'team_1',
      name: 'Alex & Sam',
      colorId: 'blue',
      iconId: 'bolt',
      playerIds: ['p0', 'p1'],
    ),
    TeamInfo(
      teamId: 'team_2',
      name: 'Kai & Mia',
      colorId: 'coral',
      iconId: 'shield',
      playerIds: ['p2', 'p3'],
    ),
    TeamInfo(
      teamId: 'team_3',
      name: 'Leo & Zoe',
      colorId: 'mint',
      iconId: 'moon',
      playerIds: ['p4', 'p5'],
    ),
  ];

  return ClientGameState(
    matchId: 1,
    phase: phase,
    round: round,
    timer: 20,
    battery: 80,
    wallet: 45,
    role: PlayerRole.goodGuy,
    myPlayerId: 'p0',
    myPairCode: '11',
    myTeamId: 'team_1',
    chatLocked: chatLocked,
    players: players,
    teams: teams,
    incomingPairRequests: const [],
    outgoingPairRequests: const [],
    partnerMessages: const [
      PartnerMessage(
        id: 'm1',
        senderId: 'p1',
        senderName: 'Sam',
        text: 'Press HELP 🟢',
        timestamp: 1734350000,
      ),
    ],
    partnerLocked: true,
    skipVotesCount: skipVotesCount,
    skipTotalCount: skipTotalCount,
    mySkipVoted: mySkipVoted,
    wiretapAvailable: wiretapAvailable,
    wiretapLeak: wiretapLeak,
    secretDeal: secretDeal,
    lastRoundResult: lastRoundResult,
    lastTrialResult: lastTrialResult,
    gameOverSummary: phase == GamePhase.gameOver
        ? const GameOverSummary(
            winnerFaction: 'GOOD_GUYS',
            winReason: 'Bunker survived all 5 rounds!',
            originalImposterTeamId: 'team_3',
            originalImposterTeamName: 'Team Dusk',
            finalImposterTeamId: 'team_3',
            finalImposterTeamName: 'Team Dusk',
            convertedTeamHappened: false,
            betrayalReveals: [
              BetrayalPairReveal(
                teamId: 'team_1',
                teamName: 'Team Grenadine',
                playerAId: 'p0',
                playerAName: 'Alex',
                playerAChoice: BetrayalChoice.loyal,
                playerABefore: 45,
                playerAAfter: 70,
                playerBId: 'p1',
                playerBName: 'Sam',
                playerBChoice: BetrayalChoice.loyal,
                playerBBefore: 45,
                playerBAfter: 70,
                outcomeLabel: 'Mutual Loyalty (+25 pts each)',
              ),
            ],
            leaderboard: [
              LeaderboardEntry(
                rank: 1,
                playerId: 'p0',
                name: 'Alex',
                avatar: 'fox',
                teamId: 'team_1',
                teamName: 'Team Grenadine',
                wallet: 70,
                finalRole: PlayerRole.goodGuy,
                wasOriginalImposter: false,
                title: 'MVP',
              ),
            ],
          )
        : null,
  );
}

void main() {
  test('white theme palette, longer timers, and JoinEndpoint work accurately', () {
    expect(DuoTrapColors.canvas, const Color(0xFFFAF9F5));
    expect(DuoTrapColors.card, const Color(0xFFFFFFFF));
    expect(DuoTrapColors.ink, const Color(0xFF141417));
    expect(DuoTrapColors.primary, const Color(0xFFE03E2D));
    expect(DuoTrapColors.coral, DuoTrapColors.primary);
    expect(GameConstants.actionSeconds, 180);
    expect(GameConstants.trialSeconds, 240);
    expect(GameConstants.betrayalSeconds, 120);

    final am = const AppStrings(AppLanguage.am);
    expect(am.roleName(PlayerRole.goodGuy), 'ተርፊ');
    expect(am.hostGame, 'ጨዋታ ክፈት');
    expect(am.joinGame, 'ጨዋታ ግባ');

    final qr = JoinEndpoint.tryParseQr('ws://192.168.43.1:8080?pin=4829');
    expect(qr, isNotNull);
    expect(qr!.host, '192.168.43.1');
    expect(qr.port, 8080);
    expect(qr.pin, '4829');

    final manual = JoinEndpoint.tryParseManual(
      hostInput: '172.20.10.1',
      pinInput: '9012',
    );
    expect(manual, isNotNull);
    expect(manual!.toQrPayload(), 'ws://172.20.10.1:8080?pin=9012');

    expect(
      HotspotIpService.scoreCandidate('ap0', '192.168.43.1'),
      greaterThan(HotspotIpService.scoreCandidate('rmnet0', '10.10.0.5')),
    );
  });

  testWidgets('Home screen renders buttons and toggles English / Romanized Amharic', (tester) async {
    final session = DuoTrapSessionController();
    addTearDown(session.dispose);

    await tester.pumpWidget(
      DuoTrapApp(
        sessionController: session,
        identityService: _FakeIdentityService(),
      ),
    );
    await tester.pump();

    expect(find.text('DuoTrap'), findsOneWidget);
    expect(find.byType(BunkerHeroGraphic), findsOneWidget);
    expect(find.byKey(const Key('home_host_button')), findsOneWidget);
    expect(find.byKey(const Key('home_join_button')), findsOneWidget);
    expect(find.text('Host Game'), findsOneWidget);
    expect(find.text('Join Game'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_toggle_pill')));
    await tester.pump();
    expect(find.text('ጨዋታ ክፈት'), findsOneWidget);
    expect(find.text('ጨዋታ ግባ'), findsOneWidget);
  });

  testWidgets('Lobby, Action Phase chat preview & pills, Round 5 Betrayal, and GameOver render cleanly', (tester) async {
    final session = DuoTrapSessionController();
    addTearDown(session.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: LobbyScreen(
          session: session,
          state: _sampleState(phase: GamePhase.lobby),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.text('Teams (3/3+)'), findsOneWidget);
    expect(find.text('Alex & Sam'), findsWidgets);
    expect(find.text('A'), findsOneWidget);

    // Role reveal screen displays blank page with custom Survivor graphic
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: MatchScreen(
          session: session,
          state: _sampleState(phase: GamePhase.roleReveal, round: 1),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.byType(RoleRevealGraphic), findsOneWidget);
    expect(find.text('Survivor'), findsOneWidget);
    expect(find.text('Tap anywhere to continue'), findsOneWidget);

    // Action phase with unread preview, Money Bag meter, and Host Continue
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: MatchScreen(
          session: session,
          state: _sampleState(
            phase: GamePhase.action,
            round: 2,
            secretDeal: const SecretDeal(
              dealId: 'deal_03',
              type: SecretDealType.doubleStakes,
              description: 'Double Stakes: 2x points and 2x Money change.',
              roundIssued: 2,
            ),
          ),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.byType(BunkerReactorMeter), findsOneWidget);
    expect(find.byKey(const Key('match_cancel_button')), findsOneWidget);
    expect(find.text('Waiting for Host to continue...'), findsOneWidget);
    expect(find.text('Add Money'), findsOneWidget);
    expect(find.text('Steal Money'), findsOneWidget);
    expect(find.text('Sam: Press HELP 🟢'), findsOneWidget);

    await tester.tap(find.text('Sam: Press HELP 🟢'));
    await tester.pump();
    expect(find.text('Chat (Sam)'), findsOneWidget);
    for (final pill in GameConstants.quickReplies) {
      expect(find.text(pill), findsWidgets);
    }
    // Collapse chat drawer before verifying compact middle views
    await tester.tap(find.text('Chat (Sam)'));
    await tester.pump();

    // Round Summary renders cleanly with no countdown timer clutter
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: MatchScreen(
          session: session,
          state: _sampleState(
            phase: GamePhase.roundSummary,
            round: 2,
            lastRoundResult: const RoundResultSummary(
              round: 2,
              helpedCount: 2,
              stoleCount: 1,
              failedSyncCount: 0,
              previousBattery: 100,
              newBattery: 100,
              bunkerShutDown: false,
            ),
          ),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.byType(BunkerReactorMeter), findsOneWidget);

    // Trial Vote & Trial Result render cleanly with Player1 & Player2 duo names
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: MatchScreen(
          session: session,
          state: _sampleState(phase: GamePhase.trial, round: 2),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.text('Vote Imposter'), findsOneWidget);
    expect(find.text('Alex & Sam'), findsOneWidget);

    // Wiretap Spy Power opens team picker and leaked chat card renders cleanly
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: MatchScreen(
          session: session,
          state: _sampleState(
            phase: GamePhase.action,
            round: 2,
            wiretapAvailable: true,
          ),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.byKey(const Key('wiretap_open_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('wiretap_open_button')));
    await tester.pumpAndSettle();
    expect(find.text('Wiretap a Team'), findsOneWidget);
    expect(find.text('Kai & Mia'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: MatchScreen(
          session: session,
          state: _sampleState(
            phase: GamePhase.trial,
            round: 2,
            wiretapLeak: const WiretapLeak(
              targetTeamId: 'team_2',
              targetTeamName: 'Kai & Mia',
              factRound: 1,
              factType: 'CHAT',
              chatSender: 'Kai',
              chatText: 'Press STEAL 🔴',
            ),
          ),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.byKey(const Key('wiretap_leak_card')), findsOneWidget);
    expect(find.text('Kai: Press STEAL 🔴'), findsOneWidget);

    // Round 5 Betrayal locks chat
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: MatchScreen(
          session: session,
          state: _sampleState(
            phase: GamePhase.betrayal,
            round: 5,
            chatLocked: true,
          ),
          language: AppLanguage.en,
          onToggleLanguage: () {},
        ),
      ),
    );
    expect(find.text('Chat Locked'), findsOneWidget);
    expect(find.text('Stay Loyal'), findsOneWidget);
    expect(find.text('Betray'), findsOneWidget);

    // GameOver screen renders leaderboard & MVP in Amharic mode too
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDuoTrapTheme(),
        home: GameOverScreen(
          session: session,
          state: _sampleState(phase: GamePhase.gameOver, round: 5),
          language: AppLanguage.am,
          onToggleLanguage: () {},
        ),
      ),
    );
    await tester.tap(find.text('እለፍ'));
    await tester.pump();
    expect(find.text('ተርፊዎች አሸነፉ!'), findsOneWidget);
    expect(find.text('ደረጃ'), findsOneWidget);
    expect(find.text('70 ነጥብ'), findsOneWidget);
    expect(find.byKey(const Key('gameover_leave_button')), findsOneWidget);
  });
}
