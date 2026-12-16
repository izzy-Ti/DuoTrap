import 'package:duotrap/models/game_models.dart';

enum AppLanguage {
  en('EN', 'English'),
  am('AM', 'Amharigna');

  const AppLanguage(this.shortCode, this.displayName);
  final String shortCode;
  final String displayName;
}

/// Complete English (`en`) and Romanized Amharic (`am`, Amharic written in
/// English letters, e.g., `wsha`, `dmet`) translations for every UI label,
/// dynamic game event, secret deal, verdict, and title.
class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;

  bool get isAm => lang == AppLanguage.am;

  String get appTitle => 'DuoTrap';

  // Common / Language
  String get langToggleLabel => isAm ? 'EN' : 'AM';
  String get cancel => isAm ? 'Tew' : 'Cancel';
  String get save => isAm ? 'Asqemit' : 'Save';
  String get close => isAm ? 'Ziga' : 'Close';
  String get skip => isAm ? 'Elif' : 'Skip';
  String get yes => isAm ? 'Awo' : 'Yes';
  String get no => isAm ? 'Ayi' : 'No';
  String get accept => isAm ? 'Tekebel' : 'Accept';
  String get reconnecting => isAm
      ? 'Ginegnunet teqwartowal — wede Host eyetegenagne new...'
      : 'Connection lost — reconnecting to Host...';

  // Home Screen
  String get homePill =>
      isAm ? 'Yale Internet • Ye 2 Budn' : 'Offline Party Game • Teams of 2';
  String get homeHeadline => isAm
      ? 'Bunker-un asnesu.\nKeflun asbelutu.'
      : 'Power the bunker.\nOutsmart the room.';
  String get homeSub => isAm
      ? 'Be and silk hotspot abro yichewotu.'
      : 'Play together on one phone\'s hotspot.';
  String get hostGame => isAm ? 'Chewata Kifet' : 'Host Game';
  String get joinGame => isAm ? 'Chewata Giba' : 'Join Game';

  // Profile Sheet
  String get hostSheetTitle => isAm ? 'Chewata Kifet' : 'Host a Match';
  String get hostSheetSub => isAm
      ? 'Mejjemeria Wi-Fi hotspot abru (internet ayasfeligm). Ersowm yichewotalu!'
      : 'Turn on your Wi-Fi hotspot first (no internet needed). You will also play!';
  String get createRoom => isAm ? 'Kefel Fitir' : 'Create Room';
  String get nickname => isAm ? 'Sime' : 'Nickname';
  String get nicknameHint => isAm ? 'Alex' : 'Alex';
  String get enterNicknameError =>
      isAm ? 'Ebako sime yasgebu.' : 'Please enter a nickname.';
  String get pickAvatar => isAm ? 'Misil Miret' : 'Pick your icon';

  String avatarLabel(String id) {
    switch (id) {
      case 'fox':
        return isAm ? 'Kebero' : 'Fox';
      case 'owl':
        return isAm ? 'Gugut' : 'Owl';
      case 'wolf':
        return isAm ? 'Tekula' : 'Wolf';
      case 'cat':
        return isAm ? 'Dmet' : 'Cat';
      case 'raven':
        return isAm ? 'Kura' : 'Raven';
      case 'bear':
        return isAm ? 'Dib' : 'Bear';
      case 'viper':
        return isAm ? 'Ebab' : 'Viper';
      case 'hawk':
        return isAm ? 'Chilfit' : 'Hawk';
      default:
        return id;
    }
  }

  // Join Screen
  String get playerProfile =>
      isAm ? 'Ye Techawach Mereja' : 'Your Profile';
  String get tabPinIp => isAm ? 'PIN ena IP' : 'PIN & IP';
  String get tabScanQr => isAm ? 'QR Anibib' : 'Scan QR';
  String get connectHotspotTitle =>
      isAm ? 'Wede Host Hotspot Tegegenagn' : 'Join Host Hotspot';
  String get connectHotspotSub => isAm
      ? 'Mejjemeria ye Host Wi-Fi hotspot gibu, keza IP ena 4-ahaz PIN yasgebu.'
      : 'Connect to the Host\'s Wi-Fi first, then enter their IP & PIN.';
  String get hostIp => isAm ? 'Ye Host IP' : 'Host IP';
  String get pinLabel => isAm ? '4-Ahaz PIN' : '4-Digit PIN';
  String get connectToRoom => isAm ? 'Wede Kefel Giba' : 'Connect to Room';
  String get invalidIpPin => isAm
      ? 'Tikkiklegna IP ena 4-ahaz PIN yasgebu.'
      : 'Enter a valid Host IP and 4-digit PIN.';
  String get couldNotConnect => isAm
      ? 'Ke Host gar megegenagnet altechalem.'
      : 'Could not connect to Host.';
  String cameraUnavailable(String code) => isAm
      ? 'Kamera alseram ($code). PIN ena IP yiteqemu.'
      : 'Camera unavailable ($code). Use PIN & IP.';

  // Lobby Screen
  String get lobbyTitle => isAm ? 'Ye Chewata Mequoya' : 'Game Lobby';
  String playersCount(int n) =>
      isAm ? '$n Techawachoch' : '$n Players';
  String get roomPin => isAm ? 'Ye Kefel PIN' : 'Room PIN';
  String get detectingIp => isAm ? 'IP eyefelleqe new...' : 'Detecting IP...';
  String codeTag(String code) => isAm ? 'Kod #$code' : 'Code #$code';
  String get customizeTeam =>
      isAm ? 'Budnihin Astekakil' : 'Edit Team';
  String get teamName => isAm ? 'Ye Budn Sime' : 'Team Name';
  String get teamShade => isAm ? 'Ye Budn Kelem' : 'Team Color';
  String get teamEmblem => isAm ? 'Milikit' : 'Emblem';
  String teamInvite(String name) => isAm
      ? '$name ke-ante gar budn mehon yifelgal!'
      : '$name wants to team up with you!';
  String get pairCodeHintLabel =>
      isAm ? '2-Ahaz Ye Budn Kod' : '2-Digit Pair Code';
  String get pairButton => isAm ? 'Teqoragn' : 'Pair';
  String get lobbyStepUnpaired => isAm
      ? 'Deleja 1: Techawach yinku weym 2-ahaz kod asgebitew budn yisru.'
      : 'Step 1: Tap a player below or enter their 2-digit code to pair up.';
  String get lobbyStepPaired => isAm
      ? 'Zigiju new! Host chewatawun eskimjemir tebequ.'
      : 'Team locked! Waiting for the Host to start.';
  String pairedTeamsTitle(int count, int minTeams) => isAm
      ? 'Ye Teqoragnu Budnoch ($count/$minTeams+)'
      : 'Paired Teams ($count/$minTeams+)';
  String get noTeamsYet => isAm
      ? 'Genna budn alteseram.'
      : 'No teams paired yet.';
  String unpairedTitle(int count) => isAm
      ? 'Gwadenya Yemifeligu ($count)'
      : 'Looking for a Partner ($count)';
  String get youTag => isAm ? 'Ene' : 'You';
  String get invitedTag => isAm ? 'Telikowal' : 'Invited';
  String pairWithCode(String code) => isAm ? 'Teqoragn #$code' : 'Pair #$code';
  String get startGame => isAm ? 'Chewata Jemir' : 'Start Game';
  String needMoreTeams(int count, int minTeams) => isAm
      ? '$minTeams+ Budn Yasfelgal ($count/$minTeams)'
      : 'Need $minTeams+ Teams ($count/$minTeams)';
  String get waitingHostStart => isAm
      ? 'Host chewatawun eskimjemir tebequ...'
      : 'Waiting for the Host to start...';

  String teamPresetName(String id, String rawName) {
    if (!isAm) return rawName;
    switch (id) {
      case 'blue':
        return 'Budn Semayawi';
      case 'coral':
        return 'Budn Qey';
      case 'mint':
        return 'Budn Mint';
      case 'violet':
        return 'Budn Hamlawi';
      case 'gold':
        return 'Budn Werq';
      case 'sky':
        return 'Budn Berhan';
      default:
        return rawName;
    }
  }

  String teamStyleLabel(String id) {
    switch (id) {
      case 'blue':
        return isAm ? 'Semayawi' : 'Blue';
      case 'coral':
        return isAm ? 'Qey' : 'Coral';
      default:
        return id;
    }
  }

  // Match HUD & Roles
  String roundHeader(int round, int total) =>
      isAm ? 'Zure $round/$total' : 'Round $round/$total';
  String get bunkerPowerLabel =>
      isAm ? 'Ye Bunker Hayl' : 'Bunker Power';
  String pointsLabel(int pts) => isAm ? '$pts netib' : '$pts pts';
  String roleName(PlayerRole role) {
    if (role == PlayerRole.imposter) {
      return isAm ? 'Asmesay' : 'Imposter';
    }
    return isAm ? 'Tiru Sew' : 'Good Guy';
  }

  String phaseLabel(GamePhase phase) {
    switch (phase) {
      case GamePhase.secretDeal:
        return isAm ? 'Memeriya' : 'Briefing';
      case GamePhase.action:
        return isAm ? 'Mircha' : 'Choose Move';
      case GamePhase.roundSummary:
        return isAm ? 'Wutet' : 'Summary';
      case GamePhase.trial:
        return isAm ? 'Chilot ena Dimts' : 'Trial & Vote';
      case GamePhase.trialResult:
        return isAm ? 'Fird' : 'Verdict';
      case GamePhase.betrayal:
        return isAm ? 'Mecherecha' : 'Final Choice';
      case GamePhase.lobby:
      case GamePhase.gameOver:
        return '';
    }
  }

  // Secret Deal
  String get secretDealTitle =>
      isAm ? 'Mistirawi Simiminet!' : 'Secret Deal!';
  String secretDealSharedNote(String partnerName) => isAm
      ? 'Yihin kard ante ena $partnerName bicha nachihu yemitayut.'
      : 'Only you and $partnerName can see this offer.';
  String roundBriefingTitle(int round) =>
      isAm ? 'Ye Zure $round Memeriya' : 'Round $round Briefing';
  String roundBriefingBody(int seconds) => isAm
      ? 'Mistirawi simiminetoch eyetelaku new. Mircha be ${seconds}s yijemiral!'
      : 'Secret Deals are going out. Action starts in ${seconds}s!';

  String secretDealText(SecretDeal deal) {
    if (!isAm) return deal.description;
    switch (deal.type) {
      case SecretDealType.stealAndStayClean:
        return 'Be-zih zure STEAL miret. Be-qetayu chilot 0 dimts ke-agegnachihu hulettachihum +${GameConstants.stealCleanDealBonus} netib tagenyalachihu!';
      case SecretDealType.frameTeam:
        final target = deal.targetTeamName ?? 'lela budn';
        return 'Be-qetayu chilot $target endigalet adirigu — hulettachihum +${GameConstants.frameTeamDealBonus} netib tagenyalachihu!';
      case SecretDealType.doubleStakes:
        return 'Etf Hayl: Be-zih zure yemimertut mircha 2x netib ena 2x hayl lewut yisetal.';
    }
  }

  // Action Phase
  String partnerReady(String name) =>
      isAm ? '$name zegtoal ✓' : '$name ready ✓';
  String partnerPicking(String name) =>
      isAm ? '$name eyemerete new...' : '$name picking...';
  String actionInstruction(String partnerName) => isAm
      ? 'Ke $partnerName gar and aynet mircha miret (yalhonen 0 netib).'
      : 'Pick the exact same move as $partnerName or both get 0 pts.';
  String get helpTitle => isAm ? 'Bunker-un Erda' : 'Help Bunker';
  String helpReward(int bat, int pts) =>
      isAm ? '+$bat% Hayl • +$pts netib' : '+$bat% Power • +$pts pts';
  String get helpDesc => isAm
      ? 'Bunker-un lemadagn hayl chemmir.'
      : 'Recharge the bunker with your partner.';
  String get stealTitle => isAm ? 'Hayl Serek' : 'Steal Power';
  String stealReward(int bat, int pts) =>
      isAm ? '$bat% Hayl • +$pts netib' : '$bat% Power • +$pts pts';
  String get stealDesc => isAm
      ? 'Le-gil tiliq netib hayl wused.'
      : 'Drain bunker power for big personal points.';
  String lockedConfirmation(String choiceLabel, String partnerName) => isAm
      ? 'Tezegtoal: $choiceLabel — $partnerName-n tebequ'
      : 'Locked: $choiceLabel — waiting for $partnerName';

  // Round Summary
  String roundResultsTitle(int round) =>
      isAm ? 'Ye Zure $round Wutet' : 'Round $round Results';
  String get helpedLabel => isAm ? 'Yereddu' : 'Helped';
  String get stoleLabel => isAm ? 'Yeserequ' : 'Stole';
  String get missedLabel => isAm ? 'Yaltesmamu' : 'Missed';
  String failedSyncBanner(int n) => isAm
      ? '$n ${n == 1 ? 'budn' : 'budnoch'} alitesmamam!'
      : '$n ${n == 1 ? 'team' : 'teams'} failed to agree!';
  String get bunkerShutdownAlert => isAm
      ? 'Ye Bunker hayl 0% geba — Asmesayoch ashenefu!'
      : 'Bunker Power hit 0% — Imposters win!';
  String batteryUpdateLine(int drain, int prev, int next) => isAm
      ? 'Ke -$drain% qinesha behwala: $prev% → $next%'
      : 'After -$drain% drain: $prev% → $next%';

  // Trial & Vote
  String get trialTitle =>
      isAm ? 'Asmesayochu Man Nachew?' : 'Who Are the Imposters?';
  String get trialSub => isAm
      ? 'Be keflu wust aweru, keza ke-tach bemistir dimts satu.'
      : 'Talk out loud in the room, then vote secretly below.';
  String votesCount(int count) => isAm
      ? '$count ${count == 1 ? 'dimts' : 'dimtsoch'}'
      : '$count ${count == 1 ? 'vote' : 'votes'}';

  String trialHeadline(TrialResultSummary res) {
    if (!isAm) return res.headline;
    if (res.exposedTeamId == null) {
      return res.tieOccurred
          ? 'Dimts tekekele! Manim aligaletem.'
          : 'Dimts altesettem — manim aligaletem.';
    }
    final name = res.exposedTeamName ?? 'Budn';
    if (res.wasImposter == true) {
      return '$name Asmesay hono TEGALETE! (-${GameConstants.caughtImposterPenalty} netib)';
    }
    return '$name NITSUNEBRE (-${GameConstants.votedInnocentPenalty} netib)!';
  }

  // Partner Betrayal
  String get finalChoiceTitle =>
      isAm ? 'Ye Mecherecha Mircha' : 'Final Choice';
  String finalChoiceSub(String partnerName) => isAm
      ? 'Ke $partnerName-m tedebiqowal. Tamenaleh weys tikedaleh?'
      : 'Hidden from $partnerName. Stay loyal or betray?';
  String get stayLoyalTitle => isAm ? 'Tamagn Hun' : 'Stay Loyal';
  String get stayLoyalReward => isAm
      ? 'Hulettum tamagn kehonu +25 netib'
      : '+25 pts each if both stay loyal';
  String get stayLoyalDesc => isAm
      ? 'Netibihin 100% astekikileh tichimari agign.'
      : 'Keep 100% of your wallet and share the bonus.';
  String get betrayTitle => isAm ? 'Gwadenyahin Kida' : 'Betray Partner';
  String betrayReward(String partnerName) => isAm
      ? 'Ye $partnerName 50% netib wused'
      : 'Steal 50% of $partnerName\'s points';
  String get betrayDesc => isAm
      ? 'Hulettum kekedu 40% yiqensal.'
      : 'If both betray, both lose 40%.';

  // Partner Chat
  String get chatLockedTitle => isAm
      ? 'Ye Gwadenya Were Tezegtoal (Mecherecha Zure)'
      : 'Partner Chat Locked (Final Round)';
  String chatWithTitle(String name) =>
      isAm ? 'Ke $name gar Mistir Were' : 'Chat with $name';
  String chatEmptyHint(String name) => isAm
      ? 'Le $name tsef — ante ena esu bicha nachihu yemitayut.'
      : 'Message $name — only you two can see this.';
  String get chatInputHint =>
      isAm ? 'Le gwadenyah tsef...' : 'Message partner...';

  List<String> get quickReplies => isAm
      ? const [
          'HELP nika 🟢',
          'STEAL nika 🔴',
          'Simiminet wesed 🤝',
          'Normal mesel 👀',
        ]
      : GameConstants.quickReplies;

  // Private Server Notices
  String translateNotice(String raw) {
    if (!isAm) return raw;
    if (raw.contains('SECRET CONVERSION')) {
      return 'MISTIRAWI QEYER: Ahum enante addis Asmesayoch nachihu!';
    }
    if (raw.contains('EXPOSED!')) {
      return 'TEGALETACHIHU! -${GameConstants.caughtImposterPenalty} netib qenesachu ena Tiru Sew honachihu.';
    }
    if (raw.contains('WRONGFULLY ACCUSED')) {
      return 'BE-SIHTET TEKEDADACHIHU! -${GameConstants.votedInnocentPenalty} netib qenesachu.';
    }
    if (raw.contains('IMPOSTER BONUS')) {
      return 'YE ASMESAY BONUS! +${GameConstants.imposterEscapedTrialBonus} netib agenyachihu.';
    }
    if (raw.contains('SECRET DEAL PAID OUT')) {
      return 'MISTIRAWI SIMIMINET TEKAFELE! Bonus netib agenyachihu.';
    }
    return raw;
  }

  // Game Over
  String get finalRevealTitle =>
      isAm ? 'Ye Mecherecha Meglecha' : 'Final Reveal';
  String get impostersWin =>
      isAm ? 'Asmesayoch Ashenefu!' : 'Imposters Win!';
  String get goodGuysWin =>
      isAm ? 'Tiru Sewoch Ashenefu!' : 'Good Guys Win!';
  String get impostersWere =>
      isAm ? 'Asmesayochu Ye-neberut' : 'The Imposters Were';
  String get betrayalRevealTitle =>
      isAm ? 'Ye Kedat Meglecha' : 'Betrayal Reveal';
  String get loyalBadge => isAm ? 'Tamagn' : 'Loyal';
  String get betrayBadge => isAm ? 'Keda' : 'Betray';
  String get leaderboardTitle =>
      isAm ? 'Ye Ashenafiwoch Zerzir' : 'Leaderboard';
  String get playAgainKeep =>
      isAm ? 'Degimeh Techewet (Budn Asqoy)' : 'Play Again (Keep Teams)';
  String get shufflePartners =>
      isAm ? 'Gwadenyochun Qelaqil' : 'Shuffle Partners';
  String get waitingHostRematch => isAm
      ? 'Host qetayun chewata eskimjemir tebequ...'
      : 'Waiting for Host to start next match...';

  String translateWinReason(GameOverSummary summary) {
    if (!isAm) return summary.winReason;
    if (summary.winReason.contains('0%')) {
      return 'Ye Bunker hayl 0% geba — Asmesayoch wediyawnu ashenefu!';
    }
    if (summary.winnerFaction == 'IMPOSTERS') {
      return 'Bunker dinwal, gin Asmesay behubetegna netib ashenefe!';
    }
    return 'Bunker be-5-tu zuroch dinewal — Tiru Sewoch ashenefu!';
  }

  String? translatePlayerTitle(String? title) {
    if (title == null || !isAm) return title;
    switch (title) {
      case 'MVP':
        return 'Ye Chewataw Kokeb (MVP)';
      case 'Cold-Blooded Backstabber':
        return 'Tiliq Kedatenga';
      case 'Master Manipulator':
        return 'Yebela Asmesay';
      case 'Loyal Soul':
        return 'Tamagn Leb';
      default:
        return title;
    }
  }

  // How to Play Guide
  String get howToPlayTitle =>
      isAm ? 'Endet Yichewetal?' : 'How to Play';
  List<String> get howToPlayBullets => isAm
      ? const [
          '1. 2-sew budn yisru (3+ budnoch). And budn bemistir Asmesay new.',
          '2. Be-iyandandu zure ante ena gwadenyah and aynet HELP weym STEAL miret.',
          '3. Bunker-u be-zure -20% yiqensal. 0% kegeba Asmesayoch yashenefalu.',
          '4. Be-Zure 5 were yizegal — tamagn hun weym gwadenyahin kida!',
        ]
      : const [
          '1. Pair into Teams of 2 (3+ teams). One team is secretly the Imposters.',
          '2. Pick the exact same move as your partner: Help (+15% power, +10 pts) or Steal (-10% power, +35 pts).',
          '3. The Bunker drains -20% each round. If it hits 0%, Imposters win immediately.',
          '4. In Round 5 chat locks — stay loyal (+25 pts) or betray your partner to steal 50%!',
        ];
}
