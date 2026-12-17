import 'package:duotrap/models/game_models.dart';

enum AppLanguage {
  en('EN', 'English'),
  am('አማ', 'አማርኛ');

  const AppLanguage(this.shortCode, this.displayName);
  final String shortCode;
  final String displayName;
}

/// Complete English (`en`) and native Amharic (`am`, Ethiopic script)
/// localization with concise copy and Money pool terminology.
class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;

  bool get isAm => lang == AppLanguage.am;

  String get appTitle => 'DuoTrap';

  // Common
  String get cancel => isAm ? 'ተው' : 'Cancel';
  String get save => isAm ? 'አስቀምጥ' : 'Save';
  String get close => isAm ? 'ዝጋ' : 'Close';
  String get skip => isAm ? 'እለፍ' : 'Skip';
  String get yes => isAm ? 'አዎ' : 'Yes';
  String get no => isAm ? 'አይ' : 'No';
  String get accept => isAm ? 'ተቀበል' : 'Accept';
  String get leaveGame => isAm ? 'ጨዋታ ውጣ' : 'Leave Game';
  String get cancelGame => isAm ? 'ጨዋታ አቋርጥ' : 'Cancel Game';
  String get cancelMatchConfirm =>
      isAm ? 'ጨዋታውን ለሁሉም ይቋረጥ?' : 'End match for everyone?';
  String get leaveMatchConfirm =>
      isAm ? 'ከጨዋታው መውጣት ትፈልጋለህ?' : 'Leave this match?';
  String get reconnecting =>
      isAm ? 'ግንኙነት ተቋርጧል — በመገናኘት ላይ...' : 'Reconnecting...';

  // Home Screen
  String get homePill => isAm ? 'ያለ ኢንተርኔት • 2v2' : 'Offline • Teams of 2';
  String get homeHeadline =>
      isAm ? 'ገንዘቡን አድን። ጓደኛህን እመን።' : 'Save the Money. Outsmart the room.';
  String get hostGame => isAm ? 'ጨዋታ ክፈት' : 'Host Game';
  String get joinGame => isAm ? 'ጨዋታ ግባ' : 'Join Game';

  // Profile Sheet & Join Screen
  String get hostSheetTitle => isAm ? 'ጨዋታ ክፈት' : 'Host Game';
  String get hostSheetSub => isAm
      ? 'መጀመሪያ Wi-Fi Hotspot አብራ።'
      : 'Turn on Wi-Fi hotspot first.';
  String get createRoom => isAm ? 'ክፍል ፍጠር' : 'Create Room';
  String get nickname => isAm ? 'ስም' : 'Name';
  String get nicknameHint => isAm ? 'አሌክስ' : 'Alex';
  String get enterNicknameError => isAm ? 'ስም አስገባ።' : 'Enter a name.';
  String get pickAvatar => isAm ? 'ምስል ምረጥ' : 'Avatar';

  String avatarLabel(String id) {
    switch (id) {
      case 'fox':
        return isAm ? 'ቀበሮ' : 'Fox';
      case 'owl':
        return isAm ? 'ጉጉት' : 'Owl';
      case 'wolf':
        return isAm ? 'ተኩላ' : 'Wolf';
      case 'cat':
        return isAm ? 'ድመት' : 'Cat';
      case 'raven':
        return isAm ? 'ቁራ' : 'Raven';
      case 'bear':
        return isAm ? 'ድብ' : 'Bear';
      case 'viper':
        return isAm ? 'እባብ' : 'Viper';
      case 'hawk':
        return isAm ? 'ጭልፊት' : 'Hawk';
      default:
        return id;
    }
  }

  String get playerProfile => isAm ? 'መረጃ' : 'Profile';
  String get tabPinIp => isAm ? 'PIN እና IP' : 'PIN & IP';
  String get tabScanQr => isAm ? 'QR ስካን' : 'Scan QR';
  String get connectHotspotTitle => isAm ? 'ክፍል ግባ' : 'Connect';
  String get hostIp => isAm ? 'Host IP' : 'Host IP';
  String get pinLabel => isAm ? '4-አሃዝ PIN' : '4-Digit PIN';
  String get connectToRoom => isAm ? 'ግባ' : 'Join';
  String get invalidIpPin =>
      isAm ? 'ትክክለኛ IP እና PIN አስገባ።' : 'Enter valid IP & 4-digit PIN.';
  String get couldNotConnect =>
      isAm ? 'መገናኘት አልተቻለም።' : 'Could not connect.';
  String cameraUnavailable(String code) =>
      isAm ? 'ካሜራ አልሰራም ($code)። PIN ተጠቀም።' : 'Camera unavailable ($code). Use PIN.';

  // Lobby Screen
  String get lobbyTitle => isAm ? 'ሎቢ' : 'Lobby';
  String playersCount(int n) => isAm ? '$n ተጫዋቾች' : '$n Players';
  String get roomPin => isAm ? 'PIN' : 'PIN';
  String get detectingIp => isAm ? 'IP በመፈለግ ላይ...' : 'Detecting IP...';
  String codeTag(String code) => '#$code';
  String get customizeTeam => isAm ? 'ቡድን አስተካክል' : 'Edit Team';
  String get teamName => isAm ? 'የቡድን ስም' : 'Team Name';
  String get teamShade => isAm ? 'ቀለም' : 'Color';
  String get teamEmblem => isAm ? 'ምልክት' : 'Icon';
  String teamInvite(String name) =>
      isAm ? '$name ጋብዞሃል!' : '$name invited you!';
  String get pairCodeHintLabel => isAm ? '2-አሃዝ ኮድ' : '2-Digit Code';
  String get pairButton => isAm ? 'ተጣመር' : 'Pair';
  String get lobbyStepUnpaired =>
      isAm ? 'ጓደኛ ምረጥ ወይም ኮድ አስገባ።' : 'Tap a player or enter code to pair.';
  String get lobbyStepPaired =>
      isAm ? 'ዝግጁ! ሆስቱን ጠብቅ።' : 'Paired! Waiting for Host.';
  String pairedTeamsTitle(int count, int minTeams) =>
      isAm ? 'ቡድኖች ($count/$minTeams+)' : 'Teams ($count/$minTeams+)';
  String get noTeamsYet => isAm ? 'ገና ቡድን የለም።' : 'No teams yet.';
  String unpairedTitle(int count) =>
      isAm ? 'ያልተጣመሩ ($count)' : 'Unpaired ($count)';
  String get youTag => isAm ? 'አንተ' : 'You';
  String get invitedTag => isAm ? 'ተልኳል' : 'Invited';
  String pairWithCode(String code) => isAm ? 'ተጣመር #$code' : 'Pair #$code';
  String get startGame => isAm ? 'ጨዋታ ጀምር' : 'Start Game';
  String needMoreTeams(int count, int minTeams) =>
      isAm ? '$minTeams+ ቡድን ያስፈልጋል ($count/$minTeams)' : 'Need $minTeams+ Teams ($count/$minTeams)';
  String get waitingHostStart =>
      isAm ? 'ሆስቱን ይጠብቁ...' : 'Waiting for Host...';

  String teamPresetName(String id, String rawName) => rawName;

  String teamStyleLabel(String id) {
    switch (id) {
      case 'blue':
        return isAm ? 'ሰማያዊ' : 'Blue';
      case 'coral':
        return isAm ? 'ቀይ' : 'Red';
      default:
        return id;
    }
  }

  // Match HUD & Roles
  String roundHeader(int round, int total) =>
      isAm ? 'ዙር $round/$total' : 'Round $round/$total';
  String get hpLabel => isAm ? 'የጋራ ገንዘብ' : 'Shared Money';
  String pointsLabel(int pts) => isAm ? '$pts ነጥብ' : '$pts pts';
  String get hostContinue => isAm ? 'ቀጥል' : 'Continue';
  String get waitingHostContinue =>
      isAm ? 'ሆስቱ እስኪቀጥል ይጠብቁ...' : 'Waiting for Host to continue...';
  String get roleRevealTap =>
      isAm ? 'ለመቀጠል እዚህ ንካ' : 'Tap anywhere to continue';
  String roleRevealWaiting(int count, int total) => isAm
      ? 'ዝግጁ ($count/$total) · ሌሎችን በመጠበቅ ላይ...'
      : 'Ready ($count/$total) · Waiting for others...';
  String get roleImposterDesc => isAm
      ? 'ገንዘቡን 0% አድርግ ወይም በብዙ ነጥብ አሸንፍ።'
      : 'Drop Money to 0% or finish richest.';
  String get roleSurvivorDesc => isAm
      ? 'በ5ቱ ዙር ገንዘቡን አድን።'
      : 'Keep shared Money above 0% through Round 5.';
  String roleName(PlayerRole role) {
    if (role == PlayerRole.imposter) {
      return isAm ? 'አስመሳይ' : 'Imposter';
    }
    return isAm ? 'ተርፊ' : 'Survivor';
  }

  String phaseLabel(GamePhase phase) {
    switch (phase) {
      case GamePhase.roleReveal:
        return isAm ? 'ሚና' : 'Role';
      case GamePhase.secretDeal:
        return isAm ? 'ስምምነት' : 'Deal';
      case GamePhase.action:
        return isAm ? 'ምርጫ' : 'Action';
      case GamePhase.roundSummary:
        return isAm ? 'ውጤት' : 'Result';
      case GamePhase.trial:
        return isAm ? 'ድምጽ' : 'Trial';
      case GamePhase.trialResult:
        return isAm ? 'ፍርድ' : 'Verdict';
      case GamePhase.betrayal:
        return isAm ? 'መጨረሻ' : 'Betrayal';
      case GamePhase.lobby:
      case GamePhase.gameOver:
        return '';
    }
  }

  // Secret Deal
  String get secretDealTitle =>
      isAm ? 'ሚስጥራዊ ስምምነት' : 'Secret Deal';
  String get wiretapBadge => isAm ? 'የስለላ ኃይል' : 'Spy Power';
  String get wiretapButton => isAm ? 'ሰልል' : 'Wiretap';
  String get wiretapSheetTitle =>
      isAm ? 'የሚሰለል ቡድን ምረጥ' : 'Wiretap a Team';
  String get wiretapSheetSub => isAm
      ? '1 እውነተኛ መረጃ ይመልከቱ — እውነት ወይም ውሸት መናገር ይችላሉ!'
      : 'See 1 real fact. Tell the truth — or lie.';
  String get wiretapLeakTitle => isAm ? 'የስለላ ውጤት' : 'Wiretap Leak';
  String get wiretapHiddenLabel =>
      isAm ? 'መረጃ ተደብቋል (ለማየት ንካ)' : 'Leak hidden (tap to view)';
  String wiretapMovedText(String teamName, String? rawMove) {
    final moveLabel = switch (rawMove) {
      'HELP' => helpTitle,
      'STEAL' => stealTitle,
      _ => isAm ? 'አልተስማሙም' : 'Missed',
    };
    return isAm
        ? '$teamName ባለፈው ዙር "$moveLabel" መርጠዋል።'
        : '$teamName pressed $moveLabel last round.';
  }

  String wiretapChatCaption(String teamName) =>
      isAm ? 'ከ$teamName የሾለከ ቻት' : 'Chat screenshot · $teamName';
  String secretDealSharedNote(String partnerName) => isAm
      ? 'ለአንተ እና ለ$partnerName ብቻ'
      : 'Only you & $partnerName see this';
  String roundBriefingTitle(int round) =>
      isAm ? 'ዙር $round' : 'Round $round';
  String roundBriefingBody(int seconds) =>
      isAm ? 'በ$seconds ሰ ይጀምራል...' : 'Starting in ${seconds}s...';

  String secretDealText(SecretDeal deal) {
    if (!isAm) return deal.description;
    switch (deal.type) {
      case SecretDealType.stealAndStayClean:
        return 'በዚህ ዙር ስረቅ ምረጥ። በችሎቱ 0 ድምጽ ካገኛችሁ +${GameConstants.stealCleanDealBonus} ነጥብ!';
      case SecretDealType.frameTeam:
        final target = deal.targetTeamName ?? 'ሌላ ቡድን';
        return '$target በችሎቱ እንዲጋለጥ አድርጉ — +${GameConstants.frameTeamDealBonus} ነጥብ!';
      case SecretDealType.doubleStakes:
        return 'እጥፍ: በዚህ ዙር 2x ነጥብ እና 2x ገንዘብ ለውጥ!';
    }
  }

  // Action Phase
  String partnerReady(String name) => isAm ? '$name ዝግጁ ✓' : '$name ready ✓';
  String partnerPicking(String name) =>
      isAm ? '$name በመምረጥ ላይ...' : '$name picking...';
  String actionInstruction(String partnerName) => isAm
      ? 'ከ$partnerName ጋር አንድ አይነት ምረጥ'
      : 'Match $partnerName\'s move';
  String get helpTitle => isAm ? 'ገንዘብ ጨምር' : 'Add Money';
  String helpReward(int hp, int pts) =>
      isAm ? '+$hp% ገንዘብ • +$pts ነጥብ' : '+$hp% Money • +$pts pts';
  String get stealTitle => isAm ? 'ገንዘብ ስረቅ' : 'Steal Money';
  String stealReward(int hp, int pts) =>
      isAm ? '$hp% ገንዘብ • +$pts ነጥብ' : '$hp% Money • +$pts pts';
  String lockedConfirmation(String choiceLabel, String partnerName) => isAm
      ? 'ተመርጧል: $choiceLabel'
      : 'Locked: $choiceLabel';

  // Round Summary
  String roundResultsTitle(int round) =>
      isAm ? 'ዙር $round ውጤት' : 'Round $round Result';
  String get helpedLabel => isAm ? 'ጨመሩ' : 'Added';
  String get stoleLabel => isAm ? 'ሰረቁ' : 'Stole';
  String get missedLabel => isAm ? 'ተለያዩ' : 'Missed';
  String failedSyncBanner(int n) =>
      isAm ? '$n ቡድን አልተስማማም!' : '$n failed to match!';
  String get hpZeroAlert =>
      isAm ? 'ገንዘቡ 0% ደረሰ — አስመሳዮች አሸነፉ!' : 'Money hit 0% — Imposters win!';
  String hpUpdateLine(int drain, int prev, int next) => isAm
      ? 'ከ-$drain% ቅነሳ በኋላ: $prev% → $next%'
      : 'After -$drain%: $prev% → $next%';

  // Trial & Vote
  String get trialTitle => isAm ? 'አስመሳዩን ምረጥ' : 'Vote Imposter';
  String get trialSub => isAm ? 'ተነጋገሩና ድምጽ ስጡ።' : 'Discuss & vote secretly.';
  String votesCount(int count) => isAm ? '$count ድምጽ' : '$count votes';

  String trialHeadline(TrialResultSummary res) {
    if (!isAm) return res.headline;
    if (res.exposedTeamId == null) {
      return res.tieOccurred ? 'ድምጽ ተመሳሰለ!' : 'ምንም ድምጽ የለም።';
    }
    final name = res.exposedTeamName ?? 'ቡድን';
    if (res.wasImposter == true) {
      return '$name አስመሳይ ሆኖ ተጋለጠ! (-${GameConstants.caughtImposterPenalty} ነጥብ)';
    }
    return '$name ንጹህ ነበር (-${GameConstants.votedInnocentPenalty} ነጥብ)!';
  }

  // Partner Betrayal
  String get finalChoiceTitle => isAm ? 'የመጨረሻ ምርጫ' : 'Final Choice';
  String finalChoiceSub(String partnerName) =>
      isAm ? 'ከ$partnerName ተደብቋል።' : 'Hidden from $partnerName.';
  String get stayLoyalTitle => isAm ? 'ታማኝ ሁን' : 'Stay Loyal';
  String get stayLoyalReward =>
      isAm ? 'ሁለቱም ታማኝ = +25 ነጥብ' : 'Both loyal = +25 pts';
  String get betrayTitle => isAm ? 'ክዳ' : 'Betray';
  String betrayReward(String partnerName) =>
      isAm ? 'የ$partnerName 50% ስረቅ' : 'Steal 50% of $partnerName';

  // Partner Chat
  String get chatLockedTitle =>
      isAm ? 'ቻት ተቆልፏል' : 'Chat Locked';
  String chatWithTitle(String name) => isAm ? 'ቻት ($name)' : 'Chat ($name)';
  String chatEmptyHint(String name) =>
      isAm ? 'ለ$name ጻፍ' : 'Message $name';
  String get chatInputHint => isAm ? 'ጻፍ...' : 'Message...';

  List<String> get quickReplies => isAm
      ? const [
          'HELP ንካ 🟢',
          'STEAL ንካ 🔴',
          'ስምምነቱን ውሰድ 🤝',
          'ኖርማል ምሰል 👀',
        ]
      : GameConstants.quickReplies;

  // Private Server Notices
  String translateNotice(String raw) {
    if (!isAm) return raw;
    if (raw.contains('SECRET CONVERSION')) {
      return 'አሁን እናንተ አዲስ አስመሳዮች ናችሁ!';
    }
    if (raw.contains('EXPOSED!')) {
      return 'ተጋልጣችኋል! -${GameConstants.caughtImposterPenalty} ነጥብ።';
    }
    if (raw.contains('WRONGFULLY ACCUSED')) {
      return 'በስህተት ተመረጣችሁ! -${GameConstants.votedInnocentPenalty} ነጥብ።';
    }
    if (raw.contains('IMPOSTER BONUS')) {
      return 'የአስመሳይ ቦነስ! +${GameConstants.imposterEscapedTrialBonus} ነጥብ።';
    }
    if (raw.contains('SECRET DEAL PAID OUT')) {
      return 'ሚስጥራዊ ስምምነት ተሳካ! ቦነስ ነጥብ።';
    }
    return raw;
  }

  // Game Over
  String get finalRevealTitle => isAm ? 'ውጤት' : 'Final Reveal';
  String get impostersWin =>
      isAm ? 'አስመሳዮች አሸነፉ!' : 'Imposters Win!';
  String get goodGuysWin =>
      isAm ? 'ተርፊዎች አሸነፉ!' : 'Survivors Win!';
  String get impostersWere => isAm ? 'አስመሳዮቹ' : 'Imposters';
  String get betrayalRevealTitle => isAm ? 'ክህደት' : 'Betrayals';
  String get loyalBadge => isAm ? 'ታማኝ' : 'Loyal';
  String get betrayBadge => isAm ? 'ከዳ' : 'Betrayed';
  String get leaderboardTitle => isAm ? 'ደረጃ' : 'Leaderboard';
  String get playAgainKeep => isAm ? 'ደግመህ ተጫወት' : 'Play Again';
  String get shufflePartners => isAm ? 'ቡድን ቀላቅል' : 'Shuffle Teams';

  String translateWinReason(GameOverSummary summary) {
    if (!isAm) return summary.winReason;
    if (summary.winReason.contains('0%')) {
      return 'ገንዘቡ 0% ደረሰ — አስመሳዮች አሸነፉ!';
    }
    if (summary.winnerFaction == 'IMPOSTERS') {
      return 'አስመሳይ በከፍተኛ ነጥብ አሸነፈ!';
    }
    return 'ገንዘቡ በ5ቱ ዙር ተረፈ!';
  }

  String translateError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('own team')) {
      return isAm ? 'በራስህ ቡድን ላይ መምረጥ አትችልም።' : 'Pick another team — not your own.';
    }
    if (lower.contains('not active') || lower.contains('phase')) {
      return isAm ? 'ዙሩ ቀድሞ አልፏል።' : 'That step just moved forward.';
    }
    if (lower.contains('chat is locked')) {
      return isAm ? 'በዙር 5 ቻት ተቆልፏል።' : 'Partner chat is locked for Round 5.';
    }
    if (lower.contains('not connected') || lower.contains('socket')) {
      return isAm ? 'ግንኙነቱን በማደስ ላይ...' : 'Refreshing connection...';
    }
    if (lower.contains('pin')) {
      return invalidIpPin;
    }
    return isAm ? 'እባክህ እንደገና ሞክር።' : raw;
  }

  String? translatePlayerTitle(String? title) {
    if (title == null || !isAm) return title;
    switch (title) {
      case 'MVP':
        return 'ኮከብ (MVP)';
      case 'Cold-Blooded Backstabber':
        return 'ትልቅ ከዳተኛ';
      case 'Master Manipulator':
        return 'ብልጥ አስመሳይ';
      case 'Loyal Soul':
        return 'ታማኝ';
      default:
        return title;
    }
  }

  // How to Play
  String get howToPlayTitle => isAm ? 'አጨዋወት' : 'How to Play';
  List<String> get howToPlayBullets => isAm
      ? const [
          '1. 2-ሰው ቡድን ሁኑ። አንድ ቡድን አስመሳይ ነው።',
          '2. ከጓደኛህ ጋር አንድ አይነት (ገንዘብ ጨምር / ስረቅ) ምረጥ።',
          '3. በዙር -20% ገንዘብ ይቀንሳል። 0% ከደረሰ አስመሳዮች ያሸንፋሉ።',
          '4. በዙር 5 ቻት ይዘጋል — ታማኝ ሁን ወይም ክዳ!',
        ]
      : const [
          '1. Pair into Teams of 2. One team is secretly the Imposters.',
          '2. Match your partner\'s move: Add Money (+15% Money, +10 pts) or Steal (-10% Money, +35 pts).',
          '3. Shared Money drops -20% every round. At 0%, Imposters win immediately.',
          '4. In Round 5 chat locks — Stay Loyal (+25 pts) or Betray (steal 50%)!',
        ];
}
