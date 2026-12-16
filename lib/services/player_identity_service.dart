import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class PlayerIdentity {
  const PlayerIdentity({
    required this.playerId,
    required this.name,
    required this.avatar,
  });

  final String playerId;
  final String name;
  final String avatar;
}

/// Persists a stable `playerId` UUID across app restarts and lockouts so
/// reconnecting restores the player's exact team, wallet, and partner chat.
class PlayerIdentityService {
  static const String _keyPlayerId = 'duotrap_player_id';
  static const String _keyName = 'duotrap_player_name';
  static const String _keyAvatar = 'duotrap_player_avatar';
  static const _uuid = Uuid();

  Future<PlayerIdentity> loadOrCreate() async {
    final prefs = await SharedPreferences.getInstance();
    var playerId = prefs.getString(_keyPlayerId);
    if (playerId == null || playerId.isEmpty) {
      playerId = _uuid.v4();
      await prefs.setString(_keyPlayerId, playerId);
    }
    final name = prefs.getString(_keyName) ?? '';
    final avatar = prefs.getString(_keyAvatar) ?? 'fox';
    return PlayerIdentity(playerId: playerId, name: name, avatar: avatar);
  }

  Future<void> saveProfile({
    required String name,
    required String avatar,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name.trim());
    await prefs.setString(_keyAvatar, avatar);
  }
}
